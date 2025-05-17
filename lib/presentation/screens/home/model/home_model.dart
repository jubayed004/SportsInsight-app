/*


class HomeModel {
  int statusCode;
  bool success;
  String message;
  Data data;

  HomeModel({
    required this.statusCode,
    required this.success,
    required this.message,
    required this.data,
  });

  factory HomeModel.fromJson(Map<String, dynamic> json) => HomeModel(
    statusCode: json["statusCode"],
    success: json["success"],
    message: json["message"],
    data: Data.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "statusCode": statusCode,
    "success": success,
    "message": message,
    "data": data.toJson(),
  };
}

class Data {
  Meta meta;
  List<Post> posts;

  Data({
    required this.meta,
    required this.posts,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    meta: Meta.fromJson(json["meta"]),
    posts: List<Post>.from(json["posts"].map((x) => Post.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "meta": meta.toJson(),
    "posts": List<dynamic>.from(posts.map((x) => x.toJson())),
  };
}

class Meta {
  int page;
  int limit;
  int total;
  int totalPage;

  Meta({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPage,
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

class Post {
  String id;
  String postTitle;
  String sportType;
  String predictionType;
  String predictionDescription;
  int winRate;
  String targetUser;
  String oddsRange;
  String postImage;
  PostedBy postedBy;
  DateTime createdAt;
  DateTime updatedAt;

  Post({
    required this.id,
    required this.postTitle,
    required this.sportType,
    required this.predictionType,
    required this.predictionDescription,
    required this.winRate,
    required this.targetUser,
    required this.oddsRange,
    required this.postImage,
    required this.postedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Post.fromJson(Map<String, dynamic> json) => Post(
    id: json["_id"],
    postTitle: json["postTitle"],
    sportType: json["sportType"],
    predictionType: json["predictionType"],
    predictionDescription: json["predictionDescription"],
    winRate: json["winRate"],
    targetUser: json["targetUser"],
    oddsRange: json["oddsRange"],
    postImage: json["post_image"],
    postedBy: PostedBy.fromJson(json["postedBy"]),
    createdAt: DateTime.parse(json["createdAt"]),
    updatedAt: DateTime.parse(json["updatedAt"]),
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
    "postedBy": postedBy.toJson(),
    "createdAt": createdAt.toIso8601String(),
    "updatedAt": updatedAt.toIso8601String(),
  };
}

class PostedBy {
  String id;
  String authId;
  String name;
  String email;
  String profileImage;
  String phoneNumber;
  DateTime createdAt;
  DateTime updatedAt;
  int v;

  PostedBy({
    required this.id,
    required this.authId,
    required this.name,
    required this.email,
    required this.profileImage,
    required this.phoneNumber,
    required this.createdAt,
    required this.updatedAt,
    required this.v,
  });

  factory PostedBy.fromJson(Map<String, dynamic> json) => PostedBy(
    id: json["_id"],
    authId: json["authId"],
    name: json["name"],
    email: json["email"],
    profileImage: json["profile_image"],
    phoneNumber: json["phoneNumber"],
    createdAt: DateTime.parse(json["createdAt"]),
    updatedAt: DateTime.parse(json["updatedAt"]),
    v: json["__v"],
  );

  Map<String, dynamic> toJson() => {
    "_id": id,
    "authId": authId,
    "name": name,
    "email": email,
    "profile_image": profileImage,
    "phoneNumber": phoneNumber,
    "createdAt": createdAt.toIso8601String(),
    "updatedAt": updatedAt.toIso8601String(),
    "__v": v,
  };
}
*/
