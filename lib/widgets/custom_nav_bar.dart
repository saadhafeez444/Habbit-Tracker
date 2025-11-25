import 'package:flutter/material.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      backgroundColor: const Color.fromARGB(255, 30, 165, 228),
      currentIndex: currentIndex,
      onTap: onTap,
      selectedItemColor: const Color.fromARGB(255, 33, 236, 243),
      unselectedItemColor: const Color.fromARGB(255, 218, 218, 218),
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home,),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.show_chart,),
          label: 'Progress',
        ),
      ],
    );
  }
}
