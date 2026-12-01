import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'student_crud_page.dart';
import 'image_upload_page.dart';

class _Task {
  final String title;
  bool done;

  _Task(this.title, {this.done = false});
}

class DashboardPage extends StatefulWidget {
  final String username;

  const DashboardPage({
    super.key,
    required this.username,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final taskController = TextEditingController();

  static const String firstName = 'Jamaillah';

  final List<_Task> tasks = [
    _Task('Finish Room Act 7'),
    _Task('Review Flutter navigation'),
    _Task('Submit assignment', done: true),
  ];

  static const List<String> quotes = [
    'Small steps every day lead to big results.',
    'Progress, not perfection.',
    'Every bug you fix makes you a better developer.',
    'Start where you are. Use what you have.',
    'Consistency beats motivation.',
    'Great apps start with a single widget.',
    'Learn a little today, build a lot tomorrow.',
  ];

  static const List<String> weekdays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday',
    'Friday', 'Saturday', 'Sunday',
  ];

  static const List<String> months = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July',
    'August', 'September', 'October', 'November', 'December',
  ];

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  IconData get greetingIcon {
    final hour = DateTime.now().hour;
    if (hour < 12) return Icons.wb_sunny_rounded;
    if (hour < 18) return Icons.wb_twilight_rounded;
    return Icons.nights_stay_rounded;
  }

  String get todayText {
    final now = DateTime.now();
    return '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }

  String get quoteOfTheDay {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    return quotes[dayOfYear % quotes.length];
  }

  int get doneCount => tasks.where((t) => t.done).length;

  void addTask() {
    final title = taskController.text.trim();
    if (title.isEmpty) return;

    setState(() {
      tasks.add(_Task(title));
    });
    taskController.clear();
  }

  void toggleTask(_Task task, bool? value) {
    setState(() {
      task.done = value ?? false;
    });
  }

  void removeTask(_Task task) {
    setState(() {
      tasks.remove(task);
    });
  }

  @override
  void dispose() {
    taskController.dispose();
    super.dispose();
  }

  // ---------- WELCOME ----------

  Widget buildWelcome() {
    return Column(
      children: [
        // Greeting pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.maroon.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(greetingIcon, size: 18, color: AppColors.maroon),
              const SizedBox(width: 8),
              Text(
                greeting,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.maroon,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Welcome, $firstName!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.maroon,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Logged in as: ${widget.username}',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 4),
        Text(
          todayText,
          style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  // ---------- QUOTE ----------

  Widget buildQuoteCard() {
    return Card(
      color: AppColors.maroon,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            const Icon(Icons.format_quote, color: Colors.white, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'QUOTE OF THE DAY',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    quoteOfTheDay,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- TO-DO ----------

  Widget buildTodoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.checklist, color: AppColors.maroon),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'My To-Do List',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.maroon,
                    ),
                  ),
                ),
                Text(
                  '$doneCount of ${tasks.length} done',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (tasks.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: Text('No tasks yet. Add one below!')),
              ),
            for (final task in tasks)
              Row(
                children: [
                  Checkbox(
                    value: task.done,
                    activeColor: AppColors.maroon,
                    onChanged: (value) => toggleTask(task, value),
                  ),
                  Expanded(
                    child: Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 15,
                        decoration:
                            task.done ? TextDecoration.lineThrough : null,
                        color: task.done ? Colors.grey : null,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => removeTask(task),
                    icon: const Icon(Icons.close, size: 20),
                    tooltip: 'Remove task',
                  ),
                ],
              ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: taskController,
                    onSubmitted: (_) => addTask(),
                    decoration: const InputDecoration(
                      hintText: 'Add a new task...',
                      isDense: true,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: addTask,
                  icon: const Icon(Icons.add_circle),
                  color: AppColors.maroon,
                  iconSize: 32,
                  tooltip: 'Add task',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------- APP OVERVIEW ----------

  Widget buildOverviewItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.maroon.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.maroon, size: 30),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.maroon,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildOverviewCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 12, 4, 10),
          child: Text(
            'App Overview',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.maroon,
            ),
          ),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              buildOverviewItem(
                icon: Icons.calculate,
                title: 'Calculator',
                subtitle: 'Basic arithmetic operations',
              ),
              buildOverviewItem(
                icon: Icons.people,
                title: 'Social',
                subtitle: 'Post, like, and comment',
              ),
              buildOverviewItem(
                icon: Icons.person,
                title: 'Profile',
                subtitle: 'Student info and logout',
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------- STUDENT RECORDS ----------

  Widget buildStudentRecordsCard() {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: AppColors.maroon,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const StudentCrudPage(),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Manage Student Records',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Add, edit, and delete students',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white70,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- UPLOAD IMAGE ----------

  Widget buildUploadImageButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const ImageUploadPage(),
            ),
          );
        },
        icon: const Icon(Icons.cloud_upload),
        label: const Text('Upload Image'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.maroon,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          20 + MediaQuery.of(context).padding.top,
          20,
          20,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              children: [
                const SizedBox(height: 4),
                buildWelcome(),
                const SizedBox(height: 20),
                buildQuoteCard(),
                const SizedBox(height: 8),
                buildTodoCard(),
                const SizedBox(height: 8),
                buildOverviewCard(),
                const SizedBox(height: 16),
                buildStudentRecordsCard(),
                const SizedBox(height: 20),
                buildUploadImageButton(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}