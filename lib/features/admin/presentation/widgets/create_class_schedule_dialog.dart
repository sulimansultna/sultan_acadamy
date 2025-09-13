import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';



class CreateClassScheduleDialog extends ConsumerStatefulWidget {
  final ClassScheduleModel? schedule;

  const CreateClassScheduleDialog({super.key, this.schedule});

  @override
  ConsumerState<CreateClassScheduleDialog> createState() => _CreateClassScheduleDialogState();
}

class ClassScheduleModel {
  final String className;
  final String subject;
  final String room;
  final String? description;
  final String teacherId;
  final List<String> studentIds;
  final DateTime startTime;
  final DateTime endTime;

  ClassScheduleModel({
    required this.className,
    required this.subject,
    required this.room,
    this.description,
    required this.teacherId,
    required this.studentIds,
    required this.startTime,
    required this.endTime,
  });
}

class _CreateClassScheduleDialogState extends ConsumerState<CreateClassScheduleDialog> {
  final _formKey = GlobalKey<FormState>();
  final _classNameController = TextEditingController();
  final _subjectController = TextEditingController();
  final _roomController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _selectedTeacherId;
  List<String> _selectedStudentIds = [];
  DateTime? _startDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  @override
  void initState() {
    super.initState();
    if (widget.schedule != null) {
      _initializeWithExistingSchedule();
    }
  }

  void _initializeWithExistingSchedule() {
    final schedule = widget.schedule!;
    _classNameController.text = schedule.className;
    _subjectController.text = schedule.subject;
    _roomController.text = schedule.room;
    _descriptionController.text = schedule.description ?? '';
    _selectedTeacherId = schedule.teacherId;
    _selectedStudentIds = List.from(schedule.studentIds);
    _startDate = schedule.startTime;
    _startTime = TimeOfDay.fromDateTime(schedule.startTime);
    _endTime = TimeOfDay.fromDateTime(schedule.endTime);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.schedule == null ? 'Create Class Schedule' : 'Edit Class Schedule',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Class Name
                      TextFormField(
                        controller: _classNameController,
                        decoration: const InputDecoration(
                          labelText: 'Class Name',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'Please enter class name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Subject
                      TextFormField(
                        controller: _subjectController,
                        decoration: const InputDecoration(
                          labelText: 'Subject',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'Please enter subject';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Teacher Selection
                      DropdownButtonFormField<String>(
                        value: _selectedTeacherId,
                        decoration: const InputDecoration(
                          labelText: 'Select Teacher',
                          border: OutlineInputBorder(),
                        ),
                        items: _getMockTeachers().map((teacher) {
                          return DropdownMenuItem(
                            value: teacher['id'],
                            child: Text(teacher['name']!),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedTeacherId = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Please select a teacher';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Room
                      TextFormField(
                        controller: _roomController,
                        decoration: const InputDecoration(
                          labelText: 'Room',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'Please enter room';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Date Selection
                      InkWell(
                        onTap: _selectDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Date',
                            border: OutlineInputBorder(),
                          ),
                          child: Text(
                            _startDate != null
                                ? '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}'
                                : 'Select Date',
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Time Selection
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => _selectTime(true),
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Start Time',
                                  border: OutlineInputBorder(),
                                ),
                                child: Text(
                                  _startTime != null
                                      ? _startTime!.format(context)
                                      : 'Select Time',
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: InkWell(
                              onTap: () => _selectTime(false),
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'End Time',
                                  border: OutlineInputBorder(),
                                ),
                                child: Text(
                                  _endTime != null
                                      ? _endTime!.format(context)
                                      : 'Select Time',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Student Selection
                      InkWell(
                        onTap: _selectStudents,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Students',
                            border: OutlineInputBorder(),
                          ),
                          child: Text(
                            _selectedStudentIds.isEmpty
                                ? 'Select Students'
                                : '${_selectedStudentIds.length} students selected',
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description (Optional)',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _saveSchedule,
                    child: Text(widget.schedule == null ? 'Create' : 'Update'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Map<String, String>> _getMockTeachers() {
    return [
      {'id': 'teacher1', 'name': 'Dr. Smith'},
      {'id': 'teacher2', 'name': 'Prof. Johnson'},
      {'id': 'teacher3', 'name': 'Ms. Davis'},
    ];
  }


  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _startDate = date;
      });
    }
  }

  Future<void> _selectTime(bool isStartTime) async {
    final time = await showTimePicker(
      context: context,
      initialTime: isStartTime 
          ? (_startTime ?? TimeOfDay.now())
          : (_endTime ?? TimeOfDay.now()),
    );
    if (time != null) {
      setState(() {
        if (isStartTime) {
          _startTime = time;
        } else {
          _endTime = time;
        }
      });
    }
  }

  void _selectStudents() {
    showDialog(
      context: context,
      builder: (context) => _StudentSelectionDialog(
        selectedStudentIds: _selectedStudentIds,
        onSelectionChanged: (selectedIds) {
          setState(() {
            _selectedStudentIds = selectedIds;
          });
        },
      ),
    );
  }

  void _saveSchedule() {
    if (_formKey.currentState?.validate() ?? false) {
      if (_startDate == null || _startTime == null || _endTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select date and time')),
        );
        return;
      }

      if (_selectedStudentIds.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select at least one student')),
        );
        return;
      }

      // Create schedule logic here
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.schedule == null 
                ? 'Class schedule created successfully'
                : 'Class schedule updated successfully'
          ),
        ),
      );
    }
  }
}

class _StudentSelectionDialog extends StatefulWidget {
  final List<String> selectedStudentIds;
  final Function(List<String>) onSelectionChanged;

  const _StudentSelectionDialog({
    required this.selectedStudentIds,
    required this.onSelectionChanged,
  });

  @override
  State<_StudentSelectionDialog> createState() => _StudentSelectionDialogState();
}

class _StudentSelectionDialogState extends State<_StudentSelectionDialog> {
  late List<String> _tempSelectedIds;

  @override
  void initState() {
    super.initState();
    _tempSelectedIds = List.from(widget.selectedStudentIds);
  }

  @override
  Widget build(BuildContext context) {
    final students = [
      {'id': 'student1', 'name': 'John Doe', 'email': 'john@email.com'},
      {'id': 'student2', 'name': 'Jane Smith', 'email': 'jane@email.com'},
      {'id': 'student3', 'name': 'Mike Johnson', 'email': 'mike@email.com'},
      {'id': 'student4', 'name': 'Sarah Wilson', 'email': 'sarah@email.com'},
      {'id': 'student5', 'name': 'Tom Brown', 'email': 'tom@email.com'},
    ];

    return AlertDialog(
      title: const Text('Select Students'),
      content: SizedBox(
        width: double.maxFinite,
        height: 400,
        child: ListView.builder(
          itemCount: students.length,
          itemBuilder: (context, index) {
            final student = students[index];
            final isSelected = _tempSelectedIds.contains(student['id']);

            return CheckboxListTile(
              title: Text(student['name']!),
              subtitle: Text(student['email']!),
              value: isSelected,
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    _tempSelectedIds.add(student['id']!);
                  } else {
                    _tempSelectedIds.remove(student['id']);
                  }
                });
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onSelectionChanged(_tempSelectedIds);
            Navigator.pop(context);
          },
          child: const Text('Done'),
        ),
      ],
    );
  }
}

