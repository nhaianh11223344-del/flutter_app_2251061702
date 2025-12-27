import 'package:cloud_firestore/cloud_firestore.dart';

class Customer {
  final String customerId;
  final String email;
  final String? password;
  final String role;
  final String fullName;
  final String phoneNumber;
  final String address;
  final String city;
  final String postalCode;
  final DateTime createdAt;
  final bool isActive;

  const Customer({
    required this.customerId,
    required this.email,
    required this.password,
    required this.role,
    required this.fullName,
    required this.phoneNumber,
    required this.address,
    required this.city,
    required this.postalCode,
    required this.createdAt,
    required this.isActive,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'email': email,
      if (password != null) 'password': password,
      'role': role,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'address': address,
      'city': city,
      'postalCode': postalCode,
      'createdAt': Timestamp.fromDate(createdAt),
      'isActive': isActive,
    };
    return map;
  }

  static Customer fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return Customer(
      customerId: doc.id,
      email: (data['email'] ?? '') as String,
      password: data['password'] as String?,
      role: (data['role'] ?? 'customer') as String,
      fullName: (data['fullName'] ?? '') as String,
      phoneNumber: (data['phoneNumber'] ?? '') as String,
      address: (data['address'] ?? '') as String,
      city: (data['city'] ?? '') as String,
      postalCode: (data['postalCode'] ?? '') as String,
      createdAt: _tsToDate(data['createdAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      isActive: (data['isActive'] ?? true) as bool,
    );
  }

  static DateTime? _tsToDate(dynamic v) {
    if (v is Timestamp) return v.toDate();
    return null;
  }
}
