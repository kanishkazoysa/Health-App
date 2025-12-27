import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';

class HealthService {
  static final HealthService _instance = HealthService._internal();
  factory HealthService() => _instance;
  HealthService._internal();

  final Health _health = Health();

  // Define the types of data we want to access
  final List<HealthDataType> _healthDataTypes = [
    HealthDataType.STEPS,
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.DISTANCE_DELTA,
    HealthDataType.HEART_RATE,
    HealthDataType.SLEEP_ASLEEP,
    HealthDataType.SLEEP_DEEP,
    HealthDataType.SLEEP_REM,
    HealthDataType.WEIGHT,
    HealthDataType.HEIGHT,
    HealthDataType.WORKOUT,
  ];

  // Request permissions
  Future<bool> requestPermissions() async {
    // Request activity recognition permission for Android
    if (await Permission.activityRecognition.isDenied) {
      await Permission.activityRecognition.request();
    }

    // Request health data permissions
    bool? hasPermissions = await _health.hasPermissions(
      _healthDataTypes,
      permissions: _healthDataTypes
          .map((type) => HealthDataAccess.READ)
          .toList(),
    );

    if (hasPermissions == false) {
      try {
        bool authorized = await _health.requestAuthorization(
          _healthDataTypes,
          permissions: _healthDataTypes
              .map((type) => HealthDataAccess.READ)
              .toList(),
        );
        return authorized;
      } catch (e) {
        print('Error requesting health permissions: $e');
        return false;
      }
    }

    return hasPermissions ?? false;
  }

  // Get steps for today
  Future<int> getTodaySteps() async {
    try {
      final now = DateTime.now();
      final midnight = DateTime(now.year, now.month, now.day);

      final steps = await _health.getHealthDataFromTypes(
        types: [HealthDataType.STEPS],
        startTime: midnight,
        endTime: now,
      );

      int totalSteps = 0;
      for (var data in steps) {
        if (data.value is NumericHealthValue) {
          totalSteps += (data.value as NumericHealthValue).numericValue.toInt();
        }
      }

      return totalSteps;
    } catch (e) {
      print('Error getting steps: $e');
      return 0;
    }
  }

  // Get active calories for today
  Future<int> getTodayActiveCalories() async {
    try {
      final now = DateTime.now();
      final midnight = DateTime(now.year, now.month, now.day);

      final calories = await _health.getHealthDataFromTypes(
        types: [HealthDataType.ACTIVE_ENERGY_BURNED],
        startTime: midnight,
        endTime: now,
      );

      int totalCalories = 0;
      for (var data in calories) {
        if (data.value is NumericHealthValue) {
          totalCalories += (data.value as NumericHealthValue).numericValue
              .toInt();
        }
      }

      return totalCalories;
    } catch (e) {
      print('Error getting calories: $e');
      return 0;
    }
  }

  // Get distance for today (in kilometers)
  Future<double> getTodayDistance() async {
    try {
      final now = DateTime.now();
      final midnight = DateTime(now.year, now.month, now.day);

      final distance = await _health.getHealthDataFromTypes(
        types: [HealthDataType.DISTANCE_DELTA],
        startTime: midnight,
        endTime: now,
      );

      double totalDistance = 0;
      for (var data in distance) {
        if (data.value is NumericHealthValue) {
          // Distance is in meters, convert to km
          totalDistance +=
              (data.value as NumericHealthValue).numericValue / 1000;
        }
      }

      return totalDistance;
    } catch (e) {
      print('Error getting distance: $e');
      return 0.0;
    }
  }

  // Get latest heart rate
  Future<int> getLatestHeartRate() async {
    try {
      final now = DateTime.now();
      final oneDayAgo = now.subtract(const Duration(days: 1));

      final heartRateData = await _health.getHealthDataFromTypes(
        types: [HealthDataType.HEART_RATE],
        startTime: oneDayAgo,
        endTime: now,
      );

      if (heartRateData.isNotEmpty) {
        final latestData = heartRateData.last;
        if (latestData.value is NumericHealthValue) {
          return (latestData.value as NumericHealthValue).numericValue.toInt();
        }
      }

      return 0;
    } catch (e) {
      print('Error getting heart rate: $e');
      return 0;
    }
  }

