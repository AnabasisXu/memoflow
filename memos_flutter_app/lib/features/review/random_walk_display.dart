import 'package:flutter/material.dart';

import '../../core/app_localization.dart';
import '../../data/models/app_preferences.dart';
import '../../i18n/strings.g.dart';

int exactDaysAgo(DateTime target, DateTime now) {
  return DateUtils.dateOnly(now).difference(DateUtils.dateOnly(target)).inDays;
}

String formatExactDaysAgo(int days, AppLanguage language) {
  return trByLanguageKey(
    language: language,
    key: 'legacy.msg_random_walk_days_ago_exact',
    params: {'days': days},
  );
}

String resolveDayPeriod(DateTime dt, BuildContext context) {
  final hour = dt.hour;
  if (hour >= 5 && hour < 8) {
    return context.t.strings.legacy.msg_random_walk_day_period_dawn;
  }
  if (hour >= 8 && hour < 11) {
    return context.t.strings.legacy.msg_random_walk_day_period_morning;
  }
  if (hour >= 11 && hour < 13) {
    return context.t.strings.legacy.msg_random_walk_day_period_noon;
  }
  if (hour >= 13 && hour < 17) {
    return context.t.strings.legacy.msg_random_walk_day_period_afternoon;
  }
  if (hour >= 17 && hour < 19) {
    return context.t.strings.legacy.msg_random_walk_day_period_dusk;
  }
  return context.t.strings.legacy.msg_random_walk_day_period_night;
}

String normalizeCreatorFallback(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  if (trimmed.contains('/')) {
    final parts = trimmed.split('/');
    final last = parts.isEmpty ? trimmed : parts.last.trim();
    if (last.isNotEmpty) return last;
  }
  return trimmed;
}

