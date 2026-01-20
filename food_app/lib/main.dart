import 'package:flutter/material.dart';
import 'screens/choice_screen.dart';
import 'services/notification_service.dart';

void main() {
  runApp(const FoodDeliveryApp());
}

class FoodDeliveryApp extends StatelessWidget {
  const FoodDeliveryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Delivery',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      home: const ChoiceScreen(),
      scaffoldMessengerKey: NotificationService.scaffoldMessengerKey,
      debugShowCheckedModeBanner: false,
    );
  }
}
