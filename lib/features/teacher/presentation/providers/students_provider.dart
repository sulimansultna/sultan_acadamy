import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/user_model.dart';

class StudentsState {
  final bool isLoading;
  final String? error;
  final List<UserModel> students;

  StudentsState({
    this.isLoading = false,
    this.error,
    this.students = const [],
  });

  StudentsState copyWith({
    bool? isLoading,
    String? error,
    List<UserModel>? students,
  }) {
    return StudentsState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      students: students ?? this.students,
    );
  }
}

class StudentsController extends StateNotifier<StudentsState> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  StudentsController() : super(StudentsState());

  Future<void> loadStudents() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'student')
          .get();

      final students = querySnapshot.docs
          .map((doc) => UserModel.fromJson(doc.data()))
          .toList();

      state = state.copyWith(
        isLoading: false,
        students: students,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> refreshStudents() async {
    await loadStudents();
  }
}

final studentsControllerProvider = StateNotifierProvider<StudentsController, StudentsState>(
  (ref) => StudentsController(),
);