
import 'package:adminplayzone/features/notifications/presentation/blocs/bloc/notification_bloc.dart';
import 'package:adminplayzone/features/notifications/presentation/blocs/bloc/notification_event.dart';
import 'package:adminplayzone/features/notifications/presentation/blocs/bloc/notification_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


import '../widgets/notification_header.dart';
import '../widgets/notification_form.dart';
import '../widgets/notification_preview.dart';
import '../widgets/send_notification_button.dart';

class SendNotificationPage extends StatefulWidget {
  const SendNotificationPage({super.key});

  @override
  State<SendNotificationPage> createState() =>
      _SendNotificationPageState();
}

class _SendNotificationPageState extends State<SendNotificationPage> {
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _sendNotification() {
    final title = _titleController.text.trim();
    final message = _messageController.text.trim();

    if (title.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى كتابة عنوان الإشعار ونص الرسالة'),
        ),
      );
      return;
    }

    context.read<NotificationBloc>().add(
      SendAnnouncementEvent(
        title: title,
        body: message,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إرسال إشعار'),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: BlocConsumer<NotificationBloc, NotificationState>(
            listener: (context, state) {
              if (state is NotificationSuccess) {
                _titleController.clear();
                _messageController.clear();
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        'تم إنشاء ${state.result.insertedCount} إشعار '
                        'من أصل ${state.result.recipientCount} عميل مستهدف',
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
              }
          
              if (state is NotificationError) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.red,
                    ),
                  );
              }
            },
            builder: (context, state) {
              final isLoading = state is NotificationLoading;
          
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const NotificationHeader(),
          
                      const SizedBox(height: 20),
          
                      NotificationForm(
                        titleController: _titleController,
                        messageController: _messageController,
                      ),
          
                      const SizedBox(height: 10),
          
                      NotificationPreview(
                        titleController: _titleController,
                        messageController: _messageController,
                      ),
          
                      const SizedBox(height: 20),
          
                      IgnorePointer(
                        ignoring: isLoading,
                        child: SendNotificationButton(
                          onPressed: _sendNotification,
                        ),
                      ),
          
                      if (isLoading) ...[
                        const SizedBox(height: 16),
                        const Center(
                          child: CircularProgressIndicator(),
                        ),
                        const SizedBox(height: 8),
                        const Center(
                          child: Text('جارٍ إرسال الإشعار...'),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
