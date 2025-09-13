import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../common/presentation/widgets/custom_app_bar.dart';
import '../providers/students_provider.dart';
import '../providers/attendance_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class StudentsListScreen extends ConsumerStatefulWidget {
  const StudentsListScreen({super.key});

  @override
  ConsumerState<StudentsListScreen> createState() => _StudentsListScreenState();
}

class _StudentsListScreenState extends ConsumerState<StudentsListScreen> {
  final Map<String, bool> _attendance = {};
  String _searchQuery = '';
  String _filterStatus = 'All'; // All, Present, Absent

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
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'All Students',
        actions: [
          TextButton(
            onPressed: () => _showFilterDialog(),
            child: const Icon(Icons.filter_list),
          ),
          TextButton(
            onPressed: () => ref.read(studentsControllerProvider.notifier).refreshStudents(),
            child: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildHeader(studentsState),
          _buildSearchBar(),
          _buildFilterChips(),
          Expanded(
            child: _buildStudentsList(studentsState, attendanceState),
          ),
          _buildBottomActions(authState.value?.uid ?? ''),
        ],
      ),
    );
  }

  Widget _buildHeader(StudentsState studentsState) {
    final totalStudents = studentsState.students.length;
    final presentCount = _attendance.values.where((present) => present).length;
    final absentCount = totalStudents - presentCount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem('Total', totalStudents.toString(), Colors.white),
          ),
          Expanded(
            child: _buildStatItem('Present', presentCount.toString(), Colors.green.shade300),
          ),
          Expanded(
            child: _buildStatItem('Absent', absentCount.toString(), Colors.red.shade300),
          ),
          Expanded(
            child: _buildStatItem(
              'Rate',
              '${totalStudents > 0 ? ((presentCount / totalStudents) * 100).toInt() : 0}%',
              Colors.orange.shade300,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: 'Search students...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          fillColor: Colors.grey[100],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildFilterChip('All'),
          const SizedBox(width: 8),
          _buildFilterChip('Present'),
          const SizedBox(width: 8),
          _buildFilterChip('Absent'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String filter) {
    final isSelected = _filterStatus == filter;
    return FilterChip(
      label: Text(filter),
      selected: isSelected,
      onSelected: (selected) => setState(() => _filterStatus = filter),
      selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
    );
  }

  Widget _buildStudentsList(StudentsState studentsState, AttendanceState attendanceState) {
    if (studentsState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (studentsState.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text('Error: ${studentsState.error}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.read(studentsControllerProvider.notifier).loadStudents(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final filteredStudents = _getFilteredStudents(studentsState.students);

    if (filteredStudents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty ? 'No students found' : 'No students enrolled',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredStudents.length,
      itemBuilder: (context, index) {
        final student = filteredStudents[index];
        return _buildStudentCard(student);
      },
    );
  }

  List<dynamic> _getFilteredStudents(List<dynamic> students) {
    var filtered = students.where((student) {
      final name = student.name.toLowerCase();
      final email = student.email.toLowerCase();
      final matchesSearch = _searchQuery.isEmpty ||
          name.contains(_searchQuery.toLowerCase()) ||
          email.contains(_searchQuery.toLowerCase());

      if (!matchesSearch) return false;

      if (_filterStatus == 'All') return true;
      
      final isPresent = _attendance[student.id] ?? false;
      return _filterStatus == 'Present' ? isPresent : !isPresent;
    }).toList();

    return filtered;
  }

  Widget _buildStudentCard(dynamic student) {
    // Initialize attendance if not set
    if (!_attendance.containsKey(student.id)) {
      _attendance[student.id] = false; // Default to absent
    }

    final isPresent = _attendance[student.id] ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: isPresent ? Colors.green.shade100 : Colors.red.shade100,
              child: Text(
                student.name.split(' ').map((e) => e[0]).join().toUpperCase(),
                style: TextStyle(
                  color: isPresent ? Colors.green.shade700 : Colors.red.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    student.email,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Student',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildAttendanceToggle(
                  'P',
                  isPresent,
                  Colors.green,
                  () => _updateAttendance(student.id, true),
                ),
                const SizedBox(width: 8),
                _buildAttendanceToggle(
                  'A',
                  !isPresent,
                  Colors.red,
                  () => _updateAttendance(student.id, false),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceToggle(String label, bool isSelected, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActions(String teacherId) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _markAllPresent,
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Mark All Present'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _markAllAbsent,
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Mark All Absent'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _saveAttendance(teacherId),
              icon: const Icon(Icons.save),
              label: const Text('Save'),
            ),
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

  void _markAllPresent() {
    final studentsState = ref.read(studentsControllerProvider);
    setState(() {
      for (final student in studentsState.students) {
        _attendance[student.id] = true;
      }
    });
  }

  void _markAllAbsent() {
    final studentsState = ref.read(studentsControllerProvider);
    setState(() {
      for (final student in studentsState.students) {
        _attendance[student.id] = false;
      }
    });
  }

  Future<void> _saveAttendance(String teacherId) async {
    final studentsState = ref.read(studentsControllerProvider);
    final students = studentsState.students.map((student) => {
      'id': student.id,
      'name': student.name,
      'rollNo': student.id,
    }).toList();

    final success = await ref.read(attendanceControllerProvider.notifier).saveAttendance(
      classId: 'class_001', // Replace with actual class ID
      teacherId: teacherId,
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

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Students'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('All Students'),
              value: 'All',
              groupValue: _filterStatus,
              onChanged: (value) {
                setState(() => _filterStatus = value!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Present Only'),
              value: 'Present',
              groupValue: _filterStatus,
              onChanged: (value) {
                setState(() => _filterStatus = value!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Absent Only'),
              value: 'Absent',
              groupValue: _filterStatus,
              onChanged: (value) {
                setState(() => _filterStatus = value!);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
