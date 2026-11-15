
import 'package:adminplayzone/features/reports/presentation/blocs/bloc/reports_bloc.dart';
import 'package:adminplayzone/features/reports/presentation/blocs/bloc/reports_event.dart';
import 'package:adminplayzone/features/reports/presentation/widgets/regular_customers_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:simple_animations/animation_builder/play_animation_builder.dart';

import '../widgets/reports_header.dart';
import '../widgets/reports_date_filter.dart';
import '../widgets/reports_overview_section.dart';
import '../widgets/revenue_statistics_section.dart';
import '../widgets/top_customers_section.dart';

enum ReportsView {
  overview,
  revenue,
  fields,
  customers,
  regularCustomers,
  bookings,
}

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  late DateTime _startDate;
  late DateTime _endDate;

  ReportsView _selectedView = ReportsView.overview;

  // تغيير هذا الرقم يجبر تقرير العملاء المعتادين على التحديث.
  int _refreshKey = 0;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();

    _startDate = DateTime(now.year, now.month, 1);
    _endDate = DateTime(now.year, now.month, now.day);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadReport();
      }
    });
  }

  // تحميل التقرير المحدد.
  void _loadReport() {
    if (!mounted) return;

    // تقرير العملاء المعتادين يجلب بياناته داخل الـ Widget.
    if (_selectedView == ReportsView.regularCustomers) {
      return;
    }

    final bloc = context.read<ReportsBloc>();

    switch (_selectedView) {
      case ReportsView.overview:
        bloc.add(
          LoadStatisticsOverview(
            startDate: _startDate,
            endDate: _endDate,
          ),
        );
        break;

      case ReportsView.revenue:
        bloc.add(
          LoadRevenueStatistics(
            startDate: _startDate,
            endDate: _endDate,
          ),
        );
        break;

      case ReportsView.fields:
        bloc.add(
          LoadFieldStatistics(
            startDate: _startDate,
            endDate: _endDate,
          ),
        );
        break;

      case ReportsView.customers:
        bloc.add(
          LoadTopCustomers(
            startDate: _startDate,
            endDate: _endDate,
          ),
        );
        break;

      case ReportsView.regularCustomers:
        break;

      case ReportsView.bookings:
        bloc.add(
          LoadBookingsReport(
            startDate: _startDate,
            endDate: _endDate,
          ),
        );
        break;
    }
  }

  // تحديث التقرير الحالي.
  Future<void> _refreshReport() async {
    if (!mounted) return;

    if (_selectedView == ReportsView.regularCustomers) {
      setState(() {
        _refreshKey++;
      });
    } else {
      _loadReport();
    }
  }

  String _viewTitle(ReportsView view) {
    switch (view) {
      case ReportsView.overview:
        return 'نظرة عامة';
      case ReportsView.revenue:
        return 'الإيرادات';
      case ReportsView.fields:
        return 'إحصائيات الملاعب';
      case ReportsView.customers:
        return 'أفضل العملاء';
      case ReportsView.regularCustomers:
        return 'العملاء المعتادين';
      case ReportsView.bookings:
        return 'تقرير الحجوزات';
    }
  }

  void _selectView(ReportsView? view) {
    if (view == null || view == _selectedView) return;

    setState(() {
      _selectedView = view;
    });

    _loadReport();
  }

  String _formatMoney(num value) {
    return '${NumberFormat('#,##0.##').format(value)} ريال';
  }

  String _formatDate(DateTime date) {
    return DateFormat('yyyy/MM/dd').format(date);
  }

  String _statusTitle(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'قيد الانتظار';
      case 'confirmed':
        return 'مؤكد';
      case 'completed':
        return 'مكتمل';
      case 'cancelled':
        return 'ملغي';
      case 'no_show':
        return 'لم يحضر';
      default:
        return status;
    }
  }

  Color _statusColor(BuildContext context, String status) {
    final colors = Theme.of(context).colorScheme;

    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'completed':
        return colors.primary;
      case 'pending':
        return colors.tertiary;
      case 'cancelled':
      case 'no_show':
        return colors.error;
      default:
        return colors.onSurfaceVariant;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الإحصائيات'),
          centerTitle: false,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: RefreshIndicator(
              onRefresh: _refreshReport,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  ReportsHeader(onRefresh: _refreshReport),
                  const SizedBox(height: 20),

                  // اختيار نوع التقرير.
                  DropdownButtonFormField<ReportsView>(
                    initialValue: _selectedView,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'نوع التقرير',
                      prefixIcon: Icon(Icons.insert_chart_outlined),
                      border: OutlineInputBorder(),
                    ),
                    items: ReportsView.values.map((view) {
                      return DropdownMenuItem<ReportsView>(
                        value: view,
                        child: Text(_viewTitle(view)),
                      );
                    }).toList(),
                    onChanged: _selectView,
                  ),

                  const SizedBox(height: 12),

                  // اختيار الفترة الزمنية المشتركة.
                  ReportsDateFilter(
                    startDate: _startDate,
                    endDate: _endDate,
                    onStartDateChanged: (date) {
                      setState(() {
                        _startDate = date;

                        if (_startDate.isAfter(_endDate)) {
                          _endDate = date;
                        }
                      });
                    },
                    onEndDateChanged: (date) {
                      setState(() {
                        _endDate = date;

                        if (_endDate.isBefore(_startDate)) {
                          _startDate = date;
                        }
                      });
                    },
                    onApply: _loadReport,
                  ),

                  const SizedBox(height: 24),

                  // تقرير العملاء المعتادين يستقبل التاريخ من الصفحة.
                  if (_selectedView == ReportsView.regularCustomers)
                    RegularCustomersSection(
                      startDate: _startDate,
                      endDate: _endDate,
                      refreshKey: _refreshKey,
                    )
                  else
                    BlocBuilder<ReportsBloc, ReportsState>(
                      builder: (context, state) {
                        if (state is ReportsLoading) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 64),
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        if (state is ReportsError) {
                          return _buildErrorState(
                            context,
                            state.message,
                          );
                        }

                        // نظرة عامة.
                        if (_selectedView == ReportsView.overview &&
                            state is StatisticsOverviewLoaded) {
                          return ReportsOverviewSection(
                            data: state.data,
                          );
                        }

                        // الإيرادات.
                        if (_selectedView == ReportsView.revenue &&
                            state is RevenueStatisticsLoaded) {
                          return RevenueStatisticsSection(
                            data: state.data,
                          );
                        }

                        // إحصائيات الملاعب.
                        if (_selectedView == ReportsView.fields &&
                            state is FieldStatisticsLoaded) {
                          return _buildFieldStatistics(
                            context,
                            state.data,
                          );
                        }

                        // أفضل العملاء.
                        if (_selectedView == ReportsView.customers &&
                            state is TopCustomersLoaded) {
                          return TopCustomersSection(
                            customers: state.data,
                          );
                        }

                        // تقرير الحجوزات.
                        if (_selectedView == ReportsView.bookings &&
                            state is BookingsReportLoaded) {
                          return _buildBookingsReport(
                            context,
                            state.data,
                          );
                        }

                        return _buildEmptyState(
                          context,
                          icon: Icons.insert_chart_outlined,
                          title: 'لا توجد بيانات معروضة',
                          subtitle:
                              'اختر التقرير والفترة الزمنية ثم اعرض النتائج.',
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // حالة الخطأ.
  Widget _buildErrorState(
    BuildContext context,
    String message,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: colors.error,
            ),
            const SizedBox(height: 12),
            Text(
              'تعذر تحميل التقرير',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _refreshReport,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }

  // إحصائيات الملاعب.
  Widget _buildFieldStatistics(
    BuildContext context,
    List<dynamic> fields,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (fields.isEmpty) {
      return _buildEmptyState(
        context,
        icon: Icons.sports_soccer_outlined,
        title: 'لا توجد بيانات للملاعب',
        subtitle: 'لم يتم العثور على إحصائيات خلال الفترة المحددة.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'إحصائيات الملاعب',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'قارن الحجوزات والإيرادات ونسبة الإشغال لكل ملعب.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        ...fields.map((field) {
          final occupancy = _occupancyValue(
            field.occupancyPercentage,
          );

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: colors.primaryContainer,
                        foregroundColor: colors.onPrimaryContainer,
                        child: const Icon(
                          Icons.sports_soccer_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          field.fieldName.toString(),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _infoRow(
                    context,
                    title: 'عدد الحجوزات',
                    value: '${field.totalBookings}',
                    icon: Icons.calendar_month_outlined,
                  ),
                  const SizedBox(height: 12),
                  _infoRow(
                    context,
                    title: 'قيمة الحجوزات',
                    value: _formatMoney(field.totalBookingValue),
                    icon: Icons.receipt_long_outlined,
                  ),
                  const SizedBox(height: 12),
                  _infoRow(
                    context,
                    title: 'المبالغ المحصلة',
                    value: _formatMoney(field.collectedAmount),
                    icon: Icons.account_balance_wallet_outlined,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'نسبة الإشغال',
                        style: theme.textTheme.bodyMedium,
                      ),
                      PlayAnimationBuilder<int>(
                        tween: IntTween(
                          begin: 0,
                          end: field.occupancyPercentage
                              .round()
                              .clamp(0, 100),
                        ),
                        duration: const Duration(seconds: 2),
                        builder: (context, animatedValue, child) {
                          return Text(
                            '$animatedValue%',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colors.primary,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: 0,
                        end: occupancy,
                      ),
                      duration: const Duration(seconds: 2),
                      curve: Curves.easeOutCubic,
                      builder: (context, animatedValue, child) {
                        return LinearProgressIndicator(
                          value: animatedValue,
                          minHeight: 8,
                          backgroundColor:
                              colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  double _occupancyValue(num percentage) {
    return (percentage / 100).clamp(0.0, 1.0).toDouble();
  }

  // تقرير الحجوزات.
  Widget _buildBookingsReport(
    BuildContext context,
    List<dynamic> bookings,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (bookings.isEmpty) {
      return _buildEmptyState(
        context,
        icon: Icons.receipt_long_outlined,
        title: 'لا توجد حجوزات',
        subtitle: 'لم يتم العثور على حجوزات خلال الفترة المحددة.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'تقرير الحجوزات',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'تفاصيل الحجوزات والمبالغ وحالة كل حجز.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        ...bookings.map((booking) {
          final status = booking.status.toString();
          final statusColor = _statusColor(context, status);

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        backgroundColor: colors.primaryContainer,
                        foregroundColor: colors.onPrimaryContainer,
                        child: const Icon(
                          Icons.receipt_long_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              booking.customerName.toString(),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'رقم الحجز: ${booking.bookingCode}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _statusTitle(status),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Divider(color: colors.outlineVariant),
                  const SizedBox(height: 8),
                  _infoRow(
                    context,
                    title: 'الملعب',
                    value: booking.fieldName.toString(),
                    icon: Icons.sports_soccer_outlined,
                  ),
                  const SizedBox(height: 12),
                  _infoRow(
                    context,
                    title: 'تاريخ الحجز',
                    value: _formatDate(booking.bookingDate),
                    icon: Icons.calendar_today_outlined,
                  ),
                  const SizedBox(height: 12),
                  _infoRow(
                    context,
                    title: 'الوقت',
                    value: '${booking.startTime} - ${booking.endTime}',
                    icon: Icons.access_time,
                  ),
                  const SizedBox(height: 12),
                  _infoRow(
                    context,
                    title: 'قيمة الحجز',
                    value: _formatMoney(booking.bookingPrice),
                    icon: Icons.receipt_outlined,
                  ),
                  const SizedBox(height: 12),
                  _infoRow(
                    context,
                    title: 'العربون',
                    value: _formatMoney(booking.depositAmount),
                    icon: Icons.payments_outlined,
                  ),
                  const SizedBox(height: 12),
                  _infoRow(
                    context,
                    title: 'المبلغ المتبقي',
                    value: _formatMoney(booking.remainingAmount),
                    icon: Icons.account_balance_wallet_outlined,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // صف موحد لعرض البيانات.
  Widget _infoRow(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final hasCurrency = value.contains('ريال');

    final normalizedValue = value
        .replaceAll('ريال', '')
        .replaceAll(',', '')
        .trim();

    final numericValue = num.tryParse(normalizedValue);

    return Row(
      children: [
        Icon(
          icon,
          size: 19,
          color: colors.onSurfaceVariant,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: numericValue == null
              ? Text(
                  value,
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                )
              : PlayAnimationBuilder<int>(
                  tween: IntTween(
                    begin: 0,
                    end: numericValue.round(),
                  ),
                  duration: const Duration(seconds: 2),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedValue, child) {
                    final formattedValue =
                        NumberFormat('#,##0').format(animatedValue);

                    return Text(
                      hasCurrency
                          ? '$formattedValue ريال'
                          : formattedValue,
                      textAlign: TextAlign.end,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // حالة عدم وجود بيانات.
  Widget _buildEmptyState(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 36,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 48,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _refreshReport,
              icon: const Icon(Icons.refresh),
              label: const Text('تحديث البيانات'),
            ),
          ],
        ),
      ),
    );
  }
}
