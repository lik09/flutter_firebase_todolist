import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class UserService {
  final CollectionReference usersCollection = FirebaseFirestore.instance
      .collection('users');

  Future<UserModel?> getCurrentUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    final doc = await usersCollection.doc(user.uid).get();
    if (!doc.exists) return null;

    return UserModel.fromMap(doc.data() as Map<String, dynamic>);
  }

  Future<void> updateUser(UserModel user) async {
    await usersCollection
        .doc(user.uid)
        .set(user.toMap(), SetOptions(merge: true));
  }

  Stream<UserModel> streamCurrentUser() {
    final user = FirebaseAuth.instance.currentUser!;
    return usersCollection.doc(user.uid).snapshots().map((snapshot) {
      final data = snapshot.data() as Map<String, dynamic>?; // cast safely
      if (data == null) throw Exception("User data is null");
      return UserModel.fromMap(data);
    });
  }
}
