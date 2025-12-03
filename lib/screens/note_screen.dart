import 'package:flutter/material.dart';
import 'package:latihan_database_with_navigations/classes/note.dart';
import 'package:latihan_database_with_navigations/database/database_helper.dart';

class NoteScreen extends StatefulWidget {
  const NoteScreen({super.key});

  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  // --- State Variables ---

  /// Controllers to manage the text in the TextFields for note properties.
  final _idController = TextEditingController();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  /// A Future that will hold the list of notes fetched from the database.
  late Future<List<Note>> _notes;

  final List<String> _categories = [
    'Personal',
    'Work',
    'Ideas',
    'To-Do',
    'Shopping',
    'Fitness',
    'Travel',
    'Books',
    'Movies',
    'Goals',
    'Finance',
    'Important',
    'Reminders',
    'Quotes',
    'Other',
  ];
  String? _selectedCategories;

  // --- Lifecycle Methods ---

  @override
  void initState() {
    super.initState();
    // Set the initial value for the dropdown
    _selectedCategories = _categories.first;
    _refreshNotes();
  }

  @override
  void dispose() {
    // It's crucial to dispose of controllers to free up resources
    _idController.dispose();
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  // --- UI Helper Methods ---

  /// Refreshes the list of notes by re-fetching them from the database
  void _refreshNotes() {
    setState(() {
      _notes = DatabaseHelper.instance.getNotes();
    });
  }

  /// Clears all the text from the input fields.
  void _clearInputFields() {
    _idController.clear();
    _titleController.clear();
    _contentController.clear();
    // Reset the dropdown to the first item
    setState(() {
      _selectedCategories = _categories.first;
    });
    FocusScope.of(context).unfocus();
  }

  /// Populates the input fields with the data from a tapped note.
  void _populateFields(Note note) {
    _idController.text = note.id;
    _titleController.text = note.title;
    _contentController.text = note.content;
    // Set the dropdown value and update the UI
    setState(() {
      if (_categories.contains(note.category)) {
        _selectedCategories = note.category;
      }
    });
  }

  /// Shows a SnackBar with a message.
  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? Theme.of(context).colorScheme.error : Colors.green[700],
      ),
    );
  }

  // --- Database CRUD Logic ---

  /// Saves or updates a note based on the ID field.
  void _saveOrUpdateNote() async {
    final id = _idController.text;
    final title = _titleController.text;
    final content = _contentController.text;

    if (id.isEmpty) {
      _showSnackBar('ID cannot be empty!', isError: true);
      return;
    }

    if (_selectedCategories == null) {
      _showSnackBar('Please select a category!', isError: true);
      return;
    }

    final existingNote = await DatabaseHelper.instance.getNoteById(id);

    final note = Note(
      id: id,
      title: title,
      content: content,
      category: _selectedCategories!,
    );

    if (existingNote != null) {
      await DatabaseHelper.instance.updateNote(note);
      _showSnackBar('Note with ID "$id" was updated successfully!');
    } else {
      await DatabaseHelper.instance.insertNote(note);
      _showSnackBar('New note with ID "$id" was saved successfully!');
    }

    _clearInputFields();
    _refreshNotes();
  }

  /// Deletes a note from the database using the ID from the input field.
  void _deleteNote() async {
    final id = _idController.text;

    if (id.isEmpty) {
      _showSnackBar(
        'Please enter the ID of the note you wish to delete.',
        isError: true,
      );
      return;
    }

    final rowsDeleted = await DatabaseHelper.instance.deleteNote(id);

    if (rowsDeleted > 0) {
      _showSnackBar('Note with ID "$id" was deleted.');
    } else {
      _showSnackBar('Error: Note with ID "$id" not found.', isError: true);
    }

    _clearInputFields();
    _refreshNotes();
  }

  // --- Build Method ---

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // --- Input Form Area ---
        Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _idController,
                decoration: InputDecoration(
                  labelText: 'ID (Primary Key)',
                  border: OutlineInputBorder(),
                  hintText: 'Enter a unique ID',
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 12,
                  ),
                ),
              ),

              SizedBox(height: 12),

              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 12,
                  ),
                ),
              ),

              SizedBox(height: 12),

              TextField(
                controller: _contentController,
                decoration: InputDecoration(
                  labelText: 'Content',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 12,
                  ),
                ),
                maxLines: 2,
              ),

              SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _selectedCategories,
                decoration: InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 12,
                  ),
                ),
                items:
                    _categories.map((String category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedCategories = newValue;
                  });
                },
              ),

              SizedBox(height: 12),

              // --- Action Buttons ---
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.save_alt_outlined),
                      label: Text('Save / Update'),
                      onPressed: _saveOrUpdateNote,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        foregroundColor:
                            Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ),

                  SizedBox(width: 12),
                  
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.delete_outline),
                      label: Text('Delete by ID'),
                      onPressed: _deleteNote,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.error,
                        foregroundColor: Theme.of(context).colorScheme.onError,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        Divider(height: 1, thickness: 2),

        // --- Notes List Area ---
        Expanded(
          child: FutureBuilder<List<Note>>(
            future: _notes,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(child: Text('No notes yet. Add one!'));
              } else {
                return ListView.builder(
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    Note note = snapshot.data![index];
                    return Card(
                      margin: EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 4.0,
                      ),
                      child: ListTile(
                        leading: Icon(Icons.notes),
                        title: Text(
                          note.title.isEmpty ? '(No Title)' : note.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              note.content.isEmpty
                                  ? '(No Content)'
                                  : note.content,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Category: ${note.category}',
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                        onTap: () => _populateFields(note),
                      ),
                    );
                  },
                );
              }
            },
          ),
        ),
      ],
    );
  }
}
