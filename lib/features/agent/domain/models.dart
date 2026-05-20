enum JobStatus {
  searching,
  workerFound,
  accepted,
  onTheWay,
  working,
  completed
}

class Worker {
  final String id;
  final String name;
  final double rating;
  final int reviewsCount;
  final String serviceType; // plumber, electrician, ac_repair, mechanic, cleaner, carpenter
  final double basePrice;
  final double distanceKm;
  final int etaMinutes;
  final bool isVerified;
  final String profileImage;
  final String title; // Pro Handyman, Expert, Verified Specialist
  final double xOffset; // For simulated map animation
  final double yOffset;

  Worker({
    required this.id,
    required this.name,
    required this.rating,
    required this.reviewsCount,
    required this.serviceType,
    required this.basePrice,
    required this.distanceKm,
    required this.etaMinutes,
    required this.isVerified,
    required this.profileImage,
    required this.title,
    this.xOffset = 0.0,
    this.yOffset = 0.0,
  });

  Worker copyWith({
    String? id,
    String? name,
    double? rating,
    int? reviewsCount,
    String? serviceType,
    double? basePrice,
    double? distanceKm,
    int? etaMinutes,
    bool? isVerified,
    String? profileImage,
    String? title,
    double? xOffset,
    double? yOffset,
  }) {
    return Worker(
      id: id ?? this.id,
      name: name ?? this.name,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      serviceType: serviceType ?? this.serviceType,
      basePrice: basePrice ?? this.basePrice,
      distanceKm: distanceKm ?? this.distanceKm,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      isVerified: isVerified ?? this.isVerified,
      profileImage: profileImage ?? this.profileImage,
      title: title ?? this.title,
      xOffset: xOffset ?? this.xOffset,
      yOffset: yOffset ?? this.yOffset,
    );
  }
}

class ServiceRequest {
  final String id;
  final String serviceCategory;
  final String urgency; // emergency, scheduled
  final double budget;
  final String locationName;
  final String description;
  final String? voiceNotePath;
  final List<String> imagePaths;

  ServiceRequest({
    required this.id,
    required this.serviceCategory,
    required this.urgency,
    required this.budget,
    required this.locationName,
    required this.description,
    this.voiceNotePath,
    required this.imagePaths,
  });
}

class Bid {
  final String id;
  final Worker worker;
  final double offeredPrice;
  final String status; // pending, accepted, rejected, negotiating
  final int counterOffersCount;

  Bid({
    required this.id,
    required this.worker,
    required this.offeredPrice,
    this.status = 'pending',
    this.counterOffersCount = 0,
  });

  Bid copyWith({
    String? id,
    Worker? worker,
    double? offeredPrice,
    String? status,
    int? counterOffersCount,
  }) {
    return Bid(
      id: id ?? this.id,
      worker: worker ?? this.worker,
      offeredPrice: offeredPrice ?? this.offeredPrice,
      status: status ?? this.status,
      counterOffersCount: counterOffersCount ?? this.counterOffersCount,
    );
  }
}

class Booking {
  final String id;
  final ServiceRequest request;
  final Worker worker;
  final double agreedPrice;
  final String txnId;
  final JobStatus status;
  final double? rating;
  final String? reviewComment;

  Booking({
    required this.id,
    required this.request,
    required this.worker,
    required this.agreedPrice,
    required this.txnId,
    required this.status,
    this.rating,
    this.reviewComment,
  });

  Booking copyWith({
    String? id,
    ServiceRequest? request,
    Worker? worker,
    double? agreedPrice,
    String? txnId,
    JobStatus? status,
    double? rating,
    String? reviewComment,
  }) {
    return Booking(
      id: id ?? this.id,
      request: request ?? this.request,
      worker: worker ?? this.worker,
      agreedPrice: agreedPrice ?? this.agreedPrice,
      txnId: txnId ?? this.txnId,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      reviewComment: reviewComment ?? this.reviewComment,
    );
  }
}
