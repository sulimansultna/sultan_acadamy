import 'package:course_app/core/router/app_router.dart';
import 'package:course_app/features/auth/data/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../screens/create_quiz_screen.dart';

class QuizManagementCard extends ConsumerStatefulWidget {
  const QuizManagementCard({super.key});

  @override
  ConsumerState<QuizManagementCard> createState() => _QuizManagementCardState();
}

class _QuizManagementCardState extends ConsumerState<QuizManagementCard> {
  List<Map<String, dynamic>> _quizzes = [];
  bool _isLoading = true;
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _loadQuizzes();
  }

  Future<void> _loadQuizzes() async {
    try {
      final user = ref.read(authRepositoryProvider).currentUser;
      if (user == null) return;

      final querySnapshot = await FirebaseFirestore.instance
          .collection('quizzes')
          .where('teacherId', isEqualTo: user.uid)
          .orderBy('createdAt', descending: true)
          .get();

      setState(() {
        _quizzes = querySnapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'id': doc.id,
            'title': data['title'] ?? 'Untitled Quiz',
            'isPublished': data['isPublished'] ?? false,
            'questions': data['questions'] ?? [],
            'timeLimit': data['timeLimit'] ?? 0,
            'createdAt': data['createdAt'],
            'publishedAt': data['publishedAt'], // Add publishedAt field
            'teacherName': data['teacherName'] ?? 'Unknown Teacher',
          };
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading quizzes: $e');
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Failed to load quizzes. Please try again.');
    }
  }

  List<Map<String, dynamic>> get _filteredQuizzes {
    if (_selectedFilter == 'All') return _quizzes;
    return _quizzes.where((quiz) {
      if (_selectedFilter == 'Published') return quiz['isPublished'] == true;
      if (_selectedFilter == 'Draft') return quiz['isPublished'] == false;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Card(
      elevation: 4,
      shadowColor: colorScheme.shadow.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colorScheme.surface,
              colorScheme.surface.withOpacity(0.8),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(theme, colorScheme),
              const SizedBox(height: 20),
              _buildFilterChips(theme, colorScheme),
              const SizedBox(height: 16),
              _buildQuizContent(theme, colorScheme),
              const SizedBox(height: 20),
              _buildActionButtons(theme, colorScheme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, ColorScheme colorScheme) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.quiz_outlined,
            color: colorScheme.onPrimaryContainer,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quiz Management',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              Text(
                'Create and manage your quizzes',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${_quizzes.length}',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips(ThemeData theme, ColorScheme colorScheme) {
    final filters = ['All', 'Published', 'Draft'];
    
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected = _selectedFilter == filter;
          final count = filter == 'All' 
              ? _quizzes.length 
              : _quizzes.where((q) => 
                  filter == 'Published' ? q['isPublished'] : !q['isPublished']
                ).length;
          
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text('$filter ($count)'),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedFilter = filter);
              },
              backgroundColor: colorScheme.surface,
              selectedColor: colorScheme.primaryContainer,
              checkmarkColor: colorScheme.onPrimaryContainer,
              labelStyle: TextStyle(
                color: isSelected 
                    ? colorScheme.onPrimaryContainer 
                    : colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildQuizContent(ThemeData theme, ColorScheme colorScheme) {
    if (_isLoading) {
      return Container(
        height: 120,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: colorScheme.primary),
              const SizedBox(height: 12),
              Text(
                'Loading quizzes...',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_filteredQuizzes.isEmpty) {
      return Container(
        height: 120,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.quiz_outlined,
                size: 48,
                color: colorScheme.onSurface.withOpacity(0.3),
              ),
              const SizedBox(height: 12),
              Text(
                _selectedFilter == 'All' 
                    ? 'Create your first quiz to get started'
                    : 'No ${_selectedFilter.toLowerCase()} quizzes found',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.6),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: _filteredQuizzes.take(5).map((quiz) => 
        _buildQuizItem(quiz, theme, colorScheme)
      ).toList(),
    );
  }

  Widget _buildQuizItem(Map<String, dynamic> quiz, ThemeData theme, ColorScheme colorScheme) {
    final isPublished = quiz['isPublished'] == true;
    final questionCount = (quiz['questions'] as List).length;
    final timeLimit = quiz['timeLimit'] ?? 0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _showQuizDetails(quiz),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isPublished ? Colors.green : Colors.orange,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              quiz['title'] ?? 'Untitled Quiz',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isPublished 
                                  // ignore: deprecated_member_use
                                  ? Colors.green.withOpacity(0.1)
                                  // ignore: deprecated_member_use
                                  : Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              isPublished ? 'Published' : 'Draft',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isPublished ? Colors.green.shade700 : Colors.orange.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.help_outline,
                            size: 16,
                            color: colorScheme.onSurface.withOpacity(0.6),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$questionCount questions',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface.withOpacity(0.7),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Icon(
                            Icons.timer_outlined,
                            size: 16,
                            color: colorScheme.onSurface.withOpacity(0.6),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${timeLimit}min',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert,
                    color: colorScheme.onSurface.withOpacity(0.7),
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18, color: colorScheme.primary),
                          const SizedBox(width: 12),
                          const Text('Edit Quiz'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'results',
                      child: Row(
                        children: [
                          Icon(Icons.analytics_outlined, size: 18, color: Colors.blue),
                          const SizedBox(width: 12),
                          const Text('View Results'),
                        ],
                      ),
                    ),
                    if (isPublished)
                      PopupMenuItem(
                        value: 'close',
                        child: Row(
                          children: [
                            Icon(Icons.visibility_off_outlined, size: 18, color: Colors.orange),
                            const SizedBox(width: 12),
                            const Text('Unpublish'),
                          ],
                        ),
                      )
                    else
                      PopupMenuItem(
                        value: 'publish',
                        child: Row(
                          children: [
                            Icon(Icons.publish_outlined, size: 18, color: Colors.green),
                            const SizedBox(width: 12),
                            const Text('Publish'),
                          ],
                        ),
                      ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, size: 18, color: Colors.red),
                          const SizedBox(width: 12),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) => _handleQuizAction(value, quiz['id']),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(ThemeData theme, ColorScheme colorScheme) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: () => _navigateToCreateQuiz(),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create Quiz'),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _quizzes.isEmpty ? null : () => _showAllQuizzes(),
            icon: const Icon(Icons.list_rounded),
            label: const Text('View All'),
            style: OutlinedButton.styleFrom(
              foregroundColor: colorScheme.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide(color: colorScheme.outline),
            ),
          ),
        ),
      ],
    );
  }

  void _navigateToCreateQuiz() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CreateQuizScreen()),
    ).then((_) => _loadQuizzes());
  }

  void _showAllQuizzes() {
    // Navigate to all quizzes screen
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('All quizzes view coming soon!'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  void _showQuizDetails(Map<String, dynamic> quiz) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        builder: (context, scrollController) => _buildQuizDetailsSheet(
          quiz, scrollController, Theme.of(context), Theme.of(context).colorScheme
        ),
      ),
    );
  }

  Widget _buildQuizDetailsSheet(
    Map<String, dynamic> quiz, 
    ScrollController scrollController,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    final questions = quiz['questions'] as List;
    final isPublished = quiz['isPublished'] == true;
    
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: colorScheme.outline.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView(
              controller: scrollController,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        quiz['title'] ?? 'Untitled Quiz',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isPublished 
                            ? Colors.green.withOpacity(0.1)
                            : Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        isPublished ? 'Published' : 'Draft',
                        style: TextStyle(
                          color: isPublished ? Colors.green.shade700 : Colors.orange.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _buildInfoCard('Questions', '${questions.length}', Icons.help_outline, colorScheme),
                    const SizedBox(width: 12),
                    _buildInfoCard('Time Limit', '${quiz['timeLimit']}min', Icons.timer_outlined, colorScheme),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Questions Preview',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...questions.take(3).map((q) => _buildQuestionPreview(q, theme, colorScheme)),
                if (questions.length > 3)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      '... and ${questions.length - 3} more questions',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.7),
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon, ColorScheme colorScheme) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorScheme.surfaceVariant.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionPreview(Map<String, dynamic> question, ThemeData theme, ColorScheme colorScheme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceVariant.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question['questionText'] ?? '',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(question['options'] as List).length} options',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  void _handleQuizAction(String action, String quizId) async {
    final quiz = _quizzes.firstWhere((q) => q['id'] == quizId);
    
    switch (action) {
      case 'edit':
        _showInfoSnackBar('Edit functionality coming soon!');
        break;
      case 'results':
        Navigator.pushNamed(
          context,
          AppRouter.quizResults,
          arguments: {
            'quizId': quizId,
            'quizTitle': quiz['title'] ?? 'Quiz Results',
          },
        );
        break;
      case 'close':
        await _toggleQuizStatus(quizId, false);
        break;
      case 'publish':
        await _toggleQuizStatus(quizId, true);
        break;
      case 'delete':
        await _deleteQuiz(quizId);
        break;
    }
  }

  Future<void> _toggleQuizStatus(String quizId, bool isPublished) async {
    try {
      final updateData = <String, dynamic>{
        'isPublished': isPublished,
      };
      
      // Add publishedAt timestamp when publishing
      if (isPublished) {
        updateData['publishedAt'] = DateTime.now().toIso8601String();
      }
      
      await FirebaseFirestore.instance
          .collection('quizzes')
          .doc(quizId)
          .update(updateData);
      
      _loadQuizzes(); // Refresh the list
      
      _showSuccessSnackBar(
        isPublished ? 'Quiz published successfully!' : 'Quiz unpublished successfully!'
      );
    } catch (e) {
      _showErrorSnackBar('Failed to update quiz status. Please try again.');
    }
  }

  Future<void> _deleteQuiz(String quizId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            const SizedBox(width: 12),
            const Text('Delete Quiz'),
          ],
        ),
        content: const Text(
          'Are you sure you want to delete this quiz? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('quizzes')
            .doc(quizId)
            .delete();
        _loadQuizzes();
        _showSuccessSnackBar('Quiz deleted successfully!');
      } catch (e) {
        _showErrorSnackBar('Failed to delete quiz. Please try again.');
      }
    }
  }

  void _showSuccessSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  void _showInfoSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.info, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: Theme.of(context).colorScheme.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }
}






