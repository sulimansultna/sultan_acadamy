import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../screens/mark_attendance_screen.dart';

class AttendanceManagementCard extends StatefulWidget {
  final String classId;
  final String className;

  const AttendanceManagementCard({
    super.key,
    this.classId = 'class_001',
    this.className = 'Mathematics',
  });

  @override
  State<AttendanceManagementCard> createState() => _AttendanceManagementCardState();
}

class _AttendanceManagementCardState extends State<AttendanceManagementCard> {
  int _presentCount = 0;
  int _totalCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTodayAttendance();
  }

  Future<void> _loadTodayAttendance() async {
    try {
      final today = DateTime.now();
      final dateString = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      
      final attendanceSnapshot = await FirebaseFirestore.instance
          .collection('attendance')
          .where('classId', isEqualTo: widget.classId)
          .where('date', isEqualTo: dateString)
          .get();

      if (attendanceSnapshot.docs.isNotEmpty) {
        final attendanceDoc = attendanceSnapshot.docs.first.data();
        final presentCount = attendanceDoc['presentCount'] ?? 0;
        final totalStudents = attendanceDoc['totalStudents'] ?? 0;
        
        setState(() {
          _presentCount = presentCount;
          _totalCount = totalStudents;
          _isLoading = false;
        });
      } else {
        setState(() {
          _presentCount = 0;
          _totalCount = 0;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _presentCount = 0;
        _totalCount = 0;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Attendance Management',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MarkAttendanceScreen(
                        classId: widget.classId,
                        className: widget.className,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.edit),
                label: const Text('Mark Attendance'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.blue[700],
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _isLoading
                        ? const Text(
                            'Loading attendance...',
                            style: TextStyle(fontSize: 14),
                          )
                        : Text(
                            _totalCount > 0
                                ? 'Today\'s attendance: $_presentCount/$_totalCount students present'
                                : 'No attendance marked today',
                            style: TextStyle(
                              color: Colors.blue[700],
                              fontSize: 14,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


