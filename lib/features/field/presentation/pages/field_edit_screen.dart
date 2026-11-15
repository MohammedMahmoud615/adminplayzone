import 'dart:io';

import 'package:adminplayzone/features/field/domain/entities/field_entity.dart';
import 'package:adminplayzone/features/field/presentation/blocs/bloc/field_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class FieldEditScreen extends StatefulWidget {
  final FieldEntity field;

  const FieldEditScreen({
    super.key,
    required this.field,
  });

  @override
  State<FieldEditScreen> createState() =>
      _FieldEditScreenState();
}

class _FieldEditScreenState extends State<FieldEditScreen> {
  late final TextEditingController nameController;
  late final TextEditingController priceController;

  XFile? selectedImage;

  late TimeOfDay openingTime;
  late TimeOfDay closingTime;

  late List<int> workingDays;

  late bool isActive;

  @override
  void initState() {
    super.initState();

    // =========================
    // البيانات الحالية
    // =========================

    nameController = TextEditingController(
      text: widget.field.name,
    );

    priceController = TextEditingController(
      text: widget.field.pricePerHour.toString(),
    );

    openingTime = _parseTime(
      widget.field.openingTime,
      const TimeOfDay(
        hour: 6,
        minute: 0,
      ),
    );

    closingTime = _parseTime(
      widget.field.closingTime,
      const TimeOfDay(
        hour: 23,
        minute: 0,
      ),
    );

    workingDays = List<int>.from(
      widget.field.workingDays,
    );

    isActive = widget.field.isActive;
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();

    super.dispose();
  }

  // =========================================================
  // اختيار الصورة
  // =========================================================

  Future<void> _pickImage() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

