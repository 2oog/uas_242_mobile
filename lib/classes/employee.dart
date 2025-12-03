/// A model class representing a single employee.
class Employee {
  /// The unique identifier for the employee, provided by the user.
  String id;

  /// The full name of the employee.
  String fullname;

  /// The date the employee was hired.
  DateTime dateHired;

  /// A flag indicating if the employee is currently active. 1 for active, 0 for inactive.
  int isActive;

  /// Constructs an [Employee] instance.
  Employee({
    required this.id,
    required this.fullname,
    required this.dateHired,
    required this.isActive,
  });

  /// Converts an [Employee] object into a [Map] object for database storage.
  /// Dates are stored as ISO 8601 strings.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullname': fullname,
      'dateHired': dateHired.toIso8601String(),
      'isActive': isActive,
    };
  }

  /// A factory constructor that creates an [Employee] object from a [Map] object.
  /// ISO 8601 strings are parsed back into [DateTime] objects.
  factory Employee.fromMap(Map<String, dynamic> map) {
    return Employee(
      id: map['id'],
      fullname: map['fullname'],
      dateHired: DateTime.parse(map['dateHired']),
      isActive: map['isActive'],
    );
  }

  /// An override of the `toString` method for easier debugging.
  @override
  String toString() {
    return 'Employee{id: $id, fullname: $fullname, dateHired: $dateHired, isActive: $isActive}';
  }
}
