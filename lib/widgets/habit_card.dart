import 'package:flutter/material.dart';
import '../models/habit.dart';

class HabitCard extends StatefulWidget {
  final Habit habit;
  final VoidCallback onTap;
  final VoidCallback onToggleComplete;
  final VoidCallback onDelete;

  const HabitCard({
    super.key, 
    required this.habit, 
    required this.onTap, 
    required this.onToggleComplete, 
    required this.onDelete
  });

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _checkAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _checkAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onToggleComplete() {
    _animationController.forward().then((_) {
      _animationController.reverse();
    });
    widget.onToggleComplete();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompleted = widget.habit.isCompleted;
    
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: ClipRect(
            child: Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        isCompleted 
                          ? Colors.green.withOpacity(0.1)
                          : theme.cardColor,
                        isCompleted 
                          ? Colors.green.withOpacity(0.05)
                          : theme.primaryColor.withOpacity(0.05),
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      // Completion checkbox
                      GestureDetector(
                        onTap: _onToggleComplete,
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 200),
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isCompleted 
                              ? Colors.green 
                              : Colors.transparent,
                            border: Border.all(
                              color: isCompleted 
                                ? Colors.green 
                                : theme.primaryColor.withOpacity(0.5),
                              width: 2,
                            ),
                          ),
                          child: isCompleted
                            ? Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 18,
                              )
                            : null,
                        ),
                      ),
                      
                      SizedBox(width: 16),
                      
                      // Habit details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.habit.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                decoration: isCompleted 
                                  ? TextDecoration.lineThrough 
                                  : null,
                                color: isCompleted 
                                  ? theme.textTheme.bodyMedium?.color?.withOpacity(0.6)
                                  : null,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                            
                            SizedBox(height: 4),
                            
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _getCategoryColor(widget.habit.category).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    widget.habit.category,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: _getCategoryColor(widget.habit.category),
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                                
                                SizedBox(width: 12),
                                
                                Row(
                                  children: [
                                    Icon(
                                      Icons.local_fire_department,
                                      size: 16,
                                      color: Colors.orange,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      '${widget.habit.currentStreak}',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.orange,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      // Delete button
                      IconButton(
                        onPressed: widget.onDelete,
                        icon: Icon(
                          Icons.delete_outline,
                          color: Colors.red.withOpacity(0.7),
                        ),
                        tooltip: 'Delete habit',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'health':
        return Colors.green;
      case 'study':
        return Colors.blue;
      case 'fitness':
        return Colors.orange;
      case 'productivity':
        return Colors.purple;
      case 'mental health':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }
}
