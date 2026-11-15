
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:supabase_flutter/supabase_flutter.dart';

class RegularCustomersSection extends StatefulWidget {
  final DateTime startDate;
  final DateTime endDate;
  final int refreshKey;

  const RegularCustomersSection({
    super.key,
    required this.startDate,
    required this.endDate,
    required this.refreshKey,
  });

  @override
  State<RegularCustomersSection> createState() =>
      _RegularCustomersSectionState();
}

class _RegularCustomersSectionState
    extends State<RegularCustomersSection> {
  final SupabaseClient _supabase = Supabase.instance.client;

  int _selectedWeekday = DateTime.saturday;
  bool _isLoading = false;
  String? _errorMessage;
  int _requestId = 0;

  List<_RegularCustomer> _customers = [];

  static const int _pageSize = 1000;

  static const Map<int, String> _weekdays = {
    DateTime.saturday: 'السبت',
    DateTime.sunday: 'الأحد',
    DateTime.monday: 'الإثنين',
    DateTime.tuesday: 'الثلاثاء',
    DateTime.wednesday: 'الأربعاء',
    DateTime.thursday: 'الخميس',
    DateTime.friday: 'الجمعة',
  };

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  @override
  void didUpdateWidget(covariant RegularCustomersSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!_sameDate(oldWidget.startDate, widget.startDate) ||
        !_sameDate(oldWidget.endDate, widget.endDate) ||
        oldWidget.refreshKey != widget.refreshKey) {
      _loadCustomers();
    }
  }

  bool _sameDate(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  String _dateKey(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  DateTime? _parseBookingDate(dynamic value) {
    if (value == null) return null;

    // عمود booking_date من نوع DATE يكون غالبًا بصيغة yyyy-MM-dd.
    final text = value.toString().trim();
    final datePart = text.length >= 10 ? text.substring(0, 10) : text;

    final parsed = DateTime.tryParse(datePart);
    if (parsed == null) return null;

    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  bool _isExcludedStatus(dynamic value) {
    final status = value?.toString().trim().toLowerCase();

    return status == 'cancelled' ||
        status == 'canceled' ||
        status == 'no_show';
  }

  Future<List<dynamic>> _fetchAllBookings({
    required String startDate,
    required String endDate,
  }) async {
    final allRows = <dynamic>[];
    var offset = 0;

    while (true) {
      final page = await _supabase
          .from('bookings')
          .select('id, user_id, booking_date, status')
          .gte('booking_date', startDate)
          .lte('booking_date', endDate)
          .order('booking_date', ascending: true)
          .order('id', ascending: true)
          .range(offset, offset + _pageSize - 1);

      allRows.addAll(page);

      if (page.length < _pageSize) {
        break;
      }

      offset += _pageSize;
    }

    return allRows;
  }

  Future<Map<String, String>> _fetchCustomerNames(
    List<String> userIds,
  ) async {
    final namesByUser = <String, String>{};

    // تقسيم الطلبات حتى لا نرسل قائمة كبيرة جدًا إلى Supabase.
    const batchSize = 100;

    for (var i = 0; i < userIds.length; i += batchSize) {
      final end = (i + batchSize < userIds.length)
          ? i + batchSize
          : userIds.length;

      final batch = userIds.sublist(i, end);

      try {
        final profiles = await _supabase
            .from('profiles')
            .select('id, full_name')
            .inFilter('id', batch);

        for (final profile in profiles) {
          final id = profile['id']?.toString();
          final rawName = profile['full_name']?.toString().trim();

          if (id != null && id.isNotEmpty) {
            namesByUser[id] = rawName != null && rawName.isNotEmpty
                ? rawName
                : 'عميل بدون اسم';
          }
        }
      } catch (_) {
        // لا نجعل مشكلة قراءة الأسماء تخفي العملاء من التقرير.
        // سيظهر اسم بديل للعملاء الذين تعذر جلب أسمائهم.
      }
    }

    return namesByUser;
  }

  Future<void> _loadCustomers() async {
    final requestId = ++_requestId;

    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final start = DateTime(
        widget.startDate.year,
        widget.startDate.month,
        widget.startDate.day,
      );

      final end = DateTime(
        widget.endDate.year,
        widget.endDate.month,
        widget.endDate.day,
      );

      if (start.isAfter(end)) {
        throw Exception('تاريخ البداية يجب أن يكون قبل تاريخ النهاية.');
      }

      final rows = await _fetchAllBookings(
        startDate: _dateKey(start),
        endDate: _dateKey(end),
      );

      // كل مستخدم يرتبط بمجموعة تواريخ فريدة.
      // تكرار أكثر من حجز في التاريخ نفسه لا يزيد عدد التواريخ.
      final datesByUser = <String, Set<String>>{};

      for (final dynamic item in rows) {
        final row = Map<String, dynamic>.from(item as Map);

        if (_isExcludedStatus(row['status'])) {
          continue;
        }

        final userId = row['user_id']?.toString().trim();
        final bookingDate = _parseBookingDate(row['booking_date']);

        if (userId == null ||
            userId.isEmpty ||
            bookingDate == null) {
          continue;
        }

        // احتياط إضافي للتأكد من أن التاريخ داخل الفترة المطلوبة.
        if (bookingDate.isBefore(start) || bookingDate.isAfter(end)) {
          continue;
        }

        // لا نحتسب إلا يوم الأسبوع الذي اختاره المستخدم.
        if (bookingDate.weekday != _selectedWeekday) {
          continue;
        }

        datesByUser.putIfAbsent(userId, () => <String>{});
        datesByUser[userId]!.add(_dateKey(bookingDate));
      }

      // العميل المعتاد: حجز في يوم الأسبوع نفسه بتاريخين مختلفين أو أكثر.
      final regularUserIds = datesByUser.entries
          .where((entry) => entry.value.length >= 2)
          .map((entry) => entry.key)
          .toList();

      if (regularUserIds.isEmpty) {
        if (!mounted || requestId != _requestId) return;

        setState(() {
          _customers = [];
          _isLoading = false;
        });
        return;
      }

      final namesByUser = await _fetchCustomerNames(regularUserIds);

      final customers = <_RegularCustomer>[];

      for (final userId in regularUserIds) {
        final uniqueDates = datesByUser[userId]!.toList()..sort();

        final lastDate = _parseBookingDate(uniqueDates.last);
        if (lastDate == null) continue;

        customers.add(
          _RegularCustomer(
            userId: userId,
            name: namesByUser[userId] ?? 'عميل بدون اسم',
            bookingCount: uniqueDates.length,
            lastBookingDate: lastDate,
          ),
        );
      }

      customers.sort((a, b) {
        final countComparison = b.bookingCount.compareTo(a.bookingCount);
        if (countComparison != 0) return countComparison;

        return b.lastBookingDate.compareTo(a.lastBookingDate);
      });

      if (!mounted || requestId != _requestId) return;

      setState(() {
        _customers = customers;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted || requestId != _requestId) return;

      setState(() {
        _customers = [];
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('yyyy/MM/dd').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'العملاء المعتادون حسب أيام الأسبوع',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'اللاعبون الذين حجزوا في يوم الأسبوع نفسه في تاريخين مختلفين أو أكثر خلال الفترة المحددة.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),

        DropdownButtonFormField<int>(
          initialValue: _selectedWeekday,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'يوم الأسبوع',
            prefixIcon: const Icon(Icons.calendar_month),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          items: _weekdays.entries.map((entry) {
            return DropdownMenuItem<int>(
              value: entry.key,
              child: Text(entry.value),
            );
          }).toList(),
          onChanged: _isLoading
              ? null
              : (value) {
                  if (value == null || value == _selectedWeekday) {
                    return;
                  }

                  setState(() {
                    _selectedWeekday = value;
                  });

                  _loadCustomers();
                },
        ),
        const SizedBox(height: 16),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.date_range, color: colors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'الفترة: ${_formatDate(widget.startDate)} - '
                  '${_formatDate(widget.endDate)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'تحديث التقرير',
                onPressed: _isLoading ? null : _loadCustomers,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.primaryContainer.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colors.primary.withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: colors.primary.withValues(alpha: 0.12),
                child: Icon(
                  Icons.people_alt_outlined,
                  color: colors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'عملاء يوم ${_weekdays[_selectedWeekday]}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'عدد العملاء المعتادين',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${_customers.length}',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (_isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 36),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_errorMessage != null)
          _MessageCard(
            icon: Icons.error_outline,
            title: 'تعذر تحميل التقرير',
            message: _errorMessage!,
            actionLabel: 'إعادة المحاولة',
            onAction: _loadCustomers,
          )
        else if (_customers.isEmpty)
          _MessageCard(
            icon: Icons.person_search_outlined,
            title: 'لا يوجد عملاء معتادون',
            message:
                'لم نجد عميلًا حجز يوم ${_weekdays[_selectedWeekday]} '
                'في تاريخين مختلفين على الأقل ضمن الفترة المحددة.',
            actionLabel: 'تحديث التقرير',
            onAction: _loadCustomers,
          )
        else ...[
          Row(
            children: [
              Text(
                'قائمة العملاء',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${_customers.length} عميل',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ListView.separated(
            itemCount: _customers.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final customer = _customers[index];

              return _CustomerCard(
                customer: customer,
                index: index + 1,
                weekday: _weekdays[_selectedWeekday]!,
                formattedDate: _formatDate(customer.lastBookingDate),
              );
            },
          ),
        ],
      ],
    );
  }
}

class _RegularCustomer {
  final String userId;
  final String name;
  final int bookingCount;
  final DateTime lastBookingDate;

  const _RegularCustomer({
    required this.userId,
    required this.name,
    required this.bookingCount,
    required this.lastBookingDate,
  });
}

class _CustomerCard extends StatelessWidget {
  final _RegularCustomer customer;
  final int index;
  final String weekday;
  final String formattedDate;

  const _CustomerCard({
    super.key,
    required this.customer,
    required this.index,
    required this.weekday,
    required this.formattedDate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: colors.primary.withValues(alpha: 0.12),
            child: Text(
              '$index',
              style: TextStyle(
                color: colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'حجز يوم $weekday في ${customer.bookingCount} تواريخ مختلفة',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'آخر حجز: $formattedDate',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              Text(
                '${customer.bookingCount}',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.primary,
                ),
              ),
              Text('تواريخ', style: theme.textTheme.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  const _MessageCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, size: 38, color: colors.primary),
          const SizedBox(height: 10),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.refresh),
            label: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
