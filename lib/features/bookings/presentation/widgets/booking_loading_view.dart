import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class BookingLoadingView extends StatelessWidget {
  const BookingLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
              width: 200,
            height: 200,
            'assets/animations/Business_plan.json',
          
          ),
          const SizedBox(height: 12),
           Text('جاري تحميل الحجوزات...',style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }
}