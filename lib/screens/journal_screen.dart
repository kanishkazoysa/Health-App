import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:intl/intl.dart';
import '../utils/colors.dart';
import '../services/health_service.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({Key? key}) : super(key: key);

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final HealthService _healthService = HealthService();

  List<Map<String, dynamic>> _workouts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWorkouts();
  }

  Future<void> _loadWorkouts() async {
    setState(() => _isLoading = true);

    final workouts = await _healthService.getTodayWorkouts();

    setState(() {
      _workouts = workouts;
      _isLoading = false;
    });
  }

  String _formatWorkoutType(String type) {
    // Convert WALKING to Walking, RUNNING to Running, etc.
    return type
        .split('_')
        .map((word) {
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');
  }

  IconData _getWorkoutIcon(String type) {
    final lowerType = type.toLowerCase();
    if (lowerType.contains('walk')) return Icons.directions_walk;
    if (lowerType.contains('run')) return Icons.directions_run;
    if (lowerType.contains('cycle') || lowerType.contains('bike'))
      return Icons.directions_bike;
    if (lowerType.contains('swim')) return Icons.pool;
    if (lowerType.contains('yoga')) return Icons.self_improvement;
    if (lowerType.contains('gym') || lowerType.contains('strength'))
      return Icons.fitness_center;
    return Icons.sports;
  }

  Color _getWorkoutColor(String type) {
    final lowerType = type.toLowerCase();
    if (lowerType.contains('walk')) return AppColors.stepsColor;
    if (lowerType.contains('run')) return AppColors.caloriesColor;
    if (lowerType.contains('cycle') || lowerType.contains('bike'))
      return Colors.green;
    if (lowerType.contains('swim')) return AppColors.sleepColor;
    return AppColors.primaryColor;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateFormat = DateFormat('d');
    final monthFormat = DateFormat('MMMM yyyy');

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadWorkouts,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.all(5.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'JOURNAL',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                        letterSpacing: 1.2,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.refresh,
                        color: AppColors.primaryColor,
                        size: 6.w,
                      ),
                      onPressed: _isLoading ? null : _loadWorkouts,
                    ),
                  ],
                ),
                SizedBox(height: 2.h),

                // Date
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      dateFormat.format(now),
                      style: TextStyle(
                        fontSize: 55.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                        height: 1,
                      ),
                    ),
                  ],
                ),
                Text(
                  monthFormat.format(now),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 4.h),

                // Character illustration placeholder
                Center(
                  child: Container(
                    width: 60.w,
                    height: 60.w,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person, size: 30.w, color: Colors.grey[400]),
                        SizedBox(height: 1.h),
                        Text(
                          'character_walking.png',
                          style: TextStyle(
                            fontSize: 9.sp,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 4.h),

                // Workouts Section
                Text(
                  'Today\'s Activities',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 2.h),

                // Loading State
                if (_isLoading)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 4.h),
                      child: CircularProgressIndicator(
                        color: AppColors.primaryColor,
                      ),
                    ),
                  )
                // Empty State
                else if (_workouts.isEmpty)
                  Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.grey[300]!, width: 1),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.fitness_center_outlined,
                          size: 15.w,
                          color: AppColors.textSecondary,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'No activities recorded today',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 0.5.h),
                        Text(
                          'Start a workout to see it here!',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                // Workout List
                else
                  Column(
                    children: [
                      ..._workouts.map((workout) {
                        final startTime = workout['startTime'] as DateTime;
                        final duration = workout['duration'] as int;
                        final type = workout['type'] as String;

                        return Container(
                          margin: EdgeInsets.only(bottom: 2.h),
                          padding: EdgeInsets.all(4.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              // Activity icon
                              Container(
                                width: 18.w,
                                height: 18.w,
                                decoration: BoxDecoration(
                                  color: _getWorkoutColor(
                                    type,
                                  ).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  _getWorkoutIcon(type),
                                  color: _getWorkoutColor(type),
                                  size: 8.w,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          DateFormat('HH:mm').format(startTime),
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Icon(
                                          Icons.emoji_events,
                                          color: Colors.amber,
                                          size: 6.w,
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 0.5.h),
                                    Text(
                                      _formatWorkoutType(type),
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    SizedBox(height: 0.5.h),
                                    Text(
                                      '$duration mins',
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ),

                SizedBox(height: 2.h),

                // Add activity hint
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppColors.primaryColor,
                        size: 6.w,
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Text(
                          'Activities are automatically synced from your health app',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
