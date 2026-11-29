import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String role; // 'user', 'owner', 'admin'
  final String status; // 'Active', 'Blocked'
  final String businessName;
  final String bankAccount;
  final List<String> savedPgIds;
  final DateTime createdAt;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.phone = '',
    this.role = 'user',
    this.status = 'Active',
    this.businessName = '',
    this.bankAccount = '',
    this.savedPgIds = const [],
    required this.createdAt,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isOwner => role.toLowerCase() == 'owner';
  bool get isUser => role.toLowerCase() == 'user';
  bool get isBlocked => status.toLowerCase() == 'blocked';

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'status': status,
      'businessName': businessName,
      'bankAccount': bankAccount,
      'savedPgIds': savedPgIds,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map, String id) {
    final rawCreated = map['createdAt'];
    DateTime parsedDate = DateTime.now();
    if (rawCreated is Timestamp) {
      parsedDate = rawCreated.toDate();
    } else if (rawCreated is String) {
      parsedDate = DateTime.tryParse(rawCreated) ?? DateTime.now();
    }

    return AppUser(
      uid: (map['uid'] as String?) ?? id,
      name: (map['name'] as String?) ?? 'User',
      email: (map['email'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      role: (map['role'] as String?) ?? 'user',
      status: (map['status'] as String?) ?? 'Active',
      businessName: (map['businessName'] as String?) ?? '',
      bankAccount: (map['bankAccount'] as String?) ?? '',
      savedPgIds: List<String>.from(map['savedPgIds'] ?? const []),
      createdAt: parsedDate,
    );
  }
}
