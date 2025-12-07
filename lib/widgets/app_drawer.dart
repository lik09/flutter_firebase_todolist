import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_firebase_todolist/pages/profile_page.dart';
import 'package:flutter_firebase_todolist/pages/reset_password_page.dart';
import 'package:flutter_firebase_todolist/pages/signin_page.dart';

class AppDrawer extends StatefulWidget {
  final Widget Function(VoidCallback openDrawer) childBuilder;

  const AppDrawer({super.key, required this.childBuilder});

  @override
  _AppDrawerState createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  final _controller = AdvancedDrawerController();
  void openDrawer() => _controller.showDrawer();

  @override
  Widget build(BuildContext context) {
    return AdvancedDrawer(
      controller: _controller,
      backdropColor: Colors.white12,
      animationCurve: Curves.easeInOut,
      animationDuration: const Duration(milliseconds: 300),
      animateChildDecoration: true,
      rtlOpening: false,
      openScale: 0.8,
      disabledGestures: false,
      childDecoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20)],
      ),
      drawer: MenuWidget(controller: _controller),
      child: widget.childBuilder(openDrawer),
    );
  }
}

class MenuWidget extends StatelessWidget {
  final AdvancedDrawerController controller;
  const MenuWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text("User not logged in"));
    }

    final userDocStream = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: StreamBuilder<DocumentSnapshot>(
              stream: userDocStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }

                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return const Text("No profile found");
                }

                final data = snapshot.data!.data() as Map<String, dynamic>;
                final fullname = data['fullname'] ?? 'Unknown';
                final email = data['email'] ?? 'No email';
                final photoUrl = data['photoUrl'] ?? '';

                return Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProfilePage(),
                          ),
                        );
                      },
                      child: CircleAvatar(
                        backgroundColor: Colors.deepPurple[200],
                        radius: 28,
                        backgroundImage: photoUrl.isNotEmpty
                            ? NetworkImage(photoUrl)
                            : null,
                        child: photoUrl.isEmpty
                            ? const Icon(Icons.person, size: 30)
                            : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fullname,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 16,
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

          const SizedBox(height: 20),
          Expanded(
            child: ListView(
              children: [
                drawerItem(Icons.lock, 'Change Password', context),
                drawerItem(Icons.language, 'Language', context),
                drawerItem(
                  Icons.logout,
                  'Logout',
                  context,
                  isLogout: true,
                  color: Colors.red,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget drawerItem(
    IconData icon,
    String title,
    BuildContext context, {
    bool isLogout = false,
    Color color = Colors.black,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color, fontSize: 18)),
      onTap: () async {
        controller.hideDrawer();
        await Future.delayed(const Duration(milliseconds: 250));
        if (isLogout) {
          try {
            await FirebaseAuth.instance.signOut();

            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const SigninPage()),
              (route) => false,
            );
          } catch (e) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Logout failed: $e')));
          }
        }

        if (title == 'Change Password') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ResetPasswordPage()),
          );
        }
      },
    );
  }
}
