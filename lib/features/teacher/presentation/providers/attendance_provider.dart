import 'package:flutter_riverpod/flutter_riverpod.dart';

class AttendanceState {
  final bool isLoading;
  final String? error;
  final List<Map<String, String>> students;
  final TodayAttendance? todayAttendance;

  AttendanceState({
    this.isLoading = false,
    this.error,
    this.students = const [],
    this.todayAttendance,
  });

  AttendanceState copyWith({
    bool? isLoading,
    String? error,
    List<Map<String, String>>? students,
    TodayAttendance? todayAttendance,
  }) {
    return AttendanceState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      students: students ?? this.students,
      todayAttendance: todayAttendance ?? this.todayAttendance,
    );
  }
}

class TodayAttendance {
  final List<StudentAttendance> studentAttendances;

  TodayAttendance({required this.studentAttendances});
}

class StudentAttendance {
  final String studentId;
  final String studentName;
  final String rollNo;
  final bool isPresent;

  StudentAttendance({
    required this.studentId,
    required this.studentName,
    required this.rollNo,
    required this.isPresent,
  });
}

class AttendanceController extends StateNotifier<AttendanceState> {
  AttendanceController() : super(AttendanceState());

  Future<void> loadStudents(String classId) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      // TODO: Replace with actual API call
      await Future.delayed(const Duration(seconds: 1));
      
      final mockStudents = [
        {'id': '1', 'name': 'John Doe', 'rollNo': '001'},
        {'id': '2', 'name': 'Jane Smith', 'rollNo': '002'},
        {'id': '3', 'name': 'Mike Johnson', 'rollNo': '003'},
      ];
      
      state = state.copyWith(
        isLoading: false,
        students: mockStudents,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<bool> saveAttendance({
    required String classId,
    required String teacherId,
    required Map<String, bool> attendanceData,
    required List<Map<String, String>> students,
  }) async {
    state = state.copyWith(isLoading: true);
    
    try {
      // TODO: Replace with actual API call
      await Future.delayed(const Duration(seconds: 1));
      
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }
}

final attendanceControllerProvider = StateNotifierProvider<AttendanceController, AttendanceState>(
  (ref) => AttendanceController(),
);