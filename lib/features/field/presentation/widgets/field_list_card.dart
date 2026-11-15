import 'package:adminplayzone/features/field/presentation/blocs/bloc/field_bloc.dart';
import 'package:adminplayzone/features/field/presentation/pages/field_edit_screen.dart';
import 'package:adminplayzone/features/field/presentation/widgets/field_card.dart';
import 'package:adminplayzone/features/field/presentation/widgets/field_edit.dart';
import 'package:adminplayzone/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FieldListCard extends StatelessWidget {
  const FieldListCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<FieldBloc>()..add(GetAllFieldsEvent()),
      child: BlocBuilder<FieldBloc, FieldState>(
        builder: (context, state) {
          if (state is FieldLoaded) {
            return ListView.separated(
              itemBuilder: (context, index) => FieldCard(
                field: state.fields[index],
                onEdit: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<FieldBloc>(),
                        child: FieldEditScreen(field: state.fields[index]),
                      ),
                    ),
                  );
                },
              ),
              separatorBuilder: (context, index) => SizedBox(height: 20),
              itemCount: state.fields.length,
            );
          }
          if (state is FieldLoading) {
            return Center(
              child: const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            );
          }
          return Center(
            child: Text(
              "لم تقم بانشاء ملاعبك الخاصه",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          );
        },
      ),
    );
  }
}
