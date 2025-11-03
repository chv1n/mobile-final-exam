import 'package:flutter/material.dart';
import 'pages/odd_numbers_page.dart';
import 'pages/change_calculator_page.dart';
import 'pages/classmates_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Final Exam',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const MainNavigator(),
    );
  }
}

class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _selectedIndex = 0;

  // รายการหน้าเพจทั้ง 3
  static const List<Widget> _pages = <Widget>[
    OddNumbersPage(),
    ChangeCalculatorPage(),
    ClassmatesPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: _pages.elementAt(_selectedIndex)),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.format_list_numbered),
            label: 'เลขคี่',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calculate),
            label: 'ทอนเงิน',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'เพื่อน'),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
