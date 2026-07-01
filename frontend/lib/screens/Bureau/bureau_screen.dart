import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../services/api_service.dart';
import 'widgets/add_task_sheet.dart';
import 'widgets/stats_banner.dart';
import 'widgets/task_card.dart';

class BureauScreen extends StatefulWidget {
  const BureauScreen({super.key});

  @override
  State<BureauScreen> createState() => _BureauScreenState();
}

class _BureauScreenState extends State<BureauScreen> with SingleTickerProviderStateMixin {
  final ApiService api = ApiService();
  final FlutterLocalNotificationsPlugin notifications = FlutterLocalNotificationsPlugin();

  List<dynamic> tasks = [];
  late TabController _tabController;
  String _currentFilter = "all";

  final Color primaryIndigo = const Color(0xFF4F46E5);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {
        if (_tabController.index == 0) _currentFilter = "all";
        if (_tabController.index == 1) _currentFilter = "pending";
        if (_tabController.index == 2) _currentFilter = "completed";
      });
    });
    initNotifications();
    loadTasks();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void initNotifications() {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    notifications.initialize(settings);
  }

  Future<void> showReminder(String title) async {
    const androidDetails = AndroidNotificationDetails(
      'task_channel', 'Tasks',
      importance: Importance.max, priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    await notifications.show(0, 'Nouvelle tâche ajoutée', title, details);
  }

  Future<void> loadTasks() async {
    final fetchedTasks = await api.getTasks();
    setState(() {
      tasks = fetchedTasks;
      tasks.sort((a, b) {
        if (a['due_date'] == null || b['due_date'] == null) return 0;
        return DateTime.parse(a['due_date']).compareTo(DateTime.parse(b['due_date']));
      });
    });
  }

  bool isOverdue(String? dueDate) {
    if (dueDate == null) return false;
    return DateTime.parse(dueDate).isBefore(DateTime.now());
  }

  String formatDate(String date) {
    final dt = DateTime.parse(date);
    return "${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')} à ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
  }

  List<dynamic> _getFilteredTasks() {
    if (_currentFilter == "pending") {
      return tasks.where((t) => t['status'] != 'completed').toList();
    } else if (_currentFilter == "completed") {
      return tasks.where((t) => t['status'] == 'completed').toList();
    }
    return tasks;
  }

  void openAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => AddTaskSheet(
        primaryColor: primaryIndigo,
        formatDate: formatDate,
        onAddTask: (title, priority, date) async {
          await api.addTask(title, priority, date.toIso8601String());
          showReminder(title);
          if (mounted) Navigator.pop(context);
          loadTasks();
        },
      ),
    );
  }

  Future<void> toggleTaskStatus(int id, String currentStatus) async {
    String newStatus = (currentStatus == 'completed') ? 'pending' : 'completed';
    setState(() {
      int index = tasks.indexWhere((t) => t['id'] == id);
      if (index != -1) tasks[index]['status'] = newStatus;
    });
    try {
      bool success = await ApiService.toggleTaskStatus(id, newStatus);
      if (success) {
        loadTasks();
        if (newStatus == 'completed' && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Livrable validé ! 🎉"), duration: Duration(milliseconds: 1000)),
          );
        }
      } else {
        loadTasks();
      }
    } catch (e) {
      loadTasks();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _getFilteredTasks();
    final theme = Theme.of(context);
    final int pendingCount = tasks.where((t) => t['status'] != 'completed').length;
    final int completedCount = tasks.where((t) => t['status'] == 'completed').length;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Mon Bureau", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
        backgroundColor: primaryIndigo,
      ),
      body: Column(
        children: [
          StatsBanner(pendingCount: pendingCount, completedCount: completedCount, primaryColor: primaryIndigo),
          Container(
            color: theme.cardColor,
            child: TabBar(
              controller: _tabController,
              labelColor: primaryIndigo,
              unselectedLabelColor: theme.textTheme.bodyMedium?.color,
              indicatorColor: primaryIndigo,
              indicatorWeight: 3,
              tabs: const [Tab(text: "Toutes"), Tab(text: "En cours"), Tab(text: "Terminées")],
            ),
          ),
          Expanded(
            child: filteredList.isEmpty
                ? Center(child: Text("Aucune tâche dans cette section", style: TextStyle(color: theme.textTheme.bodyMedium?.color)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final t = filteredList[index];
                      return TaskCard(
                        task: t,
                        isOverdue: isOverdue(t['due_date']),
                        formatDate: formatDate,
                        onDelete: () async {
                          await api.deleteTask(t['id']);
                          loadTasks();
                        },
                        onToggleStatus: () => toggleTaskStatus(t['id'], t['status'] ?? 'pending'),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openAddSheet,
        backgroundColor: primaryIndigo,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text("Tâche", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}