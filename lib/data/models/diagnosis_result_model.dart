class DiagnosisResultModel {
  final String symptom;
  final String system;
  final String component;
  final String severity;
  final double confidence;
  final List<String> recommendations;
  final DateTime timestamp;
  final String originalText;
  final int avgCost;

  DiagnosisResultModel({
    required this.symptom,
    required this.system,
    required this.component,
    required this.severity,
    required this.confidence,
    required this.recommendations,
    required this.timestamp,
    required this.originalText,
    this.avgCost = 0,
  });

  factory DiagnosisResultModel.fromJson(
      Map<String, dynamic> json, String inputText) {
    return DiagnosisResultModel(
      symptom: json['symptom'] ?? json['predicted_symptom'] ?? 'Unknown',
      system: json['system'] ?? json['predicted_system'] ?? 'Unknown',
      component: json['component'] ?? json['predicted_component'] ?? 'Unknown',
      severity: json['severity'] ?? json['predicted_severity'] ?? 'Unknown',
      confidence: (json['confidence'] ?? json['confidence_score'] ?? 0.0).toDouble(),
      recommendations: List<String>.from(json['recommendations'] ?? _getDefaultRecommendations(
        json['severity'] ?? 'Medium',
        json['component'] ?? '',
      )),
      timestamp: DateTime.now(),
      originalText: inputText,
      avgCost: (json['avg_cost'] ?? 0).toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symptom': symptom,
      'system': system,
      'component': component,
      'severity': severity,
      'confidence': confidence,
      'recommendations': recommendations,
      'timestamp': timestamp.toIso8601String(),
      'originalText': originalText,
      'avg_cost': avgCost,
    };
  }

  factory DiagnosisResultModel.fromStorageJson(Map<String, dynamic> json) {
    return DiagnosisResultModel(
      symptom: json['symptom'] ?? '',
      system: json['system'] ?? '',
      component: json['component'] ?? '',
      severity: json['severity'] ?? '',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      recommendations: List<String>.from(json['recommendations'] ?? []),
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      originalText: json['originalText'] ?? '',
      avgCost: (json['avg_cost'] ?? 0).toInt(),
    );
  }

  static List<String> _getDefaultRecommendations(String severity, String component) {
    if (severity == 'High' || severity == 'Critical') {
      return [
        'Visit a certified mechanic immediately',
        'Do not drive until issue is resolved',
        if (component.isNotEmpty) 'Inspect and replace $component if needed',
      ];
    }
    return [
      'Schedule a maintenance check soon',
      if (component.isNotEmpty) 'Have $component inspected',
      'Monitor the issue closely',
    ];
  }
}