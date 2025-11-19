import 'package:flutter/material.dart';

void main() {
  runApp(const UtsMusthofaApp());
}

class UtsMusthofaApp extends StatelessWidget {
  const UtsMusthofaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyDailyTask',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFF4F4F4),
        useMaterial3: false,
      ),
      home: const TaskHomePage(),
    );
  }
}

// ====== MODEL TUGAS ======
class Task {
  Task({
    required this.title,
    this.note = '',
    this.isDone = false,
    this.category = 'Umum',
  });

  String title;
  String note;
  bool isDone;
  String category;
}

enum TaskFilter { all, active, completed }

// ====== HALAMAN UTAMA ======
class TaskHomePage extends StatefulWidget {
  const TaskHomePage({super.key});

  @override
  State<TaskHomePage> createState() => _TaskHomePageState();
}

class _TaskHomePageState extends State<TaskHomePage> {
  final List<Task> _tasks = [];
  TaskFilter _filter = TaskFilter.all;

  List<Task> get _filteredTasks {
    switch (_filter) {
      case TaskFilter.completed:
        return _tasks.where((t) => t.isDone).toList();
      case TaskFilter.active:
        return _tasks.where((t) => !t.isDone).toList();
      case TaskFilter.all:
        return _tasks;
    }
  }

  int get _completedCount => _tasks.where((t) => t.isDone).length;

  // ====== DIALOG TAMBAH TUGAS ======
  void _showAddTaskDialog() {
    final titleController = TextEditingController();
    final noteController = TextEditingController();
    String selectedCategory = 'Umum';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text(
                'Tambah Tugas',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Judul Tugas',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: noteController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Catatan (opsional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('Kategori: '),
                        const SizedBox(width: 8),
                        DropdownButton<String>(
                          value: selectedCategory,
                          items: const [
                            DropdownMenuItem(
                              value: 'Umum',
                              child: Text('Umum'),
                            ),
                            DropdownMenuItem(
                              value: 'Kuliah',
                              child: Text('Kuliah'),
                            ),
                            DropdownMenuItem(
                              value: 'Kerja',
                              child: Text('Kerja'),
                            ),
                            DropdownMenuItem(
                              value: 'Pribadi',
                              child: Text('Pribadi'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            setStateDialog(() {
                              selectedCategory = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.trim().isEmpty) return;

                    setState(() {
                      _tasks.add(
                        Task(
                          title: titleController.text.trim(),
                          note: noteController.text.trim(),
                          category: selectedCategory,
                        ),
                      );
                    });

                    Navigator.of(ctx).pop();

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tugas berhasil ditambahkan'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ====== HAPUS TUGAS ======
  void _confirmDeleteTask(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Tugas?'),
        content: Text('Yakin ingin menghapus "${_tasks[index].title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _tasks.removeAt(index);
              });
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tugas dihapus'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // ====== GANTI FILTER LIST ======
  void _changeFilter(TaskFilter filter) {
    setState(() {
      _filter = filter;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MyDailyTask'), elevation: 0),
      body: SafeArea(
        child: Column(
          children: [
            // ====== HEADER / SUMMARY ======
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.indigo,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                      color: Colors.indigo.withValues(alpha: 0.3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      size: 40,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hai Musthofa, produktif hari ini?',
                            style: TextStyle(
                              color: Colors.indigo[100],
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$_completedCount dari ${_tasks.length} tugas selesai',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ====== FILTER CHIP ======
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildFilterChip(
                    label: 'Semua',
                    selected: _filter == TaskFilter.all,
                    onTap: () => _changeFilter(TaskFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'Aktif',
                    selected: _filter == TaskFilter.active,
                    onTap: () => _changeFilter(TaskFilter.active),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'Selesai',
                    selected: _filter == TaskFilter.completed,
                    onTap: () => _changeFilter(TaskFilter.completed),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ====== LIST TUGAS ======
            Expanded(
              child: _filteredTasks.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada tugas.\nTekan tombol + untuk menambah.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _filteredTasks.length,
                      itemBuilder: (context, index) {
                        final task = _filteredTasks[index];
                        final originalIndex = _tasks.indexOf(task);

                        return Dismissible(
                          key: ValueKey(
                            task.hashCode.toString() +
                                task.title +
                                task.category,
                          ),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.red[400],
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          confirmDismiss: (_) async {
                            _confirmDeleteTask(originalIndex);
                            return false;
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.indigo.withValues(alpha: 0.3),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: ListTile(
                              leading: Checkbox(
                                value: task.isDone,
                                onChanged: (_) {
                                  setState(() {
                                    task.isDone = !task.isDone;
                                  });
                                },
                              ),
                              title: Text(
                                task.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  decoration: task.isDone
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (task.note.isNotEmpty)
                                    Text(
                                      task.note,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          color: Colors.indigo.withValues(
                                            alpha: 0.3,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.label_outline,
                                              size: 14,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              task.category,
                                              style: const TextStyle(
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              onLongPress: () =>
                                  _confirmDeleteTask(originalIndex),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  // ====== WIDGET KECIL: FILTER CHIP ======
  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: selected ? Colors.indigo : Colors.white,
          border: Border.all(
            color: selected ? Colors.indigo : Colors.grey.shade400,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
