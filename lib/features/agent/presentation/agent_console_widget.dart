import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../domain/antigravity_orchestrator.dart';
import '../domain/models.dart';
import '../../../core/theme/app_colors.dart';

class AgentConsoleWidget extends ConsumerWidget {
  const AgentConsoleWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(antigravityOrchestratorProvider);
    final notifier = ref.read(antigravityOrchestratorProvider.notifier);

    return FloatingActionButton.extended(
      onPressed: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => _AgentConsoleSheet(
            state: state,
            onClear: () => notifier.clearLogs(),
          ),
        );
      },
      backgroundColor: AppColors.primaryBlue,
      foregroundColor: Colors.white,
      elevation: 6,
      icon: _buildPulseIndicator(state.isSearching || state.status == JobStatus.searching || state.status == JobStatus.onTheWay || state.status == JobStatus.working),
      label: Text(
        'Agent Trace (${state.logs.length})',
        style: GoogleFonts.shareTechMono(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildPulseIndicator(bool active) {
    if (!active) {
      return Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          color: Colors.green,
          shape: BoxShape.circle,
        ),
      );
    }

    return _PulsingDot();
  }
}

class _PulsingDot extends StatefulWidget {
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 10 + (6 * _controller.value),
          height: 10 + (6 * _controller.value),
          decoration: BoxDecoration(
            color: Colors.cyanAccent,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.cyanAccent.withValues(alpha: 0.5 * (1.0 - _controller.value)),
                blurRadius: 10,
                spreadRadius: 4,
              )
            ],
          ),
        );
      },
    );
  }
}

class _AgentConsoleSheet extends StatelessWidget {
  final AntigravityState state;
  final VoidCallback onClear;

  const _AgentConsoleSheet({
    required this.state,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A), // Dark terminal blue/slate
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 50,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.psychology, color: Colors.cyanAccent),
                  const SizedBox(width: 8),
                  Text(
                    'GOOGLE ANTIGRAVITY ENGINE',
                    style: GoogleFonts.shareTechMono(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: onClear,
                    icon: const Icon(Icons.delete_sweep, color: Colors.white54),
                    tooltip: 'Clear Logs',
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white54),
                  ),
                ],
              ),
            ],
          ),
          const Divider(color: Colors.white12),
          const SizedBox(height: 10),
          // Agent Status grid
          _buildAgentGrid(),
          const SizedBox(height: 16),
          // Log header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'EXECUTION TRACE LOGS',
                style: GoogleFonts.shareTechMono(
                  color: Colors.cyanAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              Text(
                '${state.logs.length} operations',
                style: GoogleFonts.shareTechMono(
                  color: Colors.white30,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Scrollable log list
          Expanded(
            child: state.logs.isEmpty
                ? Center(
                    child: Text(
                      'No system logs generated yet.\nTry placing a request or accepting a bid to trigger agents.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.shareTechMono(color: Colors.white38),
                    ),
                  )
                : ListView.builder(
                    itemCount: state.logs.length,
                    itemBuilder: (context, index) {
                      final log = state.logs[index];
                      return _buildLogCard(log);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgentGrid() {
    // Check which agent is currently active based on system status
    final activeAgent = _getActiveAgentName();

    final agents = [
      {'name': 'Intent', 'active': activeAgent == 'intent'},
      {'name': 'Discovery', 'active': activeAgent == 'discovery'},
      {'name': 'Ranking', 'active': activeAgent == 'ranking'},
      {'name': 'Recommender', 'active': activeAgent == 'recommender'},
      {'name': 'Booking', 'active': activeAgent == 'booking'},
      {'name': 'Follow-Up', 'active': activeAgent == 'follow_up'},
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 2.8,
        ),
        itemCount: agents.length,
        itemBuilder: (context, index) {
          final agent = agents[index];
          final bool isActive = agent['active'] as bool;
          return Container(
            decoration: BoxDecoration(
              color: isActive ? Colors.cyan.withValues(alpha: 0.15) : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isActive ? Colors.cyanAccent.withValues(alpha: 0.6) : Colors.white10,
              ),
            ),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isActive ? Colors.cyanAccent : Colors.white24,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    agent['name'] as String,
                    style: GoogleFonts.shareTechMono(
                      color: isActive ? Colors.cyanAccent : Colors.white70,
                      fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _getActiveAgentName() {
    if (state.isSearching) {
      return 'discovery';
    }
    if (state.status == JobStatus.searching) {
      return 'intent';
    }
    if (state.status == JobStatus.workerFound) {
      return 'ranking'; // Also recommendation fits here
    }
    if (state.status == JobStatus.accepted) {
      return 'booking';
    }
    if (state.status == JobStatus.onTheWay || state.status == JobStatus.working) {
      return 'follow_up';
    }
    return 'none';
  }

  Widget _buildLogCard(AgentLog log) {
    Color indicatorColor = Colors.grey;
    IconData icon = Icons.info_outline;

    switch (log.severity) {
      case LogSeverity.success:
        indicatorColor = Colors.greenAccent;
        icon = Icons.check_circle_outline;
        break;
      case LogSeverity.warning:
        indicatorColor = Colors.orangeAccent;
        icon = Icons.warning_amber_outlined;
        break;
      case LogSeverity.error:
        indicatorColor = Colors.redAccent;
        icon = Icons.error_outline;
        break;
      case LogSeverity.info:
        indicatorColor = Colors.cyanAccent;
        icon = Icons.lightbulb_outline;
        break;
    }

    final String timeStr = DateFormat('HH:mm:ss').format(log.timestamp);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: indicatorColor, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          log.agentName.toUpperCase(),
                          style: GoogleFonts.shareTechMono(
                            color: indicatorColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          timeStr,
                          style: GoogleFonts.shareTechMono(
                            color: Colors.white30,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      log.message,
                      style: GoogleFonts.shareTechMono(
                          color: Colors.white,

                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (log.details != null && log.details!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.14),

                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.white.withValues(alpha: 0.03)),
              ),
              child: Text(
                _formatDetails(log.details!),
                style: GoogleFonts.shareTechMono(
                  color: Colors.white54,
                  fontSize: 11,
                ),
              ),
            )
          ]
        ],
      ),
    );
  }

  String _formatDetails(Map<String, dynamic> details) {
    final buffer = StringBuffer();
    details.forEach((key, value) {
      buffer.writeln('  $key: $value');
    });
    return buffer.toString().trimRight();
  }
}
