import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'app_colors.dart';

class StudentCrudPage extends StatefulWidget {
  const StudentCrudPage({super.key});

  @override
  State<StudentCrudPage> createState() => _StudentCrudPageState();
}

class _StudentCrudPageState extends State<StudentCrudPage> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final courseController = TextEditingController();

  late final CollectionReference<Map<String, dynamic>> students;

  late final Stream<QuerySnapshot<Map<String, dynamic>>> studentStream;

  String? editingId;
  bool saving = false;
  bool deleting = false;

  @override
  void initState() {
    super.initState();

    final uid = FirebaseAuth.instance.currentUser!.uid;

    students = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('students');

    studentStream = students.snapshots();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void clearForm() {
    formKey.currentState?.reset();
    nameController.clear();
    courseController.clear();

    setState(() {
      editingId = null;
    });
  }

  // CREATE or UPDATE
  Future<void> saveStudent() async {
    if (saving || deleting) return;

    if (!formKey.currentState!.validate()) {
      return;
    }

    final data = {
      'name': nameController.text.trim(),
      'course': courseController.text.trim(),
    };

    final id = editingId;

    setState(() {
      saving = true;
    });

    try {
      if (id == null) {
        // CREATE: generate a new document.
        await students.add(data);
      } else {
        // UPDATE: modify the selected document.
        await students.doc(id).update(data);
      }

      if (!mounted) return;

      clearForm();

      showMessage(
        id == null
            ? 'Student added successfully.'
            : 'Student updated successfully.',
      );
    } on FirebaseException catch (error) {
      if (!mounted) return;

      showMessage('Save failed: ${error.code}');
    } finally {
      if (mounted) {
        setState(() {
          saving = false;
        });
      }
    }
  }

  void editStudent(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();

    nameController.text = data['name'] as String;
    courseController.text = data['course'] as String;

    setState(() {
      editingId = document.id;
    });
  }

  // DELETE
  Future<void> deleteStudent(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    if (saving || deleting) return;

    setState(() {
      deleting = true;
    });

    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: const Text('Delete Student'),
            content: Text(
              'Delete ${document.data()['name']}?',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red,
                ),
                child: const Text('Delete'),
              ),
            ],
          );
        },
      );

      if (!mounted || confirmed != true) return;

      await students.doc(document.id).delete();

      if (!mounted) return;

      if (editingId == document.id) {
        clearForm();
      }

      showMessage('Student deleted successfully.');
    } on FirebaseException catch (error) {
      if (!mounted) return;

      showMessage('Delete failed: ${error.code}');
    } finally {
      if (mounted) {
        setState(() {
          deleting = false;
        });
      }
    }
  }

  String? validateText(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'This field is required.';
    }

    if (text.length > 80) {
      return 'Use no more than 80 characters.';
    }

    return null;
  }

  @override
  void dispose() {
    nameController.dispose();
    courseController.dispose();
    super.dispose();
  }

  // ---------- UI HELPERS ----------

  InputDecoration fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.maroon),
      filled: true,
      fillColor: AppColors.maroon.withValues(alpha: 0.04),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: AppColors.maroon.withValues(alpha: 0.2),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.maroon,
          width: 2,
        ),
      ),
      floatingLabelStyle: const TextStyle(color: AppColors.maroon),
    );
  }

  Widget buildFormCard(bool busy) {
    final isEditing = editingId != null;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: AppColors.maroon.withValues(alpha: 0.15),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    isEditing
                        ? Icons.edit_rounded
                        : Icons.person_add_alt_1_rounded,
                    color: AppColors.maroon,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isEditing ? 'Edit Student' : 'Add Student',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.maroon,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: nameController,
                enabled: !busy,
                validator: validateText,
                textInputAction: TextInputAction.next,
                decoration: fieldDecoration(
                  'Student Name',
                  Icons.person,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: courseController,
                enabled: !busy,
                validator: validateText,
                decoration: fieldDecoration(
                  'Course',
                  Icons.school,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: busy ? null : saveStudent,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.maroon,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(isEditing ? Icons.check : Icons.save),
                label: Text(
                  saving
                      ? 'Saving...'
                      : isEditing
                          ? 'Update Student'
                          : 'Add Student',
                ),
              ),
              if (isEditing) ...[
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: busy ? null : clearForm,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.maroon,
                    minimumSize: const Size.fromHeight(46),
                    side: const BorderSide(color: AppColors.maroon),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Cancel Edit'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget buildStudentTile(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
    bool busy,
  ) {
    final data = document.data();
    final name = data['name'] as String;
    final course = data['course'] as String;
    final isSelected = editingId == document.id;

    return Card(
      key: ValueKey(document.id),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      color: isSelected ? AppColors.maroon.withValues(alpha: 0.06) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected
              ? AppColors.maroon
              : AppColors.maroon.withValues(alpha: 0.15),
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 4,
        ),
        leading: CircleAvatar(
          backgroundColor: AppColors.maroon,
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(course),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Edit',
              onPressed: busy ? null : () => editStudent(document),
              icon: const Icon(
                Icons.edit_rounded,
                color: Colors.blue,
              ),
            ),
            IconButton(
              tooltip: 'Delete',
              onPressed: busy ? null : () => deleteStudent(document),
              icon: const Icon(
                Icons.delete_rounded,
                color: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(
            Icons.people_outline_rounded,
            size: 56,
            color: AppColors.maroon.withValues(alpha: 0.35),
          ),
          const SizedBox(height: 10),
          Text(
            'No student records yet.',
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = saving || deleting;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Records'),
        backgroundColor: AppColors.maroon,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              buildFormCard(busy),
              const SizedBox(height: 24),

              // READ: display live Firestore documents.
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: studentStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text(
                      'Unable to load records. '
                      'Check your connection and database rules.',
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(
                          color: AppColors.maroon,
                        ),
                      ),
                    );
                  }

                  final documents = snapshot.data!.docs;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Saved Students',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.maroon,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.maroon.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${documents.length}',
                              style: const TextStyle(
                                color: AppColors.maroon,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (documents.isEmpty)
                        Center(child: buildEmptyState())
                      else
                        ...documents.map(
                          (document) => buildStudentTile(document, busy),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}