  // Get sleep duration for last night (in hours)
  Future<double> getLastNightSleep() async {
    try {
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(hours: 24));

      final sleepData = await _health.getHealthDataFromTypes(
        types: [
          HealthDataType.SLEEP_ASLEEP,
          HealthDataType.SLEEP_DEEP,
          HealthDataType.SLEEP_REM,
        ],
        startTime: yesterday,
        endTime: now,
      );

      double totalMinutes = 0;
      for (var data in sleepData) {
        if (data.value is NumericHealthValue) {
          totalMinutes += (data.value as NumericHealthValue).numericValue;
        }
      }

      return totalMinutes / 60; // Convert to hours
    } catch (e) {
      print('Error getting sleep: $e');
      return 0.0;
    }
  }

  // Get user weight (latest)
  Future<num> getLatestWeight() async {
    try {
      final now = DateTime.now();
      final oneMonthAgo = now.subtract(const Duration(days: 30));

      final weightData = await _health.getHealthDataFromTypes(
        types: [HealthDataType.WEIGHT],
        startTime: oneMonthAgo,
        endTime: now,
      );

      if (weightData.isNotEmpty) {
        final latestData = weightData.last;
        if (latestData.value is NumericHealthValue) {
          return (latestData.value as NumericHealthValue).numericValue;
        }
      }

      return 0.0;
    } catch (e) {
      print('Error getting weight: $e');
      return 0.0;
    }
  }

  // Get user height (latest)
  Future<num> getLatestHeight() async {
    try {
      final now = DateTime.now();
      final oneYearAgo = now.subtract(const Duration(days: 365));

      final heightData = await _health.getHealthDataFromTypes(
        types: [HealthDataType.HEIGHT],
        startTime: oneYearAgo,
        endTime: now,
      );

      if (heightData.isNotEmpty) {
        final latestData = heightData.last;
        if (latestData.value is NumericHealthValue) {
          return (latestData.value as NumericHealthValue).numericValue;
        }
      }

      return 0.0;
    } catch (e) {
      print('Error getting height: $e');
      return 0.0;
    }
  }

  // Get workouts for today
  Future<List<Map<String, dynamic>>> getTodayWorkouts() async {
    try {
      final now = DateTime.now();
      final midnight = DateTime(now.year, now.month, now.day);

      final workouts = await _health.getHealthDataFromTypes(
        types: [HealthDataType.WORKOUT],
        startTime: midnight,
        endTime: now,
      );

      List<Map<String, dynamic>> workoutList = [];
      for (var workout in workouts) {
        if (workout.value is WorkoutHealthValue) {
          final workoutValue = workout.value as WorkoutHealthValue;
          workoutList.add({
            'type': workoutValue.workoutActivityType.name,
            'startTime': workout.dateFrom,
            'endTime': workout.dateTo,
            'duration': workout.dateTo.difference(workout.dateFrom).inMinutes,
          });
        }
      }

      return workoutList;
    } catch (e) {
      print('Error getting workouts: $e');
      return [];
    }
  }

  // Calculate daily goal percentage
  Future<int> getDailyGoalPercentage({
    int stepsGoal = 10000,
    int caloriesGoal = 2500,
    double sleepGoal = 8.0,
  }) async {
    try {
      final steps = await getTodaySteps();
      final calories = await getTodayActiveCalories();
      final sleep = await getLastNightSleep();

      final stepsPercentage = (steps / stepsGoal * 100).clamp(0, 100);
      final caloriesPercentage = (calories / caloriesGoal * 100).clamp(0, 100);
      final sleepPercentage = (sleep / sleepGoal * 100).clamp(0, 100);

      // Average of all three
      final avgPercentage =
          (stepsPercentage + caloriesPercentage + sleepPercentage) / 3;

      return avgPercentage.round();
    } catch (e) {
      print('Error calculating goal percentage: $e');
      return 0;
    }
  }

  // Get all health data at once
  Future<Map<String, dynamic>> getAllHealthData() async {
    try {
      final steps = await getTodaySteps();
      final calories = await getTodayActiveCalories();
      final distance = await getTodayDistance();
      final heartRate = await getLatestHeartRate();
      final sleep = await getLastNightSleep();
      final weight = await getLatestWeight();
      final height = await getLatestHeight();
      final workouts = await getTodayWorkouts();
      final goalPercentage = await getDailyGoalPercentage();

      return {
        'steps': steps,
        'calories': calories,
        'distance': distance,
        'heartRate': heartRate,
        'sleep': sleep,
        'weight': weight,
        'height': height,
        'workouts': workouts,
        'goalPercentage': goalPercentage,
      };
    } catch (e) {
      print('Error getting all health data: $e');
      return {};
    }
  }
}
