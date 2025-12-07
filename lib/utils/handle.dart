import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<Map<String, dynamic>> getUserProfile() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return {'fullname': 'User', 'photoUrl': null};

  final doc = await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .get();
  print("Show Doc: ${doc.data()}");
  if (!doc.exists) {
    return {
      'fullname': 'no user',
      'email': 'no email',
      'address': null,
      'age': 0,
      'phone': null,
      'photoUrl': null,
      'role': 'user',
      'isActive': false,
    };
  }

  final data = doc.data()!;
  return {
    'fullname': data['fullname'] ?? 'nu user',
    'email': data['email'] ?? 'no email',
    'address': data['address'] ?? null,
    'age': data['age'] ?? 0,
    'phone': data['phone'] ?? null,
    'photoUrl': data['photoUrl'] ?? null,
    'role': data['role'] ?? null,
    'isActive': data['isActive'] ?? false,
  };
}
