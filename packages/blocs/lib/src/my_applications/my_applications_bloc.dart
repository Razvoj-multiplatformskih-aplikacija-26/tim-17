import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';
import 'package:use_cases/use_cases.dart';

part 'my_applications_event.dart';
part 'my_applications_state.dart';

final class MyApplicationsBloc extends Bloc<MyApplicationsEvent, MyApplicationsState> {
  MyApplicationsBloc({
    required this.watchMyApplications,
    required this.refreshMyApplications,
    required this.acknowledgeRejection,
    required this.withdrawApplication,
    this.refreshEvery,
    this._student,
  }) : super(const MyApplicationsLoading()) {
    on<MyApplicationsStudentChanged>((event, emit) async {
      _student = event.student;
      await _follow(emit);
    });
    on<MyApplicationsRequested>((event, emit) => _follow(emit));
    on<MyApplicationsRetried>((event, emit) async {
      if (state is! MyApplicationsReady) emit(const MyApplicationsLoading());
      await _refresh(emit);
    });
    on<MyApplicationsRefreshed>((event, emit) async {
      try {
        await _refresh(emit);
      } finally {
        event._handled.complete();
      }
    });
    on<_MyApplicationsArrived>(_onArrived);
    on<MyApplicationsFilterChanged>((event, emit) {
      final current = state;
      if (current is MyApplicationsLoaded) emit(current.copyWith(filter: () => event.status));
    });
    on<WithdrawRequested>(_onWithdrawRequested);
    on<MyApplicationsRejectionAcknowledged>((event, emit) => acknowledgeRejection(event.changeKey));
    on<MyApplicationsNoticeAcknowledged>((event, emit) {
      final current = state;
      if (current is MyApplicationsLoaded && current.notice != null) emit(current.copyWith(notice: () => null));
    });
  }

  final WatchMyApplications watchMyApplications;
  final RefreshMyApplications refreshMyApplications;
  final AcknowledgeRejection acknowledgeRejection;
  final WithdrawApplication withdrawApplication;
  final Duration? refreshEvery;
  User? _student;
  StreamSubscription<ApplicationsSnapshot?>? _feed;
  Timer? _poll;
  Object? _refreshFailure;

  User? get student => _student;

  Future<void> _follow(Emitter<MyApplicationsState> emit) async {
    final previous = _feed;
    _feed = null;
    unawaited(previous?.cancel());
    _poll?.cancel();
    _refreshFailure = null;
    emit(const MyApplicationsLoading());
    final student = _student;
    if (student == null) return;
    _feed = watchMyApplications(student).listen((snapshot) => add(_MyApplicationsArrived(student, snapshot)));
    if (refreshEvery case final every?) _poll = Timer.periodic(every, (_) => add(MyApplicationsRefreshed()));
    await _refresh(emit);
  }

  void _onArrived(_MyApplicationsArrived event, Emitter<MyApplicationsState> emit) {
    final snapshot = event.snapshot;
    if (event.student != _student || snapshot == null) return;
    final current = state;
    final failure = _refreshFailure;
    if (snapshot.records.isEmpty) {
      emit(
        MyApplicationsEmpty(
          refreshedAt: snapshot.refreshedAt,
          refreshFailure: failure,
          rejections: snapshot.rejections,
        ),
      );
      return;
    }
    emit(switch (current) {
      MyApplicationsLoaded() => current.copyWith(
        applications: snapshot.records,
        pending: snapshot.pending,
        refreshedAt: snapshot.refreshedAt,
        refreshFailure: () => failure,
        rejections: snapshot.rejections,
      ),
      _ => MyApplicationsLoaded(
        applications: snapshot.records,
        pending: snapshot.pending,
        refreshedAt: snapshot.refreshedAt,
        refreshFailure: failure,
        rejections: snapshot.rejections,
      ),
    });
  }

  Future<void> _refresh(Emitter<MyApplicationsState> emit) async {
    final student = _student;
    if (student == null) return;
    try {
      await refreshMyApplications(student);
      if (student != _student) return;
      _refreshFailure = null;
      final current = state;
      if (current is MyApplicationsReady && current.refreshFailure != null) emit(current.withRefreshFailure(null));
    } on Exception catch (cause) {
      if (student != _student) return;
      _refreshFailure = cause;
      final current = state;
      emit(switch (current) {
        MyApplicationsReady() => current.withRefreshFailure(cause),
        _ => MyApplicationsFailure(cause),
      });
    }
  }

  Future<void> _onWithdrawRequested(WithdrawRequested event, Emitter<MyApplicationsState> emit) async {
    final current = state;
    final student = _student;
    if (current is! MyApplicationsLoaded || current.isBusy || student == null) return;
    emit(current.copyWith(withdrawingId: () => event.id, notice: () => null));
    final Result<ApplicationRecord> result;
    try {
      result = await withdrawApplication(id: event.id, by: student);
    } on Exception catch (cause) {
      if (state case final MyApplicationsLoaded latest) {
        emit(latest.copyWith(withdrawingId: () => null, notice: () => WithdrawFailed(cause)));
      }
      return;
    }
    final latest = state;
    if (latest is! MyApplicationsLoaded) return;
    switch (result) {
      case Success(:final value):
        emit(
          latest.copyWith(
            applications: [for (final record in latest.applications) record.id == value.id ? value : record],
            withdrawingId: () => null,
            notice: () => ApplicationWithdrawn(value),
          ),
        );
      case Failure(:final error):
        emit(latest.copyWith(withdrawingId: () => null, notice: () => WithdrawRejected(error)));
    }
    await _refresh(emit);
  }

  @override
  Future<void> close() async {
    _poll?.cancel();
    await _feed?.cancel();
    return super.close();
  }
}
