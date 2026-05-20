import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'agent_log.dart';
import 'models.dart';

// Re-export for convenience so other files importing this orchestrator
// can access AgentLog + LogSeverity without adding extra imports.
export 'agent_log.dart';

class AntigravityState {
  final List<AgentLog> logs;
  final ServiceRequest? currentRequest;
  final List<Worker> discoveredWorkers;
  final List<Bid> bids;
  final Booking? currentBooking;
  final JobStatus status;
  final bool isSearching;
  final bool isBiddingActive;

  AntigravityState({
    required this.logs,
    this.currentRequest,
    required this.discoveredWorkers,
    required this.bids,
    this.currentBooking,
    this.status = JobStatus.searching,
    this.isSearching = false,
    this.isBiddingActive = false,
  });

  AntigravityState copyWith({
    List<AgentLog>? logs,
    ServiceRequest? currentRequest,
    List<Worker>? discoveredWorkers,
    List<Bid>? bids,
    Booking? currentBooking,
    JobStatus? status,
    bool? isSearching,
    bool? isBiddingActive,
  }) {
    return AntigravityState(
      logs: logs ?? this.logs,
      currentRequest: currentRequest ?? this.currentRequest,
      discoveredWorkers: discoveredWorkers ?? this.discoveredWorkers,
      bids: bids ?? this.bids,
      currentBooking: currentBooking ?? this.currentBooking,
      status: status ?? this.status,
      isSearching: isSearching ?? this.isSearching,
      isBiddingActive: isBiddingActive ?? this.isBiddingActive,
    );
  }
}

class AntigravityOrchestrator extends StateNotifier<AntigravityState> {
  AntigravityOrchestrator()
      : super(AntigravityState(
          logs: [],
          discoveredWorkers: [],
          bids: [],
        )) {
    // Initial boot log
    addLog(
      'Antigravity System',
      'Google Antigravity Agentic OS initialized. Listening for client requests...',
      LogSeverity.success,
    );
  }

  void addLog(String agentName, String message, [LogSeverity severity = LogSeverity.info, Map<String, dynamic>? details]) {
    final newLog = AgentLog(
      agentName: agentName,
      message: message,
      timestamp: DateTime.now(),
      severity: severity,
      details: details,
    );
    state = state.copyWith(logs: [newLog, ...state.logs]);
  }

  void clearLogs() {
    state = state.copyWith(logs: []);
  }

  // --- AGENT 1: Intent Understanding Agent ---
  Future<ServiceRequest> runIntentAgent({
    required String category,
    required String description,
    required String urgency,
    required double budget,
    required String location,
    String? voicePath,
  }) async {
    addLog(
      'Intent Understanding Agent',
      'Processing service request: Category=$category, Description="$description", Location="$location"',
      LogSeverity.info,
    );

    // Language identification heuristic
    String detectedLang = 'English';
    if (description.contains('chahiye') || description.contains('kharab') || description.contains('hai')) {
      detectedLang = 'Roman Urdu';
    } else if (RegExp(r'[\u0600-\u06FF]').hasMatch(description)) {
      detectedLang = 'Urdu (Arabic Script)';
    }

    addLog(
      'Intent Understanding Agent',
      'Language identified: $detectedLang. Extracting service metadata...',
      LogSeverity.info,
    );

    await Future.delayed(const Duration(milliseconds: 800));

    final parsedRequest = ServiceRequest(
      id: const Uuid().v4(),
      serviceCategory: category,
      urgency: urgency,
      budget: budget,
      locationName: location,
      description: description,
      voiceNotePath: voicePath,
      imagePaths: [],
    );

    addLog(
      'Intent Understanding Agent',
      'Extraction Complete! ServiceType="${parsedRequest.serviceCategory}", Urgency="${parsedRequest.urgency.toUpperCase()}", TargetBudget=${parsedRequest.budget} PKR',
      LogSeverity.success,
      {
        'Service': parsedRequest.serviceCategory,
        'Urgency': parsedRequest.urgency,
        'Budget': '${parsedRequest.budget} PKR',
        'Location': parsedRequest.locationName,
      },
    );

    state = state.copyWith(currentRequest: parsedRequest, isSearching: true, status: JobStatus.searching);
    return parsedRequest;
  }

