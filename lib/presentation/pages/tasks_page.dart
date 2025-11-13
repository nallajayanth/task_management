import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/auth_bloc.dart';
import '../blocs/auth_event.dart';
import '../blocs/auth_state.dart';
import '../../domain/entities/task_entity.dart';
import '../../data/datasources/supabase_remote_datasource.dart';
import '../../core/services/supabase_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/task_completion_service.dart';
import 'task_detail_page.dart';
import 'biometric_settings_page.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({Key? key}) : super(key: key);

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  String _selectedFilter = 'All';
  final TextEditingController _searchController = TextEditingController();
  final int _itemsPerPage = 10;
  int _displayedItems = 10;
  
  // Supabase service for data access
  late SupabaseRemoteDataSource _datasource;
  List<TaskEntity> _allTasks = [];
  bool _isLoading = true;

  // Team members with online status
  final List<Map<String, dynamic>> _teamMembers = [
    {'name': 'You', 'isOnline': true, 'color': Colors.blue},
    {'name': 'John Doe', 'isOnline': true, 'color': Colors.purple},
    {'name': 'Jane Smith', 'isOnline': false, 'color': Colors.orange},
    {'name': 'Mike Johnson', 'isOnline': true, 'color': Colors.green},
    {'name': 'Sarah Davis', 'isOnline': false, 'color': Colors.red},
  ];

  late TaskCompletionService _completionService;

  @override
  void initState() {
    super.initState();
    // Initialize Supabase datasource
    _datasource = SupabaseRemoteDataSource(supabaseService: SupabaseService());
    _completionService = TaskCompletionService();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      print('📡 [TasksPage] Starting to fetch tasks from Supabase...');
      final tasks = await _datasource.fetchTasks();
      print('✅ [TasksPage] Successfully fetched ${tasks.length} tasks from Supabase');
      
      // Apply completion status from local storage
      final tasksWithCompletion = tasks.map((task) {
        final isCompleted = _completionService.isTaskCompleted(task.id);
        return task.copyWith(completed: isCompleted);
      }).toList();
      
      setState(() {
        _allTasks = tasksWithCompletion;
        _displayedItems = _itemsPerPage.clamp(0, _allTasks.length);
        _isLoading = false;
      });
      
      if (tasks.isEmpty) {
        print('⚠️  [TasksPage] No tasks found in Supabase database');
      }
    } catch (e) {
      print('❌ [TasksPage] ERROR loading tasks: $e');
      setState(() {
        _isLoading = false;
        _allTasks = []; // Empty list, no fallback data
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading tasks: $e'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  List<TaskEntity> get _filteredTasks {
    var filtered = _allTasks;
    
    // Filter by status
    if (_selectedFilter == 'Active') {
      filtered = filtered.where((t) => !t.completed).toList();
    } else if (_selectedFilter == 'Completed') {
      filtered = filtered.where((t) => t.completed).toList();
    } else if (_selectedFilter == 'High Priority') {
      filtered = filtered.where((t) => t.priority >= 4).toList();
    }
    
    // Filter by search
    if (_searchController.text.isNotEmpty) {
      filtered = filtered



          .where((t) => t.title.toLowerCase().contains(
              _searchController.text.toLowerCase()))
          .toList();
    }
    
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile',
            onPressed: () {
              _showProfileDialog();
            },
          ),
          PopupMenuButton<String>(
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'settings',
                child: const Row(
                  children: [
                    Icon(Icons.settings, size: 20),
                    SizedBox(width: 8),
                    Text('Settings'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'profile',
                child: const Row(
                  children: [
                    Icon(Icons.person, size: 20),
                    SizedBox(width: 8),
                    Text('Profile'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'logout',
                child: const Row(
                  children: [
                    Icon(Icons.logout, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Logout', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
            onSelected: (String value) {
              if (value == 'logout') {
                context.read<AuthBloc>().add(const AuthLogoutRequested());
              } else if (value == 'settings') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BiometricSettingsPage(),
                  ),
                );
              } else if (value == 'profile') {
                _showProfileDialog();
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) {
                      setState(() {});
                    },
                    decoration: InputDecoration(
                      hintText: 'Search tasks...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.tune),
                  tooltip: 'Filter',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Advanced filters coming soon')),
                    );
                  },
                ),
              ],
            ),
          ),

          // Team member online status
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 60,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: _buildTeamMembersList(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.group, color: Colors.white),
                    tooltip: 'View all team members',
                    onPressed: _showTeamMembersModal,
                  ),
                ),
              ],
            ),
          ),

          // Status filter chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildStatusChip('All', _selectedFilter == 'All'),
                  const SizedBox(width: 8),
                  _buildStatusChip('Active', _selectedFilter == 'Active'),
                  const SizedBox(width: 8),
                  _buildStatusChip('Completed', _selectedFilter == 'Completed'),
                  const SizedBox(width: 8),
                  _buildStatusChip('High Priority', _selectedFilter == 'High Priority'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Task count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${_filteredTasks.length} ${_selectedFilter.toLowerCase()} task${_filteredTasks.length != 1 ? 's' : ''}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Tasks list with pull-to-refresh
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Loading tasks from Supabase...'),
                      ],
                    ),
                  )
                : _filteredTasks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.task_alt,
                          size: 64,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No tasks found',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.grey,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Create a new task to get started',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey,
                              ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _refreshTasks,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      itemCount: _displayedItems >= _filteredTasks.length 
                          ? _filteredTasks.length + 1  // All loaded, show end message
                          : _displayedItems + 1,        // Show loader
                      itemBuilder: (context, index) {
                        // Calculate actual displayed items count
                        int actualDisplayed = _displayedItems.clamp(0, _filteredTasks.length);
                        
                        // Show loading indicator or end message at the end
                        if (index == actualDisplayed) {
                          if (actualDisplayed < _filteredTasks.length) {
                            return Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Center(
                                child: Column(
                                  children: [
                                    const SizedBox(
                                      width: 30,
                                      height: 30,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Load more',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          } else {
                            return Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Center(
                                child: Text(
                                  'All tasks loaded',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Colors.grey,
                                      ),
                                ),
                              ),
                            );
                          }
                        }
                        
                        // Load more when scrolling near the end
                        if (index == actualDisplayed - 2 && actualDisplayed < _filteredTasks.length) {
                          Future.microtask(() {
                            setState(() {
                              _displayedItems = (_displayedItems + _itemsPerPage).clamp(0, _filteredTasks.length);
                            });
                          });
                        }
                        
                        return _buildTaskCard(_filteredTasks[index], index);
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6366F1),
        tooltip: 'Add new task',
        onPressed: () {
          _showCreateTaskDialog();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStatusChip(String label, bool isSelected) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      backgroundColor: Colors.grey[200],
      selectedColor: const Color(0xFF6366F1),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: FontWeight.w500,
      ),
      onSelected: (selected) {
        setState(() {
          _selectedFilter = label;
          _displayedItems = _itemsPerPage; // Reset pagination on filter change
        });
      },
    );
  }

  Widget _buildTaskCard(TaskEntity task, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      elevation: task.priority >= 4 ? 4 : 1, // Higher elevation for critical tasks
      child: InkWell(
        onTap: () {
          _showTaskDetails(task);
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Checkbox + Title + Priority Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: task.completed,
                    onChanged: (value) async {
                      try {
                        final isCompleted = value ?? false;
                        
                        // Update both Supabase and local completion service
                        final updatedTask = task.copyWith(completed: isCompleted);
                        await _datasource.updateTask(updatedTask);
                        
                        // Update local completion tracking
                        if (isCompleted) {
                          await _completionService.markTaskCompleted(task.id);
                        } else {
                          await _completionService.markTaskIncomplete(task.id);
                        }
                        
                        // Update UI
                        setState(() {
                          final index = _allTasks.indexWhere((t) => t.id == task.id);
                          if (index >= 0) {
                            _allTasks[index] = updatedTask;
                          }
                        });
                        
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isCompleted ? 'Task completed! ✓' : 'Task marked as incomplete',
                              ),
                              duration: const Duration(milliseconds: 1500),
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error updating task: $e')),
                          );
                        }
                      }
                    },
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                decoration: task.completed
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                fontWeight: FontWeight.w600,
                                color: task.completed ? Colors.grey : null,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          task.description,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  _buildPriorityBadge(task.priority),
                ],
              ),
              const SizedBox(height: 12),
              // Footer: Category + Due Date + Assignee
              Row(
                children: [
                  // Category Badge with icon
                  _buildCategoryBadge(task.category),
                  const SizedBox(width: 8),
                  const Spacer(),
                  if (task.dueDate != null)
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          _formatDate(task.dueDate!),
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  const SizedBox(width: 12),
                  if (task.assignedToUserId != null)
                    Tooltip(
                      message: task.assignedToUserId,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: const Color(0xFF6366F1),
                        child: Text(
                          (task.assignedToUserId?.isNotEmpty ?? false) 
                              ? task.assignedToUserId![0].toUpperCase() 
                              : '?',
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: const Row(
                          children: [
                            Icon(Icons.edit, size: 18),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: const Row(
                          children: [
                            Icon(Icons.delete, size: 18, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (String value) {
                      if (value == 'edit') {
                        _showCreateTaskDialog(task: task, index: index);
                      } else if (value == 'delete') {
                        _deleteTask(task, index);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityBadge(int priority) {
    final colors = [
      Colors.grey,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.red,
    ];
    final labels = ['', 'Low', 'Medium', 'High', 'Critical'];
    
    // Clamp priority to valid range (0-4)
    final validPriority = priority.clamp(0, 4);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors[validPriority].withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        labels[validPriority],
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: colors[validPriority],
        ),
      ),
    );
  }

  Widget _buildCategoryBadge(String category) {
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

    final icon = categoryIcons[category] ?? Icons.label;
    final color = categoryColors[category] ?? Colors.grey;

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
            category,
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

  String _formatDate(DateTime date) {
    final today = DateTime.now();
    final tomorrow = today.add(const Duration(days: 1));

    if (date.year == today.year &&
        date.month == today.month &&
        date.day == today.day) {
      return 'Today';
    } else if (date.year == tomorrow.year &&
        date.month == tomorrow.month &&
        date.day == tomorrow.day) {
      return 'Tomorrow';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _showProfileDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('User Profile'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Color(0xFF6366F1),
              child: Text(
                'U',
                style: TextStyle(fontSize: 32, color: Colors.white),
              ),
            ),
            SizedBox(height: 16),
            Text('Name: john@mail.com'),
            SizedBox(height: 8),
            Text('Status: Active'),
            SizedBox(height: 8),
            Text('Tasks Completed: 1'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showTeamMembersModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Team Members',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Team members list
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: _teamMembers.length,
                  itemBuilder: (context, index) {
                    final member = _teamMembers[index];
                    final name = member['name'] as String;
                    final isOnline = member['isOnline'] as bool;
                    final color = member['color'] as Color;
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            // Avatar
                            Stack(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: color.withValues(alpha: 0.3),
                                  child: Text(
                                    name[0].toUpperCase(),
                                    style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                // Status indicator
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    width: 14,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isOnline ? Colors.green : Colors.grey,
                                      border: Border.all(color: Colors.white, width: 2),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 16),
                            
                            // Member info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: isOnline ? Colors.green : Colors.grey,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        isOnline ? 'Online' : 'Offline',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isOnline ? Colors.green : Colors.grey,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            
                            // Action button
                            IconButton(
                              icon: const Icon(Icons.message_outlined),
                              tooltip: 'Send message',
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Message to $name coming soon'),
                                    duration: const Duration(milliseconds: 1500),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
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

  void _showTaskDetails(TaskEntity task) {
    // Navigate to full Task Detail Page
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailPage(task: task),
      ),
    ).then((result) {
      // Refresh if task was modified
      if (result == true) {
        _loadTasks();
      }
    });
  }

  Future<void> _deleteTask(TaskEntity task, int index) async {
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

    if (confirmed != true) return;

    try {
      await _datasource.deleteTask(task.id);
      
      if (mounted) {
        setState(() {
          _allTasks.removeAt(index);
        });
        await _loadTasks();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete task: $e')),
        );
      }
    }
  }

  void _showCreateTaskDialog({TaskEntity? task, int? index}) {
    final titleController = TextEditingController(text: task?.title ?? '');
    final descController = TextEditingController(text: task?.description ?? '');
    int selectedPriority = task?.priority ?? 3; // Default: Medium
    String selectedCategory = task?.category ?? 'General';
    DateTime? selectedDueDate = task?.dueDate;
    String selectedAssignee = task?.assignedToUserId ?? 'You';
    
    final categories = ['General', 'Design', 'Documentation', 'Bug Fix', 'Feature', 'Refactoring', 'Testing'];
    final priorities = [
      {'label': 'Low', 'value': 1},
      {'label': 'Medium', 'value': 2},
      {'label': 'High', 'value': 3},
      {'label': 'Urgent', 'value': 4},
      {'label': 'Critical', 'value': 5},
    ];
    final teamMembers = ['You', 'John Doe', 'Jane Smith', 'Mike Johnson', 'Sarah Davis'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(task == null ? 'Create Task' : 'Edit Task'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Task Title *',
                    border: OutlineInputBorder(),
                    hintText: 'Enter task name',
                  ),
                ),
                const SizedBox(height: 12),
                
                // Description
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                    hintText: 'Enter task details',
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                
                // Priority Dropdown
                const Text('Priority', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 6),
                DropdownButtonFormField<int>(
                  value: selectedPriority,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                  items: priorities.map((p) {
                    return DropdownMenuItem(
                      value: p['value'] as int,
                      child: Text(p['label'] as String),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedPriority = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                
                // Category Dropdown
                const Text('Category', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                  items: categories.map((cat) {
                    return DropdownMenuItem(
                      value: cat,
                      child: Text(cat),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedCategory = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                
                // Due Date Picker
                const Text('Due Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDueDate ?? DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (picked != null) {
                            setState(() => selectedDueDate = picked);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  selectedDueDate != null
                                      ? '${selectedDueDate!.day}/${selectedDueDate!.month}/${selectedDueDate!.year}'
                                      : 'Select date',
                                  style: TextStyle(
                                    color: selectedDueDate != null ? Colors.black : Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (selectedDueDate != null)
                      IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () => setState(() => selectedDueDate = null),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Assignee Dropdown
                const Text('Assign To', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: selectedAssignee,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                  items: teamMembers.map((member) {
                    return DropdownMenuItem(
                      value: member,
                      child: Text(member),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedAssignee = value);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Task title is required')),
                  );
                  return;
                }

                try {
                  final authState = context.read<AuthBloc>().state;
                  final userId = (authState is AuthAuthenticated) 
                      ? authState.user.id 
                      : 'unknown';
                  
                  if (task == null) {
                    // Create new task
                    final newTask = TaskEntity(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      title: titleController.text,
                      description: descController.text,
                      priority: selectedPriority,
                      category: selectedCategory,
                      dueDate: selectedDueDate ?? DateTime.now().add(const Duration(days: 1)),
                      completed: false,
                      assignedToUserId: selectedAssignee,
                      createdBy: userId,
                      createdAt: DateTime.now(),
                      updatedAt: DateTime.now(),
                      order: _allTasks.length,
                      isSynced: true,
                    );

                    try {
                      await _datasource.createTask(newTask);
                      
                      // Schedule notification for due date
                      try {
                        if (newTask.dueDate != null) {
                          final taskId = int.tryParse(newTask.id) ?? 0;
                          await NotificationService().scheduleTaskNotification(
                            taskId: taskId,
                            taskTitle: newTask.title,
                            dueDate: newTask.dueDate!,
                          );
                        }
                      } catch (e) {
                        print('❌ Error scheduling notification: $e');
                      }
                      
                      await _loadTasks();
                      
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Task created!')),
                        );
                        Navigator.pop(context);
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error creating task: $e')),
                        );
                      }
                    }
                  } else {
                    // Update existing task
                    final updatedTask = task.copyWith(
                      title: titleController.text,
                      description: descController.text,
                      priority: selectedPriority,
                      category: selectedCategory,
                      dueDate: selectedDueDate ?? DateTime.now().add(const Duration(days: 1)),
                      assignedToUserId: selectedAssignee,
                      updatedAt: DateTime.now(),
                    );

                    try {
                      await _datasource.updateTask(updatedTask);
                      await _loadTasks();
                      
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Task updated!')),
                        );
                        Navigator.pop(context);
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error updating task: $e')),
                        );
                      }
                    }
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                }
              },
              child: Text(task == null ? 'Create' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refreshTasks() async {
    // Reset displayed items to initial
    setState(() {
      _displayedItems = _itemsPerPage;
    });
    
    // Load fresh data from Supabase
    await _loadTasks();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tasks refreshed'),
          duration: Duration(milliseconds: 1500),
        ),
      );
    }
  }

  List<Widget> _buildTeamMembersList() {
    return _teamMembers.map((member) {
      final isOnline = member['isOnline'] as bool;
      final color = member['color'] as Color;
      final name = member['name'] as String;

      return Padding(
        padding: const EdgeInsets.only(right: 12.0),
        child: Tooltip(
          message: '$name\n${isOnline ? 'Online' : 'Offline'}',
          child: Column(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: color.withValues(alpha: 0.3),
                    child: Text(
                      name[0].toUpperCase(),
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // Online/Offline indicator
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isOnline ? Colors.green : Colors.grey,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: 50,
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10),
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
