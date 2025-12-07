import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_firebase_todolist/pages/signin_page.dart';
import 'package:flutter_firebase_todolist/utils/show_snackbar.dart';
import 'package:flutter_firebase_todolist/widgets/build_input_field_widget.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  bool loading = false;

  Future<void> sendResetEmail() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: emailController.text.trim(),
      );

      showAppSnackBar(context, 'Reset email sent! Check your inbox.');
    } on FirebaseAuthException catch (e) {
      showAppSnackBar(
        context,
        "Error: ${e.message}",
        bgColor: Color(0xffFF937E),
      );
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Reset Password")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // TextField(
            //   controller: emailController,
            //   decoration: const InputDecoration(
            //     labelText: "Email",
            //     border: OutlineInputBorder(),
            //   ),
            // ),
            Form(
              key: _formKey,
              child: BuildInputFieldWidget(
                controller: emailController,
                hintText: "Enter your email",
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
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : sendResetEmail,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text("Send Reset Email"),
            ),
          ],
        ),
      ),
    );
  }
}