  // --- AGENT 2: Provider Discovery Agent ---
  Future<List<Worker>> runProviderDiscoveryAgent(ServiceRequest request) async {
    addLog(
      'Provider Discovery Agent',
      'Initiating geo-radius scan (5.0 km) for active "${request.serviceCategory}" workers nearby...',
      LogSeverity.info,
    );

    await Future.delayed(const Duration(milliseconds: 1000));

    // Preset mock workers matching exactly the screenshots
    final allMockWorkers = [
      Worker(
        id: 'w1',
        name: 'Ahmed Hassan',
        rating: 4.9,
        reviewsCount: 124,
        serviceType: 'plumbing',
        basePrice: 1400,
        distanceKm: 2.1,
        etaMinutes: 8,
        isVerified: true,
        profileImage: 'https://images.unsplash.com/photo-1540569014015-19a7be504e3a?w=150',
        title: 'Verified Specialist',
        xOffset: -0.15,
        yOffset: 0.1,
      ),
      Worker(
        id: 'w2',
        name: 'Sara Khan',
        rating: 4.8,
        reviewsCount: 89,
        serviceType: 'plumbing',
        basePrice: 1650,
        distanceKm: 1.2,
        etaMinutes: 3,
        isVerified: true,
        profileImage: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
        title: 'Pro Handyman',
        xOffset: 0.2,
        yOffset: -0.1,
      ),
      Worker(
        id: 'w3',
        name: 'Zubair Malik',
        rating: 4.7,
        reviewsCount: 210,
        serviceType: 'plumbing',
        basePrice: 1500,
        distanceKm: 3.5,
        etaMinutes: 12,
        isVerified: false,
        profileImage: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
        title: 'Expert',
        xOffset: -0.05,
        yOffset: -0.2,
      ),
      Worker(
        id: 'w4',
        name: 'Alex Rivera',
        rating: 4.9,
        reviewsCount: 412,
        serviceType: 'plumbing',
        basePrice: 1300,
        distanceKm: 0.8,
        etaMinutes: 2,
        isVerified: true,
        profileImage: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
        title: 'Master plumber',
        xOffset: 0.05,
        yOffset: 0.18,
      ),
    ];

    // Filter by service category (we simulate by mapping standard categories to plumbing or general)
    final matched = allMockWorkers; 

    addLog(
      'Provider Discovery Agent',
      'Found ${matched.length} active matching providers within service radius. Broadening broadcast...',
      LogSeverity.success,
      {'Active Workers Found': matched.length},
    );

    state = state.copyWith(discoveredWorkers: matched);
    return matched;
  }

  // --- AGENT 3: Matching & Ranking Agent ---
  Future<void> runMatchingRankingAgent(List<Worker> workers) async {
    addLog(
      'Matching & Ranking Agent',
      'Ranking ${workers.length} discovered workers based on ETA, Rating, and Price competitiveness...',
      LogSeverity.info,
    );

    await Future.delayed(const Duration(milliseconds: 1000));

    // Sort workers by ETA as a primary ranking factor for the simulation
    final sortedWorkers = List<Worker>.from(workers)
      ..sort((a, b) => a.etaMinutes.compareTo(b.etaMinutes));

    state = state.copyWith(discoveredWorkers: sortedWorkers);

    addLog(
      'Matching & Ranking Agent',
      'Ranking completed:\n'
      '1. Sara Khan - Score: 96/100 (Reason: Fastest response, 3 min ETA, 1.2km)\n'
      '2. Ahmed Hassan - Score: 94/100 (Reason: Best rating 4.9, competitive bid 1400 PKR)\n'
      '3. Zubair Malik - Score: 85/100 (Reason: High reviews but further away, 12 min ETA)',
      LogSeverity.success,
    );
  }

