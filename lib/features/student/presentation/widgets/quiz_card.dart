import 'package:course_app/core/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../auth/data/auth_repository.dart';

class QuizCard extends ConsumerStatefulWidget {
  const QuizCard({super.key});

  @override
  ConsumerState<QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends ConsumerState<QuizCard> {
  List<Map<String, dynamic>> _availableQuizzes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAvailableQuizzes();
  }

  Future<void> _loadAvailableQuizzes() async {
    try {
      final user = ref.read(authRepositoryProvider).currentUser;
      if (user == null) return;

      // Get published quizzes
      final querySnapshot = await FirebaseFirestore.instance
          .collection('quizzes')
          .where('isPublished', isEqualTo: true)
          .orderBy('publishedAt', descending: true)
          .get();

      // Check which quizzes student hasn't taken yet
      final quizzes = <Map<String, dynamic>>[];
      
      for (final doc in querySnapshot.docs) {
        final quizData = doc.data();
        
        // Check if student has already taken this quiz
        final submissionQuery = await FirebaseFirestore.instance
            .collection('quiz_submissions')
            .where('quizId', isEqualTo: doc.id)
            .where('studentId', isEqualTo: user.uid)
            .get();

        if (submissionQuery.docs.isEmpty) {
          quizzes.add({
            'id': doc.id,
            'title': quizData['title'] ?? 'Untitled Quiz',
            'teacherName': quizData['teacherName'] ?? 'Unknown Teacher',
            'timeLimit': quizData['timeLimit'] ?? 30,
            'questions': quizData['questions'] ?? [],
            'publishedAt': quizData['publishedAt'],
          });
        }
      }

      setState(() {
        _availableQuizzes = quizzes;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading quizzes: $e');
      setState(() {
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
                  Icons.quiz,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Available Quizzes',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _availableQuizzes.isEmpty ? Colors.grey : Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_availableQuizzes.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_availableQuizzes.isEmpty)
              _buildEmptyState()
            else
              ..._availableQuizzes.take(3).map((quiz) => Column(
                children: [
                  _buildQuizItem(context, quiz),
                  if (quiz != _availableQuizzes.last) const Divider(),
                ],
              )),
            if (_availableQuizzes.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _showAllQuizzes(),
                  child: Text(_availableQuizzes.length == 1 
                      ? 'Take Quiz' 
                      : 'View All Quizzes (${_availableQuizzes.length})'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: 100,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.quiz_outlined,
              size: 48,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 8),
            Text(
              'No quizzes available',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizItem(BuildContext context, Map<String, dynamic> quiz) {
    final questionCount = (quiz['questions'] as List).length;
    final timeLimit = quiz['timeLimit'] ?? 30;
    
    return InkWell(
      onTap: () => _showQuizModal(context, quiz),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quiz['title'],
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'By ${quiz['teacherName']} • $questionCount questions • ${timeLimit}min',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }

  void _showQuizModal(BuildContext context, Map<String, dynamic> quiz) {
    final questionCount = (quiz['questions'] as List).length;
    final timeLimit = quiz['timeLimit'] ?? 30;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(quiz['title']),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Teacher: ${quiz['teacherName']}'),
            const SizedBox(height: 8),
            Text('• Duration: ${timeLimit} minutes'),
            Text('• Questions: $questionCount'),
            Text('• Passing score: 70%'),
            const SizedBox(height: 16),
            const Text(
              'Make sure you have a stable internet connection before starting.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _startQuiz(quiz);
            },
            child: const Text('Start Quiz'),
          ),
        ],
      ),
    );
  }

  void _startQuiz(Map<String, dynamic> quiz) {
    Navigator.pushNamed(
      context,
      AppRouter.takeQuiz,
      arguments: {'quiz': quiz},
    ).then((_) => _loadAvailableQuizzes()); // Refresh after quiz completion
  }

  void _showAllQuizzes() {
    // Navigate to all quizzes screen or show bottom sheet
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                'Available Quizzes',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: _availableQuizzes.length,
                  itemBuilder: (context, index) {
                    final quiz = _availableQuizzes[index];
                    return Card(
                      child: ListTile(
                        title: Text(quiz['title']),
                        subtitle: Text('By ${quiz['teacherName']} • ${(quiz['questions'] as List).length} questions'),
                        trailing: const Icon(Icons.arrow_forward),
                        onTap: () {
                          Navigator.pop(context);
                          _showQuizModal(context, quiz);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



