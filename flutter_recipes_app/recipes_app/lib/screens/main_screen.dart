import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:recipes_app/providers/favorites_provider.dart';
import 'package:recipes_app/screens/home_screen.dart';
import 'package:recipes_app/screens/favorites_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final favoritesCount = context.select<FavoritesProvider, int>(
      (provider) => provider.count,
    );

    final screens = [
      const HomeScreen(),
      const FavoritesScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        selectedItemColor: const Color(0xFFB54415),
        unselectedItemColor: Colors.grey,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Բաղադրատոմսեր',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: favoritesCount > 0,
              label: Text('$favoritesCount'),
              child: const Icon(Icons.favorite),
            ),
            label: 'Սիրելիներ',
          ),
        ],
      ),
    );
  }
}
