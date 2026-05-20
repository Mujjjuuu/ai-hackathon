import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../agent/domain/antigravity_orchestrator.dart';
import '../../../agent/presentation/agent_console_widget.dart';
import 'live_matching_screen.dart';

class CreateRequestScreen extends ConsumerStatefulWidget {
  final String category; // plumbing, electrician, ac_repair, mechanic, cleaner, carpenter

  const CreateRequestScreen({super.key, required this.category});

  @override
  ConsumerState<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends ConsumerState<CreateRequestScreen> {
  // Voice Recording Simulation
  bool _isRecording = false;
  bool _hasRecorded = false;
  int _recordSeconds = 0;
  Timer? _recordTimer;
  
  // Budget & Urgency states
  double _budget = 1400;
  bool _isEmergency = true;
  final _textDescController = TextEditingController();

  // Preset Mock Images matching screenshot 3
  final List<String> _attachedImages = [
    'https://images.unsplash.com/photo-1504307651254-35680f356dfd?w=150', // metal pipes
    'https://images.unsplash.com/photo-1584622650111-993a426fbf0a?w=150', // sink/bathroom leak
  ];

  @override
  void dispose() {
    _recordTimer?.cancel();
    _textDescController.dispose();
    super.dispose();
  }

  void _startRecording() {
    setState(() {
      _isRecording = true;
      _recordSeconds = 0;
      _hasRecorded = false;
    });
    ref.read(antigravityOrchestratorProvider.notifier).addLog(
      'Audio Input Agent',
      'Microphone input activated. Buffering speech streaming...',
      LogSeverity.info,
    );
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _recordSeconds++;
      });
    });
  }

  void _stopRecording() {
    _recordTimer?.cancel();
    setState(() {
      _isRecording = false;
      _hasRecorded = true;
    });
    // Auto-transcribe using simulated speech-to-text
    final String transcription = _getSimulatedTranscription();
    _textDescController.text = transcription;
    ref.read(antigravityOrchestratorProvider.notifier).addLog(
      'Speech-To-Text Agent',
      'Transcription finished: "$transcription"',
      LogSeverity.success,
    );
  }

  String _getSimulatedTranscription() {
    switch (widget.category) {
      case 'plumbing':
        return 'Kitchen sink pipe leak ho gaya hai, paani beh raha hai jaldi aayen.';
      case 'ac_repair':
        return 'AC thandi hawa nahi de raha aur compressor se aawaz aa rahi hai.';
      case 'electrician':
        return 'Main board mein short circuit hua hai aur light chali gayi hai.';
      default:
        return 'Urgent help required for ${widget.category} repair work in my home.';
    }
  }

  String _getCategoryHeroImage() {
    switch (widget.category) {
      case 'plumbing':
        return 'https://images.unsplash.com/photo-1504307651254-35680f356dfd?w=600';
      case 'ac_repair':
        return 'https://images.unsplash.com/photo-1621905252507-b354bc25edac?w=600';
      case 'electrician':
        return 'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=600';
      default:
        return 'https://images.unsplash.com/photo-1581244277943-fe4a9c777189?w=600';
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = ref.watch(localizationProvider);
    final categoryName = localization.translate(widget.category);
    final heroImg = _getCategoryHeroImage();

    return Scaffold(
      appBar: AppBar(
        title: Text(localization.translate('describe_problem')),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Hero Card
                _buildHeroCard(categoryName, heroImg),
                const SizedBox(height: 20),

                // 2. Describe Problem Box / Voice Note
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localization.translate('describe_problem'),
                        style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                      const SizedBox(height: 12),
                      _buildVoiceRecorderCard(localization),
                      const SizedBox(height: 16),
                      // Text fallback
                      TextField(
                        controller: _textDescController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText: 'Enter text details here...',
                          fillColor: Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 3. Photo Upload UI
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'PHOTOS (${_attachedImages.length})',
                            style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textLight),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _attachedImages.add('https://images.unsplash.com/photo-1542013936693-8848e5740a7a?w=150');
                              });
                            },
                            child: Text(
                              localization.translate('add_more'),
                              style: GoogleFonts.inter(fontSize: 13, color: AppColors.primaryBlue, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildPhotosRow(),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 4. Urgency
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localization.translate('how_fast'),
                        style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildUrgencyCard(
                              title: localization.translate('emergency'),
                              active: _isEmergency,
                              onTap: () => setState(() => _isEmergency = true),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildUrgencyCard(
                              title: localization.translate('scheduled'),
                              active: !_isEmergency,
                              onTap: () => setState(() => _isEmergency = false),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 5. Budget Slider
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            localization.translate('your_budget'),
                            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                          ),
                          Text(
                            '${_budget.toInt()} PKR',
                            style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                          ),
                        ],
                      ),
                      Slider(
                        value: _budget,
                        min: 500,
                        max: 5000,
                        divisions: 45,
                        activeColor: AppColors.primaryBlue,
                        inactiveColor: AppColors.border,
                        onChanged: (val) {
                          setState(() => _budget = val);
                        },
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(localization.translate('low_budget'), style: GoogleFonts.inter(fontSize: 12, color: AppColors.textLight)),
                          Text(localization.translate('high_quality'), style: GoogleFonts.inter(fontSize: 12, color: AppColors.textLight)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 6. Action Button Fixed at Bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  )
                ],
              ),
              child: ElevatedButton(
                onPressed: () => _handleSubmitRequest(context),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(localization.translate('find_workers')),
                    const SizedBox(width: 8),
                    const Icon(Icons.search),
                  ],
                ),
              ),
            ),
          ),
          
          // Floating Trace Console
          const Positioned(
            bottom: 100,
            right: 20,
            child: AgentConsoleWidget(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(String title, String image) {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Stack(
        children: [
          Positioned.fill(child: Image.network(image, fit: BoxFit.cover)),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black87, Colors.black.withValues(alpha: 0.2)],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 16,
            left: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.teal,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    title.toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Emergency Repair',
                  style: GoogleFonts.inter(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceRecorderCard(AppLocalizations loc) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          GestureDetector(
            onLongPressStart: (_) => _startRecording(),
            onLongPressEnd: (_) => _stopRecording(),
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: _isRecording ? AppColors.red : AppColors.primaryBlue,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (_isRecording ? AppColors.red : AppColors.primaryBlue).withValues(alpha: 0.3),
                    blurRadius: 15,
                    spreadRadius: 4,
                  )
                ],
              ),
              child: Icon(
                _isRecording ? Icons.fiber_manual_record : Icons.mic,
                color: Colors.white,
                size: 36,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _isRecording
                ? 'RECORDING... (${_recordSeconds}s)'
                : (_hasRecorded ? loc.translate('voice_recorded') : loc.translate('hold_to_record')),
            style: GoogleFonts.inter(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: _isRecording ? AppColors.red : AppColors.primaryBlue,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _hasRecorded ? loc.translate('tap_to_play') : loc.translate('voice_hint'),
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 12, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotosRow() {
    return SizedBox(
      height: 80,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ..._attachedImages.map((img) {
            return Stack(
              children: [
                Container(
                  margin: const EdgeInsets.only(right: 12),
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(image: Image.network(img).image, fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 16,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _attachedImages.remove(img);
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                      child: const Icon(Icons.close, color: Colors.white, size: 14),
                    ),
                  ),
                )
              ],
            );
          }),
          // Dotted outline for "+ Add more" matching screenshot
          GestureDetector(
            onTap: () {
              setState(() {
                _attachedImages.add('https://images.unsplash.com/photo-1542013936693-8848e5740a7a?w=150');
              });
            },
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, style: BorderStyle.solid),
              ),
              child: const Icon(Icons.add_a_photo_outlined, color: AppColors.textLight),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUrgencyCard({required String title, required bool active, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: active ? AppColors.primaryBlue : AppColors.background,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: active ? AppColors.primaryBlue : AppColors.border),
        ),
        child: Center(
          child: Text(
            title,
            style: GoogleFonts.inter(
              color: active ? Colors.white : AppColors.textLight,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSubmitRequest(BuildContext context) async {
    final orchestrator = ref.read(antigravityOrchestratorProvider.notifier);
    
    // 1. Trigger Intent Understanding Agent
    final request = await orchestrator.runIntentAgent(
      category: widget.category,
      description: _textDescController.text.isNotEmpty 
          ? _textDescController.text 
          : 'Urgent plumbing issue, pipe leakage',
      urgency: _isEmergency ? 'emergency' : 'scheduled',
      budget: _budget,
      location: 'Islamabad, G-11 Sector',
      voicePath: _hasRecorded ? 'audio_simulated.wav' : null,
    );

    // Navigate to live matching (radar) screen
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (c) => const LiveMatchingScreen()),
    );

    // 2. Discover nearby workers
    final workers = await orchestrator.runProviderDiscoveryAgent(request);

    // 3. Rank workers
    await orchestrator.runMatchingRankingAgent(workers);

    // 4. Generate recommendations
    await orchestrator.runRecommendationAgent(workers);

    // 5. Broadcast requests and generate competitive bids in the background
    await orchestrator.simulateIncomingBids();
  }
}
