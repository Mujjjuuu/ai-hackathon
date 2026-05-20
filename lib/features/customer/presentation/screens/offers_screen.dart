import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../agent/domain/antigravity_orchestrator.dart';
import '../../../agent/domain/models.dart';
import '../../../agent/presentation/agent_console_widget.dart';
import 'tracking_screen.dart';

class OffersScreen extends ConsumerStatefulWidget {
  const OffersScreen({super.key});

  @override
  ConsumerState<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends ConsumerState<OffersScreen> {
  int _activeTab = 1; // 0: Nearby, 1: Offers

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(antigravityOrchestratorProvider);
    final localization = ref.watch(localizationProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'ServiceHub',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            ref.read(antigravityOrchestratorProvider.notifier).resetWorkflow();
            Navigator.pop(context);
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 18,
              backgroundImage: NetworkImage(state.discoveredWorkers.isNotEmpty 
                  ? state.discoveredWorkers[0].profileImage 
                  : 'https://images.unsplash.com/photo-1540569014015-19a7be504e3a?w=150'),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 16),
                
                // 1. Rounded Capsule Tab Switcher
                _buildTabSwitcher(localization, state.bids.length),
                const SizedBox(height: 20),

                // 2. Active Tab Content
                Expanded(
                  child: _activeTab == 0
                      ? _buildNearbyList(state, localization)
                      : _buildOffersList(state, localization),
                ),
              ],
            ),
          ),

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

  Widget _buildTabSwitcher(AppLocalizations loc, int offersCount) {
    return Container(
      height: 54,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(27),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _activeTab = 0),
              child: Container(
                decoration: BoxDecoration(
                  color: _activeTab == 0 ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(23),
                  boxShadow: _activeTab == 0
                      ? [const BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))]
                      : null,
                ),
                child: Center(
                  child: Text(
                    loc.translate('nearby'),
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: _activeTab == 0 ? AppColors.primaryBlue : AppColors.textLight,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _activeTab = 1),
              child: Container(
                decoration: BoxDecoration(
                  color: _activeTab == 1 ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(23),
                  boxShadow: _activeTab == 1
                      ? [const BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))]
                      : null,
                ),
                child: Center(
                  child: Text(
                    '${loc.translate('offers')} ($offersCount)',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: _activeTab == 1 ? AppColors.primaryBlue : AppColors.textLight,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNearbyList(AntigravityState state, AppLocalizations loc) {
    return ListView.builder(
      itemCount: state.discoveredWorkers.length,
      itemBuilder: (context, index) {
        final worker = state.discoveredWorkers[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: ListTile(
            leading: CircleAvatar(backgroundImage: NetworkImage(worker.profileImage)),
            title: Text(worker.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${worker.rating}★ | ${worker.title}'),
            trailing: Text('${worker.etaMinutes}m away', style: const TextStyle(color: AppColors.teal, fontWeight: FontWeight.bold)),
          ),
        );
      },
    );
  }

  Widget _buildOffersList(AntigravityState state, AppLocalizations loc) {
    if (state.bids.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: AppColors.primaryBlue),
            const SizedBox(height: 16),
            Text(
              'Awaiting bids from nearby workers...',
              style: GoogleFonts.inter(color: AppColors.textLight),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: state.bids.length,
      padding: const EdgeInsets.only(bottom: 100),
      itemBuilder: (context, index) {
        final bid = state.bids[index];
        final worker = bid.worker;
        
        // Highlights based on type of recommendation
        bool isBestValue = worker.name == 'Ahmed Hassan';
        bool isFastest = worker.name == 'Sara Khan';
        
        Color borderColor = AppColors.border;
        String? badgeText;
        Color badgeColor = Colors.grey;

        if (isBestValue) {
          borderColor = AppColors.teal;
          badgeText = loc.translate('best_value');
          badgeColor = AppColors.teal;
        } else if (isFastest) {
          borderColor = Colors.cyan;
          badgeText = loc.translate('fastest');
          badgeColor = Colors.cyan.shade600;
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: borderColor,
              width: (isBestValue || isFastest) ? 2 : 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x08000000),
                blurRadius: 8,
                offset: Offset(0, 4),
              )
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Image with "PRO" overlay
                    Stack(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: NetworkImage(worker.profileImage),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        if (isBestValue)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F766E),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'PRO',
                                style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    
                    // Middle Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                worker.name,
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: AppColors.textDark,
                                ),
                              ),
                              if (badgeText != null) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: badgeColor.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    badgeText,
                                    style: TextStyle(
                                      color: badgeColor,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ]
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.orange, size: 14),
                              const SizedBox(width: 2),
                              Text(
                                '${worker.rating}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '(${worker.reviewsCount} reviews)',
                                style: const TextStyle(color: AppColors.textLight, fontSize: 12),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          // Stats Bar (grey box)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isFastest ? Icons.flash_on : Icons.access_time,
                                  size: 14,
                                  color: isFastest ? AppColors.teal : AppColors.textLight,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${worker.etaMinutes} min away',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isFastest ? AppColors.teal : AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(width: 1, height: 12, color: Colors.grey.shade300),
                                const SizedBox(width: 8),
                                Icon(
                                  worker.isVerified ? Icons.verified_user : Icons.thumb_up_alt_outlined,
                                  size: 14,
                                  color: AppColors.textLight,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  worker.isVerified ? 'Verified' : 'Expert',
                                  style: const TextStyle(fontSize: 12, color: AppColors.textDark),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                    
                    // Price Tag
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${bid.offeredPrice.toInt()}',
                          style: GoogleFonts.inter(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const Text(
                          'PKR',
                          style: TextStyle(fontSize: 11, color: AppColors.textLight, fontWeight: FontWeight.bold),
                        ),
                        if (bid.status == 'negotiating') ...[
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.orange.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Counter sent',
                              style: TextStyle(color: AppColors.orange, fontSize: 8, fontWeight: FontWeight.bold),
                            ),
                          )
                        ]
                      ],
                    )
                  ],
                ),
              ),
              
              // Action Buttons - Matches screenshot 2
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _handleAcceptBid(context, bid),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          backgroundColor: AppColors.primaryBlue,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(loc.translate('accept'), style: const TextStyle(fontSize: 15)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _showNegotiateDialog(context, bid),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          backgroundColor: const Color(0xFFE5E7EB),
                          foregroundColor: AppColors.textDark,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        child: Text(loc.translate('negotiate'), style: const TextStyle(fontSize: 15)),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        );
      },
    );
  }

  void _handleAcceptBid(BuildContext context, Bid bid) {
    ref.read(antigravityOrchestratorProvider.notifier).runBookingAgent(bid);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (c) => const TrackingScreen()),
    );
  }

  void _showNegotiateDialog(BuildContext context, Bid bid) {
    double counterVal = bid.offeredPrice - 200;
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text('Counter Offer for ${bid.worker.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Propose a lower price. Worker can accept, counter-offer, or decline.'),
                  const SizedBox(height: 20),
                  Text(
                    '${counterVal.toInt()} PKR',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                  ),
                  Slider(
                    value: counterVal,
                    min: bid.worker.basePrice * 0.8,
                    max: bid.offeredPrice,
                    divisions: 10,
                    activeColor: AppColors.teal,
                    onChanged: (val) {
                      setStateDialog(() {
                        counterVal = val;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: AppColors.textLight)),
                ),
                ElevatedButton(
                  onPressed: () {
                    ref.read(antigravityOrchestratorProvider.notifier).negotiateBid(bid.id, counterVal);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, minimumSize: const Size(100, 40)),
                  child: const Text('Send Offer'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
