import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const TaskMasterProApp());
}

class TaskItem {
  final String id;
  final String title;
  final String category;
  final String priority;
  final String dueTime;
  bool completed;

  TaskItem({
    required this.id,
    required this.title,
    required this.category,
    required this.priority,
    required this.dueTime,
    this.completed = false,
  });
}

class TaskMasterProApp extends StatelessWidget {
  const TaskMasterProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'إنجاز المهام الاحترافي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF09090D),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF38BDF8),
          brightness: Brightness.dark,
          primary: const Color(0xFFF4F1E8),
          secondary: const Color(0xFF38BDF8),
          surface: const Color(0xFF12131A),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: TaskMasterHomeScreen(),
      ),
    );
  }
}

class TaskMasterHomeScreen extends StatefulWidget {
  const TaskMasterHomeScreen({super.key});

  @override
  State<TaskMasterHomeScreen> createState() => _TaskMasterHomeScreenState();
}

class _TaskMasterHomeScreenState extends State<TaskMasterHomeScreen> {
  String _selectedCategory = 'الكل';
  int _pomodoroSeconds = 25 * 60;
  bool _timerRunning = false;
  Timer? _timer;

  final List<TaskItem> _tasks = [
    TaskItem(
      id: '1',
      title: 'مراجعة التصميم النهائي لواجهة التطبيق',
      category: 'العمل',
      priority: 'عاجل',
      dueTime: '10:30 ص',
      completed: true,
    ),
    TaskItem(
      id: '2',
      title: 'إطلاق بناء APK السحابي للإصدار الجديد',
      category: 'العمل',
      priority: 'عاجل',
      dueTime: '12:00 م',
      completed: true,
    ),
    TaskItem(
      id: '3',
      title: 'تجهيز عرض المشروع للعميل ومراجعة الميزات',
      category: 'العمل',
      priority: 'مهم',
      dueTime: '04:00 م',
      completed: false,
    ),
    TaskItem(
      id: '4',
      title: 'جلسة قراءة هندسة البرمجيات (20 صفحة)',
      category: 'شخصي',
      priority: 'عادي',
      dueTime: '08:30 م',
      completed: false,
    ),
  ];

  void _toggleTimer() {
    if (_timerRunning) {
      _timer?.cancel();
      setState(() => _timerRunning = false);
    } else {
      setState(() => _timerRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_pomodoroSeconds > 0) {
          setState(() => _pomodoroSeconds--);
        } else {
          t.cancel();
          setState(() => _timerRunning = false);
        }
      });
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _timerRunning = false;
      _pomodoroSeconds = 25 * 60;
    });
  }

  void _showAddTaskSheet() {
    final controller = TextEditingController();
    String category = 'العمل';
    String priority = 'عاجل';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF14151E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: EdgeInsets.only(
                  right: 20,
                  left: 20,
                  top: 20,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'إضافة مهمة جديدة',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: controller,
                      decoration: InputDecoration(
                        hintText: 'اكتب عنوان المهمة...',
                        filled: true,
                        fillColor: const Color(0xFF1C1D29),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: ['العمل', 'شخصي', 'عاجل'].map((cat) {
                        final selected = category == cat;
                        return ChoiceChip(
                          label: Text(cat),
                          selected: selected,
                          onSelected: (_) => setSheetState(() => category = cat),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton(
                        onPressed: () {
                          final text = controller.text.trim();
                          if (text.isNotEmpty) {
                            setState(() {
                              _tasks.insert(
                                0,
                                TaskItem(
                                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                                  title: text,
                                  category: category,
                                  priority: priority,
                                  dueTime: 'اليوم',
                                ),
                              );
                            });
                            Navigator.pop(ctx);
                          }
                        },
                        child: const Text('حفظ المهمة'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = _tasks.where((t) => t.completed).length;
    final progress = _tasks.isEmpty ? 0.0 : completedCount / _tasks.length;
    final filtered = _selectedCategory == 'الكل'
        ? _tasks
        : _tasks.where((t) => t.category == _selectedCategory || t.priority == _selectedCategory).toList();
    final mins = (_pomodoroSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_pomodoroSeconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF09090D),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('إنجاز المهام الاحترافي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Text('Task Master Pro • v2.4.0', style: TextStyle(fontSize: 11, color: Colors.white54)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTaskSheet,
        backgroundColor: const Color(0xFFF4F1E8),
        foregroundColor: const Color(0xFF09090D),
        icon: const Icon(Icons.add_task),
        label: const Text('مهمة جديدة', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          // Hero Completion Progress & Pomodoro Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF151824), Color(0xFF101118)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF282B3A)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('معدل الإنجاز اليومي', style: TextStyle(color: Colors.white70, fontSize: 13)),
                          const SizedBox(height: 4),
                          Text(
                            '${(progress * 100).round()}% مكتمل',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFF4F1E8)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'أنجزت $completedCount من أصل ${_tasks.length} مهام اليوم',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF38BDF8)),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 64,
                      height: 64,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 6,
                            backgroundColor: Colors.white12,
                            valueColor: const AlwaysStoppedAnimation(Color(0xFF10B981)),
                          ),
                          Text('$completedCount/${_tasks.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24, color: Colors.white12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.timer_outlined, color: Color(0xFFF59E0B), size: 20),
                        const SizedBox(width: 8),
                        Text('مؤقت بومودورو: $mins:$secs', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Row(
                      children: [
                        TextButton(
                          onPressed: _toggleTimer,
                          child: Text(_timerRunning ? 'إيقاف مؤقت' : 'بدء التركيز'),
                        ),
                        IconButton(
                          onPressed: _resetTimer,
                          icon: const Icon(Icons.refresh, size: 18),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Category Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['الكل', 'العمل', 'شخصي', 'عاجل'].map((cat) {
                final selected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // Task Cards
          ...filtered.map((task) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF13141C),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: task.completed ? const Color(0xFF10B981).withOpacity(0.4) : const Color(0xFF232533),
                ),
              ),
              child: ListTile(
                onTap: () => setState(() => task.completed = !task.completed),
                leading: Checkbox(
                  value: task.completed,
                  activeColor: const Color(0xFF10B981),
                  onChanged: (v) => setState(() => task.completed = v ?? false),
                ),
                title: Text(
                  task.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    decoration: task.completed ? TextDecoration.lineThrough : null,
                    color: task.completed ? Colors.white54 : const Color(0xFFF4F1E8),
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('${task.category} • ${task.priority} • ${task.dueTime}', style: const TextStyle(fontSize: 12, color: Colors.white60)),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.white38, size: 20),
                  onPressed: () => setState(() => _tasks.removeWhere((t) => t.id == task.id)),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}