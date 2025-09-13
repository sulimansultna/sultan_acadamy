import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/students_provider.dart';
import '../providers/attendance_provider.dart';

class StudentListCard extends ConsumerStatefulWidget {
  final String classId;
  final String className;

  const StudentListCard({
    super.key,
    required this.classId,
    required this.className,
  });

  @override
  ConsumerState<StudentListCard> createState() => _StudentListCardState();
}

class _StudentListCardState extends ConsumerState<StudentListCard> {
  final Map<String, bool> _attendance = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(studentsControllerProvider.notifier).loadStudents();
    });
  }

  @override
  Widget build(BuildContext context) {
    final studentsState = ref.watch(studentsControllerProvider);
    final attendanceState = ref.watch(attendanceControllerProvider);

    // Calculate attendance stats
    final totalStudents = studentsState.students.length;
    final presentCount = _attendance.values.where((present) => present).length;
    final absentCount = totalStudents - presentCount;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.people,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Students Overview',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                Text(
                  '$totalStudents Students',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatusItem(
                    context,
                    'Present',
                    presentCount.toString(),
                    Colors.green,
                  ),
                ),
                Expanded(
                  child: _buildStatusItem(
                    context,
                    'Absent',
                    absentCount.toString(),
                    Colors.red,
                  ),
                ),
                Expanded(
                  child: _buildStatusItem(
                    context,
                    'Total',
                    totalStudents.toString(),
                    Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            
            if (studentsState.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (studentsState.error != null)
              Center(child: Text('Error: ${studentsState.error}'))
            else
              ...studentsState.students.take(3).map((student) {
                // Initialize attendance if not set
                if (!_attendance.containsKey(student.id)) {
                  _attendance[student.id] = true; // Default to present
                }
                
                final isPresent = _attendance[student.id] ?? true;
                return _buildStudentItem(
                  context,
                  student.name,
                  isPresent ? 'Present' : 'Absent',
                  student.email,
                  isPresent ? Colors.green : Colors.red,
                  student.id,
                );
              }).toList(),
            
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/students-list');
                    },
                    child: const Text('View All Students'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: attendanceState.isLoading ? null : _saveAttendance,
                    child: attendanceState.isLoading
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save Attendance'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusItem(
    BuildContext context,
    String label,
    String count,
    Color color,
  ) {
    return Column(
      children: [
        Text(
          count,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
        ),
      ],
    );
  }

  Widget _buildStudentItem(
    BuildContext context,
    String name,
    String status,
    String email,
    Color statusColor,
    String studentId,
  ) {
    final isPresent = _attendance[studentId] ?? true;
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: statusColor.withOpacity(0.1),
            child: Text(
              name.split(' ').map((e) => e[0]).join(),
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                Text(
                  email,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => _updateAttendance(studentId, true),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isPresent ? Colors.green : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'P',
                    style: TextStyle(
                      color: isPresent ? Colors.white : Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: () => _updateAttendance(studentId, false),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: !isPresent ? Colors.red : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'A',
                    style: TextStyle(
                      color: !isPresent ? Colors.white : Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _updateAttendance(String studentId, bool isPresent) {
    setState(() {
      _attendance[studentId] = isPresent;
    });
  }

  Future<void> _saveAttendance() async {
    final studentsState = ref.read(studentsControllerProvider);
    final students = studentsState.students.map((student) => {
      'id': student.id,
      'name': student.name,
      'rollNo': student.id, // Using ID as rollNo for now
    }).toList();

    final success = await ref.read(attendanceControllerProvider.notifier).saveAttendance(
      classId: widget.classId,
      teacherId: 'current_teacher_id', // Get from auth provider
      attendanceData: _attendance,
      students: students,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Attendance saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}

