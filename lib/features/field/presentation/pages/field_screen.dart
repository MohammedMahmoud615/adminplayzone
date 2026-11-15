import 'package:adminplayzone/features/field/presentation/widgets/field_add.dart';
import 'package:adminplayzone/features/field/presentation/widgets/field_list_card.dart';
import 'package:flutter/material.dart';

class FieldScreen extends StatefulWidget {
  const FieldScreen({super.key});

  @override
  State<FieldScreen> createState() => _FieldScreenState();
}

class _FieldScreenState extends State<FieldScreen> {
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).appBarTheme.shadowColor,
          title: Text(
            'الملاعب',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                width: 80,
                child: ElevatedButton(
                  onPressed: () {
                    FieldAdd().addField(context);
                  },
                  child: const Icon(
                    Icons.add,
                    size: 25,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: const Column(
          children: [
            Expanded(
              child: FieldListCard(),
            ),
          ],
        ),
      ),
    );
  }
}