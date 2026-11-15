
import 'package:adminplayzone/features/blocked_periods/presentation/widgets/helpers/blocked_period_time_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:adminplayzone/features/blocked_periods/presentation/blocs/bloc/blocked_period_bloc.dart';
import 'package:adminplayzone/features/blocked_periods/presentation/blocs/bloc/blocked_period_event.dart';
import 'package:adminplayzone/features/blocked_periods/presentation/blocs/bloc/blocked_period_state.dart';

import 'blocked_period_time_selector.dart';

class AddBlockedPeriodSheet extends StatefulWidget {
  const AddBlockedPeriodSheet({
    super.key,
    required this.fields,
    required this.onSave,
  });

  final List<Map<String, dynamic>> fields;

  final Future<void> Function({
    required int fieldId,
    required String fieldName,
    required DateTime startDate,
    required DateTime endDate,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
    required String reason,
    required List<int>? repeatWeekdays,
  }) onSave;

  @override
  State<AddBlockedPeriodSheet> createState() =>
      _AddBlockedPeriodSheetState();
}

class _AddBlockedPeriodSheetState
    extends State<AddBlockedPeriodSheet> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _reasonController =
      TextEditingController();

  static const _weekdays = [
    {'number': 1, 'name': 'الاثنين'},
    {'number': 2, 'name': 'الثلاثاء'},
    {'number': 3, 'name': 'الأربعاء'},
    {'number': 4, 'name': 'الخميس'},
    {'number': 5, 'name': 'الجمعة'},
    {'number': 6, 'name': 'السبت'},
    {'number': 7, 'name': 'الأحد'},
  ];

  int? _fieldId;

  bool _allDays = true;
  bool _isSaving = false;
  bool _isLoadingSlots = false;

  final Set<int> _selectedWeekdays = {};

  DateTime _startDate = DateUtils.dateOnly(DateTime.now());

  DateTime _endDate = DateUtils.dateOnly(
    DateTime.now().add(const Duration(days: 30)),
  );

  int? _startMinute;
  int? _endMinute;

  int _requestId = 0;

  Map<String, dynamic>? get _selectedField {
    for (final field in widget.fields) {
      if (field['id'].toString() == _fieldId.toString()) {
        return field;
      }
    }

    return null;
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return '${date.year}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.day.toString().padLeft(2, '0')}';
  }

  TimeOfDay _toTime(int minutes) {
    return TimeOfDay(
      hour: minutes ~/ 60,
      minute: minutes % 60,
    );
  }

  List<DateTime> _getDates() {
    final field = _selectedField;

    if (field == null) return [];

    return BlockedPeriodTimeHelper.buildDates(
      start: _startDate,
      end: _endDate,
      field: field,
      allDays: _allDays,
      selectedDays: _selectedWeekdays,
    );
  }

  void _loadSlots() {
    final field = _selectedField;

    if (field == null) return;

    final dates = _getDates();

    setState(() {
      _startMinute = null;
      _endMinute = null;
      _isLoadingSlots = dates.isNotEmpty;
      _requestId++;
    });

    if (dates.isEmpty) return;

    context.read<BlockedPeriodBloc>().add(
      LoadBookedSlots(
        fieldId: _fieldId!,
        dates: dates,
      ),
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: isStart
          ? DateUtils.dateOnly(DateTime.now())
          : _startDate,
      lastDate: DateUtils.dateOnly(
        DateTime.now().add(const Duration(days: 365 * 5)),
      ),
      helpText: isStart
          ? 'اختر تاريخ بداية التجميد'
          : 'اختر تاريخ نهاية التجميد',
    );

    if (selected == null || !mounted) return;

    setState(() {
      if (isStart) {
        _startDate = DateUtils.dateOnly(selected);

        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate;
        }
      } else {
        _endDate = DateUtils.dateOnly(selected);
      }
    });

    _loadSlots();
  }

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    final field = _selectedField;

    if (field == null) return;

    if (_endDate.isBefore(_startDate)) {
      _showMessage('تاريخ النهاية يجب أن يكون بعد البداية.');
      return;
    }

    if (!_allDays && _selectedWeekdays.isEmpty) {
      _showMessage('اختر يوماً واحداً على الأقل.');
      return;
    }

    if (_isLoadingSlots) {
      _showMessage('انتظر حتى يتم تحميل الحجوزات.');
      return;
    }

    if (_startMinute == null || _endMinute == null) {
      _showMessage('اختر ساعات التجميد أولاً.');
      return;
    }

    if (_endMinute! <= _startMinute! ||
        (_endMinute! - _startMinute!) % 60 != 0) {
      _showMessage('يجب أن تكون مدة التجميد ساعات كاملة.');
      return;
    }

    final dates = _getDates();

    if (dates.isEmpty) {
      _showMessage('لا توجد أيام عمل ضمن الاختيارات.');
      return;
    }

    setState(() => _isSaving = true);

    try {
      await widget.onSave(
        fieldId: _fieldId!,
        fieldName: field['name'].toString(),
        startDate: _startDate,
        endDate: _endDate,
        startTime: _toTime(_startMinute!),
        endTime: _toTime(_endMinute!),
        reason: _reasonController.text.trim(),
        repeatWeekdays: _allDays
            ? null
            : (_selectedWeekdays.toList()..sort()),
      );

      if (mounted) Navigator.pop(context);
    } catch (_) {
      // رسالة الخطأ تظهر من الصفحة.
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Widget _buildTimeSelector() {
    final field = _selectedField;

    if (field == null) {
      return const Text('اختر الملعب أولاً.');
    }

    final dates = _getDates();

    if (dates.isEmpty) {
      return const Text('لا توجد أيام عمل ضمن اختياراتك.');
    }

    return BlocConsumer<BlockedPeriodBloc, BlockedPeriodState>(
      listener: (context, state) {
        if (state is BlockedPeriodSlotsLoaded &&
            state.fieldId == _fieldId) {
          setState(() => _isLoadingSlots = false);
        }

        if (state is BlockedPeriodError) {
          setState(() => _isLoadingSlots = false);
          _showMessage(state.message);
        }
      },
      builder: (context, state) {
        if (_isLoadingSlots) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (state is! BlockedPeriodSlotsLoaded ||
            state.fieldId != _fieldId) {
          return TextButton.icon(
            onPressed: _loadSlots,
            icon: const Icon(Icons.refresh),
            label: const Text('تحميل الأوقات'),
          );
        }

        final datesLoaded = dates.every(
          (date) => state.bookedSlots.containsKey(
            BlockedPeriodTimeHelper.dateKey(date),
          ),
        );

        if (!datesLoaded) {
          return const Text('بيانات الحجوزات غير مكتملة.');
        }

        return BlockedPeriodTimeSelector(
          key: ValueKey(_requestId),
          field: field,
          dates: dates,
          bookedSlots: state.bookedSlots,
          onChanged: (start, end) {
            setState(() {
              _startMinute = start;
              _endMinute = end;
            });
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 12,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.dividerColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'تجميد فترة محددة',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'حدد المدة والأوقات والأيام التي لن تكون متاحة للحجز.',
                  ),

                  const SizedBox(height: 24),

                  DropdownButtonFormField<int>(
                    value: _fieldId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'الملعب',
                      prefixIcon: Icon(Icons.sports_soccer_rounded),
                      border: OutlineInputBorder(),
                    ),
                    items: widget.fields.map((field) {
                      final id = int.parse(field['id'].toString());

                      return DropdownMenuItem(
                        value: id,
                        child: Text(field['name'].toString()),
                      );
                    }).toList(),
                    onChanged: _isSaving
                        ? null
                        : (value) {
                            setState(() => _fieldId = value);
                            _loadSlots();
                          },
                    validator: (value) =>
                        value == null ? 'اختر الملعب' : null,
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'مدة التجميد',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  _DateButton(
                    label: 'تاريخ البداية',
                    date: _startDate,
                    formatDate: _formatDate,
                    onTap: () => _pickDate(isStart: true),
                  ),

                  const SizedBox(height: 12),

                  _DateButton(
                    label: 'تاريخ النهاية',
                    date: _endDate,
                    formatDate: _formatDate,
                    onTap: () => _pickDate(isStart: false),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'أيام التكرار',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  RadioListTile<bool>(
                    value: true,
                    groupValue: _allDays,
                    title: const Text('جميع الأيام'),
                    subtitle: const Text('جميع أيام عمل الملعب'),
                    contentPadding: EdgeInsets.zero,
                    onChanged: _isSaving
                        ? null
                        : (value) {
                            setState(() => _allDays = value!);
                            _loadSlots();
                          },
                  ),

                  RadioListTile<bool>(
                    value: false,
                    groupValue: _allDays,
                    title: const Text('أيام محددة من الأسبوع'),
                    contentPadding: EdgeInsets.zero,
                    onChanged: _isSaving
                        ? null
                        : (value) {
                            setState(() => _allDays = value!);
                            _loadSlots();
                          },
                  ),

                  if (!_allDays)
                    Wrap(
                      spacing: 8,
                      children: _weekdays.map((day) {
                        final number = day['number'] as int;

                        return FilterChip(
                          label: Text(day['name'] as String),
                          selected: _selectedWeekdays.contains(number),
                          onSelected: _isSaving
                              ? null
                              : (selected) {
                                  setState(() {
                                    if (selected) {
                                      _selectedWeekdays.add(number);
                                    } else {
                                      _selectedWeekdays.remove(number);
                                    }
                                  });

                                  _loadSlots();
                                },
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 20),

                  Text(
                    'الأوقات اليومية',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  _buildTimeSelector(),

                  const SizedBox(height: 20),

                  // سبب التجميد أو اسم صاحب الحجز
                  TextFormField(
                    controller: _reasonController,
                    enabled: !_isSaving,
                    maxLength: 100,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'السبب أو اسم صاحب الحجز',
                      hintText:
                          'مثلاً: صيانة الملعب أو الحجز باسم أحمد',
                      prefixIcon: Icon(Icons.edit_note_rounded),
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'اكتب سبب التجميد أو اسم صاحب الحجز';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: _isSaving ? null : _save,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.lock_clock_rounded),
                      label: Text(
                        _isSaving
                            ? 'جارٍ الحفظ...'
                            : 'حفظ فترة التجميد',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({
    required this.label,
    required this.date,
    required this.formatDate,
    required this.onTap,
  });

  final String label;
  final DateTime date;
  final String Function(DateTime) formatDate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 54),
        alignment: Alignment.centerRight,
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_month_rounded),
          const SizedBox(width: 12),
          Expanded(
            child: Text('$label: ${formatDate(date)}'),
          ),
          const Icon(Icons.edit_calendar_rounded, size: 18),
        ],
      ),
    );
  }
}
