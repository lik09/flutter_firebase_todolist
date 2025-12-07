// import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class FacebookSigninService {
//   final FirebaseAuth _auth = FirebaseAuth.instance;

//   Future<Map<String, dynamic>?> signInWithFacebook() async {
//     try {
//       // Trigger Facebook Login
//       final LoginResult result = await FacebookAuth.instance.login();

//       if (result.status == LoginStatus.success) {
//         final accessToken = result.accessToken!.token;

//         // Create a credential for Firebase
//         final OAuthCredential credential =
//             FacebookAuthProvider.credential(accessToken);

//         // Sign in with Firebase
//         final userCredential = await _auth.signInWithCredential(credential);
//         final user = userCredential.user;

//         // Save user in Firestore
//         if (user != null) {
//           final doc = FirebaseFirestore.instance.collection("users").doc(user.uid);
//           if (!(await doc.get()).exists) {
//             await doc.set({
//               "fullname": user.displayName ?? "",
//               "email": user.email ?? "",
//               "photoUrl": user.photoURL ?? "",
//               "role": "user",
//               "isActive": true,
//               "createdAt": FieldValue.serverTimestamp(),
//             });
//           }

//           return {
//             "success": true,
//             "name": user.displayName,
//             "email": user.email,
//           };
//         }
//       } else if (result.status == LoginStatus.cancelled) {
//         return {"success": false, "error": "Facebook login cancelled"};
//       } else {
//         return {"success": false, "error": result.message};
//       }
//     } catch (e) {
//       return {"success": false, "error": e.toString()};
//     }
//   }

//   Future<void> logout() async {
//     await FacebookAuth.instance.logOut();
//     await _auth.signOut();
//   }
// }
