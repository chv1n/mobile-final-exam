import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert'; // สำหรับ jsonEncode

class AddClassmatePage extends StatefulWidget {
  const AddClassmatePage({super.key});

  @override
  State<AddClassmatePage> createState() => _AddClassmatePageState();
}

class _AddClassmatePageState extends State<AddClassmatePage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Controller สำหรับรับค่าจากฟอร์ม
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();

  @override
  void dispose() {
    // คืนค่า Controller เมื่อหน้านี้ถูกปิด
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  Future<void> _saveClassmate() async {
    // 1. ตรวจสอบความถูกต้องของฟอร์ม
    if (!_formKey.currentState!.validate()) {
      return; // ถ้าฟอร์มไม่ถูกต้อง, ไม่ต้องทำต่อ
    }

    setState(() { _isLoading = true; });

    // 2. URL ของ API (Endpoint สำหรับ POST)
    // !!! สำคัญ: ใช้ 10.0.2.2 ถ้าทดสอบบน Android Emulator
    const String apiUrl = "http://10.0.2.2:3000/classmates";

    try {
      // 3. ส่งข้อมูล (POST Request)
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          // Key ต้องตรงกับที่ Backend (Node.js) กำหนด
          'first_name': _firstNameController.text,
          'last_name': _lastNameController.text,
          'phone': _phoneController.text,
          'latitude': double.tryParse(_latitudeController.text) ?? 0.0,
          'longitude': double.tryParse(_longitudeController.text) ?? 0.0,
        }),
      );

      // 4. ตรวจสอบผลลัพธ์
      if (response.statusCode == 201) { // 201 = Created (สร้างสำเร็จ)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('บันทึกข้อมูลเพื่อนสำเร็จ'),
            backgroundColor: Colors.green,
          ),
        );
        // กลับไปหน้า List (และส่งสัญญาณว่าสำเร็จ = true)
        Navigator.pop(context, true); 
      } else {
        // แสดง Error ถ้า API ส่งค่าผิดพลาด
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('เกิดข้อผิดพลาด: ${response.body}')),
        );
      }
    } catch (e) {
      // แสดง Error ถ้าเชื่อมต่อ API ไม่ได้
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('การเชื่อมต่อล้มเหลว: $e')),
      );
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('เพิ่มประวัติเพื่อน'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form( // ใช้ Form widget ครอบ
            key: _formKey, // ผูก GlobalKey
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTextField(
                  controller: _firstNameController,
                  label: 'ชื่อ',
                  icon: Icons.person,
                  isRequired: true,
                ),
                _buildTextField(
                  controller: _lastNameController,
                  label: 'นามสกุล',
                  icon: Icons.person_outline,
                  isRequired: true,
                ),
                _buildTextField(
                  controller: _phoneController,
                  label: 'เบอร์โทร',
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                ),
                _buildTextField(
                  controller: _latitudeController,
                  label: 'ละติจูด (e.g., 13.736717)',
                  icon: Icons.location_on,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                _buildTextField(
                  controller: _longitudeController,
                  label: 'ลองจิจูด (e.g., 100.523186)',
                  icon: Icons.location_on,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  // ถ้ากำลังโหลด ให้แสดง ProgressIndicator, มิฉะนั้นแสดงปุ่ม
                  onPressed: _isLoading ? null : _saveClassmate,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('บันทึกข้อมูล', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget ช่วยสร้าง TextFormField ให้ดูสะอาดตา
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool isRequired = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        keyboardType: keyboardType,
        // ตรวจสอบค่า
        validator: (value) {
          if (isRequired && (value == null || value.isEmpty)) {
            return 'กรุณากรอก$label';
          }
          return null;
        },
      ),
    );
  }
}