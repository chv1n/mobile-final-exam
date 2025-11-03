class Classmate {
  final int id;
  final String firstName;
  final String lastName;
  final String phone;
  final double latitude;
  final double longitude;

  Classmate({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.latitude,
    required this.longitude,
  });

  // ส่วนนี้จะใช้เมื่อรับข้อมูลจาก API (JSON)
  factory Classmate.fromJson(Map<String, dynamic> json) {
    return Classmate(
      id: json['id'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      phone: json['phone'],
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }
}
