import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_todolist/pages/main_page.dart';
import 'package:flutter_firebase_todolist/pages/otp_page.dart';
import 'package:flutter_firebase_todolist/utils/show_snackbar.dart';

class PhoneSigninPage extends StatefulWidget {
  const PhoneSigninPage({super.key});

  @override
  _PhoneSigninPageState createState() => _PhoneSigninPageState();
}

class _PhoneSigninPageState extends State<PhoneSigninPage> {
  final phoneController = TextEditingController();
  final codeCountryController = TextEditingController(text: "+855");

  String verificationId = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Phone SignIn")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 2,
                    blurRadius: 7,
                    offset: Offset(0, 2),
                  ),
                ],
              ),

              child: Row(
                children: [
                  // Country code box
                  Container(
                    width: 60,
                    child: TextFormField(
                      controller: codeCountryController,
                      maxLength: 4,

                      decoration: InputDecoration(
                        counterText: '',
                        hintText: '+855',

                        border: OutlineInputBorder(borderSide: BorderSide.none),
                        contentPadding: EdgeInsets.only(
                          top: 10,
                          bottom: 10,
                          left: 10,
                        ),
                      ),
                    ),
                  ),

                  Container(
                    width: 1.5,
                    height: 20,
                    color: Colors.grey.shade400,
                  ),

                  // Phone number input
                  Expanded(
                    child: TextFormField(
                      maxLength: 10,
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: "Phone Number",

                        border: OutlineInputBorder(borderSide: BorderSide.none),
                        contentPadding: EdgeInsets.only(
                          top: 10,
                          bottom: 10,
                          right: 10,
                          left: 5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 25),
            Container(
              width: double.infinity,

              height: 48,

              child: ElevatedButton(
                onPressed: sendOTP,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      Colors.deepPurple.shade300, // Button background color
                  foregroundColor: Colors.white, // Text color

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25), // Rounded corners
                  ),
                ),
                child: Text(
                  "Send OTP",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> sendOTP() async {
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber:
          "${codeCountryController.text.trim()}${phoneController.text.trim()}",
      verificationCompleted: (credential) async {
        await FirebaseAuth.instance.signInWithCredential(credential);
      },
      verificationFailed: (e) {
        print(e);
        // ScaffoldMessenger.of(
        //   context,
        // ).showSnackBar(SnackBar(content: Text(e.message!)));

        showAppSnackBar(context, e.message!, bgColor: Color(0xffF4B342));
      },
      codeSent: (verificationId, _) {
        this.verificationId = verificationId;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OTPPage(verificationId: verificationId),
          ),
        );
      },
      codeAutoRetrievalTimeout: (verificationId) {},
    );
  }

  Future<void> signInWithCredential(PhoneAuthCredential credential) async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      User user = userCredential.user!;

      // Firestore user creation for new users
      if (userCredential.additionalUserInfo?.isNewUser ?? false) {
        final doc = FirebaseFirestore.instance.collection("users").doc(user.uid);
        await doc.set({
          "fullname": "",
          "email": "",
          "photoUrl": "",
          "phone": user.phoneNumber,
          "address": null,
          "age": 0,
          "role": "user",
          "isActive": true,
          "createdAt": FieldValue.serverTimestamp(),
        });
      }

      showAppSnackBar(context, "Login successful!", bgColor: Colors.deepPurple.shade200);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MainPage()),
      );
    } catch (e) {
      showAppSnackBar(context, "Sign-in failed", bgColor: Colors.red);
    }
  }

}
