import 'package:flutter/material.dart';

class OddNumbersPage extends StatelessWidget {
  const OddNumbersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('เมนู 1: เลขคี่ (ไม่เกิน 1000)')),
      body: ListView.builder(
        // มีเลขคี่ 500 ตัว ระหว่าง 1 ถึง 1000 (1, 3, 5, ..., 999)
        itemCount: 500,
        itemBuilder: (context, index) {
          // สูตรหาเลขคี่: (index * 2) + 1
          // index 0 -> (0*2)+1 = 1
          // index 1 -> (1*2)+1 = 3
          // index 2 -> (2*2)+1 = 5
          final oddNumber = (index * 2) + 1;

          return ListTile(
            leading: CircleAvatar(
              child: Text('${index + 1}'), // ลำดับที่
            ),
            title: Text(
              'เลขคี่: $oddNumber',
              style: const TextStyle(fontSize: 18),
            ),
          );
        },
      ),
    );
  }
}
