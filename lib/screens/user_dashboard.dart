import 'package:flutter/material.dart';

class UserDashboard extends StatelessWidget {
  final String userName;
  const UserDashboard({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: Center(
        child: Text('Welcome, $userName', style: const TextStyle(fontSize: 24)),
      ),
    );
  }
}
