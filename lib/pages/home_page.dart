import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_firebase_todolist/pages/add_todo_list_page.dart';
import 'package:flutter_firebase_todolist/utils/handle.dart';
import 'package:flutter_firebase_todolist/widgets/app_drawer.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<Map<String, dynamic>> userProfileFuture;
  late Future<List<Map<String, dynamic>>> userTodosFuture;
  bool isGridLayout = true;
  @override
  void initState() {
    super.initState();
    userProfileFuture = getUserProfile();
    userTodosFuture = getUserTodos();
  }

  //
  Future<List<Map<String, dynamic>>> getUserTodos() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('todo-list')
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'id': doc.id,
        'title': data['title'] ?? 'Untitled',
        'description': data['description'] ?? '',
        'isDone': data['isDone'] ?? false,
        'dueDate': data['dueDate']?.toDate(), // optional
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return AppDrawer(
      childBuilder: (openDrawer) => Scaffold(
        appBar: AppBar(
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              FutureBuilder<Map<String, dynamic>>(
                future: userProfileFuture,
                builder: (context, snapshot) {
                  String photoUrl = '';
                  if (snapshot.hasData && snapshot.data!['photoUrl'] != null) {
                    photoUrl = snapshot.data!['photoUrl'];
                  }

                  return GestureDetector(
                    onTap: openDrawer,
                    child: CircleAvatar(
                      backgroundColor: Colors.deepPurple[200],
                      radius: 25,
                      backgroundImage: photoUrl.isNotEmpty
                          ? NetworkImage(photoUrl)
                          : null,
                      child: photoUrl.isEmpty ? const Icon(Icons.person) : null,
                    ),
                  );
                },
              ),
              const SizedBox(width: 10),
              FutureBuilder<Map<String, dynamic>>(
                future: userProfileFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Text('Loading...');
                  }
                  if (snapshot.hasError || !snapshot.hasData) {
                    return const Text('Error');
                  }
                  final fullname = snapshot.data!['fullname'] ?? 'User';
                  return Text(fullname, style: const TextStyle(fontSize: 18));
                },
              ),
            ],
          ),
          actions: [
            Icon(Icons.notifications, size: 30),
            const SizedBox(width: 10),
            Icon(Icons.search, size: 30),
            const SizedBox(width: 18),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Due Task',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isGridLayout = !isGridLayout;
                      });
                    },
                    child: Container(
                      width: 35,
                      height: 35,
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: !isGridLayout
                          ? Image.asset(
                              'images/icons/layout-gird.png',
                              scale: 14,
                              color: Colors.white,
                            )
                          : Image.asset(
                              'images/icons/layout-list.png',
                              scale: 14,
                              color: Colors.white,
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: userTodosFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error loading todo list'));
                    }
                    final todos = snapshot.data ?? [];
                    if (todos.isEmpty) {
                      return const Center(child: Text('No todo list'));
                    }

                    if (isGridLayout) {
                      return GridView.builder(
                        itemCount: todos.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 18,
                              crossAxisSpacing: 18,
                              childAspectRatio: 1,
                            ),
                        itemBuilder: (context, index) {
                          final todo = todos[index];
                          final docId = todo['id'];

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      AddTodoListPage(todo: todo),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.deepPurple[200],
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          todo['title'],
                                          maxLines: 1,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            decoration: todo['isDone'] == true
                                                ? TextDecoration.lineThrough
                                                : null,
                                          ),
                                        ),
                                      ),
                                      Checkbox(
                                        visualDensity: VisualDensity.compact,
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        value: todo['isDone'],
                                        onChanged: (val) async {
                                          final user =
                                              FirebaseAuth.instance.currentUser;
                                          if (user == null) return;

                                          await FirebaseFirestore.instance
                                              .collection('users')
                                              .doc(user.uid)
                                              .collection('todo-list')
                                              .doc(docId)
                                              .update({'isDone': val});

                                          setState(() {
                                            todos[index]['isDone'] = val;
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    todo['description'],
                                    maxLines: 5,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black54,
                                      decoration: todo['isDone'] == true
                                          ? TextDecoration.lineThrough
                                          : null,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    } else {
                      return ListView.builder(
                        itemCount: todos.length,
                        itemBuilder: (context, index) {
                          final todo = todos[index];
                          final docId = todo['id'];

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      AddTodoListPage(todo: todo),
                                ),
                              );
                            },
                            child: Container(
                              margin: EdgeInsets.only(bottom: 16),
                              padding: EdgeInsets.only(
                                left: 14,
                                right: 14,
                                bottom: 14,
                                top: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.deepPurple[200],
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          todo['title'],
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            decoration: todo['isDone'] == true
                                                ? TextDecoration.lineThrough
                                                : null,
                                          ),
                                        ),
                                      ),
                                      Checkbox(
                                        visualDensity: VisualDensity.compact,
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        value: todo['isDone'],
                                        onChanged: (val) async {
                                          final user =
                                              FirebaseAuth.instance.currentUser;
                                          if (user == null) return;

                                          await FirebaseFirestore.instance
                                              .collection('users')
                                              .doc(user.uid)
                                              .collection('todo-list')
                                              .doc(docId)
                                              .update({'isDone': val});

                                          setState(() {
                                            todos[index]['isDone'] = val;
                                          });
                                        },
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: 8),

                                  Text(
                                    todo['description'],
                                    maxLines: 4,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      height: 1.3,
                                      color: Colors.black87,
                                      decoration: todo['isDone'] == true
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