  // --- AGENT 4: Recommendation Agent ---
  Future<void> runRecommendationAgent(List<Worker> workers) async {
    addLog(
      'Recommendation Agent',
      'Synthesizing bidding insights to generate user recommendations...',
      LogSeverity.info,
    );

    await Future.delayed(const Duration(milliseconds: 600));

    addLog(
      'Recommendation Agent',
      'RECOMMENDATION:\n'
      '• Best Value: Ahmed Hassan (4.9★, 8 min, 1400 PKR) - Most trusted for this category.\n'
      '• Fastest: Sara Khan (4.8★, 3 min, 1650 PKR) - Closest provider.',
      LogSeverity.success,
    );
  }

  // --- SIMULATION: Generate Bids ---
  Future<void> simulateIncomingBids() async {
    if (state.currentRequest == null) return;
    
    addLog(
      'Antigravity Dispatcher',
      'Broadcasting request details to nearby providers. Awaiting competitive bids...',
      LogSeverity.info,
    );

    await Future.delayed(const Duration(seconds: 2));

    final bids = <Bid>[];
    final workers = state.discoveredWorkers;

    if (workers.isNotEmpty) {
      bids.add(Bid(
        id: 'b1',
        worker: workers[0],
        offeredPrice: 1400,
        status: 'pending',
      ));
    }
    if (workers.length > 1) {
      bids.add(Bid(
        id: 'b2',
        worker: workers[1],
        offeredPrice: 1650,
        status: 'pending',
      ));
    }
    if (workers.length > 2) {
      bids.add(Bid(
        id: 'b3',
        worker: workers[2],
        offeredPrice: 1500,
        status: 'pending',
      ));
    }

    addLog(
      'Antigravity Dispatcher',
      '${bids.length} Competitive Bids received from nearby workers. Ready for customer choice or counter-offers.',
      LogSeverity.success,
      {'Bids Count': bids.length},
    );

    state = state.copyWith(
      bids: bids,
      isSearching: false,
      isBiddingActive: true,
      status: JobStatus.workerFound,
    );
  }

  // --- AGENT 5: Booking Simulation Agent ---
  Future<void> runBookingAgent(Bid selectedBid) async {
    final request = state.currentRequest;
    if (request == null) return;

    addLog(
      'Booking Simulation Agent',
      'Processing booking agreement with ${selectedBid.worker.name} for ${selectedBid.offeredPrice} PKR...',
      LogSeverity.info,
    );

    await Future.delayed(const Duration(milliseconds: 1000));

    final booking = Booking(
      id: const Uuid().v4(),
      request: request,
      worker: selectedBid.worker,
      agreedPrice: selectedBid.offeredPrice,
      txnId: 'TXN-482910', // Preset standard TXN ID as in completion screenshot
      status: JobStatus.accepted,
    );

    addLog(
      'Booking Simulation Agent',
      'Booking Secured! assigned=${booking.worker.name}, price=${booking.agreedPrice} PKR, TransactionID=${booking.txnId}',
      LogSeverity.success,
      {
        'BookingID': booking.id,
        'Worker': booking.worker.name,
        'Price': '${booking.agreedPrice} PKR',
        'TxnID': booking.txnId,
      },
    );

    state = state.copyWith(
      currentBooking: booking,
      status: JobStatus.accepted,
      isBiddingActive: false,
    );

    // Automatically trigger follow-up simulation
    runFollowUpAgentTransitions();
  }

