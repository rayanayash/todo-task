import 'package:todo_tasks_app/database/database.dart';
import 'package:todo_tasks_app/models/note_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:todo_tasks_app/noti_services.dart';
import '../main.dart';
import 'add_note_screen.dart';
import 'package:timezone/data/latest.dart' as tzData;


class HomeScreen extends StatefulWidget {
  final NotiServices noti;

  HomeScreen({required this.noti});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Note>> _noteList;

  final DateFormat _dateFormatter = DateFormat('MMM-dd-yyyy');

  // ignore: unused_field
  DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Set<int> _selectedNotes = {};
  bool _isSelectionMode = false;

  @override
  void initState() {
    super.initState();
    _updateNoteList();
    // Test notification
    //_showSavedNotification();
  }

  void _updateNoteList() {
    setState(() {
      _noteList = DatabaseHelper.instance.getNoteList();
    });
  }

  // Helper to show an instant notification for testing
  Future<void> _showSavedNotification() async {
    await widget.noti.showNotification(
        id: 0,
        title: 'Task Saved!',
        body: 'Your Task is Saved Perfectly!',
    );
  }

  //  DELETE FUNCTION
  void _deleteSelectedNotes() async {
    for (int id in _selectedNotes) {
      await DatabaseHelper.instance.deleteNote(id);
    }

    setState(() {
      _selectedNotes.clear();
      _isSelectionMode = false;
      _updateNoteList();
    });
  }

  Widget _buildNote(Note note) {
    final now = DateTime.now();
    //final bool isOverdue = note.date != null && note.date!.isBefore(now);
    final bool isOverdue =
        note.date != null &&
            note.date!.isBefore(DateTime.now()) &&
            note.status == 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),

        child: Column(
          children: [
            ListTile(
              title: Text(
                note.title!,
                style: TextStyle(
                  color: isOverdue ? Colors.red : Colors.deepPurple,
                  decoration: note.status == 0
                      ? TextDecoration.none
                      : TextDecoration.lineThrough,
                  fontSize: 22,
                ),
              ),
              subtitle: Text(
                note.date != null
                    ? '${_dateFormatter.format(note.date!)} ${DateFormat('hh:mm a').format(note.date!)} - ${note.priority}'
                    : '',
                style: TextStyle(
                  color: isOverdue ? Colors.red : Colors.black,
                  decoration: note.status == 0
                      ? TextDecoration.none
                      : TextDecoration.lineThrough,
                  fontSize: 18,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // ✔ COMPLETE
                  Checkbox(
                    value: note.status == 1,
                    onChanged: (value) {
                      note.status = value! ? 1 : 0;
                      DatabaseHelper.instance.updateNote(note);

                      setState(() {
                        _updateNoteList();
                      });
                    },
                  ),

                  // 🗑 SELECT FOR DELETE
                  // 🗑 DELETE ICON
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      bool? confirm = await showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text("Delete Task"),
                          content: Text("Are you sure?"),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: Text("Cancel")),
                            TextButton(onPressed: () => Navigator.pop(context, true), child: Text("Delete")),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await DatabaseHelper.instance.deleteNote(note.id!);
                        setState(() {
                          _updateNoteList();
                        });
                      }
                    },
                  ),
                ],
              ),
              onTap: () => Navigator.push(
                context,
                CupertinoPageRoute(
                  builder: (_) => AddNoteScreen(
                    note: note,
                    updateNoteList: _updateNoteList,
                    noti: widget.noti,
                  ),
                ),
              ),
            ),
            const Divider(height: 5, color: Colors.blue, thickness: 2),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColor,
        onPressed: () {
            Navigator.push(
              context,
              CupertinoPageRoute(
                builder: (_) => AddNoteScreen(
                  updateNoteList: _updateNoteList,
                  noti: widget.noti,
                ),
              ));
        },
        child: const Icon(Icons.add),
      ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFE3F2FD), // light blue
                Color(0xFFE0F7FA), // aqua
                Color(0xFFE8F5E9), // light green
                Color(0xFFFDE2FF), // soft pink
                Color(0xFFF3E8FF), // lavender
                Color(0xFFFFEEF3), // very light pink
              ],
              stops: [0.05, 0.25, 0.45, 0.7, 0.9, 1.0],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child:  FutureBuilder<List<Note>>(
            future: _noteList,
            builder: (context, AsyncSnapshot snapshot) {
            //1. SHOW LOADING
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            //2. SHOW ERROR (THIS IS WHAT YOU NEED NOW)
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'ERROR: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }

            //3. SAFE DATA
            final notes = snapshot.data ?? [];

            final int completedNoteCount =
                notes.where((note) => note.status == 1).length;

          // Show 0 of 0 if the list is empty
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 80),
            itemCount: notes.length + 1,
            itemBuilder: (BuildContext context, int index) {
              if (index == 0) {
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Text(
                                  'My Notes',
                                  style: TextStyle(
                                    color: Colors.deepPurple,
                                    fontSize: 34,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                              const SizedBox(height: 6),
                              Text(
                                '$completedNoteCount of ${notes.length} completed',
                                style: const TextStyle(
                                  color: Colors.deepPurple,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.tealAccent.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.task_alt, color: Colors.teal, size: 28),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Progress Bar 🔥
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: notes.isEmpty ? 0 : completedNoteCount / notes.length,
                          backgroundColor: Colors.white24,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: 35),

                    ],
                  ),
                );
              }
              return _buildNote(notes[index - 1]);
            },
          );
        },
      ),
    ),
    );
  }
}
