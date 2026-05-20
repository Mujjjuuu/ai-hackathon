import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../agent/presentation/agent_console_widget.dart';
import '../../../agent/domain/antigravity_orchestrator.dart';
import '../../../agent/domain/models.dart';
import 'create_request_screen.dart';
import 'live_matching_screen.dart';
import 'offers_screen.dart';
import 'tracking_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = ref.watch(localizationProvider);
    final agentState = ref.watch(antigravityOrchestratorProvider);

    // Static Category Data with Unsplash images
    final categories = [
      {
        'id': 'plumbing',
        'key': 'plumber',
        'image': 'https://images.unsplash.com/photo-1581244277943-fe4a9c777189?w=400&auto=format&fit=crop&q=80',
        'price': '800 PKR',
      },
      {
        'id': 'electrician',
        'key': 'electrician',
        'image': 'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=400&auto=format&fit=crop&q=80',
        'price': '600 PKR',
      },
      {
        'id': 'ac_repair',
        'key': 'ac_repair',
        'image': 'https://images.unsplash.com/photo-1527018601619-a508a2be00cd?w=400&auto=format&fit=crop&q=80',
        'price': '1200 PKR',
      },
      {
        'id': 'mechanic',
        'key': 'mechanic',
        'image': 'https://images.unsplash.com/photo-1486006920555-c77dce18193b?w=400&auto=format&fit=crop&q=80',
        'price': '1000 PKR',
      },
      {
        'id': 'cleaner',
        'key': 'cleaner',
        'image': 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=400&auto=format&fit=crop&q=80',
        'price': '500 PKR',
      },
      {
        'id': 'carpenter',
        'key': 'carpenter',
        'image': 'https://images.unsplash.com/photo-1533090161767-e6ffed986c88?w=400&auto=format&fit=crop&q=80',
        'price': '900 PKR',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.location_on, color: AppColors.teal, size: 24),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Islamabad, G-11 Sector',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  'Current Location detected',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.1),
              child: const Icon(Icons.person, color: AppColors.primaryBlue),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                
                // Active Dispatch Notification Widget
                if (agentState.currentRequest != null)
                  _buildActiveRequestWidget(context, agentState, localization),
                
                // Welcome Text
                Text(
                  'Bismillah! Kya kaam karwana hai?',
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBlue,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Choose a service or tell the AI what you need.',
                  style: GoogleFonts.inter(fontSize: 14, color: AppColors.textLight),
                ),
                const SizedBox(height: 20),

                // Search & Voice Input Box
                _buildSearchBanner(context, localization),
                const SizedBox(height: 24),

                // Service Categories Grid Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'All Services',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      'Image-First Select',
                      style: GoogleFonts.inter(fontSize: 12, color: AppColors.teal, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Service Grid (Clean rounded cards with real images)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    return _buildServiceCard(context, cat, localization);
                  },
                ),
                
                const SizedBox(height: 24),
                
                // Suggested Area
                Text(
                  localization.translate('suggested_for_you'),
                  style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
                const SizedBox(height: 12),
                _buildSuggestionCard(localization),
                
                const SizedBox(height: 100), // Spacing for floating trace console
              ],
            ),
          ),
          
          // Floating Antigravity Agent Trace Console overlay
          const Positioned(
            bottom: 24,
            right: 20,
            child: AgentConsoleWidget(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBanner(BuildContext context, AppLocalizations loc) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          )
        ],
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: AppColors.primaryBlue),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () {
                // Navigate to Create Request Screen directly
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (c) => const CreateRequestScreen(category: 'plumbing'),
                  ),
                );
              },
              child: Text(
                'e.g. "AC technician chahiye urgent"',
                style: GoogleFonts.inter(color: AppColors.textLight, fontSize: 14),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.mic, color: AppColors.primaryBlue, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(BuildContext context, Map<String, String> cat, AppLocalizations loc) {
    final name = loc.translate(cat['key']!);
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (c) => CreateRequestScreen(category: cat['id']!),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // Image
              Positioned.fill(
                child: Image.network(
                  cat['image']!,
                  fit: BoxFit.cover,
                  loadingBuilder: (c, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: AppColors.border.withValues(alpha: 0.5),
                      child: const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryBlue),
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Dark Gradient Overlay for readability
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withValues(alpha: 0.65),
                        Colors.black.withValues(alpha: 0.15),
                      ],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                ),
              ),
              // Text Content
              Positioned(
                bottom: 12,
                left: 12,
                right: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Price Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.teal,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Est: ${cat['price']}',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveRequestWidget(BuildContext context, AntigravityState state, AppLocalizations loc) {
    String statusText = 'Request Broadcast Active';
    IconData icon = Icons.radar_outlined;
    Color iconColor = AppColors.teal;
    Widget targetScreen = const LiveMatchingScreen();

    if (state.isBiddingActive) {
      statusText = 'Bids Received! Compare offers';
      icon = Icons.local_offer_outlined;
      iconColor = AppColors.orange;
      targetScreen = const OffersScreen();
    } else if (state.currentBooking != null) {
      targetScreen = const TrackingScreen();
      switch (state.status) {
        case JobStatus.accepted:
          statusText = 'Worker Assigned';
          icon = Icons.check_circle_outline;
          iconColor = AppColors.green;
          break;
        case JobStatus.onTheWay:
          statusText = 'Worker En-route (ETA: ${state.currentBooking!.worker.etaMinutes}m)';
          icon = Icons.directions_bike;
          iconColor = AppColors.infoBlue;
          break;
        case JobStatus.working:
          statusText = 'Job in Progress';
          icon = Icons.handyman_outlined;
          iconColor = AppColors.primaryBlue;
          break;
        case JobStatus.completed:
          statusText = 'Job Completed. Rate Worker';
          icon = Icons.star_outline;
          iconColor = AppColors.green;
          break;
        default:
          break;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withValues(alpha: 0.05),
        border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.2), width: 1.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: iconColor.withValues(alpha: 0.1),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Active Order: ${state.currentRequest?.serviceCategory.toUpperCase()}',
                  style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                ),
                const SizedBox(height: 2),
                Text(
                  statusText,
                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (c) => targetScreen));
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(80, 36),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              backgroundColor: AppColors.primaryBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            child: Text('View', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionCard(AppLocalizations loc) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              'https://images.unsplash.com/photo-1504384308090-c894fdcc538d?w=150',
              width: 60,
              height: 60,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Seasonal Tip: AC Servicing',
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textDark),
                ),
                const SizedBox(height: 2),
                Text(
                  'Summer heat is here! Clean your AC filters for lower bills.',
                  style: GoogleFonts.inter(fontSize: 12, color: AppColors.textLight),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
