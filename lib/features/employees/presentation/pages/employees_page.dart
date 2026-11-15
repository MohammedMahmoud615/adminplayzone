
import 'package:adminplayzone/features/employees/presentation/blocs/bloc/employees_bloc.dart';
import 'package:adminplayzone/features/employees/presentation/blocs/bloc/employees_event.dart';
import 'package:adminplayzone/features/employees/presentation/blocs/bloc/employees_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/employee_entity.dart';
import '../widgets/employee_card.dart';
import '../widgets/employee_form_dialog.dart';

class EmployeesPage extends StatefulWidget {
  const EmployeesPage({super.key});

  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<EmployeesBloc>().add(
            const LoadEmployeesEvent(),
          );
    });
  }

  Future<void> _openForm({
    EmployeeEntity? employee,
  }) async {
    final result = await showDialog<EmployeeFormData>(
      context: context,
      builder: (_) => EmployeeFormDialog(employee: employee),
    );

    if (!mounted || result == null) return;

    final bloc = context.read<EmployeesBloc>();

    if (employee == null) {
      bloc.add(
        CreateEmployeeEvent(
          email: result.email,
          password: result.password,
          fullName: result.fullName,
          phone: result.phone,
        ),
      );
    } else {
      bloc.add(
        UpdateEmployeeEvent(
          employeeId: employee.id,
          fullName: result.fullName,
          phone: result.phone,
        ),
      );
    }
  }

  Future<void> _toggleActive(EmployeeEntity employee) async {
    final nextActive = !employee.isActive;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          nextActive ? 'إعادة تفعيل الموظف' : 'إيقاف الموظف',
        ),
        content: Text(
          nextActive
              ? 'هل تريد إعادة تفعيل حساب ${employee.fullName}؟'
              : 'هل تريد إيقاف حساب ${employee.fullName}؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    context.read<EmployeesBloc>().add(
          SetEmployeeActiveEvent(
            employeeId: employee.id,
            isActive: nextActive,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة الموظفين'),
          actions: [
            IconButton(
              tooltip: 'تحديث القائمة',
              onPressed: () {
                context.read<EmployeesBloc>().add(
                      const LoadEmployeesEvent(),
                    );
              },
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.person_add_alt_1),
          label: const Text('إضافة موظف'),
        ),
        body: BlocConsumer<EmployeesBloc, EmployeesState>(
          listenWhen: (previous, current) =>
              previous.status != current.status &&
              (current.status == EmployeesStatus.actionSuccess ||
                  current.status == EmployeesStatus.failure),
          listener: (context, state) {
            final message = state.message;
            if (message == null || message.isEmpty) return;
      
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(message),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          },
          builder: (context, state) {
            if (state.status == EmployeesStatus.initial ||
                (state.status == EmployeesStatus.loading &&
                    state.employees.isEmpty)) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }
      
            if (state.status == EmployeesStatus.failure &&
                state.employees.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        state.message ?? 'تعذر تحميل الموظفين',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () {
                          context.read<EmployeesBloc>().add(
                                const LoadEmployeesEvent(),
                              );
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              );
            }
      
            if (state.employees.isEmpty) {
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<EmployeesBloc>().add(
                        const LoadEmployeesEvent(),
                      );
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  children: const [
                    SizedBox(height: 100),
                    Icon(
                      Icons.groups_outlined,
                      size: 64,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'لا يوجد موظفون حتى الآن',
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'اضغط على «إضافة موظف» لإنشاء أول حساب.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }
      
            return Stack(
              children: [
                RefreshIndicator(
                  onRefresh: () async {
                    context.read<EmployeesBloc>().add(
                          const LoadEmployeesEvent(),
                        );
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                    children: [
                      Text(
                        'عدد الموظفين: ${state.employees.length}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      ...state.employees.map(
                        (employee) => EmployeeCard(
                          employee: employee,
                          onEdit: () => _openForm(employee: employee),
                          onToggleActive: () => _toggleActive(employee),
                        ),
                      ),
                    ],
                  ),
                ),
                if (state.status == EmployeesStatus.loading)
                  const Align(
                    alignment: Alignment.topCenter,
                    child: LinearProgressIndicator(),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
