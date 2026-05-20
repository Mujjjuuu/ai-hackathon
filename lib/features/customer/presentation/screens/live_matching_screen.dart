import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../agent/domain/antigravity_orchestrator.dart';
import '../../../agent/presentation/agent_console_widget.dart';
import 'offers_screen.dart';

class LiveMatchingScreen extends ConsumerStatefulWidget {
  const LiveMatchingScreen({super.key});

  @override
  ConsumerState<LiveMatchingScreen> createState() => _LiveMatchingScreenState();
}

class _LiveMatchingScreenState extends ConsumerState<LiveMatchingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _radarController;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    // Check periodically if bids have arrived from backend simulation. If yes, auto-redirect to OffersScreen.
    _navigationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final state = ref.read(antigravityOrchestratorProvider);
      if (state.isBiddingActive) {
        timer.cancel();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (c) => const OffersScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _radarController.dispose();
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(antigravityOrchestratorProvider);
    final localization = ref.watch(localizationProvider);
    
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          // 1. Interactive Custom Grid Map with radar pulse
          Positioned.fill(
            child: Container(
              color: const Color(0xFF0F172A), // Dark slate blue background
              child: Stack(
                children: [
                  // Vector Grid Painter
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _GridMapPainter(animationValue: _radarController.value),
                    ),
                  ),
                  
                  // Pulsing Search Radar
                  Center(
                    child: AnimatedBuilder(
                      animation: _radarController,
                      builder: (context, child) {
                        return Container(
                          width: 250 * _radarController.value,
                          height: 250 * _radarController.value,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.teal.withValues(alpha: 1.0 - _radarController.value),
                              width: 2,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Center Pin (Customer Location)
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

                  // Worker Location Pins on Map
                  ...state.discoveredWorkers.map((worker) {
                    return Positioned(
                      left: (screenWidth / 2) + (worker.xOffset * screenWidth),
                      top: (screenHeight / 2) + (worker.yOffset * screenHeight),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: AppColors.teal,
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
                            ),
                            child: const Icon(Icons.handyman, color: Colors.white, size: 16),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${worker.name.split(' ').first} (${worker.etaMinutes}m)',
                              style: const TextStyle(color: Colors.white, fontSize: 8),
                            ),
                          )
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          // 2. Top Banner (Finding nearby workers...) - Matches screenshot 5
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  )
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundImage: NetworkImage(state.discoveredWorkers.isNotEmpty 
                        ? state.discoveredWorkers[0].profileImage 
                        : 'https://images.unsplash.com/photo-1540569014015-19a7be504e3a?w=150'),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localization.translate('finding_workers'),
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '12 Professionals Active in your area',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textLight,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      ref.read(antigravityOrchestratorProvider.notifier).resetWorkflow();
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.05),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, size: 16, color: AppColors.textLight),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Bottom Panel (Live Updates / Boost Visibility) - Matches screenshot 5
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 15,
                    offset: Offset(0, -5),
                  )
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bottom Sheet drag handle line
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Live Updates header with viewing count
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        localization.translate('live_updates'),
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.teal.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '3 VIEWING',
                          style: GoogleFonts.inter(
                            color: AppColors.teal,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Horizontal scrolling of workers reviewing details
                  SizedBox(
                    height: 90,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buildViewingWorkerCard(
                          name: 'Alex Rivera',
                          role: 'Pro Handyman',
                          status: 'Reviewing your task details',
                          image: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
                        ),
                        const SizedBox(width: 12),
                        _buildViewingWorkerCard(
                          name: 'Ahmed Hassan',
                          role: 'Verified Specialist',
                          status: 'Checking audio explanation',
                          image: 'https://images.unsplash.com/photo-1540569014015-19a7be504e3a?w=150',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Boost Visibility Button
                  ElevatedButton(
                    onPressed: () {
                      ref.read(antigravityOrchestratorProvider.notifier).addLog(
                        'Boost Agent',
                        'Customer boosted request visibility. Service priority escalated.',
                        LogSeverity.warning,
                      );
                      // Force quicker simulation response
                      ref.read(antigravityOrchestratorProvider.notifier).simulateIncomingBids();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      minimumSize: const Size(double.infinity, 56),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(localization.translate('boost_visibility')),
                        const SizedBox(width: 8),
                        const Icon(Icons.flash_on, size: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Floating Trace Console
          const Positioned(
            bottom: 260,
            right: 20,
            child: AgentConsoleWidget(),
          ),
        ],
      ),
    );
  }

  Widget _buildViewingWorkerCard({
    required String name,
    required String role,
    required String status,
    required String image,
  }) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundImage: NetworkImage(image),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  name,
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textDark),
                ),
                Text(
                  role,
                  style: GoogleFonts.inter(fontSize: 11, color: AppColors.textLight),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.visibility, size: 12, color: AppColors.teal),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        status,
                        style: GoogleFonts.inter(fontSize: 10, color: AppColors.teal, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Painter for Vector-Grid Map Background
class _GridMapPainter extends CustomPainter {
  final double animationValue;

  _GridMapPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.cyan.withValues(alpha: 0.08)
      ..strokeWidth = 1.0;

    final roadPaint = Paint()
      ..color = Colors.cyan.withValues(alpha: 0.15)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    // Draw Grid lines
    double gridStep = 40.0;
    for (double x = 0; x < size.width; x += gridStep) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += gridStep) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Draw simulated road lines
    canvas.drawLine(Offset(0, size.height * 0.4), Offset(size.width, size.height * 0.4), roadPaint);
    canvas.drawLine(Offset(0, size.height * 0.75), Offset(size.width, size.height * 0.75), roadPaint);
    canvas.drawLine(Offset(size.width * 0.3, 0), Offset(size.width * 0.3, size.height), roadPaint);
    canvas.drawLine(Offset(size.width * 0.7, 0), Offset(size.width * 0.7, size.height), roadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
