class Note {
  int? id;
  String? title;
  DateTime? date;
  String? priority;
  int? status;

  Note({this.id, this.title, this.date, this.priority, this.status});

  // Convert a Note into a Map. The keys must correspond to the names of the
  // columns in the database.
  // Convert a Note into a Map for SQLite

  Map<String, dynamic> toMap() {
     final map = <String, dynamic>{};

    if (id != null) {
      map['id'] = id;
    }

    map['title'] = title;
    map['date'] = date?.toIso8601String();
    map['priority'] = priority;
    map['status'] = status;
    return map;
  }

  // Create a Note object from a Map (read from SQLite)
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      date: map['date'] != null ? DateTime.parse(map['date']) : null,
      priority: map['priority'],
      status: map['status'],
    );
  }
}
