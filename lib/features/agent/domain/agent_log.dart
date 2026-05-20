enum LogSeverity { info, success, warning, error }

class AgentLog {
  final String agentName;
  final String message;
  final DateTime timestamp;
  final LogSeverity severity;
  final Map<String, dynamic>? details;

  AgentLog({
    required this.agentName,
    required this.message,
    required this.timestamp,
    this.severity = LogSeverity.info,
    this.details,
  });
}
