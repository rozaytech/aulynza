import 'package:flutter/material.dart';
import '../widgets/sidebar.dart';

class MainLayout extends StatelessWidget {
  final Widget child;
  final String location;

  const MainLayout({
    super.key,
    required this.child,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          Sidebar(location: location),
          Expanded(
            child: child,
          ),
        ],
      ),
    );
  }
}