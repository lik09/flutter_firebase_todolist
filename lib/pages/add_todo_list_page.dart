import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_firebase_todolist/pages/home_page.dart';
import 'package:flutter_firebase_todolist/pages/main_page.dart';
import 'package:flutter_firebase_todolist/utils/show_snackbar.dart';
import 'package:flutter_firebase_todolist/widgets/build_input_field_widget.dart';

class AddTodoListPage extends StatefulWidget {
  final Map<String, dynamic>? todo; // 👈 receive todo map (nullable)

  const AddTodoListPage({super.key, this.todo});

  @override
  State<AddTodoListPage> createState() => _AddTodoListPageState();
}

class _AddTodoListPageState extends State<AddTodoListPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();

    // If editing, fill form
    if (widget.todo != null) {
      _titleController.text = widget.todo!['title'];
      _descController.text = widget.todo!['description'];
      if (widget.todo!['dueDate'] != null) {
        _dueDate = widget.todo!['dueDate'];
      }
    }
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _saveTodo() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('todo-list');
    String message = "";

    // ------------------------ UPDATE MODE ------------------------
    if (widget.todo != null) {
      await ref.doc(widget.todo!['id']).update({
        'title': _titleController.text,
        'description': _descController.text,
        'dueDate': _dueDate != null ? Timestamp.fromDate(_dueDate!) : null,
      });
      message = "Update Successful!";
    }
    // ------------------------ ADD MODE ------------------------
    else {
      await ref.add({
        'title': _titleController.text,
        'description': _descController.text,
        'dueDate': _dueDate != null ? Timestamp.fromDate(_dueDate!) : null,
        'isDone': false,
        'createdAt': Timestamp.now(),
      });
      message = "Add Successful!";
    }

    showAppSnackBar(context, message, bgColor: Colors.purple.shade300);

    await Future.delayed(const Duration(milliseconds: 800));

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => MainPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.todo != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Edit Todo" : "Add Todo"),
        actions: [
          if (isEdit)
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'delete') {
                  final confirm = await showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text("Delete Todo"),
                      content: Text(
                        "Are you sure you want to delete this item?",
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(
                            "Delete",
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user != null) {
                      await FirebaseFirestore.instance
                          .collection('users')
                          .doc(user.uid)
                          .collection('todo-list')
                          .doc(widget.todo!['id'])
                          .delete();

                      setState(() {}); // refresh UI
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => MainPage()),
                    );
                  }
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'delete',
                  child: Text("Delete", style: TextStyle(color: Colors.red)),
                ),
              ],
              icon: Icon(Icons.more_vert),
            ),
          const SizedBox(width: 6),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter title' : null,
              ),
              SizedBox(height: 18),
              TextFormField(
                controller: _descController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter description' : null,
              ),
              SizedBox(height: 18),

              // DUE DATE
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _dueDate == null
                          ? "No due date"
                          : "Due: ${_dueDate!.toLocal().toString().split(' ')[0]}",
                    ),
                  ),
                  TextButton(
                    onPressed: _pickDueDate,
                    child: Text("Select Date"),
                  ),
                ],
              ),

              SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveTodo,
                  child: Text(isEdit ? "Update" : "Save"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
