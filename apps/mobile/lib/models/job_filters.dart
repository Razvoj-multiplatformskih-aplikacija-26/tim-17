import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

export 'package:domain/domain.dart' show JobCategory, JobFilters, JobSort, PayType, WorkShift;

const serbianCities = [
  'Beograd',
  'Novi Sad',
  'Niš',
  'Kragujevac',
  'Subotica',
  'Zrenjanin',
  'Pančevo',
  'Čačak',
  'Kraljevo',
  'Novi Pazar',
  'Leskovac',
  'Smederevo',
];

extension WorkShiftIcon on WorkShift {
  IconData get icon => switch (this) {
    WorkShift.morning => Icons.wb_sunny_outlined,
    WorkShift.afternoon => Icons.wb_twilight_rounded,
    WorkShift.night => Icons.nightlight_outlined,
    WorkShift.weekend => Icons.weekend_outlined,
    WorkShift.flexible => Icons.schedule_rounded,
  };
}

extension PayTypeIcon on PayType {
  IconData get icon => switch (this) {
    PayType.daily => Icons.payments_outlined,
    PayType.hourly => Icons.timer_outlined,
    PayType.perTask => Icons.task_alt_rounded,
  };
}

extension JobCategoryIcon on JobCategory {
  IconData get icon => switch (this) {
    JobCategory.hospitality => Icons.local_cafe_outlined,
    JobCategory.retail => Icons.storefront_outlined,
    JobCategory.warehouse => Icons.inventory_2_outlined,
    JobCategory.promotion => Icons.campaign_outlined,
    JobCategory.office => Icons.desk_outlined,
    JobCategory.delivery => Icons.delivery_dining_outlined,
    JobCategory.events => Icons.celebration_outlined,
    JobCategory.it => Icons.code_rounded,
  };
}

extension JobSortIcon on JobSort {
  IconData get icon => switch (this) {
    JobSort.newest => Icons.fiber_new_outlined,
    JobSort.payHighest => Icons.trending_up_rounded,
    JobSort.payLowest => Icons.trending_down_rounded,
    JobSort.dailyHighest => Icons.payments_outlined,
    JobSort.hoursShortest => Icons.hourglass_bottom_rounded,
    JobSort.hoursLongest => Icons.hourglass_top_rounded,
    JobSort.startSoonest => Icons.event_available_outlined,
  };
}
