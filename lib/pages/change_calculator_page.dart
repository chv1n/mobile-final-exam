import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class ChangeCalculatorPage extends StatefulWidget {
  const ChangeCalculatorPage({super.key});

  @override
  State<ChangeCalculatorPage> createState() => _ChangeCalculatorPageState();
}

class _ChangeCalculatorPageState extends State<ChangeCalculatorPage> {
  final _totalPriceController = TextEditingController();
  final _amountPaidController = TextEditingController();

  int _totalChange = 0;
  final Map<int, int> _changeBreakdown = {};

  // ใช้สำหรับจัดรูปแบบตัวเลข (ใส่คอมม่า)
  final currencyFormat = NumberFormat("#,##0", "en_US");

  void _calculateChange() {
    // 1. ดึงค่าจาก TextField
    final int totalPrice = int.tryParse(_totalPriceController.text) ?? 0;
    final int amountPaid = int.tryParse(_amountPaidController.text) ?? 0;

    // 2. ตรวจสอบเงื่อนไข
    if (amountPaid < totalPrice) {
      setState(() {
        _totalChange = 0;
        _changeBreakdown.clear();
      });
      // แสดงข้อความเตือน
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('จำนวนเงินที่จ่ายน้อยกว่าราคาสินค้า'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // 3. คำนวณเงินทอน
    int remainingChange = amountPaid - totalPrice;
    final Map<int, int> breakdown = {};
    const List<int> denominations = [500, 100, 50, 20, 10, 5, 2, 1];

    for (int denom in denominations) {
      int count = remainingChange ~/ denom; // หารเอาส่วน
      if (count > 0) {
        breakdown[denom] = count;
        remainingChange = remainingChange % denom; // เอาเศษ
      }
    }

    // 4. อัปเดต UI
    setState(() {
      _totalChange = amountPaid - totalPrice;
      _changeBreakdown.clear();
      _changeBreakdown.addAll(breakdown);
    });

    // ซ่อนคีย์บอร์ด
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('เมนู 2: ทอนเงินอัตโนมัติ')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTextField(
                controller: _totalPriceController,
                label: '2.1 ราคาสินค้าทั้งหมด (บาท)',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _amountPaidController,
                label: '2.2 จำนวนเงินสดที่ลูกค้าจ่าย (บาท)',
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _calculateChange,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 18),
                ),
                child: const Text('คำนวณเงินทอน'),
              ),
              const SizedBox(height: 24),
              const Divider(),
              _buildResult(),
            ],
          ),
        ),
      ),
    );
  }

  // Widget สำหรับสร้างช่องกรอกข้อความ
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    );
  }

  // Widget สำหรับแสดงผลลัพธ์
  Widget _buildResult() {
    if (_totalChange <= 0 && _changeBreakdown.isEmpty) {
      return const Center(child: Text('กรุณากรอกข้อมูลและกดคำนวณ'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 2.3 จำนวนเงินทอน
        Text(
          '2.3 จำนวนเงินทอน: ${currencyFormat.format(_totalChange)} บาท',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        const SizedBox(height: 16),
        // 2.4 รายการธนบัตร/เหรียญ
        const Text(
          '2.4 รายการเงินทอน:',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ..._changeBreakdown.entries.map((entry) {
          final int denom = entry.key; // 500, 100, ...
          final int count = entry.value; // จำนวน
          final String type = (denom >= 20) ? 'ธนบัตร' : 'เหรียญ';

          return ListTile(
            leading: CircleAvatar(child: Text(denom.toString())),
            title: Text('$type $denom บาท'),
            trailing: Text(
              '$count ${type == 'ธนบัตร' ? 'ใบ' : 'เหรียญ'}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          );
        }).toList(),
      ],
    );
  }
}
