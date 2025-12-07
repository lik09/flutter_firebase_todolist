import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_todolist/pages/edit_profile_page.dart';
import 'package:flutter_firebase_todolist/widgets/build_row_detile_profile_widget.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(child: Text("No profile found"));
            }

            final data = snapshot.data!.data() as Map<String, dynamic>;
            final photoUrl = data['photoUrl'] ?? 'Unknown';
            final fullname = data['fullname'] ?? 'Unknown';
            final email = data['email'] ?? 'No email';
            final address = data['address'] ?? '';
            final age = data['age'] ?? 0;
            final phone = data['phone'] ?? '';
            final role = data['role'] ?? '';
            final isActive = data['isActive'] ?? false;

            return Stack(
              children: [
                // ------------------ SCROLL VIEW FULL PAGE ------------------
                SizedBox(
                  height: MediaQuery.of(context).size.height,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // ------------------ TOP BAR ------------------
                        Container(
                          width: double.infinity,
                          height: 200,
                          color: Colors.deepPurple[400],
                          child: Padding(
                            padding: const EdgeInsets.only(
                              bottom: 130,
                              left: 18,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () => Navigator.pop(context),
                                      child: const Icon(
                                        Icons.arrow_back_ios,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'Profile',
                                      style: TextStyle(
                                        fontSize: 25,
                                        fontWeight: FontWeight.w400,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                // ------------------ POPUP EDIT MENU ------------------
                                PopupMenuButton<String>(
                                  onSelected: (value) async {
                                    if (value == 'edit') {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              EditProfilePage(userData: data),
                                        ),
                                      );
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text(
                                        "Edit Profile",
                                        style: TextStyle(color: Colors.black),
                                      ),
                                    ),
                                  ],
                                  icon: const Icon(
                                    Icons.more_vert,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // ------------------ PROFILE DETAILS ------------------
                        Container(
                          width: double.infinity,
                          color: Colors.white,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 50),
                                BuildRowDetileProfileWidget(
                                  title: 'Address',
                                  resultTitle: address,
                                ),
                                const SizedBox(height: 10),
                                BuildRowDetileProfileWidget(
                                  title: 'Age',
                                  resultTitle: age.toString(),
                                ),
                                const SizedBox(height: 10),
                                BuildRowDetileProfileWidget(
                                  title: 'Phone',
                                  resultTitle: phone,
                                ),
                                const SizedBox(height: 10),
                                BuildRowDetileProfileWidget(
                                  title: 'Role',
                                  resultTitle: role,
                                ),
                                const SizedBox(height: 10),
                                BuildRowDetileProfileWidget(
                                  title: 'Status',
                                  resultTitle: isActive ? 'Active' : 'Inactive',
                                ),
                                const SizedBox(height: 80),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // ------------------ NAME + EMAIL OVERLAY ------------------
                Positioned(
                  left: 145,
                  top: 130,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullname,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        email,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
                // ------------------ PROFILE PICTURE ------------------
                Positioned(
                  left: 20,
                  top: 105,
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: CircleAvatar(
                          backgroundColor: Colors.deepPurple[200],
                          radius: 55,
                          backgroundImage: photoUrl.isNotEmpty
                              ? NetworkImage(photoUrl)
                              : null,
                          child: photoUrl.isEmpty
                              ? const Icon(Icons.person, size: 90)
                              : null,
                        ),
                      ),

                      // CAMERA ICON (bottom-right)
                      const Positioned(
                        bottom: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.deepPurple,
                          child: Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