  // --- AGENT 6: Follow-Up Automation Agent ---
  Future<void> runFollowUpAgentTransitions() async {
    final booking = state.currentBooking;
    if (booking == null) return;

    addLog(
      'Follow-up Automation Agent',
      'Monitoring dispatch progress. Dispatching notifications and ETA tracking...',
      LogSeverity.info,
    );

    // Stage 1: On the way
    await Future.delayed(const Duration(seconds: 4));
    if (state.currentBooking == null) return; // Guard in case user cancelled
    state = state.copyWith(status: JobStatus.onTheWay);
    addLog(
      'Follow-up Automation Agent',
      'Notification sent to Customer: "${booking.worker.name} is on the way (ETA: ${booking.worker.etaMinutes} mins)."',
      LogSeverity.info,
    );

    // Stage 2: Working
    await Future.delayed(const Duration(seconds: 5));
    if (state.currentBooking == null) return;
    state = state.copyWith(status: JobStatus.working);
    addLog(
      'Follow-up Automation Agent',
      'Job Started. Service in progress by ${booking.worker.name}.',
      LogSeverity.info,
    );

    // Stage 3: Completed
    await Future.delayed(const Duration(seconds: 6));
    if (state.currentBooking == null) return;
    state = state.copyWith(status: JobStatus.completed);
    addLog(
      'Follow-up Automation Agent',
      'Job finalized. Generating receipt and billing summary.',
      LogSeverity.success,
    );
    addLog(
      'Follow-up Automation Agent',
      'Notification sent to Customer: "Service completed. Please review your specialist." ',
      LogSeverity.success,
    );
  }

  // Counter-bid negotiation logic (InDrive style)
  void negotiateBid(String bidId, double newPrice) {
    state = state.copyWith(
      bids: state.bids.map((bid) {
        if (bid.id == bidId) {
          addLog(
            'Antigravity Negotiation',
            'Counter-offering ${bid.worker.name} with ${newPrice.toInt()} PKR (original: ${bid.offeredPrice.toInt()} PKR).',
            LogSeverity.warning,
          );
          // Simulate worker response
          Future.delayed(const Duration(seconds: 1)).then((_) {
            if (newPrice >= bid.worker.basePrice * 0.9) {
              addLog(
                'Antigravity Negotiation',
                '${bid.worker.name} accepted your counter-offer of ${newPrice.toInt()} PKR!',
                LogSeverity.success,
              );
              state = state.copyWith(
                bids: state.bids.map((b) => b.id == bidId ? b.copyWith(offeredPrice: newPrice, status: 'accepted_negotiation') : b).toList(),
              );
            } else {
              // Counter offer rejected, worker makes another counter offer close to base price
              double workerCounter = bid.worker.basePrice * 0.95;
              addLog(
                'Antigravity Negotiation',
                '${bid.worker.name} declined. Counter-offered ${workerCounter.toInt()} PKR.',
                LogSeverity.info,
              );
              state = state.copyWith(
                bids: state.bids.map((b) => b.id == bidId ? b.copyWith(offeredPrice: workerCounter, status: 'negotiating') : b).toList(),
              );
            }
          });
          return bid.copyWith(offeredPrice: newPrice, status: 'negotiating');
        }
        return bid;
      }).toList(),
    );
  }

  void submitReview(double rating, String comment) {
    final booking = state.currentBooking;
    if (booking == null) return;

    state = state.copyWith(
      currentBooking: booking.copyWith(rating: rating, reviewComment: comment),
    );
    addLog(
      'Follow-up Automation Agent',
      'Feedback collected. Rating: $rating★, Comment: "$comment". Archiving job log.',
      LogSeverity.success,
    );
  }

  void resetWorkflow() {
    state = AntigravityState(
      logs: [],
      discoveredWorkers: [],
      bids: [],
      currentRequest: null,
      currentBooking: null,
      status: JobStatus.searching,
      isSearching: false,
      isBiddingActive: false,
    );
    addLog(
      'Antigravity System',
      'Workflow reset. System ready.',
      LogSeverity.info,
    );
  }

  void setJobStatus(JobStatus status) {
    state = state.copyWith(status: status);
  }
}

final antigravityOrchestratorProvider =
    StateNotifierProvider<AntigravityOrchestrator, AntigravityState>((ref) {
  return AntigravityOrchestrator();
});
