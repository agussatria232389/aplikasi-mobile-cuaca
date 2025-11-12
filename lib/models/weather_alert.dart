import 'package:flutter/material.dart';

class WeatherAlert {
  final String sender;
  final String event;
  final DateTime start;
  final DateTime end;
  final String description;
  final List<String> tags;

  WeatherAlert({
    required this.sender,
    required this.event,
    required this.start,
    required this.end,
    required this.description,
    required this.tags,
  });

  // Factory constructor for One Call API 3.0
  factory WeatherAlert.fromOneCallApi(Map<String, dynamic> json) {
    return WeatherAlert(
      sender: json['sender_name'] ?? 'Unknown',
      event: json['event'] ?? 'Weather Alert',
      start: DateTime.fromMillisecondsSinceEpoch(json['start'] * 1000),
      end: DateTime.fromMillisecondsSinceEpoch(json['end'] * 1000),
      description: json['description'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sender_name': sender,
      'event': event,
      'start': start.millisecondsSinceEpoch ~/ 1000,
      'end': end.millisecondsSinceEpoch ~/ 1000,
      'description': description,
      'tags': tags,
    };
  }

  // Getters for display purposes
  String get formattedStartTime {
    return '${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')}';
  }

  String get formattedEndTime {
    return '${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}';
  }

  String get formattedDateRange {
    if (start.day == end.day && start.month == end.month) {
      return '${start.day}/${start.month}';
    } else {
      return '${start.day}/${start.month} - ${end.day}/${end.month}';
    }
  }

  String get timeRange {
    return '$formattedStartTime - $formattedEndTime';
  }

  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(start) && now.isBefore(end);
  }

  bool get isUpcoming {
    return DateTime.now().isBefore(start);
  }

  bool get isExpired {
    return DateTime.now().isAfter(end);
  }

  AlertSeverity get severity {
    final eventLower = event.toLowerCase();
    final descriptionLower = description.toLowerCase();

    if (eventLower.contains('extreme') ||
        eventLower.contains('severe') ||
        descriptionLower.contains('dangerous') ||
        descriptionLower.contains('life-threatening')) {
      return AlertSeverity.extreme;
    } else if (eventLower.contains('warning') ||
               descriptionLower.contains('warning')) {
      return AlertSeverity.severe;
    } else if (eventLower.contains('watch') ||
               descriptionLower.contains('watch')) {
      return AlertSeverity.moderate;
    } else {
      return AlertSeverity.minor;
    }
  }

  String get shortDescription {
    // Extract first sentence or truncate to reasonable length
    final sentences = description.split(RegExp(r'[.!?]'));
    if (sentences.isNotEmpty) {
      var firstSentence = sentences[0].trim();
      if (firstSentence.length > 100) {
        return '${firstSentence.substring(0, 100)}...';
      }
      return firstSentence;
    }
    return description.length > 100 ? '${description.substring(0, 100)}...' : description;
  }
}

enum AlertSeverity {
  minor,
  moderate,
  severe,
  extreme;

  Color get color {
    switch (this) {
      case AlertSeverity.minor:
        return const Color(0xFFFFA726); // Orange
      case AlertSeverity.moderate:
        return const Color(0xFFFFCA28); // Amber
      case AlertSeverity.severe:
        return const Color(0xFFEF5350); // Red
      case AlertSeverity.extreme:
        return const Color(0xFFB71C1C); // Dark Red
    }
  }

  String get label {
    switch (this) {
      case AlertSeverity.minor:
        return 'Minor';
      case AlertSeverity.moderate:
        return 'Moderate';
      case AlertSeverity.severe:
        return 'Severe';
      case AlertSeverity.extreme:
        return 'Extreme';
    }
  }
}