import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GoogleAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email'],
  );

  Future<Map<String, dynamic>?> signInWithGoogle() async {
    try {
      // 🔥 Force account to choose every time
      await _googleSignIn.signOut();

      // Pick account
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final googleAuth = await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;

      // Save user in Firestore
      if (user != null) {
        final doc = FirebaseFirestore.instance
            .collection("users")
            .doc(user.uid);

        bool isNewUser = false;

        if (!(await doc.get()).exists) {
          isNewUser = true;
          await doc.set({
            "fullname": user.displayName ?? "",
            "email": user.email ?? "",
            "photoUrl": user.photoURL ?? "",
            "address": null,
            "age": 0,
            "phone": null,
            "role": "user",
            "isActive": true,
            "createdAt": FieldValue.serverTimestamp(),
          });
        }

        return {
          "success": true,
          "isNewUser": isNewUser,
          "name": user.displayName,
          "email": user.email,
        };
      }

      return null;
    } catch (e) {
      print("Google Sign-In Error: $e");
      return {"success": false, "error": e.toString()};
    }
  }

  Future<void> logout() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
