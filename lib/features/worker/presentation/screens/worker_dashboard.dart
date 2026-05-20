import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../agent/domain/antigravity_orchestrator.dart';
import '../../../agent/presentation/agent_console_widget.dart';
import '../../../customer/presentation/screens/home_screen.dart';

class WorkerDashboard extends ConsumerStatefulWidget {
  const WorkerDashboard({super.key});

  @override
  ConsumerState<WorkerDashboard> createState() => _WorkerDashboardState();
}

class _WorkerDashboardState extends ConsumerState<WorkerDashboard> {
  bool _isOnline = true;
  double _counterPrice = 1600.0;
  bool _showingIncomingRequest = true;
  int _countdownSeconds = 30;
  Timer? _countdownTimer;

  // Custom Worker job simulation states
  bool _hasActiveJob = false;
  String _jobState = 'idle'; // idle, heading, working, finished

  @override
  void initState() {
    super.initState();
    // Start count down for simulated customer request
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isOnline && _showingIncomingRequest && _countdownSeconds > 0) {
        if (!mounted) return;
        setState(() {
          _countdownSeconds--;
        });
      } else if (_countdownSeconds == 0) {
        setState(() {
          _showingIncomingRequest = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(antigravityOrchestratorProvider);
    final localization = ref.watch(localizationProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Worker Console',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const HomeScreen()));
            },
            icon: const Icon(Icons.swap_horiz, color: AppColors.teal),
            label: const Text('Customer Mode', style: TextStyle(color: AppColors.teal, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                
                // 1. Online/Offline toggle card
                _buildDutyStatusCard(),
                const SizedBox(height: 20),

                // 2. Metrics (Jobs completed, earnings)
                _buildMetricsGrid(),
                const SizedBox(height: 24),

                Text(
                  'Active Operations',
                  style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
                const SizedBox(height: 12),

                // 3. Body Content: Active Job vs Waiting
                Expanded(
                  child: _buildMainContent(state),
                ),
              ],
            ),
          ),

          // 4. Floating Incoming Request Dialog Overlay (Uber-style)
          if (_isOnline && _showingIncomingRequest && !_hasActiveJob)
            _buildIncomingRequestOverlay(state, localization),

          // Floating Trace Console
          const Positioned(
            bottom: 24,
            right: 20,
            child: AgentConsoleWidget(),
          ),
        ],
      ),
    );
  }

  Widget _buildDutyStatusCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isOnline ? AppColors.green.withValues(alpha: 0.08) : Colors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _isOnline ? AppColors.green : Colors.red, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: _isOnline ? AppColors.green : Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isOnline ? 'DUTY ONLINE' : 'DUTY OFFLINE',
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textDark),
                  ),
                  Text(
                    _isOnline ? 'Receiving dispatch broadcasts' : 'Turn online to get jobs',
                    style: GoogleFonts.inter(fontSize: 11, color: AppColors.textLight),
                  ),
                ],
              ),
            ],
          ),
          Switch(
            value: _isOnline,
            activeThumbColor: AppColors.green,
            onChanged: (val) {
              setState(() {
                _isOnline = val;
                ref.read(antigravityOrchestratorProvider.notifier).addLog(
                  'Worker Service Agent',
                  'Worker toggled status to ${_isOnline ? "Online" : "Offline"}',
                  _isOnline ? LogSeverity.success : LogSeverity.warning,
                );
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid() {
    return Row(
      children: [
        Expanded(
          child: _buildMetricTile('Today\'s Income', '4,800 PKR', Icons.account_balance_wallet_outlined, AppColors.teal),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildMetricTile('Jobs Done', '4 Completed', Icons.done_all, AppColors.primaryBlue),
        ),
      ],
    );
  }

  Widget _buildMetricTile(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(value, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textDark)),
          Text(label, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textLight)),
        ],
      ),
    );
  }

  Widget _buildMainContent(AntigravityState state) {
    if (_hasActiveJob) {
      return _buildActiveJobTracker(state);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.radar_outlined, size: 48, color: AppColors.textLight),
          const SizedBox(height: 16),
          Text(
            _isOnline ? 'Scanning for broadcasts...' : 'You are offline',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark),
          ),
          const SizedBox(height: 6),
          Text(
            _isOnline ? 'Nearby client requests will pop up automatically.' : 'Toggle switch at top to begin work.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 12, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveJobTracker(AntigravityState state) {
    String textBtn = 'Start Service';
    IconData icon = Icons.play_arrow;
    Color color = AppColors.primaryBlue;

    if (_jobState == 'heading') {
      textBtn = 'Arrived at Location';
      icon = Icons.location_on;
      color = AppColors.teal;
    } else if (_jobState == 'working') {
      textBtn = 'Mark Job Completed';
      icon = Icons.check_circle;
      color = AppColors.green;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: const [BoxShadow(color: Color(0x06000000), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('ACTIVE ASSIGNMENT', style: TextStyle(color: AppColors.primaryBlue, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              Text(
                'State: ${_jobState.toUpperCase()}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.teal, fontSize: 12),
              )
            ],
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage('https://images.unsplash.com/photo-1540569014015-19a7be504e3a?w=150'),
              ),
              SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mujtaba Chaudhry', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  Text('G-11/2 Islamabad | 1.4 km away', style: TextStyle(color: AppColors.textLight, fontSize: 12)),
                ],
              )
            ],
          ),
          const Divider(height: 24),
          const Text(
            'Requested details:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 4),
          const Text(
            '"Kitchen sink piping leak ho gaya hai, urgent repair chahiye."',
            style: TextStyle(color: AppColors.textLight, fontSize: 13, fontStyle: FontStyle.italic),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: () {
              setState(() {
                if (_jobState == 'heading') {
                  _jobState = 'working';
                } else if (_jobState == 'working') {
                  _jobState = 'finished';
                  _hasActiveJob = false;
                  ref.read(antigravityOrchestratorProvider.notifier).addLog(
                    'Worker System',
                    'Job marked complete. Client invoice dispatched.',
                    LogSeverity.success,
                  );
                } else {
                  _jobState = 'heading';
                }
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: color, minimumSize: const Size(double.infinity, 54)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white),
                const SizedBox(width: 8),
                Text(textBtn),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIncomingRequestOverlay(AntigravityState state, AppLocalizations loc) {
    return Positioned(
      bottom: 120,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primaryBlue, width: 2),
          boxShadow: const [
            BoxShadow(color: Colors.black38, blurRadius: 20, offset: Offset(0, 10))
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.flash_on, color: AppColors.orange, size: 20),
                    const SizedBox(width: 6),
                    Text(
                      'INCOMING DISPATCH',
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.orange),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                  child: Text('${_countdownSeconds}s left', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                )
              ],
            ),
            const SizedBox(height: 12),
            const Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundImage: NetworkImage('https://images.unsplash.com/photo-1540569014015-19a7be504e3a?w=150'),
                ),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Mujtaba (Customer)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('Islamabad | 1.5 km away', style: TextStyle(color: AppColors.textLight, fontSize: 12)),
                  ],
                )
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
              child: const Row(
                children: [
                  Icon(Icons.mic, color: AppColors.primaryBlue, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '"Kitchen sink leakage problem..."',
                      style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Client Budget', style: TextStyle(color: AppColors.textLight, fontSize: 11)),
                    Text('1,400 PKR', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primaryBlue)),
                  ],
                ),
                // Counter Price Input
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () => setState(() => _counterPrice -= 100),
                    ),
                    Text('${_counterPrice.toInt()} PKR', style: const TextStyle(fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () => setState(() => _counterPrice += 100),
                    ),
                  ],
                )
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _showingIncomingRequest = false;
                        _hasActiveJob = true;
                        _jobState = 'heading';
                      });
                      ref.read(antigravityOrchestratorProvider.notifier).addLog(
                        'Worker Dispatch',
                        'Request accepted. Navigating to client...',
                        LogSeverity.success,
                      );
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, minimumSize: const Size(double.infinity, 46)),
                    child: const Text('Accept (1,400 PKR)'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _showingIncomingRequest = false;
                      });
                      ref.read(antigravityOrchestratorProvider.notifier).addLog(
                        'Worker Dispatch',
                        'Counter bid of ${_counterPrice.toInt()} PKR submitted to client.',
                        LogSeverity.info,
                      );
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.teal, minimumSize: const Size(double.infinity, 46)),
                    child: const Text('Send Counter'),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
