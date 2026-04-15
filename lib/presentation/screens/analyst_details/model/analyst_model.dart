class AnalystModel {
    final int? statusCode;
    final bool? success;
    final String? message;
    final Data? data;

    AnalystModel({
        this.statusCode,
        this.success,
        this.message,
        this.data,
    });

    factory AnalystModel.fromJson(Map<String, dynamic> json) => AnalystModel(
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
    final PostedBy? postedBy;
    final DateTime? createdAt;
    final DateTime? updatedAt;
    final int? v;

    Data({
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
        this.v,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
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
        postedBy: json["postedBy"] == null ? null : PostedBy.fromJson(json["postedBy"]),
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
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
        "postedBy": postedBy?.toJson(),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
    };
}

class PostedBy {
    final String? id;
    final String? authId;
    final String? name;
    final String? email;
    final DateTime? createdAt;
    final DateTime? updatedAt;
    final int? v;
    final String? phoneNumber;
    final String? profileImage;

    PostedBy({
        this.id,
        this.authId,
        this.name,
        this.email,
        this.createdAt,
        this.updatedAt,
        this.v,
        this.phoneNumber,
        this.profileImage,
    });

    factory PostedBy.fromJson(Map<String, dynamic> json) => PostedBy(
        id: json["_id"],
        authId: json["authId"],
        name: json["name"],
        email: json["email"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        phoneNumber: json["phoneNumber"],
        profileImage: json["profile_image"],
    );

    Map<String, dynamic> toJson() => {
        "_id": id,
        "authId": authId,
        "name": name,
        "email": email,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "phoneNumber": phoneNumber,
        "profile_image": profileImage,
    };
}
