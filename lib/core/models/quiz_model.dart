class QuizModel {
  final String id;
  final String title;
  final String teacherId;
  final String teacherName;
  final List<Map<String, dynamic>> questions;
  final int timeLimit;
  final bool isPublished;
  final DateTime createdAt;
  final DateTime? publishedAt;

  QuizModel({
    required this.id,
    required this.title,
    required this.teacherId,
    required this.teacherName,
    required this.questions,
    required this.timeLimit,
    required this.isPublished,
    required this.createdAt,
    this.publishedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'questions': questions,
      'timeLimit': timeLimit,
      'isPublished': isPublished,
      'createdAt': createdAt.toIso8601String(),
      'publishedAt': publishedAt?.toIso8601String(),
    };
  }

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    return QuizModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      teacherId: json['teacherId'] ?? '',
      teacherName: json['teacherName'] ?? '',
      questions: (json['questions'] as List?)
          ?.cast<Map<String, dynamic>>() ?? [],
      timeLimit: json['timeLimit'] ?? 0,
      isPublished: json['isPublished'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      publishedAt: json['publishedAt'] != null 
          ? DateTime.parse(json['publishedAt']) 
          : null,
    );
  }
}
