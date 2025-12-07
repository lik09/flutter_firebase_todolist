import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_todolist/utils/show_snackbar.dart';
import 'package:flutter_firebase_todolist/widgets/build_input_field_widget.dart';

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic> userData; // receive current user data
  const EditProfilePage({super.key, required this.userData});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  bool isFormValid = false;

  late TextEditingController _fullnameController;
  late TextEditingController _emailController;
  late TextEditingController _ageController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  bool? _isActive;

  @override
  void initState() {
    super.initState();
    _fullnameController = TextEditingController(
      text: widget.userData['fullname'] ?? '',
    );
    _emailController = TextEditingController(
      text: widget.userData['email'] ?? '',
    );
    _ageController = TextEditingController(
      text: (widget.userData['age'] ?? 0).toString(),
    );
    _phoneController = TextEditingController(
      text: widget.userData['phone'] ?? '',
    );
    _addressController = TextEditingController(
      text: widget.userData['address'] ?? '',
    );
    _isActive = widget.userData['isActive'] ?? true;

    // Listen to changes to validate form
    _fullnameController.addListener(_validateForm);
    _emailController.addListener(_validateForm);

    // Initial validation
    _validateForm();
  }

  void _validateForm() {
    bool valid =
        (_emailController.text.isNotEmpty &&
        _fullnameController.text.isNotEmpty);
    if (valid != isFormValid) {
      setState(() {
        isFormValid = valid;
      });
    }
  }

  Future<void> editProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final age = int.tryParse(_ageController.text.trim()) ?? 0;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'fullname': _fullnameController.text.trim(),
      'email': _emailController.text.trim(),
      'age': age,
      'phone': _phoneController.text.trim(),
      'address': _addressController.text.trim(),
      'isActive': _isActive,
      'lastLogin': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    showAppSnackBar(
      context,
      'Profile updated',
      bgColor: Colors.purple.shade300,
    );
    Navigator.pop(context, true); // return true to signal update
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('Edit Profile')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                const SizedBox(height: 50),
                BuildInputFieldWidget(
                  controller: _fullnameController,
                  hintText: 'Full Name',
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'Full Name cannot be empty'
                      : null,
                ),
                const SizedBox(height: 25),
                BuildInputFieldWidget(
                  controller: _emailController,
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
                const SizedBox(height: 25),
                BuildInputFieldWidget(
                  controller: _ageController,
                  hintText: 'Age',
                  type: InputFieldType.number,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Age cannot be empty' : null,
                ),
                const SizedBox(height: 25),
                BuildInputFieldWidget(
                  controller: _addressController,
                  hintText: 'Address',
                ),
                const SizedBox(height: 25),
                BuildInputFieldWidget(
                  controller: _phoneController,
                  hintText: 'Phone',
                  type: InputFieldType.number,
                ),
                const SizedBox(height: 25),

                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  height: 55,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: DropdownButtonFormField<bool>(
                      value: _isActive,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      isDense: true, // Makes the content vertically centered
                      isExpanded: true, // Make it use full width
                      items: const [
                        DropdownMenuItem(value: true, child: Text('Active')),
                        DropdownMenuItem(value: false, child: Text('Inactive')),
                      ],
                      onChanged: (val) => setState(() => _isActive = val),
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                ElevatedButton(
                  onPressed: () {
                    if (isFormValid) {
                      editProfile();
                    } else {
                      showAppSnackBar(
                        context,
                        "Fix error",
                        bgColor: Colors.red,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text(
                    'Edit Profile',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
