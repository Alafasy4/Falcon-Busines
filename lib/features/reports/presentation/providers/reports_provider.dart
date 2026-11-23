import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:falcon_business/features/reports/domain/models/report_summary.dart';
import 'package:falcon_business/features/business/presentation/providers/business_provider.dart';
import 'package:falcon_business/features/reports/data/services/report_service.dart';
import 'package:falcon_business/services/supabase/supabase_service.dart';

class ReportPeriodNotifier extends Notifier<DateTimeRange> {
  @override
  DateTimeRange build() {
    final now = DateTime.now();
    return DateTimeRange(
      start: DateTime(now.year, now.month, 1),
      end: now,
    );
  }

  void setRange(DateTimeRange range) {
    state = range;
  }
}

final reportPeriodProvider = NotifierProvider.autoDispose<ReportPeriodNotifier, DateTimeRange>(ReportPeriodNotifier.new);

final reportServiceProvider = Provider((ref) => ReportService(SupabaseService.client));

final reportSummaryProvider = FutureProvider.autoDispose<ReportSummary>((ref) async {
  final isAdmin = ref.watch(isAdminProvider);

  if (!isAdmin) {
    return ReportSummary.empty();
  }

  final business = ref.watch(tenantBusinessProvider).value;
  if (business == null) return ReportSummary.empty();

  final period = ref.watch(reportPeriodProvider);
  return await ref.read(reportServiceProvider).getSummary(business.id, period);
});

final masterReportSummaryProvider = FutureProvider.autoDispose<ReportSummary>((ref) async {
  final membershipsAsync = ref.watch(userBusinessesMembershipProvider);
  final memberships = membershipsAsync.value;
  if (memberships == null || memberships.isEmpty) return ReportSummary.empty();

  final period = ref.watch(reportPeriodProvider);
  final reportService = ref.read(reportServiceProvider);

  try {
    final summaries = await Future.wait(
      memberships.map((m) => reportService.getSummary(m['business_id'] as String, period)),
    );

    return summaries.fold<ReportSummary>(ReportSummary.empty(), (prev, element) => prev + element);
  } catch (e) {
    return ReportSummary.empty();
  }
});
