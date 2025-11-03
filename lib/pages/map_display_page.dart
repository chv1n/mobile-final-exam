import 'package:flutter/material.dart';
import 'package:flutter_final_exam/model/classmate.dart';
import 'package:flutter_map/flutter_map.dart'; // import ตัวนี้
import 'package:latlong2/latlong.dart'; // import ตัวนี้สำหรับ LatLng

class MapDisplayPage extends StatefulWidget {
  final Classmate classmate;

  const MapDisplayPage({super.key, required this.classmate});

  @override
  State<MapDisplayPage> createState() => _MapDisplayPageState();
}

class _MapDisplayPageState extends State<MapDisplayPage> {
  late LatLng _homeLocation;

  @override
  void initState() {
    super.initState();
    _homeLocation = LatLng(
      widget.classmate.latitude,
      widget.classmate.longitude,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('แผนที่บ้านของ ${widget.classmate.firstName}'),
      ),
      body: FlutterMap(
        // เปลี่ยนจาก GoogleMap
        options: MapOptions(
          initialCenter: _homeLocation, // เปลี่ยนจาก initialCameraPosition
          initialZoom: 15.0,
        ),
        children: [
          // 1. นี่คือชั้นของแผนที่ (Tile Layer)
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName:
                'com.example.flutter_final_exam', // ใส่ชื่อ package app ของคุณ
          ),
          // 2. นี่คือชั้นของหมุด (Marker Layer)
          MarkerLayer(
            markers: [
              Marker(
                width: 80.0,
                height: 80.0,
                point: _homeLocation,
                child: Tooltip(
                  // ใช้ Tooltip แทน InfoWindow
                  message: 'บ้านของ ${widget.classmate.firstName}',
                  child: const Icon(
                    Icons.location_pin,
                    color: Colors.red,
                    size: 40,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
