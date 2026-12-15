class CourseModel {
  final int id;
  final String title;
  final String? thumbnail;
  final double regularPrice;
  final double? salePrice;
  final double averageRating;
  final int studentsCount;
  final int bundlesCount;
  final int reviewsCount;
  final dynamic category;
  final List<TopicModel> topics;
  final List<BundleModel> bundles;

  CourseModel({
    required this.id,
    required this.title,
    this.thumbnail,
    required this.regularPrice,
    this.salePrice,
    required this.averageRating,
    required this.studentsCount,
    required this.bundlesCount,
    this.reviewsCount = 0,
    this.category,
    this.topics = const [],
    this.bundles = const [],
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      title: json['title'] ?? 'Untitled Course',
      thumbnail: json['thumbnail'],
      regularPrice: double.tryParse(json['regular_price']?.toString() ?? '') ?? 0.0,
      salePrice: json['sale_price'] != null ? double.tryParse(json['sale_price'].toString()) : null,
      averageRating: double.tryParse(json['average_rating']?.toString() ?? '') ?? 0.0,
      studentsCount: int.tryParse(json['students_count']?.toString() ?? '') ?? 0,
      bundlesCount: int.tryParse(json['bundles_count']?.toString() ?? '') ?? 0,
      reviewsCount: int.tryParse(json['reviews_count']?.toString() ?? '') ?? 0,
      category: json['category'] is String 
          ? {'name': json['category']} 
          : (json['category'] is Map ? Map<String, dynamic>.from(json['category']) : null),
      topics: (json['topics'] as List?)?.map((e) => TopicModel.fromJson(e)).toList() ?? [],
      bundles: (json['bundles'] as List?)?.map((e) => BundleModel.fromJson(e)).toList() ?? [],
    );
  }
}

class TopicModel {
  final int id;
  final String title;
  final List<LessonModel> lessons;

  TopicModel({
    required this.id,
    required this.title,
    this.lessons = const [],
  });

  factory TopicModel.fromJson(Map<String, dynamic> json) {
    return TopicModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      title: json['title'] ?? 'Untitled Section',
      lessons: (json['lessons'] as List?)?.map((e) => LessonModel.fromJson(e)).toList() ?? [],
    );
  }
}

class LessonModel {
  final int id;
  final String title;
  final String? duration;

  LessonModel({
    required this.id,
    required this.title,
    this.duration,
  });

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    return LessonModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      title: json['title'] ?? 'Untitled Lesson',
      duration: json['duration']?.toString(),
    );
  }
}

class BundleModel {
  final int id;
  final String title;
  final String? thumbnail;
  final double price;
  final int coursesCount;
  final String? description;
  final List<CourseModel> courses;

  BundleModel({
    required this.id,
    required this.title,
    this.thumbnail,
    required this.price,
    required this.coursesCount,
    this.description,
    this.courses = const [],
  });

  factory BundleModel.fromJson(Map<String, dynamic> json) {
    return BundleModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      title: json['title'] ?? 'Untitled Bundle',
      thumbnail: json['thumbnail'],
      price: double.tryParse(json['price']?.toString() ?? '') ?? 0.0,
      coursesCount: int.tryParse(json['courses_count']?.toString() ?? '') ?? 0,
      description: json['description'],
      courses: (json['courses'] as List?)?.map((e) => CourseModel.fromJson(e)).toList() ?? [],
    );
  }
}
