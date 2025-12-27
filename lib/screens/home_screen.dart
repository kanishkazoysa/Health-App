import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../utils/colors.dart';
import '../widgets/custom_bottom_nav.dart';
import '../services/health_service.dart';
import 'journal_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final HealthService _healthService = HealthService();

  final List<Widget> _screens = [
    const HomeContent(),
    const JournalScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: _screens[_currentIndex],
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}

class HomeContent extends StatefulWidget {
  const HomeContent({Key? key}) : super(key: key);

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  final HealthService _healthService = HealthService();

  bool _isLoading = true;
  bool _permissionsGranted = false;

  Map<String, dynamic> _healthData = {
    'steps': 0,
    'calories': 0,
    'distance': 0.0,
    'heartRate': 0,
    'sleep': 0.0,
    'goalPercentage': 0,
  };

  @override
  void initState() {
    super.initState();
    _initializeHealth();
  }

  Future<void> _initializeHealth() async {
    setState(() => _isLoading = true);

    // Request permissions
    final granted = await _healthService.requestPermissions();

    if (granted) {
      // Fetch health data
      final data = await _healthService.getAllHealthData();
      setState(() {
        _permissionsGranted = true;
        _healthData = data;
        _isLoading = false;
      });
    } else {
      setState(() {
        _permissionsGranted = false;
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshData() async {
    final data = await _healthService.getAllHealthData();
    setState(() {
      _healthData = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _refreshData,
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
                      'DAILY GOAL',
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
                      onPressed: _isLoading ? null : _refreshData,
                    ),
                  ],
                ),
                SizedBox(height: 1.h),

                // Loading or Permission State
                if (_isLoading)
                  _buildLoadingState()
                else if (!_permissionsGranted)
                  _buildPermissionDeniedState()
                else
                  _buildHealthDataContent(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 10.h),
          CircularProgressIndicator(color: AppColors.primaryColor),
          SizedBox(height: 2.h),
          Text(
            'Loading health data...',
            style: TextStyle(fontSize: 13.sp, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionDeniedState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 10.h),
          Icon(
            Icons.health_and_safety_outlined,
            size: 20.w,
            color: AppColors.textSecondary,
          ),
          SizedBox(height: 2.h),
          Text(
            'Health Permissions Required',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 1.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: Text(
              'Please grant access to your health data to track your daily activities',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ),
          SizedBox(height: 3.h),
          ElevatedButton(
            onPressed: _initializeHealth,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 1.5.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Grant Permissions',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthDataContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Big percentage
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${_healthData['goalPercentage'] ?? 0}',
              style: TextStyle(
                fontSize: 55.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryColor,
                height: 1,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: 2.h),
              child: Text(
                '%',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 3.h),

        // Steps Card
        _buildStatCard(
          icon: Icons.directions_walk,
          color: AppColors.stepsColor,
          value: '${_healthData['steps'] ?? 0}',
          label: 'steps',
        ),
        SizedBox(height: 2.h),

        // Calories Card
        _buildStatCard(
          icon: Icons.local_fire_department,
          color: AppColors.caloriesColor,
          value: '${_healthData['calories'] ?? 0}',
          label: 'calories',
        ),
        SizedBox(height: 2.h),

        // Distance Card
        _buildStatCard(
          icon: Icons.route,
          color: AppColors.sleepColor,
          value: '${(_healthData['distance'] ?? 0.0).toStringAsFixed(2)} km',
          label: 'distance',
        ),
        SizedBox(height: 2.h),

        // Heart Rate Card (if available)
        if (_healthData['heartRate'] != null && _healthData['heartRate'] > 0)
          _buildStatCard(
            icon: Icons.favorite,
            color: Colors.red,
            value: '${_healthData['heartRate']} bpm',
            label: 'heart rate',
          ),
        if (_healthData['heartRate'] != null && _healthData['heartRate'] > 0)
          SizedBox(height: 2.h),

        // Sleep Card
        _buildStatCard(
          icon: Icons.bedtime,
          color: AppColors.sleepColor,
          value: '${(_healthData['sleep'] ?? 0.0).toStringAsFixed(1)}h',
          label: 'sleep',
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
                  'character_illustration.png',
                  style: TextStyle(fontSize: 9.sp, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 4.h),

        // Health tip card
        Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: const Color(0xFFFFE5E5),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            children: [
              Container(
                width: 15.w,
                height: 15.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.lightbulb_outline,
                  color: Colors.amber[700],
                  size: 8.w,
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Keep moving to reach\nyour daily goals!',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      'Health Tip',
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color color,
    required String value,
    required String label,
  }) {
    return Container(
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
          Container(
            width: 12.w,
            height: 12.w,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 6.w),
          ),
          SizedBox(width: 4.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
