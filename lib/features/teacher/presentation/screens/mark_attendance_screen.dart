import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../common/presentation/widgets/custom_app_bar.dart';
import '../../../auth/presentation/providers/auth_provider.dart';


class MarkAttendanceScreen extends ConsumerStatefulWidget {
  final String classId;
  final String className;

  const MarkAttendanceScreen({
    super.key,
    required this.classId,
    required this.className,
  });

  @override
  ConsumerState<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends ConsumerState<MarkAttendanceScreen> {
  final Map<String, bool> _attendance = {};
  bool _hasChanges = false;
  List<Map<String, dynamic>> _students = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStudentsFromFirebase();
  }

  Future<void> _loadStudentsFromFirebase() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Fetch students from Firebase
      final studentsSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'student')
          .get();

      final students = studentsSnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'name': data['name'] ?? 'Unknown',
          'email': data['email'] ?? '',
          'rollNo': data['rollNo'] ?? doc.id.substring(0, 6),
        };
      }).toList();

      // Check if attendance already exists for today
      final today = DateTime.now();
      final dateString = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      
      final attendanceSnapshot = await FirebaseFirestore.instance
          .collection('attendance')
          .where('classId', isEqualTo: widget.classId)
          .where('date', isEqualTo: dateString)
          .get();

      // Initialize attendance map
      for (var student in students) {
        if (attendanceSnapshot.docs.isNotEmpty) {
          // Load existing attendance
          final attendanceDoc = attendanceSnapshot.docs.first;
          final attendanceData = attendanceDoc.data()['students'] as Map<String, dynamic>? ?? {};
          _attendance[student['id']] = attendanceData[student['id']] ?? true;
        } else {
          // Default to present
          _attendance[student['id']] = true;
        }
      }

      setState(() {
        _students = students;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Mark Attendance',
        actions: [
          if (_hasChanges)
            TextButton(
              onPressed: () => _saveAttendance(authState.value?.uid ?? ''),
              child: const Text(
                'Save',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Error: $_error'),
                      ElevatedButton(
                        onPressed: _loadStudentsFromFirebase,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    _buildHeader(),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _students.length,
                        itemBuilder: (context, index) {
                          final student = _students[index];
                          return _buildStudentTile(student);
                        },
                      ),
                    ),
                  ],
                ),
      bottomNavigationBar: _buildBottomBar(authState.value?.uid ?? ''),
    );
  }

  Widget _buildHeader() {
    final presentCount = _attendance.values.where((present) => present).length;
    final totalCount = _students.length;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Date: ${DateTime.now().toString().split(' ')[0]}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Class: ${widget.className}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$presentCount/$totalCount Present',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStudentTile(Map<String, dynamic> student) {
    final isPresent = _attendance[student['id']] ?? true;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isPresent ? Colors.green : Colors.red,
          child: Text(
            student['rollNo'].toString().substring(0, 2).toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        title: Text(
          student['name'],
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text('Roll No: ${student['rollNo']}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAttendanceButton(
              'Present',
              isPresent,
              Colors.green,
              () => _updateAttendance(student['id'], true),
            ),
            const SizedBox(width: 8),
            _buildAttendanceButton(
              'Absent',
              !isPresent,
              Colors.red,
              () => _updateAttendance(student['id'], false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceButton(
    String label,
    bool isSelected,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : color,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(String teacherId) {
    final presentCount = _attendance.values.where((present) => present).length;
    final absentCount = _students.length - presentCount;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$presentCount',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const Text(
                  'Present',
                  style: TextStyle(fontSize: 12, color: Colors.green),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$absentCount',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                const Text(
                  'Absent',
                  style: TextStyle(fontSize: 12, color: Colors.red),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _isLoading ? null : () => _saveAttendance(teacherId),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save Attendance'),
            ),
          ),
        ],
      ),
    );
  }

  void _updateAttendance(String studentId, bool isPresent) {
    setState(() {
      _attendance[studentId] = isPresent;
      _hasChanges = true;
    });
  }

  Future<void> _saveAttendance(String teacherId) async {
    if (teacherId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Teacher ID not found'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Attendance'),
        content: const Text('Are you sure you want to save today\'s attendance?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              
              try {
                setState(() => _isLoading = true);
                
                final today = DateTime.now();
                final dateString = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
                
                // Prepare student attendance data
                final studentAttendanceList = _students.map((student) {
                  return {
                    'studentId': student['id'],
                    'studentName': student['name'],
                    'rollNo': student['rollNo'],
                    'isPresent': _attendance[student['id']] ?? true,
                  };
                }).toList();

                // Save to Firebase attendance collection
                final attendanceData = {
                  'classId': widget.classId,
                  'className': widget.className,
                  'teacherId': teacherId,
                  'date': dateString,
                  'timestamp': FieldValue.serverTimestamp(),
                  'students': Map.fromEntries(
                    _attendance.entries.map((e) => MapEntry(e.key, e.value))
                  ),
                  'studentDetails': studentAttendanceList,
                  'totalStudents': _students.length,
                  'presentCount': _attendance.values.where((present) => present).length,
                  'absentCount': _students.length - _attendance.values.where((present) => present).length,
                };

                // Check if attendance already exists for today
                final existingAttendance = await FirebaseFirestore.instance
                    .collection('attendance')
                    .where('classId', isEqualTo: widget.classId)
                    .where('date', isEqualTo: dateString)
                    .get();

                if (existingAttendance.docs.isNotEmpty) {
                  // Update existing attendance
                  await existingAttendance.docs.first.reference.update(attendanceData);
                } else {
                  // Create new attendance record
                  await FirebaseFirestore.instance
                      .collection('attendance')
                      .add(attendanceData);
                }

                setState(() {
                  _hasChanges = false;
                  _isLoading = false;
                });
                
                final presentCount = _attendance.values.where((present) => present).length;
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Attendance saved! $presentCount students present'),
                    backgroundColor: Colors.green,
                  ),
                );
                
                Navigator.pop(context);
              } catch (e) {
                setState(() => _isLoading = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to save: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

