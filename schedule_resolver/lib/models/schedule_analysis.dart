class ScheduleAnalysis {
  final String analysisId;
  final DateTime createdAt;
  final List<String> recommendations;
  final Map<String, dynamic> insights;
  final String overallScore;
  final List<TimeSlot> optimizedSchedule;

  ScheduleAnalysis({
    required this.analysisId,
    required this.createdAt,
    required this.recommendations,
    required this.insights,
    required this.overallScore,
    required this.optimizedSchedule,
  });

  factory ScheduleAnalysis.fromJson(Map<String, dynamic> json) {
    return ScheduleAnalysis(
      analysisId: json['analysisId']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
      recommendations: json['recommendations'] != null
          ? List<String>.from(
          json['recommendations'].map((r) => r?.toString() ?? '')
      )
          : [],
      insights: json['insights'] != null
          ? Map<String, dynamic>.from(json['insights'])
          : {},
      overallScore: json['overallScore']?.toString() ?? 'B',
      optimizedSchedule: json['optimizedSchedule'] != null
          ? (json['optimizedSchedule'] as List)
          .where((slot) => slot != null)
          .map((slot) => TimeSlot.fromJson(slot))
          .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'analysisId': analysisId,
      'createdAt': createdAt.toIso8601String(),
      'recommendations': recommendations,
      'insights': insights,
      'overallScore': overallScore,
      'optimizedSchedule': optimizedSchedule.map((s) => s.toJson()).toList(),
    };
  }
}

class TimeSlot {
  final String taskId;
  final String taskTitle;
  final DateTime startTime;
  final DateTime endTime;
  final String priority;

  TimeSlot({
    required this.taskId,
    required this.taskTitle,
    required this.startTime,
    required this.endTime,
    required this.priority,
  });

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      taskId: json['taskId']?.toString() ?? '',
      taskTitle: json['taskTitle']?.toString() ?? 'Untitled Task',
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'].toString())
          : DateTime.now(),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'].toString())
          : DateTime.now().add(const Duration(hours: 1)),
      priority: json['priority']?.toString() ?? 'medium',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'taskId': taskId,
      'taskTitle': taskTitle,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'priority': priority,
    };
  }

  int get durationInMinutes {
    return endTime.difference(startTime).inMinutes;
  }
}