    if (image != null) {
      setState(() {
        selectedImage = image;
      });
    }
  }

  // =========================================================
  // حفظ التعديل
  // =========================================================

  void _updateField() {
    final name = nameController.text.trim();

    final price = double.tryParse(
      priceController.text.trim(),
    );

    // =========================
    // التحقق من الاسم
    // =========================

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'أدخل اسم الملعب',
          ),
        ),
      );

      return;
    }

    // =========================
    // التحقق من السعر
    // =========================

    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'أدخل سعرًا صحيحًا',
          ),
        ),
      );

      return;
    }

    // =========================
    // إنشاء الملعب المعدل
    // =========================

    final updatedField = FieldEntity(
      id: widget.field.id,

      name: name,

      // إذا لم يختار صورة جديدة
      // نحافظ على الصورة القديمة
      imageUrl: widget.field.imageUrl,

      description: widget.field.description,

      pricePerHour: price,

      openingTime: _formatTime(openingTime),

      closingTime: _formatTime(closingTime),

      workingDays: List<int>.from(
        workingDays,
      ),

      address: widget.field.address,

      phone: widget.field.phone,

      isActive: isActive,
    );

    // =========================
    // إرسال حدث التعديل
    // =========================

    context.read<FieldBloc>().add(
          UpdateFieldEvent(
            field: updatedField,
            image: selectedImage,
          ),
        );
  }

  // =========================================================
  // تحويل الوقت إلى String
  // =========================================================

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0
        ? 12
        : time.hourOfPeriod;

    final minute = time.minute
        .toString()
        .padLeft(2, '0');

    final period = time.period == DayPeriod.am
        ? 'AM'
        : 'PM';

    return '$hour:$minute $period';
  }

  // =========================================================
  // تحويل String إلى TimeOfDay
  // =========================================================

  TimeOfDay _parseTime(
    String time,
    TimeOfDay fallback,
  ) {
    try {
      final parts = time.trim().split(' ');

      final timePart = parts[0];

      final period = parts.length > 1
          ? parts[1].toUpperCase()
          : '';

      final timeParts = timePart.split(':');

      int hour = int.parse(
        timeParts[0],
      );

      final minute = int.parse(
        timeParts[1],
      );

      if (period == 'PM' && hour != 12) {
        hour += 12;
      }

      if (period == 'AM' && hour == 12) {
        hour = 0;
      }

      return TimeOfDay(
        hour: hour,
        minute: minute,
      );
    } catch (_) {
      return fallback;
    }
  }

  // =========================================================
  // اختيار وقت الافتتاح
  // =========================================================

  Future<void> _selectOpeningTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: openingTime,
    );

    if (time != null) {
      setState(() {
        openingTime = time;
      });
    }
  }

  // =========================================================
  // اختيار وقت الإغلاق
  // =========================================================

  Future<void> _selectClosingTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: closingTime,
    );

    if (time != null) {
      setState(() {
        closingTime = time;
      });
    }
  }

  // =========================================================
  // أيام العمل
  // =========================================================

  Widget _dayChip({
    required String label,
    required int day,
  }) {
    return FilterChip(
      label: Text(label),

      selected: workingDays.contains(day),

      onSelected: (selected) {
        setState(() {
          if (selected) {
            if (!workingDays.contains(day)) {
              workingDays.add(day);
            }
          } else {
            workingDays.remove(day);
          }
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'تعديل ملعب',
        ),
      ),

      body: BlocListener<FieldBloc, FieldState>(
        listener: (context, state) {
          // =========================
          // خطأ
          // =========================

          if (state is FieldError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.message,
                ),
              ),
            );
          }

          // =========================
          // نجاح
          // =========================

          if (state is FieldLoaded) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'تم تعديل الملعب بنجاح',
                ),
              ),
            );

            Navigator.pop(context);
          }
        },

        child: BlocBuilder<FieldBloc, FieldState>(
          builder: (context, state) {
            final isLoading =
                state is FieldLoading;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),

              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 700,
                  ),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,

                    children: [
                      // =================================================
                      // الصورة
                      // =================================================

                      GestureDetector(
                        onTap: isLoading
                            ? null
                            : _pickImage,

                        child: Container(
                          height: 220,
                          width: double.infinity,

                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(16),

                            color: Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                          ),

                          child: ClipRRect(
                            borderRadius:
                                BorderRadius.circular(16),

                            child: selectedImage != null
                                ? Image.file(
                                    File(
                                      selectedImage!.path,
                                    ),
                                    fit: BoxFit.cover,
                                  )

                                : widget.field.imageUrl
                                        .isNotEmpty
                                    ? Image.network(
                                        widget.field.imageUrl,

                                        fit: BoxFit.cover,

                                        errorBuilder: (
                                          context,
                                          error,
                                          stackTrace,
                                        ) {
                                          return const Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment
                                                    .center,
                                            children: [
                                              Icon(
                                                Icons
                                                    .broken_image_outlined,
                                                size: 50,
                                              ),
                                              SizedBox(
                                                height: 8,
                                              ),
                                              Text(
                                                'تعذر تحميل الصورة',
                                              ),
                                            ],
                                          );
                                        },
                                      )

                                    : const Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment
                                                .center,
                                        children: [
                                          Icon(
                                            Icons
                                                .add_photo_alternate_outlined,
                                            size: 50,
                                          ),
                                          SizedBox(
                                            height: 8,
                                          ),
                                          Text(
                                            'إضافة صورة الملعب',
                                          ),
                                        ],
                                      ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // =================================================
                      // اسم الملعب
                      // =================================================

                      TextField(
                        controller: nameController,

                        enabled: !isLoading,

                        decoration:
                            const InputDecoration(
                          labelText: 'اسم الملعب',
                          prefixIcon: Icon(
                            Icons.sports_soccer,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // =================================================
                      // السعر
                      // =================================================

                      TextField(
                        controller: priceController,

                        enabled: !isLoading,

                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),

                        decoration:
                            const InputDecoration(
                          labelText: 'السعر لكل ساعة',
                          prefixIcon: Icon(
                            Icons.payments_outlined,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // =================================================
                      // وقت الافتتاح
                      // =================================================

                      Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.access_time,
                          ),

                          title: const Text(
                            'وقت الافتتاح',
                          ),

                          subtitle: Text(
                            openingTime.format(
                              context,
                            ),
                          ),

                          trailing: const Icon(
                            Icons.chevron_left,
                          ),

                          onTap: isLoading
                              ? null
                              : _selectOpeningTime,
                        ),
                      ),

                      // =================================================
                      // وقت الإغلاق
                      // =================================================

                      Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.access_time_filled,
                          ),

                          title: const Text(
                            'وقت الإغلاق',
                          ),

                          subtitle: Text(
                            closingTime.format(
                              context,
                            ),
                          ),

                          trailing: const Icon(
                            Icons.chevron_left,
                          ),

                          onTap: isLoading
                              ? null
                              : _selectClosingTime,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // =================================================
                      // أيام العمل
                      // =================================================

                      const Text(
                        'أيام العمل',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _dayChip(
                            label: 'السبت',
                            day: 1,
                          ),

                          _dayChip(
                            label: 'الأحد',
                            day: 2,
                          ),

                          _dayChip(
                            label: 'الاثنين',
                            day: 3,
                          ),

                          _dayChip(
                            label: 'الثلاثاء',
                            day: 4,
                          ),

                          _dayChip(
                            label: 'الأربعاء',
                            day: 5,
                          ),

                          _dayChip(
                            label: 'الخميس',
                            day: 6,
                          ),

                          _dayChip(
                            label: 'الجمعة',
                            day: 7,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // =================================================
                      // حالة الملعب
                      // =================================================

                      Card(
                        child: SwitchListTile(
                          title: const Text(
                            'الملعب فعال',
                          ),

                          subtitle: Text(
                            isActive
                                ? 'الملعب متاح للحجز'
                                : 'الملعب غير متاح للحجز',
                          ),

                          value: isActive,

                          onChanged: isLoading
                              ? null
                              : (value) {
                                  setState(() {
                                    isActive = value;
                                  });
                                },
                        ),
                      ),

                      const SizedBox(height: 30),

                      // =================================================
                      // زر الحفظ
                      // =================================================

                      SizedBox(
                        height: 52,

                        child: ElevatedButton.icon(
                          onPressed: isLoading
                              ? null
                              : _updateField,

                          icon: isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.save_outlined,
                                ),

                          label: Text(
                            isLoading
                                ? 'جاري الحفظ...'
                                : 'حفظ التعديل',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}