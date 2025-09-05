import 'package:workout_helper_app_v2/models/base_model.dart';

class TaskTime {
  final int hour;
  final int minute;
  final String? test;

  TaskTime({required this.hour, required this.minute, this.test})
    : assert(hour >= 0 && hour < 24, 'Hour must be between 0 and 23'),
      assert(minute >= 0 && minute < 60, 'Minute must be between 0 and 59');

  factory TaskTime.fromMap(Map<String, dynamic> map) {
    return TaskTime(
      hour: BaseModel.parseInteger(map['hour']),
      minute: BaseModel.parseInteger(map['minute']),
      test: BaseModel.parseString(map['test']),
    );
  }

  factory TaskTime.fromJson(Map<String, dynamic> json) =>
      TaskTime.fromMap(json);

  Map<String, dynamic> toMap() {
    return {'hour': hour, 'minute': minute, if (test != null) 'test': test};
  }

  Map<String, dynamic> toJson() => toMap();

  // Create from Duration
  factory TaskTime.fromDuration(Duration duration) {
    final totalMinutes = duration.inMinutes;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return TaskTime(hour: hours, minute: minutes);
  }

  // Create from minutes
  factory TaskTime.fromMinutes(int totalMinutes) {
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return TaskTime(hour: hours, minute: minutes);
  }

  // Convert to Duration
  Duration toDuration() {
    return Duration(hours: hour, minutes: minute);
  }

  // Get total minutes
  int get totalMinutes => hour * 60 + minute;

  // Validation
  bool get isValid => hour >= 0 && hour < 24 && minute >= 0 && minute < 60;

  // String representations
  String get formattedTime {
    final hourStr = hour.toString().padLeft(2, '0');
    final minuteStr = minute.toString().padLeft(2, '0');
    return '$hourStr:$minuteStr';
  }

  String get displayTime {
    if (hour == 0) {
      return '${minute}m';
    } else if (minute == 0) {
      return '${hour}h';
    } else {
      return '${hour}h ${minute}m';
    }
  }

  String get shortDisplayTime {
    if (hour == 0) {
      return '${minute}m';
    } else {
      return '${hour}h ${minute}m';
    }
  }

  // Comparison operators
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TaskTime && other.hour == hour && other.minute == minute;
  }

  @override
  int get hashCode => hour.hashCode ^ minute.hashCode;

  int compareTo(TaskTime other) {
    final thisMinutes = totalMinutes;
    final otherMinutes = other.totalMinutes;
    return thisMinutes.compareTo(otherMinutes);
  }

  // Arithmetic operations
  TaskTime operator +(TaskTime other) {
    final totalMinutes = this.totalMinutes + other.totalMinutes;
    return TaskTime.fromMinutes(totalMinutes);
  }

  TaskTime operator -(TaskTime other) {
    final totalMinutes = this.totalMinutes - other.totalMinutes;
    return TaskTime.fromMinutes(totalMinutes < 0 ? 0 : totalMinutes);
  }

  TaskTime operator *(int multiplier) {
    final totalMinutes = this.totalMinutes * multiplier;
    return TaskTime.fromMinutes(totalMinutes);
  }

  @override
  String toString() => formattedTime;
}
