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

  String _formatTime(int totalSeconds) {
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _toggleTask(String id) {
    setState(() {
      final index = _tasks.indexWhere((task) => task.id == id);
      if (index != -1) {
        _tasks[index].completed = !_tasks[index].completed;
      }
    });
  }

  void _deleteTask(String id) {
    setState(() {
      _tasks.removeWhere((task) => task.id == id);
    });
  }

  void _showAddTaskSheet() {
    final controller = TextEditingController();
    String category = 'العمل';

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
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: controller,
                      autofocus: true,
                      style: const TextStyle(color: Colors.white),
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
                      height: 54,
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
                                  priority: 'عادي',
                                  dueTime: 'الآن',
                                ),
                              );
                            });
                            Navigator.pop(ctx);
                          }
                        },
                        child: const Text('حفظ المهمة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
    final filteredTasks = _selectedCategory == 'الكل'
        ? _tasks
        : _tasks.where((t) => t.category == _selectedCategory).toList();

    final doneCount = _tasks.where((t) => t.completed).length;
    final totalCount = _tasks.length;
    final percent = totalCount == 0 ? 0 : (doneCount / totalCount * 100).toInt();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'إنجاز المهام الاحترافي',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                      ),
                      Text(
                        'نظام إنجاز المهام وبومودورو • v2.4.0',
                        style: TextStyle(color: Colors.grey[500], fontSize: 12),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.lightBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Task Master Pro',
                      style: TextStyle(color: Colors.lightBlue, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF161926), Color(0xFF101119)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFF252736)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('معدل الإنجاز اليومي', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                            const SizedBox(height: 4),
                            Text('$percent% مكتمل', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                            Text('أنجزت $doneCount من $totalCount مهام اليوم', style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 12)),
                          ],
                        ),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 60, height: 60,
                              child: CircularProgressIndicator(
                                value: totalCount == 0 ? 0 : doneCount / totalCount,
                                strokeWidth: 6,
                                backgroundColor: Colors.white10,
                                color: const Color(0xFF10B981),
                              ),
                            ),
                            Text('$doneCount/$totalCount', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(color: Color(0xFF232534)),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.timer_outlined, color: Colors.amber, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'مؤقت التركيز: ${_formatTime(_pomodoroSeconds)}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: _toggleTimer,
                          style: TextButton.styleFrom(
                            backgroundColor: const Color(0xFF1D2030),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Color(0xFF2E334B))),
                          ),
                          child: Text(_timerRunning ? 'إيقاف' : 'بدء التركيز', style: const TextStyle(color: Color(0xFF38BDF8))),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _showAddTaskSheet,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF12131A),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF252736)),
                        ),
                        child: const Text('أضف مهمة جديدة...', style: TextStyle(color: Colors.grey)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filled(
                    onPressed: _showAddTaskSheet,
                    icon: const Icon(Icons.add),
                    style: IconButton.styleFrom(backgroundColor: const Color(0xFFF4F1E8), foregroundColor: Colors.black),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['الكل', 'العمل', 'شخصي', 'عاجل'].map((cat) {
                    final isSelected = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: isSelected,
                        onSelected: (val) => setState(() => _selectedCategory = cat),
                        backgroundColor: const Color(0xFF12131A),
                        selectedColor: const Color(0xFFF4F1E8),
                        labelStyle: TextStyle(color: isSelected ? Colors.black : Colors.grey),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredTasks.length,
                itemBuilder: (context, index) {
                  final task = filteredTasks[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF12131A),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: task.completed ? const Color(0xFF10B981).withOpacity(0.3) : const Color(0xFF252736),
                      ),
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: task.completed,
                          onChanged: (_) => _toggleTask(task.id),
                          activeColor: const Color(0xFF10B981),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                style: TextStyle(
                                  decoration: task.completed ? TextDecoration.lineThrough : null,
                                  color: task.completed ? Colors.grey : Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(task.category, style: const TextStyle(fontSize: 10, color: Color(0xFF38BDF8))),
                                  const SizedBox(width: 8),
                                  Text(task.dueTime, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _deleteTask(task.id),
                          icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                        ),
                      ],
                    ),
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
