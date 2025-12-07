import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter_firebase_todolist/pages/add_todo_list_page.dart';
import 'package:flutter_firebase_todolist/pages/home_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _index = 0;

  final List<Widget> _pages = [
    HomePage(),
    AddTodoListPage(),
    Center(child: Text('Profile Page', style: TextStyle(fontSize: 25))),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 100,
              offset: Offset(0, -3), // shadow above the navbar
            ),
          ],
        ),
        child: CurvedNavigationBar(
          index: _index,
          height: 60,
          backgroundColor: Colors.transparent,
          color: Colors.white,
          buttonBackgroundColor: Colors.white,
          animationDuration: Duration(milliseconds: 300),
          animationCurve: Curves.easeInOut,
          items: [
            Padding(
              padding: const EdgeInsets.all(5.0),
              child: Image.asset(
                'images/icons/layout-gird.png',
                scale: 12,
                color: Colors.black,
              ),
            ),
            Icon(Icons.add, size: 32, color: Colors.black),
            Icon(Icons.calendar_today_outlined, size: 32, color: Colors.black),
          ],
          onTap: (i) {
            setState(() {
              _index = i;
            });
          },
        ),
      ),
    );
  }
}
