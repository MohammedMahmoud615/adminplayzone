import 'dart:io';

import 'package:adminplayzone/features/field/domain/entities/field_entity.dart';
import 'package:adminplayzone/features/field/presentation/blocs/bloc/field_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class FieldEdit {
  Future<void> editField(
    BuildContext context,
    FieldEntity field,
  ) async {
    // نأخذ نفس الـ FieldBloc الموجود في FieldScreen
    final fieldBloc = context.read<FieldBloc>();

    // =========================
    // Controllers
    // =========================

    final nameController = TextEditingController(
      text: field.name,
    );

    final priceController = TextEditingController(
      text: field.pricePerHour.toString(),
    );

    // =========================
    // الصورة الجديدة
    // =========================

    XFile? selectedImage;

    // =========================
    // الأوقات الحالية
    // =========================

    TimeOfDay openingTime = _parseTime(
      field.openingTime,
      const TimeOfDay(
        hour: 6,
        minute: 0,
      ),
    );

    TimeOfDay closingTime = _parseTime(
      field.closingTime,
      const TimeOfDay(
        hour: 23,
        minute: 0,
      ),
    );

    // =========================
    // أيام العمل
    // =========================

    List<int> workingDays = List<int>.from(
      field.workingDays,
    );

    // =========================
    // حالة الملعب
    // =========================

    bool isActive = field.isActive;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return BlocProvider.value(
          value: fieldBloc,
          child: BlocListener<FieldBloc, FieldState>(
            listener: (context, state) {
              // =========================
              // خطأ
              // =========================

              if (state is FieldError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                  ),
                );
              }

              // =========================
              // نجاح
              // =========================

              if (state is FieldLoaded) {
                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'تم تعديل الملعب بنجاح',
                    ),
                  ),
                );
              }
            },
            child: StatefulBuilder(
              builder: (
                context,
                setDialogState,
              ) {
                return AlertDialog(
                  title: const Text(
                    'تعديل الملعب',
                  ),

                  content: SizedBox(
                    width: 500,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // =========================
                          // صورة الملعب
                          // =========================

                          GestureDetector(
                            onTap: () async {
                              final image =
                                  await ImagePicker().pickImage(
                                source: ImageSource.gallery,
                              );

                              if (image != null) {
                                setDialogState(() {
                                  selectedImage = image;
                                });
                              }
                            },
                            child: Container(
                              height: 150,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(12),
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                              ),
                              child: selectedImage != null
                                  ? ClipRRect(
                                      borderRadius:
                                          BorderRadius.circular(12),
                                      child: Image.file(
                                        File(
                                          selectedImage!.path,
                                        ),
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                      ),
                                    )
                                  : field.imageUrl.isNotEmpty
                                      ? ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: Image.network(
                                            field.imageUrl,
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                            errorBuilder: (
                                              context,
                                              error,
                                              stackTrace,
                                            ) {
                                              return const Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons
                                                        .broken_image_outlined,
                                                    size: 40,
                                                  ),
                                                  SizedBox(height: 8),
                                                  Text(
                                                    'تعذر تحميل الصورة',
                                                  ),
                                                ],
                                              );
                                            },
                                          ),
                                        )
                                      : const Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons
                                                  .add_photo_alternate_outlined,
                                              size: 40,
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              'إضافة صورة الملعب',
                                            ),
                                          ],
                                        ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // =========================
                          // اسم الملعب
                          // =========================

                          TextField(
                            controller: nameController,
                            decoration: const InputDecoration(
                              labelText: 'اسم الملعب',
                              prefixIcon: Icon(
                                Icons.sports_soccer,
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // =========================
                          // السعر
                          // =========================

                          TextField(
                            controller: priceController,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'السعر لكل ساعة',
                              prefixIcon: Icon(
                                Icons.payments_outlined,
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // =========================
                          // وقت الافتتاح
                          // =========================

                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.access_time,
                            ),
                            title: const Text(
                              'وقت الافتتاح',
                            ),
                            subtitle: Text(
                              openingTime.format(context),
                            ),
                            onTap: () async {
                              final time =
                                  await showTimePicker(
                                context: context,
                                initialTime: openingTime,
                              );

                              if (time != null) {
                                setDialogState(() {
                                  openingTime = time;
                                });
                              }
                            },
                          ),

                          const Divider(),

                          // =========================
                          // وقت الإغلاق
                          // =========================

                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.access_time_filled,
                            ),
                            title: const Text(
                              'وقت الإغلاق',
                            ),
                            subtitle: Text(
                              closingTime.format(context),
                            ),
                            onTap: () async {
                              final time =
                                  await showTimePicker(
                                context: context,
                                initialTime: closingTime,
                              );

                              if (time != null) {
                                setDialogState(() {
                                  closingTime = time;
                                });
                              }
                            },
                          ),

                          const SizedBox(height: 8),

                          // =========================
                          // أيام العمل
                          // =========================

                          const Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              'أيام العمل',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _dayChip(
                                label: 'السبت',
                                day: 1,
                                selectedDays: workingDays,
                                onChanged: (selected) {
                                  setDialogState(() {
                                    if (selected) {
                                      if (!workingDays.contains(1)) {
                                        workingDays.add(1);
                                      }
                                    } else {
                                      workingDays.remove(1);
                                    }
                                  });
                                },
                              ),

                              _dayChip(
                                label: 'الأحد',
                                day: 2,
                                selectedDays: workingDays,
                                onChanged: (selected) {
                                  setDialogState(() {
                                    if (selected) {
                                      if (!workingDays.contains(2)) {
                                        workingDays.add(2);
                                      }
                                    } else {
                                      workingDays.remove(2);
                                    }
                                  });
                                },
                              ),

                              _dayChip(
                                label: 'الاثنين',
                                day: 3,
                                selectedDays: workingDays,
                                onChanged: (selected) {
                                  setDialogState(() {
                                    if (selected) {
                                      if (!workingDays.contains(3)) {
                                        workingDays.add(3);
                                      }
                                    } else {
                                      workingDays.remove(3);
                                    }
                                  });
                                },
                              ),

                              _dayChip(
                                label: 'الثلاثاء',
                                day: 4,
                                selectedDays: workingDays,
                                onChanged: (selected) {
                                  setDialogState(() {
                                    if (selected) {
                                      if (!workingDays.contains(4)) {
                                        workingDays.add(4);
                                      }
                                    } else {
                                      workingDays.remove(4);
                                    }
                                  });
                                },
                              ),

                              _dayChip(
                                label: 'الأربعاء',
                                day: 5,
                                selectedDays: workingDays,
                                onChanged: (selected) {
                                  setDialogState(() {
                                    if (selected) {
                                      if (!workingDays.contains(5)) {
                                        workingDays.add(5);
                                      }
                                    } else {
                                      workingDays.remove(5);
                                    }
                                  });
                                },
                              ),

                              _dayChip(
                                label: 'الخميس',
                                day: 6,
                                selectedDays: workingDays,
                                onChanged: (selected) {
                                  setDialogState(() {
                                    if (selected) {
                                      if (!workingDays.contains(6)) {
                                        workingDays.add(6);
                                      }
                                    } else {
                                      workingDays.remove(6);
                                    }
                                  });
                                },
                              ),

                              _dayChip(
                                label: 'الجمعة',
                                day: 7,
                                selectedDays: workingDays,
                                onChanged: (selected) {
                                  setDialogState(() {
                                    if (selected) {
                                      if (!workingDays.contains(7)) {
                                        workingDays.add(7);
                                      }
                                    } else {
                                      workingDays.remove(7);
                                    }
                                  });
                                },
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // =========================
                          // حالة الملعب
                          // =========================

                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'الملعب فعال',
                            ),
                            value: isActive,
                            onChanged: (value) {
                              setDialogState(() {
                                isActive = value;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // =========================
                  // الأزرار
                  // =========================

                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                      },
                      child: const Text(
                        'إلغاء',
                      ),
                    ),

                    BlocBuilder<FieldBloc, FieldState>(
                      builder: (context, state) {
                        final isLoading =
                            state is FieldLoading;

                        return ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () {
                                  // =========================
                                  // قراءة البيانات
                                  // =========================

                                  final name =
                                      nameController.text.trim();

                                  final price =
                                      double.tryParse(
                                    priceController.text.trim(),
                                  );

                                  // =========================
                                  // التحقق من الاسم
                                  // =========================

                                  if (name.isEmpty) {
                                    ScaffoldMessenger.of(
                                      context,
                                    ).showSnackBar(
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

                                  if (price == null ||
                                      price <= 0) {
                                    ScaffoldMessenger.of(
                                      context,
                                    ).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'أدخل سعرًا صحيحًا',
                                        ),
                                      ),
                                    );
                                    return;
                                  }

                                  // =========================
                                  // إنشاء البيانات المعدلة
                                  // =========================

                                  final updatedField =
                                      FieldEntity(
                                    id: field.id,
                                    name: name,

                                    // إذا لم يختر المستخدم
                                    // صورة جديدة نحافظ
                                    // على الصورة القديمة.
                                    imageUrl:
                                        field.imageUrl,

                                    pricePerHour:
                                        price,

                                    openingTime:
                                        openingTime.format(
                                      context,
                                    ),

                                    closingTime:
                                        closingTime.format(
                                      context,
                                    ),

                                    workingDays:
                                        List<int>.from(
                                      workingDays,
                                    ),

                                    description:
                                        field.description,

                                    address:
                                        field.address,

                                    phone:
                                        field.phone,

                                    isActive:
                                        isActive,
                                  );

                                  // =========================
                                  // إرسال التعديل
                                  // =========================

                                  context
                                      .read<FieldBloc>()
                                      .add(
                                    UpdateFieldEvent(
                                      field:
                                          updatedField,
                                      image:
                                          selectedImage,
                                    ),
                                  );
                                },
                          child: isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'حفظ التعديل',
                                ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );

    // =========================
    // تنظيف Controllers
    // =========================

    await Future<void>.delayed(
      const Duration(
        milliseconds: 300,
      ),
    );

    nameController.dispose();
    priceController.dispose();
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

      // مثال:
      // 6:00 AM
      // 11:00 PM

      final timePart = parts[0];
      final period =
          parts.length > 1 ? parts[1].toUpperCase() : '';

      final timeParts = timePart.split(':');

      int hour = int.parse(timeParts[0]);
      final int minute = int.parse(timeParts[1]);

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
  // أيام العمل
  // =========================================================

  Widget _dayChip({
    required String label,
    required int day,
    required List<int> selectedDays,
    required ValueChanged<bool> onChanged,
  }) {
    return FilterChip(
      label: Text(label),
      selected: selectedDays.contains(day),
      onSelected: onChanged,
    );
  }
}
