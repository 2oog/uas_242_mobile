import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latihan_database_with_navigations/classes/employee.dart';
import 'package:latihan_database_with_navigations/database/database_helper.dart';

class EmployeeScreen extends StatefulWidget {
  const EmployeeScreen({super.key});

  @override
  State<EmployeeScreen> createState() => _EmployeeScreenState();
}

class _EmployeeScreenState extends State<EmployeeScreen> {
  // --- State Variables ---

  /// Controllers to manage the text in the TextFields.
  final _idController = TextEditingController();
  final _fullnameController = TextEditingController();

  /// Holds the selected date for when the employee was hired.
  DateTime? _selectedDateHired;

  /// Tracks the state of the 'Is Active' switch.
  bool _isActive = true;

  /// A Future that will hold the list of employees fetched from the database.
  late Future<List<Employee>> _employees;

  // --- Lifecycle Methods ---

  @override
  void initState() {
    super.initState();
    _refreshEmployees();
  }

  @override
  void dispose() {
    // It's crucial to dispose of controllers to free up resources
    _idController.dispose();
    _fullnameController.dispose();
    super.dispose();
  }

  // --- UI Helper Methods ---

  /// Refreshes the list of employees by re-fetching them from the database.
  void _refreshEmployees() {
    setState(() {
      _employees = DatabaseHelper.instance.getEmployees();
    });
  }

  /// Clears all the text from the input fields and resets state.
  void _clearInputFields() {
    _idController.clear();
    _fullnameController.clear();
    setState(() {
      _selectedDateHired = null;
      _isActive = true;
    });
    FocusScope.of(context).unfocus();
  }

  /// Populates the input fields with the data from a tapped employee card.
  void _populateFields(Employee employee) {
    _idController.text = employee.id;
    _fullnameController.text = employee.fullname;
    setState(() {
      _selectedDateHired = employee.dateHired;
      _isActive = employee.isActive == 1;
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

  /// Shows a date picker dialog to select the hiring date.
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateHired ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDateHired) {
      setState(() {
        _selectedDateHired = picked;
      });
    }
  }

  // --- Database CRUD Logic ---

  /// Saves or updates an employee based on the ID field.
  void _saveOrUpdateEmployee() async {
    final id = _idController.text;
    final fullname = _fullnameController.text;

    if (id.isEmpty || fullname.isEmpty) {
      _showSnackBar('ID and Fullname cannot be empty!', isError: true);
      return;
    }

    if (_selectedDateHired == null) {
      _showSnackBar('Please select a date hired!', isError: true);
      return;
    }

    final existingEmployee = await DatabaseHelper.instance.getEmployeeById(id);

    final employee = Employee(
      id: id,
      fullname: fullname,
      dateHired: _selectedDateHired!,
      isActive: _isActive ? 1 : 0,
    );

    if (existingEmployee != null) {
      await DatabaseHelper.instance.updateEmployee(employee);
      _showSnackBar('Employee with ID "$id" was updated successfully!');
    } else {
      await DatabaseHelper.instance.insertEmployee(employee);
      _showSnackBar('New employee with ID "$id" was saved successfully!');
    }

    _clearInputFields();
    _refreshEmployees();
  }

  /// Deletes an employee from the database using the ID from the input field.
  void _deleteEmployee() async {
    final id = _idController.text;

    if (id.isEmpty) {
      _showSnackBar(
        'Please enter the ID of the employee you wish to delete.',
        isError: true,
      );
      return;
    }

    final rowsDeleted = await DatabaseHelper.instance.deleteEmployee(id);

    if (rowsDeleted > 0) {
      _showSnackBar('Employee with ID "$id" was deleted.');
    } else {
      _showSnackBar('Error: Employee with ID "$id" not found.', isError: true);
    }

    _clearInputFields();
    _refreshEmployees();
  }

  // --- Build Method ---

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // --- Input Form Area ---
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _idController,
                decoration: const InputDecoration(
                  labelText: 'ID (Primary Key)',
                  border: OutlineInputBorder(),
                  hintText: 'Enter a unique employee ID',
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 12,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: _fullnameController,
                decoration: const InputDecoration(
                  labelText: 'Fullname',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 12,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // --- Date Hired Picker ---
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedDateHired == null
                          ? 'Select hiring date'
                          : 'Hired: ${DateFormat('dd MMM yyyy').format(_selectedDateHired!)}',
                    ),
                    TextButton(
                      onPressed: () => _selectDate(context),
                      child: const Text('Choose Date'),
                    ),
                  ],
                ),
              ),

              // --- Is Active Switch ---
              SwitchListTile(
                title: const Text('Is Active'),
                value: _isActive,
                onChanged: (bool value) {
                  setState(() {
                    _isActive = value;
                  });
                },
                contentPadding: EdgeInsets.symmetric(
                  vertical: 2,
                  horizontal: 4,
                ),
              ),

              const SizedBox(height: 4),

              // --- Action Buttons ---
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.save_alt_outlined),
                      label: const Text('Save / Update'),
                      onPressed: _saveOrUpdateEmployee,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        foregroundColor:
                            Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete by ID'),
                      onPressed: _deleteEmployee,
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

        const Divider(height: 1, thickness: 1),

        // --- Employees List Area ---
        Expanded(
          child: FutureBuilder<List<Employee>>(
            future: _employees,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No employees yet. Add one!'));
              } else {
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    Employee employee = snapshot.data![index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 4.0,
                      ),
                      child: ListTile(
                        leading: Icon(Icons.perm_identity),
                        title: Text(
                          employee.fullname,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hired: ${DateFormat('dd MMMM yyyy').format(employee.dateHired)}',
                            ),
                            Text(
                              employee.isActive == 1 ? 'Active' : 'Inactive',
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                color:
                                    employee.isActive == 1
                                        ? Colors.green[700]
                                        : Colors.red[700],
                              ),
                            ),
                          ],
                        ),
                        onTap: () => _populateFields(employee),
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
