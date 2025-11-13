import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/comment_entity.dart';
import '../../data/datasources/supabase_remote_datasource.dart';
import '../../core/services/supabase_service.dart';
import '../blocs/auth_bloc.dart';
import '../blocs/auth_state.dart';

class TaskDetailPage extends StatefulWidget {
  final TaskEntity task;

  const TaskDetailPage({
    Key? key,
    required this.task,
  }) : super(key: key);

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _commentController;
  late TaskEntity _currentTask;
  List<CommentEntity> _comments = [];
  bool _isEditing = false;
  bool _isSaving = false;
  bool _isLoadingComments = false;

  @override
  void initState() {
    super.initState();
    _currentTask = widget.task;
    _titleController = TextEditingController(text: _currentTask.title);
    _descriptionController = TextEditingController(text: _currentTask.description);
    _commentController = TextEditingController();
    // Comments feature disabled - table not available
    // _loadComments();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    if (!mounted) return;
    setState(() => _isLoadingComments = true);
    try {
      final remoteDataSource = SupabaseRemoteDataSource(
        supabaseService: SupabaseService(),
      );
      final comments = await remoteDataSource.fetchComments(_currentTask.id);
      if (mounted) {
        setState(() => _comments = comments);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load comments: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingComments = false);
      }
    }
  }

  Future<void> _saveTask() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title cannot be empty')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final updatedTask = _currentTask.copyWith(
        title: _titleController.text,
        description: _descriptionController.text,
      );

      final remoteDataSource = SupabaseRemoteDataSource(
        supabaseService: SupabaseService(),
      );
      await remoteDataSource.updateTask(updatedTask);

      setState(() {
        _currentTask = updatedTask;
        _isEditing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task updated successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save task: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) {
      return;
    }

    try {
      String userId = 'unknown';
      String userName = 'Current User';
      
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        userId = authState.user.id;
        userName = authState.user.name;
      }

      final newComment = CommentEntity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        taskId: _currentTask.id,
        userId: userId,
        content: _commentController.text.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        userName: userName,
      );

      final remoteDataSource = SupabaseRemoteDataSource(
        supabaseService: SupabaseService(),
      );
      await remoteDataSource.createComment(newComment);

      _commentController.clear();
      if (mounted) {
        // await _loadComments();  // Comments feature disabled
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Comment added successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add comment: $e')),
        );
      }
    }
  }

  Future<void> _deleteComment(String commentId) async {
    try {
      final remoteDataSource = SupabaseRemoteDataSource(
        supabaseService: SupabaseService(),
      );
      await remoteDataSource.deleteComment(commentId);

      if (mounted) {
        // await _loadComments();  // Comments feature disabled
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Comment deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete comment: $e')),
        );
      }
    }
  }

  Future<void> _deleteTask() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final remoteDataSource = SupabaseRemoteDataSource(
        supabaseService: SupabaseService(),
      );
      await remoteDataSource.deleteTask(_currentTask.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task deleted')),
        );
        Navigator.pop(context, true); // Return true to refresh tasks list
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete task: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, _isEditing);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: _isEditing ? const Text('Edit Task') : const Text('Task Details'),
          elevation: 0,
          actions: [
            if (!_isEditing)
              PopupMenuButton<String>(
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: const Row(
                      children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Edit')],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: const Row(
                      children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text('Delete', style: TextStyle(color: Colors.red))],
                    ),
                  ),
                ],
                onSelected: (value) {
                  if (value == 'edit') {
                    setState(() => _isEditing = true);
                  } else if (value == 'delete') {
                    _deleteTask();
                  }
                },
              ),
            if (_isEditing)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: _isSaving
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : TextButton(
                          onPressed: _saveTask,
                          child: const Text('Save'),
                        ),
                ),
              ),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Task Header
              _buildTaskHeader(),
              const Divider(height: 32),

              // Task Details
              _buildTaskDetails(),
              const Divider(height: 32),

              // Comments Section (disabled - feature not available)
              // _buildCommentsSection(),
              // const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isEditing)
            TextField(
              controller: _titleController,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: 'Task title',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            )
          else
            Text(
              _currentTask.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildPriorityBadge(),
              const SizedBox(width: 8),
              _buildCategoryBadge(),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _currentTask = _currentTask.copyWith(
                      completed: !_currentTask.completed,
                    );
                  });
                  _saveTask();
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentTask.completed ? Colors.green : Colors.grey.withValues(alpha: 0.2),
                  ),
                  child: Icon(
                    _currentTask.completed ? Icons.check : Icons.check_box_outline_blank,
                    color: _currentTask.completed ? Colors.white : Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTaskDetails() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Description',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          if (_isEditing)
            TextField(
              controller: _descriptionController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Task description',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                contentPadding: const EdgeInsets.all(12),
              ),
            )
          else
            Text(
              _currentTask.description,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
          const SizedBox(height: 24),
          const Text(
            'Details',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _buildDetailRow('Due Date', _formatDate(_currentTask.dueDate)),
          _buildDetailRow('Assigned To', _currentTask.assignedTo ?? 'Unassigned'),
          _buildDetailRow('Status', _currentTask.completed ? 'Completed' : 'In Progress'),
          if (!_isEditing)
            _buildDetailRow('Created', _formatDate(_currentTask.createdAt)),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Comments',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          // Add Comment Input
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commentController,
                  maxLines: null,
                  decoration: InputDecoration(
                    hintText: 'Add a comment...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: _addComment,
                tooltip: 'Send comment',
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Comments List
          if (_isLoadingComments)
            const Center(child: CircularProgressIndicator())
          else if (_comments.isEmpty)
            Center(
              child: Text(
                'No comments yet',
                style: TextStyle(color: Colors.grey[500]),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _comments.length,
              itemBuilder: (context, index) {
                final comment = _comments[index];
                return _buildCommentCard(comment);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildCommentCard(CommentEntity comment) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  comment.userName,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                GestureDetector(
                  onTap: () => _deleteComment(comment.id),
                  child: Icon(Icons.close, size: 18, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              comment.content,
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              _formatDate(comment.createdAt),
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityBadge() {
    final priority = _currentTask.priority.clamp(0, 4);
    final colors = [Colors.grey, Colors.blue, Colors.orange, Colors.red, Colors.purple];
    final labels = ['Low', 'Medium', 'High', 'Urgent', 'Critical'];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colors[priority].withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        labels[priority],
        style: TextStyle(
          color: colors[priority],
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final taskDate = DateTime(date.year, date.month, date.day);

    if (taskDate == today) {
      return 'Today';
    } else if (taskDate == yesterday) {
      return 'Yesterday';
    } else if (taskDate.year == now.year) {
      return '${date.day} ${_getMonthName(date.month)}';
    } else {
      return '${date.day} ${_getMonthName(date.month)} ${date.year}';
    }
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  Widget _buildCategoryBadge() {
    // Map categories to icons and colors
    final categoryIcons = {
      'Design': Icons.palette,
      'Documentation': Icons.description,
      'General': Icons.check_circle,
      'Bug Fix': Icons.bug_report,
      'Feature': Icons.lightbulb,
      'Refactoring': Icons.build,
      'Testing': Icons.verified,
    };

    final categoryColors = {
      'Design': Colors.purple,
      'Documentation': Colors.cyan,
      'General': Colors.grey,
      'Bug Fix': Colors.red,
      'Feature': Colors.green,
      'Refactoring': Colors.orange,
      'Testing': Colors.indigo,
    };

    final icon = categoryIcons[_currentTask.category] ?? Icons.label;
    final color = categoryColors[_currentTask.category] ?? Colors.grey;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            _currentTask.category,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
