import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../common/presentation/widgets/custom_app_bar.dart';

class StudentOverviewScreen extends ConsumerStatefulWidget {
  final String classId;
  final String className;

  const StudentOverviewScreen({
    super.key,
    required this.classId,
    required this.className,
  });

  @override
  ConsumerState<StudentOverviewScreen> createState() => _StudentOverviewScreenState();
}

class _StudentOverviewScreenState extends ConsumerState<StudentOverviewScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, bool> _todayAttendance = {};
  List<Map<String, dynamic>> _students = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadTodayAttendance();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadTodayAttendance() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final today = DateTime.now();
      final dateString = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      
      // Get today's attendance record
      final attendanceSnapshot = await FirebaseFirestore.instance
          .collection('attendance')
          .where('classId', isEqualTo: widget.classId)
          .where('date', isEqualTo: dateString)
          .get();

      if (attendanceSnapshot.docs.isNotEmpty) {
        final attendanceDoc = attendanceSnapshot.docs.first.data();
        final studentDetails = List<Map<String, dynamic>>.from(attendanceDoc['studentDetails'] ?? []);
        final attendanceData = Map<String, bool>.from(attendanceDoc['students'] ?? {});
        
        setState(() {
          _students = studentDetails;
          _todayAttendance = attendanceData;
          _isLoading = false;
        });
      } else {
        // No attendance record for today
        setState(() {
          _students = [];
          _todayAttendance = {};
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Student Overview',
        actions: [
          IconButton(
            onPressed: _loadTodayAttendance,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildClassHeader(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTodayView(),
                _buildWeeklyView(),
                _buildMonthlyView(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassHeader() {
    final totalStudents = _students.length;
    final presentCount = _todayAttendance.values.where((present) => present).length;
    final absentCount = totalStudents - presentCount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Theme.of(context).primaryColor, Theme.of(context).primaryColor.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.className,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Date: ${DateTime.now().toString().split(' ')[0]}',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatItem('Total', totalStudents.toString(), Colors.white),
              _buildStatItem('Present', presentCount.toString(), Colors.green.shade300),
              _buildStatItem('Absent', absentCount.toString(), Colors.red.shade300),
              _buildStatItem('Rate', '${totalStudents > 0 ? ((presentCount / totalStudents) * 100).toInt() : 0}%', Colors.orange.shade300),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: color.withOpacity(0.8),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: Theme.of(context).primaryColor,
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.grey[600],
        tabs: const [
          Tab(text: 'Today'),
          Tab(text: 'Weekly'),
          Tab(text: 'Monthly'),
        ],
      ),
    );
  }

  Widget _buildTodayView() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text('Error: $_error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadTodayAttendance,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_students.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'No attendance record found for today',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Attendance has not been marked yet',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _students.length,
      itemBuilder: (context, index) {
        final student = _students[index];
        return _buildStudentCard(student);
      },
    );
  }

  Widget _buildStudentCard(Map<String, dynamic> student) {
    final isPresent = _todayAttendance[student['studentId']] ?? false;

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
                student['rollNo'].toString().substring(0, 2).toUpperCase(),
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
                    student['studentName'] ?? 'Unknown',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Roll No: ${student['rollNo']}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isPresent ? Colors.green : Colors.red,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                isPresent ? 'Present' : 'Absent',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyView() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _getWeeklyAttendance(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final weeklyData = snapshot.data ?? [];
        
        if (weeklyData.isEmpty) {
          return const Center(
            child: Text('No weekly attendance data available'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: weeklyData.length,
          itemBuilder: (context, index) {
            final studentData = weeklyData[index];
            final presentDays = studentData['presentDays'] as int;
            final totalDays = studentData['totalDays'] as int;
            final percentage = totalDays > 0 ? (presentDays / totalDays) : 0.0;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      studentData['studentName'],
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('Roll No: ${studentData['rollNo']}'),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('This Week: $presentDays/$totalDays days'),
                        Text(
                          '${(percentage * 100).toInt()}%',
                          style: TextStyle(
                            color: percentage >= 0.8 ? Colors.green : Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: percentage,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        percentage >= 0.8 ? Colors.green : Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMonthlyView() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _getMonthlyAttendance(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final monthlyData = snapshot.data ?? [];
        
        if (monthlyData.isEmpty) {
          return const Center(
            child: Text('No monthly attendance data available'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: monthlyData.length,
          itemBuilder: (context, index) {
            final studentData = monthlyData[index];
            final presentDays = studentData['presentDays'] as int;
            final totalDays = studentData['totalDays'] as int;
            final percentage = totalDays > 0 ? (presentDays / totalDays) : 0.0;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      studentData['studentName'],
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('Roll No: ${studentData['rollNo']}'),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('This Month: $presentDays/$totalDays days'),
                        Text(
                          '${(percentage * 100).toInt()}%',
                          style: TextStyle(
                            color: percentage >= 0.85 ? Colors.green : Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: percentage,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        percentage >= 0.85 ? Colors.green : Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> _getWeeklyAttendance() async {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    final attendanceSnapshot = await FirebaseFirestore.instance
        .collection('attendance')
        .where('classId', isEqualTo: widget.classId)
        .where('date', isGreaterThanOrEqualTo: _formatDate(startOfWeek))
        .where('date', isLessThanOrEqualTo: _formatDate(endOfWeek))
        .get();

    return _calculateAttendanceStats(attendanceSnapshot.docs);
  }

  Future<List<Map<String, dynamic>>> _getMonthlyAttendance() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    final attendanceSnapshot = await FirebaseFirestore.instance
        .collection('attendance')
        .where('classId', isEqualTo: widget.classId)
        .where('date', isGreaterThanOrEqualTo: _formatDate(startOfMonth))
        .where('date', isLessThanOrEqualTo: _formatDate(endOfMonth))
        .get();

    return _calculateAttendanceStats(attendanceSnapshot.docs);
  }

  List<Map<String, dynamic>> _calculateAttendanceStats(List<QueryDocumentSnapshot> docs) {
    final Map<String, Map<String, dynamic>> studentStats = {};

    for (final doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final studentDetails = List<Map<String, dynamic>>.from(data['studentDetails'] ?? []);

      for (final student in studentDetails) {
        final studentId = student['studentId'];
        final studentName = student['studentName'];
        final rollNo = student['rollNo'];
        final isPresent = student['isPresent'] as bool;

        if (!studentStats.containsKey(studentId)) {
          studentStats[studentId] = {
            'studentName': studentName,
            'rollNo': rollNo,
            'presentDays': 0,
            'totalDays': 0,
          };
        }

        studentStats[studentId]!['totalDays']++;
        if (isPresent) {
          studentStats[studentId]!['presentDays']++;
        }
      }
    }

    return studentStats.values.toList();
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}


