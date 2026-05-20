import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../agent/domain/antigravity_orchestrator.dart';
import '../../../agent/presentation/agent_console_widget.dart';
import 'home_screen.dart';

class CompletionScreen extends ConsumerStatefulWidget {
  const CompletionScreen({super.key});

  @override
  ConsumerState<CompletionScreen> createState() => _CompletionScreenState();
}

class _CompletionScreenState extends ConsumerState<CompletionScreen> {
  double _rating = 0.0;
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(antigravityOrchestratorProvider);
    final localization = ref.watch(localizationProvider);
    final booking = state.currentBooking;
    
    final String workerName = booking?.worker.name ?? 'Marcus Thompson';
    final String workerTitle = booking?.worker.title ?? 'Verified Specialist';
    final String profileImg = booking?.worker.profileImage ?? 'https://images.unsplash.com/photo-1540569014015-19a7be504e3a?w=150';
    final double agreedPrice = booking?.agreedPrice ?? 1400.0;
    final String txnId = booking?.txnId ?? 'TXN-482910';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'ServiceHub',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
        ),
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          // Main Scrollable area matching screenshot 1
          SingleChildScrollView(
            padding: const EdgeInsets.only(left: 24, right: 24, bottom: 120),
            child: Column(
              children: [
                const SizedBox(height: 24),
                
                // 1. Checkmark Circle Animation
                Center(
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: AppColors.teal.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: const BoxDecoration(
                          color: Color(0xFF6EE7B7), // Bright mint green
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check, size: 64, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // 2. Service Completed Title
                Text(
                  localization.translate('service_completed'),
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBlue,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your ${booking?.request.serviceCategory ?? "service"} repair has been finalized.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppColors.textLight,
                  ),
                ),
                const SizedBox(height: 24),

                // 3. Receipt Box - Matches screenshot 1
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(color: Color(0x06000000), blurRadius: 10, offset: Offset(0, 4))
                    ],
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            localization.translate('total_amount'),
                            style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.textDark, fontSize: 16),
                          ),
                          Text(
                            '${agreedPrice.toInt()} PKR',
                            style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.receipt_long_outlined, color: AppColors.textLight, size: 18),
                              const SizedBox(width: 8),
                              Text(txnId, style: GoogleFonts.shareTechMono(color: AppColors.textLight)),
                            ],
                          ),
                          GestureDetector(
                            onTap: () => _showReceiptDetails(context, agreedPrice, txnId),
                            child: Text(
                              localization.translate('view_receipt'),
                              style: GoogleFonts.inter(
                                color: AppColors.primaryBlue,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          )
                        ],
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 4. Specialist Feedback Box - Matches screenshot 1
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      // Profile info
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundImage: NetworkImage(profileImg),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  workerName,
                                  style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark),
                                ),
                                Text(
                                  workerTitle,
                                  style: GoogleFonts.inter(fontSize: 12, color: AppColors.teal, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        localization.translate('rate_experience'),
                        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textLight),
                      ),
                      const SizedBox(height: 12),
                      
                      // Interactive Stars
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          return IconButton(
                            icon: Icon(
                              index < _rating ? Icons.star : Icons.star_border,
                              color: Colors.orange,
                              size: 32,
                            ),
                            onPressed: () {
                              setState(() {
                                _rating = index + 1.0;
                              });
                            },
                          );
                        }),
                      ),
                      const SizedBox(height: 12),

                      // Comment Textfield
                      TextField(
                        controller: _commentController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: localization.translate('add_comment'),
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 5. Fixed bottom action bar (Done & TRANSACTION SECURED) - Matches screenshot 1
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              color: Colors.white,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      ref.read(antigravityOrchestratorProvider.notifier).submitReview(_rating, _commentController.text);
                      ref.read(antigravityOrchestratorProvider.notifier).resetWorkflow();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (c) => const HomeScreen()),
                        (route) => false,
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(localization.translate('done')),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_ios, size: 14),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'TRANSACTION SECURED',
                    style: GoogleFonts.shareTechMono(
                      color: AppColors.textLight.withValues(alpha: 0.6),
                      fontSize: 10,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                ],
              ),
            ),
          ),

          // Floating Trace Console
          const Positioned(
            bottom: 120,
            right: 20,
            child: AgentConsoleWidget(),
          ),
        ],
      ),
    );
  }

  void _showReceiptDetails(BuildContext context, double price, String txn) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Booking Receipt', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildReceiptRow('Base Payout', '${(price * 0.9).toInt()} PKR'),
              _buildReceiptRow('Platform Service Fee', '${(price * 0.1).toInt()} PKR'),
              const Divider(),
              _buildReceiptRow('Total Amount', '${price.toInt()} PKR', isBold: true),
              _buildReceiptRow('Transaction ID', txn),
              _buildReceiptRow('Payment Status', 'PAID (Cash/Wallet)'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            )
          ],
        );
      },
    );
  }

  Widget _buildReceiptRow(String label, String val, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.textLight, fontSize: 13, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(val, style: TextStyle(color: AppColors.textDark, fontSize: 13, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}
