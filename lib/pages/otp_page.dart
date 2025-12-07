import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_todolist/pages/main_page.dart';
import 'package:flutter_firebase_todolist/utils/show_snackbar.dart';

class OTPPage extends StatefulWidget {
  final String verificationId;
  const OTPPage({super.key, required this.verificationId});

  @override
  _OTPPageState createState() => _OTPPageState();
}

class _OTPPageState extends State<OTPPage> {
  // OTP controllers
  final otp1Controller = TextEditingController();
  final otp2Controller = TextEditingController();
  final otp3Controller = TextEditingController();
  final otp4Controller = TextEditingController();
  final otp5Controller = TextEditingController();
  final otp6Controller = TextEditingController();

  // Focus nodes
  final focus1 = FocusNode();
  final focus2 = FocusNode();
  final focus3 = FocusNode();
  final focus4 = FocusNode();
  final focus5 = FocusNode();
  final focus6 = FocusNode();

  @override
  void dispose() {
    // Dispose controllers and focus nodes
    otp1Controller.dispose();
    otp2Controller.dispose();
    otp3Controller.dispose();
    otp4Controller.dispose();
    otp5Controller.dispose();
    otp6Controller.dispose();

    focus1.dispose();
    focus2.dispose();
    focus3.dispose();
    focus4.dispose();
    focus5.dispose();
    focus6.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Enter OTP")),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
        child: Column(
          children: [
            SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OTPInputField(
                  controller: otp1Controller,
                  focusNode: focus1,
                  nextFocus: focus2,
                ),
                OTPInputField(
                  controller: otp2Controller,
                  focusNode: focus2,
                  nextFocus: focus3,
                ),
                OTPInputField(
                  controller: otp3Controller,
                  focusNode: focus3,
                  nextFocus: focus4,
                ),
                OTPInputField(
                  controller: otp4Controller,
                  focusNode: focus4,
                  nextFocus: focus5,
                ),
                OTPInputField(
                  controller: otp5Controller,
                  focusNode: focus5,
                  nextFocus: focus6,
                ),
                OTPInputField(controller: otp6Controller, focusNode: focus6),
              ],
            ),

            SizedBox(height: 40),

            // Verify OTP Button
            ElevatedButton(
              onPressed: verifyOTP,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple.shade300,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: Text(
                "Verify OTP",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Verify OTP
  Future<void> verifyOTP() async {
    final otp =
        otp1Controller.text +
        otp2Controller.text +
        otp3Controller.text +
        otp4Controller.text +
        otp5Controller.text +
        otp6Controller.text;

    if (otp.length < 6) {
      showAppSnackBar(
        context,
        "Please enter all 6 digits",
        bgColor: Colors.red,
      );
      return;
    }

    PhoneAuthCredential credential = PhoneAuthProvider.credential(
      verificationId: widget.verificationId,
      smsCode: otp,
    );

    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithCredential(credential);
      User user = userCredential.user!;

      // Create Firestore document if new user
      if (userCredential.additionalUserInfo?.isNewUser ?? false) {
        final doc = FirebaseFirestore.instance
            .collection("users")
            .doc(user.uid);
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

      showAppSnackBar(
        context,
        "Login successful!",
        bgColor: Colors.deepPurple.shade200,
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MainPage()),
      );
    } catch (e) {
      showAppSnackBar(context, "Invalid OTP", bgColor: Colors.red);
    }
  }
}

// OTP Input Field Widget
class OTPInputField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final FocusNode? nextFocus;

  const OTPInputField({
    super.key,
    required this.controller,
    required this.focusNode,
    this.nextFocus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50,
      height: 55,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,

        maxLength: 1,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          counterText: '',
          border: OutlineInputBorder(borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.deepPurple, width: 2),
          ),
        ),
        onChanged: (value) {
          // Only digits allowed
          if (value.isNotEmpty && !RegExp(r'^[0-9]$').hasMatch(value)) {
            controller.clear();
          } else if (value.isNotEmpty) {
            // Move focus to next field
            nextFocus?.requestFocus();
          }
        },
      ),
    );
  }
}
