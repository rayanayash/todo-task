import 'package:todo_tasks_app/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database.dart';
import '../models/note_model.dart';
import 'package:todo_tasks_app/noti_services.dart';

class AddNoteScreen extends StatefulWidget {
  late final Note? note;
  final Function? updateNoteList;
  final NotiServices noti;

  AddNoteScreen({
    this.note,
    this.updateNoteList,
    required this.noti,
  });

  @override
  _AddNoteScreenState createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final _formKey = GlobalKey<FormState>();

  TimeOfDay? _selectedTime;

  String _title = "";
  String _priority = "Low";
  DateTime _date = DateTime.now();

  String btnText = "Add Note";
  String titleText = "Add Note";

  TextEditingController _dateController = TextEditingController();

  final DateFormat _dateFormatter = DateFormat('MM/dd/yyyy');
  final DateFormat _timeFormatter = DateFormat('hh:mm a');

  final List<String> _priorities = ["Low", "Medium", "High"];

  @override
  void initState() {
    super.initState();

    if (widget.note != null) {
      _title = widget.note!.title!;
      _date = widget.note!.date!;
      _priority = widget.note!.priority!;

      btnText = "Update Note";
      titleText = "Update Note";
    } else {
      btnText = "Add Note";
      titleText = "Add Note";
    }
    _dateController.text = _dateFormatter.format(_date);
  }

  @override
  void dispose(){
    _dateController.dispose();
    super.dispose();
  }

  _handleDatePicker() async {
    DateTime? date = await showDatePicker(
        context: context,
        initialDate: _date,
        firstDate: DateTime(2000),
        lastDate: DateTime(2100));

    if (date != null && date != _date) {
      setState(() {
        _date = DateTime(
          date.year,
          date.month,
          date.day,
          _date.hour,
          _date.minute,
        );
        _dateController.text = _dateFormatter.format(date);
      });
    }
  }

