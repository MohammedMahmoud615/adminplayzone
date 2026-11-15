
import 'package:flutter/material.dart';

class NotificationForm extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController messageController;

  const NotificationForm({
    super.key,
    required this.titleController,
    required this.messageController,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'عنوان الإشعار',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: titleController,
          maxLength: 50,
          decoration: InputDecoration(
            hintText: 'مثلاً: عرض خاص اليوم',
            prefixIcon: const Icon(Icons.title_rounded),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),


        Text(
          'نص الرسالة',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: messageController,
          maxLength: 200,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'اكتب تفاصيل الإشعار هنا...',
            alignLabelWithHint: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}
