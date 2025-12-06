import '../utils/shared_import.dart';

class HealthService {
  static final HealthService _instance = HealthService._internal();
  factory HealthService() => _instance;
  HealthService._internal();

  final Health health = Health();

  Future<void> syncHealthData() async {
    var types = [
      HealthDataType.STEPS,
      HealthDataType.ACTIVE_ENERGY_BURNED,
    ];

    bool requested = false;
    try {
      requested = await health.requestAuthorization(types);
    } catch (e) {
      print("Error requesting health auth: $e");
      toast("Error requesting health permissions");
      return;
    }

    if (requested) {
      var now = DateTime.now();
      var midnight = DateTime(now.year, now.month, now.day);

      try {
        int? steps = await health.getTotalStepsInInterval(midnight, now);

        if (steps != null) {
          if (kDebugMode) {
            print("Synced Steps: $steps");
          }
        }

        List<HealthDataPoint> healthData = await health.getHealthDataFromTypes(
          types: [HealthDataType.ACTIVE_ENERGY_BURNED],
          startTime: midnight,
          endTime: now,
        );

        double calories = 0;
        for (var point in healthData) {
          if (point.value is NumericHealthValue) {
            calories += (point.value as NumericHealthValue).numericValue;
          }
        }

        if (kDebugMode) {
          print("Synced Calories: $calories");
        }

        toast(
            "Health Synced: $steps steps, ${calories.toStringAsFixed(0)} kcal");
      } catch (e) {
        if (kDebugMode) {
          print("Error syncing health data: $e");
        }
        toast("Error syncing data");
      }
    } else {
      toast("Health permission denied");
    }
  }
}
