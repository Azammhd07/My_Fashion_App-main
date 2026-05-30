import 'package:flutter/material.dart';

class QuickAccessPanel extends StatelessWidget {
  final int currentIndex;

  const QuickAccessPanel({super.key, required this.currentIndex});

  static const _routes = ['/home', '/products', '/cart', '/profile'];

  void _navigate(BuildContext context, int index) {
    if (index == currentIndex) return;
    final currentRoute = ModalRoute.of(context)?.settings.name;
    final targetRoute = _routes[index];
    if (currentRoute == targetRoute) return;

    Navigator.pushReplacementNamed(context, targetRoute);
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Color.fromARGB(255, 87, 7, 7),
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white70,
      selectedLabelStyle: TextStyle(fontSize: 12),
      unselectedLabelStyle: TextStyle(fontSize: 11),
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.grid_view),
          label: 'Products',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_cart),
          label: 'Cart',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
      onTap: (index) => _navigate(context, index),
    );
  }
}
