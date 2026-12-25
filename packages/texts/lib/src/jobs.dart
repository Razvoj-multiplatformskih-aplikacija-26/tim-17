import 'package:domain/domain.dart';

import 'serbian.dart';

String hourlyPayLabel(int dinars) => '$dinars RSD/h';

String jobsCountLabel(int count) => '$count ${pluralize(count, one: 'oglas', few: 'oglasa', many: 'oglasa')}';

extension WorkShiftLabel on WorkShift {
  String get label => switch (this) {
    WorkShift.morning => 'Prva smena',
    WorkShift.afternoon => 'Druga smena',
    WorkShift.night => 'Noćna smena',
    WorkShift.weekend => 'Vikend',
    WorkShift.flexible => 'Fleksibilno',
  };
}

extension PayTypeLabel on PayType {
  String get label => switch (this) {
    PayType.daily => 'Dnevnica',
    PayType.hourly => 'Po satu',
    PayType.perTask => 'Po zadatku',
  };
}

extension JobCategoryLabel on JobCategory {
  String get label => switch (this) {
    JobCategory.hospitality => 'Ugostiteljstvo',
    JobCategory.retail => 'Prodaja',
    JobCategory.warehouse => 'Magacin',
    JobCategory.promotion => 'Promocije',
    JobCategory.office => 'Administracija',
    JobCategory.delivery => 'Dostava',
    JobCategory.events => 'Događaji',
    JobCategory.it => 'IT',
  };
}

extension JobSortLabel on JobSort {
  String get label => switch (this) {
    JobSort.newest => 'Najnovije',
    JobSort.payHighest => 'Najveća satnica',
    JobSort.payLowest => 'Najmanja satnica',
    JobSort.dailyHighest => 'Najveća dnevnica',
    JobSort.hoursShortest => 'Najkraće radno vreme',
    JobSort.hoursLongest => 'Najduže radno vreme',
    JobSort.startSoonest => 'Najskoriji početak',
  };
}
