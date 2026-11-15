import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class EmptyBookingsView extends StatelessWidget {

  const EmptyBookingsView({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
          Lottie.asset(
            width: 200,
            height: 200,
            'assets/animations/nothing.json'),
            const SizedBox(height: 16),
            const Text(
              'لا توجد حجوزات',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
          
          ],
        ),
      ),
    );
  }
}