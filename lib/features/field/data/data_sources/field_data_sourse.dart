
import 'dart:io';

import 'package:adminplayzone/features/field/data/models/field_model.dart';
import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class FieldDataSourse {
  Future<List<FieldModel>> getAllFields();

  Future<Unit> addField(FieldModel fieldModel, XFile? image);

  Future<Unit> updateField(FieldModel fieldModel, XFile? image);
}

class FieldDataSourseImple implements FieldDataSourse {
  final SupabaseClient supabase;

  FieldDataSourseImple({required this.supabase});

  static const String _bucketName = 'fields';

  // ============================================================
  // ADD FIELD
  // ============================================================

  @override
  Future<Unit> addField(
    FieldModel fieldModel,
    XFile? image,
  ) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('يجب تسجيل الدخول قبل إضافة ملعب');
    }

    String imageUrl = fieldModel.imageUrl;
    String? uploadedImagePath;
    bool databaseInserted = false;

    try {
      // 1. رفع الصورة إن وجدت
      if (image != null) {
        uploadedImagePath = _generateImagePath(
          image.name,
          'new_field',
        );

        await supabase.storage.from(_bucketName).upload(
          uploadedImagePath,
          File(image.path),
          fileOptions: const FileOptions(
            upsert: false,
          ),
        );

        imageUrl = supabase.storage
            .from(_bucketName)
            .getPublicUrl(uploadedImagePath);
      }

      // 2. تجهيز بيانات الملعب
      final data = fieldModel.toMap();

      data.remove('id');
      data['image_url'] = imageUrl;
      data['owner_id'] = user.id;

      // 3. حفظ الملعب في قاعدة البيانات
      final inserted = await supabase
          .from('fields')
          .insert(data)
          .select('id');

      if (inserted.isEmpty) {
        throw Exception('لم يتم حفظ الملعب في قاعدة البيانات');
      }

      databaseInserted = true;

      print('========== ADD FIELD SUCCESS ==========');
      print('FIELD ID: ${inserted.first['id']}');
      print('IMAGE PATH: $uploadedImagePath');

      return unit;
    } catch (e, stackTrace) {
      print('ADD FIELD FAILED: $e');
      print(stackTrace);

      // حذف الصورة إذا فشل حفظ بيانات الملعب
      if (!databaseInserted && uploadedImagePath != null) {
        try {
          await _tryDeleteStorageObject(
            uploadedImagePath,
            label: 'ADD IMAGE CLEANUP',
          );
        } catch (cleanupError) {
          print('ADD IMAGE CLEANUP FAILED: $cleanupError');
        }
      }

      rethrow;
    }
  }

  // ============================================================
  // GET ALL FIELDS
  // ============================================================

  @override
  Future<List<FieldModel>> getAllFields() async {
    final response = await supabase
        .from('fields')
        .select();

    return response
        .map((json) => FieldModel.fromJson(json))
        .toList();
  }

  // ============================================================
  // UPDATE FIELD
  // ============================================================

  @override
  Future<Unit> updateField(
    FieldModel fieldModel,
    XFile? image,
  ) async {
    final fieldId = fieldModel.id;

    if (fieldId == null || fieldId.isEmpty) {
      throw Exception('معرّف الملعب غير موجود');
    }

    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception(
        'انتهت جلسة تسجيل الدخول، سجّل الدخول مجددًا',
      );
    }

    String? newImagePath;
    bool databaseUpdated = false;

    try {
      // 1. جلب بيانات الملعب القديمة
      final currentField = await supabase
          .from('fields')
          .select('image_url, owner_id')
          .eq('id', fieldId)
          .single();

      final oldImageUrl =
          currentField['image_url']?.toString() ?? '';

      final ownerId = currentField['owner_id']?.toString();

      // 2. التأكد من ملكية الملعب
      if (ownerId != user.id) {
        throw Exception(
          'لا يمكنك تعديل هذا الملعب لأنك لست مالكه',
        );
      }

      var imageUrl = oldImageUrl;

      // 3. رفع الصورة الجديدة أولاً
      if (image != null) {
        newImagePath = _generateImagePath(
          image.name,
          fieldId,
        );

        print('========== NEW IMAGE UPLOAD ==========');
        print('USER ID: ${user.id}');
        print('NEW IMAGE PATH: $newImagePath');

        await supabase.storage.from(_bucketName).upload(
          newImagePath,
          File(image.path),
          fileOptions: const FileOptions(
            upsert: false,
          ),
        );

        imageUrl = supabase.storage
            .from(_bucketName)
            .getPublicUrl(newImagePath);

        print('NEW IMAGE URL: $imageUrl');
      }

      // 4. تجهيز بيانات التحديث
      final data = fieldModel.toMap();

      // منع تغيير معرّف الملعب أو مالكه
      data.remove('id');
      data.remove('owner_id');

      data['image_url'] = imageUrl;

      // 5. تحديث قاعدة البيانات
      final updatedRows = await supabase
          .from('fields')
          .update(data)
          .eq('id', fieldId)
          .eq('owner_id', user.id)
          .select('id');

      if (updatedRows.isEmpty) {
        throw Exception(
          'لم يتم تحديث الملعب. تحقق من صلاحيات قاعدة البيانات.',
        );
      }

      databaseUpdated = true;

      print('========== FIELD UPDATE SUCCESS ==========');
      print('FIELD ID: $fieldId');
      print('NEW IMAGE URL: $imageUrl');

      // 6. حذف الصورة القديمة بعد نجاح التحديث
      if (image != null && oldImageUrl.isNotEmpty) {
        await _deleteOldImageSafely(
          oldImageUrl: oldImageUrl,
          currentFieldId: fieldId,
        );
      }

      return unit;
    } catch (e, stackTrace) {
      print('UPDATE FIELD FAILED: $e');
      print(stackTrace);

      // حذف الصورة الجديدة إذا فشل تحديث قاعدة البيانات
      if (!databaseUpdated && newImagePath != null) {
        try {
          await _tryDeleteStorageObject(
            newImagePath,
            label: 'NEW IMAGE CLEANUP',
          );
        } catch (cleanupError) {
          print('NEW IMAGE CLEANUP FAILED: $cleanupError');
        }
      }

      rethrow;
    }
  }

  // ============================================================
  // DELETE OLD IMAGE SAFELY
  // ============================================================

  Future<void> _deleteOldImageSafely({
    required String oldImageUrl,
    required String currentFieldId,
  }) async {
    try {
      // 1. استخراج مسار الصورة القديمة
      final oldImagePath = _getStoragePath(oldImageUrl);

      if (oldImagePath == null) {
        print('OLD IMAGE DELETE SKIPPED: INVALID URL');
        return;
      }

      // 2. التأكد أن الصورة غير مستخدمة في ملعب آخر
      final otherFields = await supabase
          .from('fields')
          .select('id')
          .eq('image_url', oldImageUrl)
          .neq('id', currentFieldId);

      if (otherFields.isNotEmpty) {
        print(
          'OLD IMAGE DELETE SKIPPED: '
          'IMAGE IS USED BY ANOTHER FIELD',
        );
        return;
      }

      print('========== DELETE OLD IMAGE ==========');
      print('OLD IMAGE URL: $oldImageUrl');
      print('OLD IMAGE PATH: $oldImagePath');

      // 3. حذف الصورة القديمة
      await _tryDeleteStorageObject(
        oldImagePath,
        label: 'OLD IMAGE DELETE',
      );
    } catch (e, stackTrace) {
      // لا نلغي تحديث الملعب إذا فشل حذف الصورة القديمة
      print('OLD IMAGE CLEANUP FAILED: $e');
      print(stackTrace);

      print(
        'WARNING: FIELD UPDATED BUT OLD IMAGE WAS NOT DELETED',
      );
    }
  }

  // ============================================================
  // DELETE STORAGE OBJECT
  // ============================================================

  Future<void> _tryDeleteStorageObject(
    String path, {
    required String label,
  }) async {
    print('========== $label ==========');
    print('CURRENT USER: ${supabase.auth.currentUser?.id}');
    print('BUCKET: $_bucketName');
    print('FILE PATH: $path');

    try {
      // حذف الصورة مباشرة دون استخدام list أو search
      final response = await supabase.storage
          .from(_bucketName)
          .remove([path]);

      print('========== STORAGE DELETE RESPONSE ==========');

      print(
        'DELETE RESPONSE: '
        '${response.map((file) => file.name).toList()}',
      );

      print('DELETE RESPONSE COUNT: ${response.length}');

      if (response.isEmpty) {
        print(
          'WARNING: STORAGE RETURNED AN EMPTY DELETE RESPONSE.',
        );
        return;
      }

      print('DELETE SUCCESS');
      print('DELETED FILE: $path');
    } on StorageException catch (e, stackTrace) {
      print('========== STORAGE EXCEPTION ==========');
      print('STATUS CODE: ${e.statusCode}');
      print('ERROR: ${e.error}');
      print('MESSAGE: ${e.message}');
      print(stackTrace);

      rethrow;
    } catch (e, stackTrace) {
      print('========== DELETE UNKNOWN ERROR ==========');
      print('ERROR: $e');
      print(stackTrace);

      rethrow;
    }
  }

  // ============================================================
  // GENERATE UNIQUE IMAGE PATH
  // ============================================================

  String _generateImagePath(
    String fileName,
    String identifier,
  ) {
    final extension = _getFileExtension(fileName);

    return '${DateTime.now().microsecondsSinceEpoch}_'
        '$identifier.$extension';
  }

  // ============================================================
  // GET FILE EXTENSION
  // ============================================================

  String _getFileExtension(String fileName) {
    final dotIndex = fileName.lastIndexOf('.');

    if (dotIndex == -1 || dotIndex == fileName.length - 1) {
      return 'jpg';
    }

    final extension = fileName
        .substring(dotIndex + 1)
        .toLowerCase();

    const allowedExtensions = {
      'jpg',
      'jpeg',
      'png',
      'webp',
    };

    if (!allowedExtensions.contains(extension)) {
      throw Exception('صيغة الصورة غير مدعومة: $extension');
    }

    return extension;
  }

  // ============================================================
  // EXTRACT STORAGE PATH FROM PUBLIC URL
  // ============================================================

  String? _getStoragePath(String imageUrl) {
    try {
      final uri = Uri.parse(imageUrl);

      const marker = '/storage/v1/object/public/fields/';

      final index = uri.path.indexOf(marker);

      if (index == -1) {
        print('INVALID STORAGE URL: $imageUrl');
        return null;
      }

      final encodedPath = uri.path.substring(
        index + marker.length,
      );

      if (encodedPath.isEmpty) {
        print('EMPTY STORAGE PATH');
        return null;
      }

      final decodedPath = Uri.decodeComponent(encodedPath);

      print('EXTRACTED STORAGE PATH: $decodedPath');

      return decodedPath;
    } catch (e, stackTrace) {
      print('STORAGE PATH EXTRACTION FAILED: $e');
      print(stackTrace);

      return null;
    }
  }
}
