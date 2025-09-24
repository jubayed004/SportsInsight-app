class HomeModel {
  final int? statusCode;
  final bool? success;
  final String? message;
  final Data? data;

  HomeModel({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  HomeModel copyWith({
    int? statusCode,
    bool? success,
    String? message,
    Data? data,
  }) =>
      HomeModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        message: message ?? this.message,
        data: data ?? this.data,
      );

  factory HomeModel.fromJson(Map<String, dynamic> json) => HomeModel(
    statusCode: json["statusCode"],
    success: json["success"],
    message: json["message"],
    data: json["data"] == null ? null : Data.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "statusCode": statusCode,
    "success": success,
    "message": message,
    "data": data?.toJson(),
  };
}

class Data {
  final Meta? meta;
  final List<HomePost>? posts;

  Data({
    this.meta,
    this.posts,
  });

  Data copyWith({
    Meta? meta,
    List<HomePost>? posts,
  }) =>
      Data(
        meta: meta ?? this.meta,
        posts: posts ?? this.posts,
      );

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]),
    posts: json["posts"] == null ? [] : List<HomePost>.from(json["posts"]!.map((x) => HomePost.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "meta": meta?.toJson(),
    "posts": posts == null ? [] : List<dynamic>.from(posts!.map((x) => x.toJson())),
  };
}

class Meta {
  final int? page;
  final int? limit;
  final int? total;
  final int? totalPage;

  Meta({
    this.page,
    this.limit,
    this.total,
    this.totalPage,
  });

  Meta copyWith({
    int? page,
    int? limit,
    int? total,
    int? totalPage,
  }) =>
      Meta(
        page: page ?? this.page,
        limit: limit ?? this.limit,
        total: total ?? this.total,
        totalPage: totalPage ?? this.totalPage,
      );

  factory Meta.fromJson(Map<String, dynamic> json) => Meta(
    page: json["page"],
    limit: json["limit"],
    total: json["total"],
    totalPage: json["totalPage"],
  );

  Map<String, dynamic> toJson() => {
    "page": page,
    "limit": limit,
    "total": total,
    "totalPage": totalPage,
  };
}

class HomePost {
  final String? id;
  final String? postTitle;
  final String? sportType;
  final String? predictionType;
  final String? predictionDescription;
  final int? winRate;
  final String? targetUser;
  final String? oddsRange;
  final String? postImage;
  final String? postedBySuperAdmin;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? postedBy;

  HomePost({
    this.id,
    this.postTitle,
    this.sportType,
    this.predictionType,
    this.predictionDescription,
    this.winRate,
    this.targetUser,
    this.oddsRange,
    this.postImage,
    this.postedBySuperAdmin,
    this.createdAt,
    this.updatedAt,
    this.postedBy,
  });

  HomePost copyWith({
    String? id,
    String? postTitle,
    String? sportType,
    String? predictionType,
    String? predictionDescription,
    int? winRate,
    String? targetUser,
    String? oddsRange,
    String? postImage,
    String? postedBySuperAdmin,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? postedBy,
  }) =>
      HomePost(
        id: id ?? this.id,
        postTitle: postTitle ?? this.postTitle,
        sportType: sportType ?? this.sportType,
        predictionType: predictionType ?? this.predictionType,
        predictionDescription: predictionDescription ?? this.predictionDescription,
        winRate: winRate ?? this.winRate,
        targetUser: targetUser ?? this.targetUser,
        oddsRange: oddsRange ?? this.oddsRange,
        postImage: postImage ?? this.postImage,
        postedBySuperAdmin: postedBySuperAdmin ?? this.postedBySuperAdmin,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        postedBy: postedBy ?? this.postedBy,
      );

  factory HomePost.fromJson(Map<String, dynamic> json) => HomePost(
    id: json["_id"],
    postTitle: json["postTitle"],
    sportType: json["sportType"],
    predictionType: json["predictionType"],
    predictionDescription: json["predictionDescription"],
    winRate: json["winRate"],
    targetUser: json["targetUser"],
    oddsRange: json["oddsRange"],
    postImage: json["post_image"],
    postedBySuperAdmin: json["postedBySuperAdmin"],
    createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
    updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
    postedBy: json["postedBy"],
  );

  Map<String, dynamic> toJson() => {
    "_id": id,
    "postTitle": postTitle,
    "sportType": sportType,
    "predictionType": predictionType,
    "predictionDescription": predictionDescription,
    "winRate": winRate,
    "targetUser": targetUser,
    "oddsRange": oddsRange,
    "post_image": postImage,
    "postedBySuperAdmin": postedBySuperAdmin,
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
    "postedBy": postedBy,
  };
}
