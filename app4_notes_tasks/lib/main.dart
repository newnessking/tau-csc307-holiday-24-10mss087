import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const NotesApp());
}

// Data model for notes and tasks.
class Note {
  final String id;
  String title;
  String body;
  final DateTime createdAt;
  bool isTask;
  bool completed;
  bool pinned;

  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isTask = false,
    this.completed = false,
    this.pinned = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'createdAt': createdAt.toIso8601String(),
    'isTask': isTask,
    'completed': completed,
    'pinned': pinned,
  };

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isTask: json['isTask'] as bool,
      completed: json['completed'] as bool,
      pinned: json['pinned'] as bool,
    );
  }
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Offline Notes & Tasks',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const NotesHomePage(),
    );
  }
}

class NotesHomePage extends StatefulWidget {
  const NotesHomePage({super.key});

  @override
  State<NotesHomePage> createState() => _NotesHomePageState();
}

class _NotesHomePageState extends State<NotesHomePage> {
  List<Note> notes = [];
  String searchQuery = '';
  String selectedFilter = 'All';
  bool loading = true;
  bool saving = false;

  final storage = SharedPreferencesAsync();

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  // Load previously saved notes from local storage.
  Future<void> loadNotes() async {
    try {
      final savedNotes = await storage.getString('notes');

      final loadedNotes = savedNotes == null
          ? <Note>[]
          : (jsonDecode(savedNotes) as List)
                .map(
                  (item) =>
                      Note.fromJson(Map<String, dynamic>.from(item as Map)),
                )
                .toList();

      if (!mounted) return;

      setState(() {
        notes = loadedNotes;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to load saved notes')),
      );
    }
  }

  // Save notes as JSON in local storage.
  Future<void> saveNotes() async {
    setState(() => saving = true);

    try {
      await storage.setString(
        'notes',
        jsonEncode(notes.map((note) => note.toJson()).toList()),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Unable to save notes')));
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  // Search and filter notes in real time.
  List<Note> get filteredNotes {
    final query = searchQuery.toLowerCase();

    final result = notes.where((note) {
      final matchesSearch =
          note.title.toLowerCase().contains(query) ||
          note.body.toLowerCase().contains(query);

      bool matchesFilter = true;

      if (selectedFilter == 'Notes') {
        matchesFilter = !note.isTask;
      } else if (selectedFilter == 'Tasks') {
        matchesFilter = note.isTask;
      } else if (selectedFilter == 'Completed') {
        matchesFilter = note.isTask && note.completed;
      } else if (selectedFilter == 'Pinned') {
        matchesFilter = note.pinned;
      }

      return matchesSearch && matchesFilter;
    }).toList();

    result.sort((a, b) {
      if (a.pinned != b.pinned) {
        return a.pinned ? -1 : 1;
      }

      return b.createdAt.compareTo(a.createdAt);
    });

    return result;
  }

  // Create or edit a note.
  Future<void> showNoteEditor({Note? existingNote}) async {
    final titleController = TextEditingController(
      text: existingNote?.title ?? '',
    );

    final bodyController = TextEditingController(
      text: existingNote?.body ?? '',
    );

    bool isTask = existingNote?.isTask ?? false;

    final result = await showDialog<Note>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: Text(existingNote == null ? 'Create Note' : 'Edit Note'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: bodyController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      title: const Text('Create as task'),
                      value: isTask,
                      onChanged: (value) {
                        updateDialog(() {
                          isTask = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final title = titleController.text.trim();
                    final body = bodyController.text.trim();

                    if (title.isEmpty) {
                      return;
                    }

                    final note = Note(
                      id:
                          existingNote?.id ??
                          DateTime.now().microsecondsSinceEpoch.toString(),
                      title: title,
                      body: body,
                      createdAt: existingNote?.createdAt ?? DateTime.now(),
                      isTask: isTask,
                      completed: isTask && (existingNote?.completed ?? false),
                      pinned: existingNote?.pinned ?? false,
                    );

                    Navigator.pop(dialogContext, note);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    // Dispose controllers after the dialog has closed.
    Future.delayed(const Duration(milliseconds: 400), () {
      titleController.dispose();
      bodyController.dispose();
    });

    if (result == null || !mounted) return;

    setState(() {
      if (existingNote == null) {
        notes.add(result);
      } else {
        final index = notes.indexWhere((note) => note.id == existingNote.id);

        if (index != -1) {
          notes[index] = result;
        }
      }
    });

    await saveNotes();
  }

  // Delete a note after confirmation.
  Future<void> deleteNote(Note note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete item?'),
        content: Text('Are you sure you want to delete "${note.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      notes.removeWhere((item) => item.id == note.id);
    });

    await saveNotes();
  }

  Future<void> togglePin(Note note) async {
    setState(() {
      note.pinned = !note.pinned;
    });

    await saveNotes();
  }

  Future<void> toggleCompleted(Note note) async {
    setState(() {
      note.completed = !note.completed;
    });

    await saveNotes();
  }

  String formatDate(DateTime date) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');

    return '${twoDigits(date.day)}/'
        '${twoDigits(date.month)}/${date.year} '
        '${twoDigits(date.hour)}:${twoDigits(date.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final visibleNotes = filteredNotes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes & Task Manager'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: loading || saving ? null : () => showNoteEditor(),
        icon: const Icon(Icons.add),
        label: const Text('New Item'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    color: Colors.indigo.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          buildStatistic(
                            'Total',
                            notes.length,
                            Icons.description,
                          ),
                          buildStatistic(
                            'Tasks',
                            notes.where((n) => n.isTask).length,
                            Icons.task_alt,
                          ),
                          buildStatistic(
                            'Done',
                            notes.where((n) => n.isTask && n.completed).length,
                            Icons.check_circle,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: 'Search notes and tasks...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: ['All', 'Notes', 'Tasks', 'Completed', 'Pinned']
                        .map((filter) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(filter),
                              selected: selectedFilter == filter,
                              onSelected: (_) {
                                setState(() {
                                  selectedFilter = filter;
                                });
                              },
                            ),
                          );
                        })
                        .toList(),
                  ),
                ),
                const SizedBox(height: 10),
                if (saving) const LinearProgressIndicator(),
                Expanded(
                  child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : visibleNotes.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.note_alt_outlined,
                                size: 70,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 15),
                              Text(
                                'No items found',
                                style: TextStyle(fontSize: 20),
                              ),
                              Text('Add a note or task to begin'),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                          itemCount: visibleNotes.length,
                          itemBuilder: (context, index) {
                            final note = visibleNotes[index];

                            return buildNoteCard(note);
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildStatistic(String label, int count, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.indigo),
        const SizedBox(height: 5),
        Text(
          '$count',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(label),
      ],
    );
  }

  Widget buildNoteCard(Note note) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  note.isTask ? Icons.task_alt : Icons.description,
                  color: Colors.indigo,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    note.title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      decoration: note.completed
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                ),
                if (note.pinned)
                  const Icon(Icons.push_pin, color: Colors.orange),
              ],
            ),
            const SizedBox(height: 10),
            Text(note.body),
            const SizedBox(height: 10),
            Text(
              'Created: ${formatDate(note.createdAt)}',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const Divider(),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (note.isTask)
                  FilterChip(
                    label: Text(note.completed ? 'Completed' : 'Pending'),
                    selected: note.completed,
                    onSelected: saving ? null : (_) => toggleCompleted(note),
                  ),
                IconButton(
                  tooltip: 'Pin or unpin',
                  icon: Icon(
                    note.pinned ? Icons.push_pin : Icons.push_pin_outlined,
                  ),
                  onPressed: saving ? null : () => togglePin(note),
                ),
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit),
                  onPressed: saving
                      ? null
                      : () => showNoteEditor(existingNote: note),
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: saving ? null : () => deleteNote(note),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
