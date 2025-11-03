import 'package:flutter/material.dart';
import 'package:flutter_final_exam/model/classmate.dart';
import 'package:http/http.dart' as http; // สำหรับเรียก API
import 'dart:convert'; // สำหรับแปลง JSON
import 'dart:async'; // สำหรับ Error handling

// import หน้าแผนที่ (ถ้าใช้) และหน้าเพิ่มเพื่อน
import 'map_display_page.dart'; // หรือ flutter_map
import 'add_classmate_page.dart'; // <<< เพิ่ม import นี้

class ClassmatesPage extends StatefulWidget {
  const ClassmatesPage({super.key});

  @override
  State<ClassmatesPage> createState() => _ClassmatesPageState();
}

class _ClassmatesPageState extends State<ClassmatesPage> {
  // 1. เปลี่ยน Mock Data เป็น List ว่าง
  List<Classmate> _classmates = [];
  bool _isLoading = true;
  String? _errorMessage;

  // !!! สำคัญ: ใช้ 10.0.2.2 ถ้าทดสอบบน Android Emulator
  // ถ้าทดสอบบนมือถือจริง ให้ใช้ IP ของคอมพิวเตอร์ (เช่น 192.168.1.10)
  final String _apiUrl = "http://10.0.2.2:3000/classmates";

  @override
  void initState() {
    super.initState();
    // 2. เมื่อหน้านี้ถูกเปิด ให้ไปดึงข้อมูลจาก API
    _fetchClassmates();
  }

  // --- 3. ฟังก์ชันสำหรับดึงข้อมูลจาก API (GET) ---
  Future<void> _fetchClassmates() async {
    // ไม่ต้อง setState ให้ _isLoading = true ตอน Refresh
    // แต่ถ้าเป็นครั้งแรก (initState) ต้องทำ
    if (_classmates.isEmpty) {
      setState(() {
        _isLoading = true;
      });
    }
    _errorMessage = null; // เคลียร์ error เก่า

    try {
      final response = await http
          .get(Uri.parse(_apiUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        // ถอดรหัส JSON
        final List<dynamic> data = jsonDecode(response.body);

        setState(() {
          _classmates = data.map((json) => Classmate.fromJson(json)).toList();
        });
      } else {
        // จัดการ Error จาก Server
        setState(() {
          _errorMessage = "Server Error: ${response.statusCode}";
        });
      }
    } on TimeoutException {
      setState(() {
        _errorMessage = "เชื่อมต่อล้มเหลว (Timeout)";
      });
    } on http.ClientException {
      setState(() {
        _errorMessage = "ไม่สามารถเชื่อมต่อ API ได้ (ตรวจสอบ 10.0.2.2)";
      });
    } catch (e) {
      // จัดการ Error อื่นๆ
      setState(() {
        _errorMessage = "เกิดข้อผิดพลาด: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // --- 4. ฟังก์ชันสำหรับนำทางไปหน้า "เพิ่มเพื่อน" ---
  Future<void> _navigateToAddPage() async {
    // await: เรารอให้หน้า AddClassmatePage ปิดกลับมา
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const AddClassmatePage()),
    );

    // ถ้าหน้าที่ปิดกลับมาส่งค่า true (คือบันทึกสำเร็จ)
    if (result == true) {
      // ให้ดึงข้อมูลเพื่อนใหม่ทันที
      _fetchClassmates();
    }
  }

  // (ฟังก์ชัน _navigateToMap เหมือนเดิม)
  void _navigateToMap(Classmate classmate) {
    Navigator.push(
      context,
      MaterialPageRoute(
        // แก้เป็น MapDisplayPage หรือหน้าที่คุณใช้ (เช่น ที่ใช้ flutter_map)
        builder: (context) => MapDisplayPage(classmate: classmate),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('เมนู 3: ประวัติเพื่อน'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchClassmates, // 5. ปุ่ม Refresh
          ),
        ],
      ),
      // 6. เปลี่ยน body ให้จัดการสถานะ Loading, Error, และ Empty
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddPage, // 7. แก้ไข onPressed
        tooltip: 'เพิ่มเพื่อน',
        child: const Icon(Icons.add),
      ),
    );
  }

  // Widget สำหรับจัดการ Body
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _fetchClassmates,
              child: const Text('ลองอีกครั้ง'),
            ),
          ],
        ),
      );
    }

    if (_classmates.isEmpty) {
      return const Center(
        child: Text(
          'ไม่มีข้อมูลเพื่อน\nกดปุ่ม + เพื่อเพิ่ม',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    }

    // ถ้ามีข้อมูล
    return ListView.builder(
      itemCount: _classmates.length,
      itemBuilder: (context, index) {
        final classmate = _classmates[index];
        return ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text('${classmate.firstName} ${classmate.lastName}'),
          subtitle: Text(classmate.phone),
          // แก้ไข Icon ตรงนี้ให้เป็น map ตามรูป
          trailing: const Icon(Icons.map),
          onTap: () => _navigateToMap(classmate),
        );
      },
    );
  }
}
