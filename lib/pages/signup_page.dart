import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:flutter_firebase_todolist/pages/signin_page.dart';
import 'package:flutter_firebase_todolist/utils/show_snackbar.dart';
import 'package:flutter_firebase_todolist/widgets/build_input_field_widget.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController fullnameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController comfirmPassController = TextEditingController();

  bool isLoading = false;

  // -----------------------------------------------------------
  // SIGNUP FUNCTION
  // -----------------------------------------------------------
  Future<void> registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    if (passwordController.text.trim() != comfirmPassController.text.trim()) {
      showAppSnackBar(
        context,
        "Password and Confirm Password do not match",
        bgColor: Color(0xFFF4B342),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // 1. Create User in FirebaseAuth
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text.trim(),
          );

      User user = userCredential.user!;

      // 2. Save user profile into Firestore
      await FirebaseFirestore.instance.collection("users").doc(user.uid).set({
        "uid": user.uid,
        "fullname": fullnameController.text.trim(),
        "email": user.email,
        "phone": "",
        "address": "",
        "age": 0,
        "photoUrl": "",
        "role": "user",
        "isActive": true,
        "createdAt": FieldValue.serverTimestamp(),
        "lastLogin": FieldValue.serverTimestamp(),
      });

      showAppSnackBar(
        context,
        "Account created successfully!",
        bgColor: Colors.deepPurpleAccent.shade200,
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => SigninPage()),
      );
    } on FirebaseAuthException catch (e) {
      // ---------- PRINT ERROR TO DEBUG CONSOLE ----------
      print("Firebase Auth Error Code: ${e.code}");
      print("Firebase Auth Error Message: ${e.message}");
      print("Full Error: $e");
      // -------------------------------------------------

      String msg = "";

      if (e.code == "email-already-in-use") {
        msg = "This email is already in use.";
      } else if (e.code == "invalid-email") {
        msg = "Email is invalid.";
      } else if (e.code == "weak-password") {
        msg = "Password is too weak.";
      } else {
        msg = e.message ?? "Signup failed.";
      }

      showAppSnackBar(context, msg, bgColor: Color(0xffF4B342));
    } catch (e) {
      // PRINT unexpected error (not FirebaseAuth)
      print("Unexpected Error: $e");

      showAppSnackBar(context, 'Something went wrong.');
    } finally {
      setState(() => isLoading = false);
    }
  }

  // -----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                SizedBox(height: 60),

                Text(
                  "Let's get started",
                  style: TextStyle(
                    color: Colors.deepPurple[400],
                    fontSize: 25,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                SizedBox(height: 30),

                Form(
                  key: _formKey,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      children: [
                        BuildInputFieldWidget(
                          controller: fullnameController,
                          hintText: "Full Name",
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Full Name cannot be empty';
                            }
                            return null;
                          },
                        ),

                        SizedBox(height: 25),

                        BuildInputFieldWidget(
                          controller: emailController,
                          hintText: "Email",
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Email cannot be empty';
                            }
                            if (!RegExp(
                              r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$',
                            ).hasMatch(value)) {
                              return 'Invalid email format';
                            }
                            return null;
                          },
                        ),

                        SizedBox(height: 25),

                        BuildInputFieldWidget(
                          controller: passwordController,
                          hintText: "Password",
                          type: InputFieldType.password,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Password cannot be empty';
                            }
                            if (value.length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                        ),

                        SizedBox(height: 25),

                        BuildInputFieldWidget(
                          controller: comfirmPassController,
                          hintText: "Confirm Password",
                          type: InputFieldType.password,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Confirm Password cannot be empty';
                            }
                            return null;
                          },
                        ),

                        SizedBox(height: 25),

                        Container(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : registerUser,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurple[400],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: isLoading
                                ? CircularProgressIndicator(color: Colors.white)
                                : Text(
                                    'Sign Up',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 40),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 30),
                          child: Row(
                            children: [
                              Expanded(child: Divider()),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                child: Text(
                                  'Or',
                                  style: TextStyle(fontSize: 18),
                                ),
                              ),
                              Expanded(child: Divider()),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        Text(
                          'sign up with',
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 15),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.purple[50],
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                child: Image.asset(
                                  'images/icons/google.png',
                                  width: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.purple[50],
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                child: Image.asset(
                                  'images/icons/facebook.png',
                                  width: 25,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Already have an account? ",
                              style: TextStyle(fontSize: 14),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SigninPage(),
                                  ),
                                );
                              },
                              child: Text(
                                "Sign In",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
