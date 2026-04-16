import 'package:flutter/material.dart';

import 'package:freshclean/screens/dashboard_screen.dart';
import 'package:freshclean/screens/price_screen.dart';
import 'package:freshclean/screens/profile_screen.dart';
import 'package:freshclean/screens/track_order_screen.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Map<String, dynamic>? user;

  const CustomBottomNav({super.key, this.currentIndex = 0, this.user});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      selectedItemColor: Colors.blue,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        if (index == currentIndex) return;

        if (index == 0) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomeScreen(user: user)),
          );
        } else if (index == 1) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => TrackOrderWidget(user: user),
            ),
          );
        } else if (index == 2) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => PriceScreen(user: user)),
          );
        } else if (index == 3) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => ProfileScreen(user: user)),
          );
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "HOME"),
        BottomNavigationBarItem(
          icon: Icon(Icons.local_shipping),
          label: "TRACK",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.attach_money),
          label: "PRICING",
        ),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "PROFILE"),
      ],
    );
  }
}
