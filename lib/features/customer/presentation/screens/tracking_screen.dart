import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../agent/domain/antigravity_orchestrator.dart';
import '../../../agent/domain/models.dart';
import '../../../agent/presentation/agent_console_widget.dart';
import 'completion_screen.dart';

class TrackingScreen extends ConsumerStatefulWidget {
  const TrackingScreen({super.key});

  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _gridAnimationController;
  Timer? _statusTickTimer;
  
  // Simulated Worker Coordinates for path tracking (animates from starting offset to center)
  double _workerX = -0.15;
  double _workerY = 0.1;
  int _simulatedEta = 8;

  @override
  void initState() {
    super.initState();
    _gridAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    final state = ref.read(antigravityOrchestratorProvider);
    if (state.currentBooking != null) {
      _workerX = state.currentBooking!.worker.xOffset;
      _workerY = state.currentBooking!.worker.yOffset;
      _simulatedEta = state.currentBooking!.worker.etaMinutes;
    }

    // Timer to simulate physical worker movement and state progression
    _statusTickTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final state = ref.read(antigravityOrchestratorProvider);
      if (!mounted) return;
      
      setState(() {
        if (state.status == JobStatus.onTheWay) {
          // Move worker closer to center (0.0, 0.0)
          _workerX = _workerX * 0.85;
          _workerY = _workerY * 0.85;
          if (_simulatedEta > 1) {
            _simulatedEta = (_simulatedEta - 1).clamp(1, 10);
          }
        } else if (state.status == JobStatus.working || state.status == JobStatus.completed) {
          _workerX = 0.0;
          _workerY = 0.0;
          _simulatedEta = 0;
        }
      });

      // Auto route to completion screen once status hits completed
      if (state.status == JobStatus.completed) {
        timer.cancel();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (c) => const CompletionScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _gridAnimationController.dispose();
    _statusTickTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(antigravityOrchestratorProvider);
    final localization = ref.watch(localizationProvider);
    
    final booking = state.currentBooking;
    if (booking == null) {
      return const Scaffold(body: Center(child: Text('No active booking found.')));
    }

    return Scaffold(
      body: Stack(
        children: [
          // 1. Live Animated Map Tracking
          Positioned.fill(
            child: Container(
              color: const Color(0xFF0F172A),
              child: Stack(
                children: [
                  // Grid
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _TrackingGridPainter(animationValue: _gridAnimationController.value),
                    ),
                  ),

                  // Route Line (Customer to Worker)
                  CustomPaint(
                    size: Size.infinite,
                    painter: _RouteLinePainter(workerX: _workerX, workerY: _workerY),
                  ),

                  // Customer Pin
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.person_pin_circle, color: Colors.white, size: 36),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue,
                            borderRadius: const BorderRadius.all(Radius.circular(8)),
                          ),
                          child: const Text(
                            'YOU',
                            style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                        )
                      ],
                    ),
                  ),

                  // Moving Worker Pin
                  AnimatedAlign(
                    duration: const Duration(seconds: 1),
                    alignment: Alignment(_workerX * 4, _workerY * 4), // Scale offset for visual spacing
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppColors.teal,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 6, spreadRadius: 1)],
                          ),
                          child: const Icon(Icons.directions_bike, color: Colors.white, size: 24),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            booking.worker.name,
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Top Header (Status banner)
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.teal.withValues(alpha: 0.1),
                    child: const Icon(Icons.delivery_dining, color: AppColors.teal),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getStatusTitle(state.status, localization, booking.worker.name),
                          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryBlue),
                        ),
                        Text(
                          _getStatusSubText(state.status, _simulatedEta),
                          style: GoogleFonts.inter(fontSize: 12, color: AppColors.textLight),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Bottom sheet lifecycle card
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(28), topRight: Radius.circular(28)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, -4))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Worker Details Row
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundImage: NetworkImage(booking.worker.profileImage),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              booking.worker.name,
                              style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textDark),
                            ),
                            Text(
                              '${booking.worker.title} | ${booking.worker.rating}★',
                              style: GoogleFonts.inter(fontSize: 13, color: AppColors.textLight),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${booking.agreedPrice.toInt()}',
                            style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                          ),
                          const Text('PKR agreed', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
                        ],
                      )
                    ],
                  ),
                  const Divider(height: 24),

                  // Lifecycle Stepper (Horizontal)
                  _buildStepper(state.status),
                  const SizedBox(height: 20),

                  // Emergency bypass button in case they want to complete instantly
                  OutlinedButton(
                    onPressed: () {
                      ref.read(antigravityOrchestratorProvider.notifier).setJobStatus(JobStatus.completed);
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      side: const BorderSide(color: AppColors.teal),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text('Simulate Instant Completion', style: GoogleFonts.inter(color: AppColors.teal, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),

          // Floating Trace Console
          const Positioned(
            bottom: 240,
            right: 20,
            child: AgentConsoleWidget(),
          ),
        ],
      ),
    );
  }

  String _getStatusTitle(JobStatus status, AppLocalizations loc, String workerName) {
    switch (status) {
      case JobStatus.accepted:
        return 'Booking Confirmed';
      case JobStatus.onTheWay:
        return '$workerName is coming';
      case JobStatus.working:
        return 'Work in progress';
      case JobStatus.completed:
        return 'Service completed';
      default:
        return 'En-route';
    }
  }

  String _getStatusSubText(JobStatus status, int eta) {
    switch (status) {
      case JobStatus.accepted:
        return 'Worker preparing toolkit';
      case JobStatus.onTheWay:
        return 'Estimated arrival: $eta min';
      case JobStatus.working:
        return 'Worker fixing the issue';
      case JobStatus.completed:
        return 'Generating receipt';
      default:
        return '';
    }
  }

  Widget _buildStepper(JobStatus activeStatus) {
    final steps = [
      {'status': JobStatus.accepted, 'label': 'Accepted'},
      {'status': JobStatus.onTheWay, 'label': 'On The Way'},
      {'status': JobStatus.working, 'label': 'Working'},
      {'status': JobStatus.completed, 'label': 'Done'},
    ];

    int activeIndex = steps.indexWhere((step) => step['status'] == activeStatus);
    if (activeIndex == -1 && activeStatus == JobStatus.searching) activeIndex = 0;

    return Row(
      children: List.generate(steps.length, (index) {
        final step = steps[index];
        final bool isPast = index < activeIndex;
        final bool isCurrent = index == activeIndex;
        final bool isUpcoming = index > activeIndex;

        Color circleColor = Colors.grey.shade300;
        Color textColor = AppColors.textLight;
        if (isPast) {
          circleColor = AppColors.teal;
          textColor = AppColors.teal;
        } else if (isCurrent) {
          circleColor = AppColors.primaryBlue;
          textColor = AppColors.primaryBlue;
        }

        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: Container(height: 2, color: index == 0 ? Colors.transparent : (isUpcoming ? Colors.grey.shade300 : AppColors.teal))),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(color: circleColor, shape: BoxShape.circle),
                    child: Center(
                      child: isPast
                          ? const Icon(Icons.check, size: 16, color: Colors.white)
                          : Text('${index + 1}', style: TextStyle(color: isCurrent ? Colors.white : AppColors.textLight, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  Expanded(child: Container(height: 2, color: index == steps.length - 1 ? Colors.transparent : (index < activeIndex ? AppColors.teal : Colors.grey.shade300))),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                step['label'] as String,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                  color: textColor,
                ),
              )
            ],
          ),
        );
      }),
    );
  }
}

// Vector Grid Painter for tracking screen
class _TrackingGridPainter extends CustomPainter {
  final double animationValue;
  _TrackingGridPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.cyan.withValues(alpha: 0.05)
      ..strokeWidth = 1.0;
    
    double step = 50.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Custom Painter to draw connection line
class _RouteLinePainter extends CustomPainter {
  final double workerX;
  final double workerY;

  _RouteLinePainter({required this.workerX, required this.workerY});

  @override
  void paint(Canvas canvas, Size size) {
    final routePaint = Paint()
      ..color = AppColors.teal.withValues(alpha: 0.4)
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final double screenWidth = size.width;
    final double screenHeight = size.height;

    final customerOffset = Offset(screenWidth / 2, screenHeight / 2);
    // Align mapping matching the widget position logic
    final workerOffset = Offset(
      (screenWidth / 2) + (workerX * 4 * (screenWidth / 2)),
      (screenHeight / 2) + (workerY * 4 * (screenHeight / 2)),
    );

    // Draw dashed path
    final path = Path()
      ..moveTo(customerOffset.dx, customerOffset.dy)
      ..lineTo(workerOffset.dx, workerOffset.dy);
    
    canvas.drawPath(path, routePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
