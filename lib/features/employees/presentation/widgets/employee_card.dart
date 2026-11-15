
import 'package:flutter/material.dart';

import '../../domain/entities/employee_entity.dart';

class EmployeeCard extends StatelessWidget {
  final EmployeeEntity employee;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;

  const EmployeeCard({
    super.key,
    required this.employee,
    required this.onEdit,
    required this.onToggleActive,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: colorScheme.primaryContainer,
              child: Icon(
                Icons.person_outline,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    employee.fullName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    employee.email,
                    textDirection: TextDirection.ltr,
                  ),
                  if (employee.phone.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      employee.phone,
                      textDirection: TextDirection.ltr,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Chip(
                    avatar: Icon(
                      employee.isActive
                          ? Icons.check_circle_outline
                          : Icons.pause_circle_outline,
                      size: 18,
                    ),
                    label: Text(
                      employee.isActive ? 'نشط' : 'متوقف',
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'خيارات الموظف',
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'toggle') onToggleActive();
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text('تعديل البيانات'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: 'toggle',
                  child: ListTile(
                    leading: Icon(
                      employee.isActive
                          ? Icons.person_off_outlined
                          : Icons.person_outline,
                    ),
                    title: Text(
                      employee.isActive
                          ? 'إيقاف الحساب'
                          : 'إعادة التفعيل',
                    ),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
