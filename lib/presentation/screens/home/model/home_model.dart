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
    final bool? isFree;
    final String? sportType;
    final String? predictionType;
    final String? predictionDescription;
    final int? winRate;
    final String? targetUser;
    final String? oddsRange;
    final String? postImage;
    final String? postedBy;
    final DateTime? createdAt;
    final DateTime? updatedAt;
    final bool? isBlur;

    HomePost({
        this.id,
        this.postTitle,
        this.isFree,
        this.sportType,
        this.predictionType,
        this.predictionDescription,
        this.winRate,
        this.targetUser,
        this.oddsRange,
        this.postImage,
        this.postedBy,
        this.createdAt,
        this.updatedAt,
        this.isBlur,
    });

    factory HomePost.fromJson(Map<String, dynamic> json) => HomePost(
        id: json["_id"],
        postTitle: json["postTitle"],
        isFree: json["isFree"],
        sportType: json["sportType"],
        predictionType: json["predictionType"],
        predictionDescription: json["predictionDescription"],
        winRate: json["winRate"],
        targetUser: json["targetUser"],
        oddsRange: json["oddsRange"],
        postImage: json["post_image"],
        postedBy: json["postedBy"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        isBlur: json["isBlur"],
    );

    Map<String, dynamic> toJson() => {
        "_id": id,
        "postTitle": postTitle,
        "isFree": isFree,
        "sportType": sportType,
        "predictionType": predictionType,
        "predictionDescription": predictionDescription,
        "winRate": winRate,
        "targetUser": targetUser,
        "oddsRange": oddsRange,
        "post_image": postImage,
        "postedBy": postedBy,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "isBlur": isBlur,
    };
}