  void _handleTimePicker() async {
    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date),
    );

    if (time != null) {
      setState(() {
        _date = DateTime(
          _date.year,
          _date.month,
          _date.day,
          time.hour,
          time.minute,
        );
      });
    }
  }

  _delete() async {
    await widget.noti.notificationsPlugin.cancel(widget.note!.id!);

    await DatabaseHelper.instance.deleteNote(widget.note!.id!);

    widget.updateNoteList!();

    Navigator.pop(context);
  }

  _submit() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      Note note = Note(title: _title, date: _date, priority: _priority);

      if (widget.note == null) {
        note.status = 0;

        // Insert and get ID
        int id = await DatabaseHelper.instance.insertNote(note);
        note.id = id;

        // 1 Schedule in-app notification
        await widget.noti.scheduleNotification(
          id: id,
          title: "Task Reminder",
          body: "${note.title} - ${note.priority}",
          date: note.date!,
        );
        // ✅ SHOW ONLY HERE
        await widget.noti.showNotification(
          id: id,
          title: "Task Saved",
          body: "Your task has been created successfully",
        );
      }
      else {
        note.id = widget.note!.id;
        note.status = widget.note!.status;

        await DatabaseHelper.instance.updateNote(note);
        await widget.noti.notificationsPlugin.cancel(note.id!);

        await widget.noti.scheduleNotification(
          id: note.id!,
          title: "Task Reminder",
          body: "${note.title} - ${note.priority}",
          date: note.date!,
        );
        // ✅ SHOW ONLY HERE
        await widget.noti.showNotification(
          id: note.id!,
          title: "Task Updated",
          body: "Your task has been updated successfully",
        );
      }
      widget.updateNoteList!();

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    _dateController.text = _dateFormatter.format(DateTime.now());
    return Scaffold(
        body: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Container(
              width: double.infinity,
              height: double.infinity,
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
              child: SingleChildScrollView(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 25, vertical: 50),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => HomeScreen(noti: widget.noti),
                            )),
                        child: Icon(
                          Icons.arrow_back_ios,
                          color: Theme.of(context).primaryColor,
                          size: 30,
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        titleText,
                        style: TextStyle(
                          color: Colors.deepPurple,
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 10),
                      Form(
                        key: _formKey,
                        child: Column(children: <Widget>[
                          Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: TextFormField(
                                style: TextStyle(fontSize: 18),
                                decoration: InputDecoration(
                                  labelText: 'Title',
                                  labelStyle: TextStyle(
                                    fontSize: 18,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                validator: (input) =>
                                input!.trim().isEmpty ? "Please enter a note title " : null ,
                                onSaved: (input) => _title = input!,
                                initialValue: _title,
                              )),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: TextFormField(
                              readOnly: true,
                              controller: _dateController,
                              style: TextStyle(fontSize: 18),
                              onTap: _handleDatePicker,
                              decoration: InputDecoration(
                                labelText: 'Date',
                                labelStyle: TextStyle(
                                  fontSize: 18,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: TextFormField(
                              readOnly: true,
                              onTap: _handleTimePicker,
                              decoration: InputDecoration(
                                labelText: 'Time',
                                labelStyle: TextStyle(fontSize: 18),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              controller: TextEditingController(
                                text: _timeFormatter.format(_date),
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: DropdownButtonFormField(
                              isDense: true ,
                              icon: Icon(Icons.arrow_drop_down_circle),
                              iconSize: 22,
                              iconEnabledColor: Theme.of(context).primaryColor,
                              items: _priorities.map((String priority) {
                                return DropdownMenuItem(
                                  value: priority,
                                  child: Text(
                                    priority,
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 18,
                                    ),
                                  ),
                                );
                              }).toList(),
                              style: TextStyle(fontSize: 18),
                              decoration: InputDecoration(
                                labelText: 'Priority',
                                labelStyle: TextStyle(fontSize: 18),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              validator: (input) => _priority == null ? "Please enter a level" : null,
                              onChanged: (value) =>
                                  setState(() => _priority = value.toString()),
                              initialValue: _priority,
                            ),
                          ),
                          Container(
                            margin: EdgeInsets.symmetric(vertical: 20),
                            height: 60,
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () =>
                              /*Use _selectedTime if picked, otherwise fallback to _date
                                final scheduledTime = _selectedTime != null
                                    ? DateTime(_date.year, _date.month, _date.day, _selectedTime!.hour, _selectedTime!.minute)
                                    : _date;

                                // Ensure user picked a time
                                if (scheduledTime.isBefore(DateTime.now())) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("Selected time must be in the future!")),
                                  );
                                  return;
                                }

                                // 🔥 TEST: instant notification
                                await widget.noti.showNotification(
                                  title: "Test",
                                  body: "This should appear instantly",
                                );*/

                                _submit(),

                                /* Create a DateTime for scheduling
                                final now = DateTime.now();
                                final scheduledDate = DateTime(
                                  now.year,
                                  now.month,
                                  now.day,
                                  _selectedTime?.hour ?? now.hour,
                                  _selectedTime?.minute ?? now.minute,
                                );

                                // Schedule the notification
                                await NotiServices().scheduleNotification(
                                  id: DateTime.now().millisecondsSinceEpoch ~/ 1000, // unique id
                                  title: _title,
                                  body: "Don't forget your task!", // dynamic body if needed
                                  date: scheduledDate,
                                );
                                print("Notification scheduled at: $scheduledDate");
                              },*/
                              child: Text(
                                btnText,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                            ),
                          ),
                          widget.note != null ? Container(
                            margin: EdgeInsets.symmetric(vertical: 20),
                            height: 60,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.deepPurple,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: ElevatedButton(
                              onPressed: _delete,
                              child: Text(
                                'Delete Note',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                            ),
                          )  : const SizedBox.shrink(), ]                          ),
                      )],
                  ),
                ),
              ),
            )
        )
    );
  }
}
