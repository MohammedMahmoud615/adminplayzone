
import 'dart:io';

import 'package:adminplayzone/features/field/domain/entities/field_entity.dart';
import 'package:adminplayzone/features/field/presentation/blocs/bloc/field_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class FieldAdd {
  Future<void> addField(BuildContext context) async {
    // نأخذ نفس الـ FieldBloc الموجود في FieldScreen
    final fieldBloc = context.read<FieldBloc>();

    final nameController = TextEditingController();
    final priceController = TextEditingController();

    XFile? selectedImage;

    TimeOfDay openingTime = const TimeOfDay(
      hour: 6,
      minute: 0,
    );

    TimeOfDay closingTime = const TimeOfDay(
      hour: 23,
      minute: 0,
    );

    List<int> workingDays = [1, 2, 3, 4, 5, 6, 7];

    bool isActive = true;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return BlocProvider.value(
          value: fieldBloc,
          child: BlocListener<FieldBloc, FieldState>(
            listener: (context, state) {
              if (state is FieldError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                  ),
                );
              }

              if (state is FieldLoaded) {
                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تمت إضافة الملعب بنجاح'),
                  ),
                );
              }
            },
            child: StatefulBuilder(
              builder: (context, setDialogState) {
                return AlertDialog(
                  title: const Text('إضافة ملعب'),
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
                              child: selectedImage == null
                                  ? const Column(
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
                                    )
                                  : ClipRRect(
                                      borderRadius:
                                          BorderRadius.circular(12),
                                      child: Image.file(
                                        File(selectedImage!.path),
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                      ),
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
                              prefixIcon:
                                  Icon(Icons.sports_soccer),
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
                              prefixIcon:
                                  Icon(Icons.payments_outlined),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // =========================
                          // وقت الافتتاح
                          // =========================
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading:
                                const Icon(Icons.access_time),
                            title:
                                const Text('وقت الافتتاح'),
                            subtitle:
                                Text(openingTime.format(context)),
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
                            title:
                                const Text('وقت الإغلاق'),
                            subtitle:
                                Text(closingTime.format(context)),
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
                            title:
                                const Text('الملعب فعال'),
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
                      child: const Text('إلغاء'),
                    ),

                    BlocBuilder<FieldBloc, FieldState>(
                      builder: (context, state) {
                        final isLoading =
                            state is FieldLoading;

                        return ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () {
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
                                  // إنشاء الملعب
                                  // =========================
                                  final field = FieldEntity(
                                    name: name,
                                    imageUrl: '',
                                    pricePerHour: price,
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
                                    isActive: isActive,
                                  );

                                  // =========================
                                  // إرسال الملعب + الصورة
                                  // =========================
                                  context
                                      .read<FieldBloc>()
                                      .add(
                                    AddFieldEvent(
                                      field: field,
                                      image: selectedImage,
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
                              : const Text('إضافة'),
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

  await Future<void>.delayed(
  const Duration(milliseconds: 300),
);

nameController.dispose();
priceController.dispose();
  }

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

