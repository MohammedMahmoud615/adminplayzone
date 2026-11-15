import 'package:flutter/material.dart';

class BookingButtonSeclction extends StatefulWidget {
  const BookingButtonSeclction({
    super.key,
    required this.typs,
  });

  final ValueChanged<String> typs;

  @override
  State<BookingButtonSeclction> createState() =>
      _BookingButtonSeclctionState();
}

class _BookingButtonSeclctionState extends State<BookingButtonSeclction> {
  int selectedIndex = 1;

  final List<String> labels = [
    'المنتظرة',
    'المكتملة',
    'مجاني',
    'المنتهية',
  ];

  final List<String> types = [
    'pending',
    'completed',
    'confirmed',
    'no_show',
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(8),
      child: SizedBox(
        height: 52,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = constraints.maxWidth / 4;

            return Stack(
              children: [
                Row(
                  children: List.generate(4, (index) {
                    final isSelected = selectedIndex == index + 1;

                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          setState(() {
                            selectedIndex = index + 1;
                          });

                          widget.typs(types[index]);
                        },
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 250),
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium!
                                .copyWith(
                                  fontSize: 14,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? colorScheme.primary
                                      : colorScheme.onSurface,
                                ),
                            child: Text(
                              labels[index],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),

                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  bottom: 0,
                  right: (selectedIndex - 1) * itemWidth,
                  child: Container(
                    width: itemWidth,
                    height: 3,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
