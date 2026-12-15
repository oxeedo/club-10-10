class ReviewModel {
  final int id;
  final int rating;
  final String comment;
  final String createdAt;
  final ReviewUserModel user;
  final ReviewCourseModel course;
  final List<ReviewReplyModel> replies;

  ReviewModel({
    required this.id,
    required this.rating,
    required this.comment,
    required this.createdAt,
    required this.user,
    required this.course,
    required this.replies,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: json['comment'] ?? '',
      createdAt: json['created_at'] ?? '',
      user: ReviewUserModel.fromJson(json['user'] ?? {}),
      course: ReviewCourseModel.fromJson(json['course'] ?? {}),
      replies: (json['replies'] as List? ?? [])
          .map((r) => ReviewReplyModel.fromJson(r))
          .toList(),
    );
  }
}

class ReviewUserModel {
  final int id;
  final String name;
  final String? profilePhoto;

  ReviewUserModel({
    required this.id,
    required this.name,
    this.profilePhoto,
  });

  factory ReviewUserModel.fromJson(Map<String, dynamic> json) {
    return ReviewUserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] ?? 'Unknown User',
      profilePhoto: json['profile_photo'],
    );
  }
}

class ReviewCourseModel {
  final int id;
  final String title;

  ReviewCourseModel({
    required this.id,
    required this.title,
  });

  factory ReviewCourseModel.fromJson(Map<String, dynamic> json) {
    return ReviewCourseModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] ?? 'Untitled Course',
    );
  }
}

class ReviewReplyModel {
  final int id;
  final String reply;
  final String createdAt;

  ReviewReplyModel({
    required this.id,
    required this.reply,
    required this.createdAt,
  });

  factory ReviewReplyModel.fromJson(Map<String, dynamic> json) {
    return ReviewReplyModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      reply: json['reply'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }
}

class ReviewStats {
  final double averageRating;
  final int totalReviews;
  final int fiveStars;
  final int fourStars;
  final int threeStars;
  final int twoStars;
  final int oneStar;

  ReviewStats({
    required this.averageRating,
    required this.totalReviews,
    required this.fiveStars,
    required this.fourStars,
    required this.threeStars,
    required this.twoStars,
    required this.oneStar,
  });

  factory ReviewStats.fromJson(Map<String, dynamic> json) {
    return ReviewStats(
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      totalReviews: (json['total_reviews'] as num?)?.toInt() ?? 0,
      fiveStars: (json['five_stars'] as num?)?.toInt() ?? 0,
      fourStars: (json['four_stars'] as num?)?.toInt() ?? 0,
      threeStars: (json['three_stars'] as num?)?.toInt() ?? 0,
      twoStars: (json['two_stars'] as num?)?.toInt() ?? 0,
      oneStar: (json['one_star'] as num?)?.toInt() ?? 0,
    );
  }
}
