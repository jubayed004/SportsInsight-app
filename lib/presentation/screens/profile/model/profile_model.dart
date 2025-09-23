class ProfileModel {
  final int? statusCode;
  final bool? success;
  final String? message;
  final Data? data;

  ProfileModel({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  ProfileModel copyWith({
    int? statusCode,
    bool? success,
    String? message,
    Data? data,
  }) =>
      ProfileModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        message: message ?? this.message,
        data: data ?? this.data,
      );

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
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
  final AuthId? authId;
  final String? name;
  final String? email;
  final bool? isSubscribed;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? v;
  final DateTime? subscriptionEndDate;
  final SubscriptionPlan? subscriptionPlan;
  final DateTime? subscriptionStartDate;
  final String? address;
  final String? phoneNumber;
  final String? profileImage;
  final String? packageType;

  Data({
    this.id,
    this.authId,
    this.name,
    this.email,
    this.isSubscribed,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.subscriptionEndDate,
    this.subscriptionPlan,
    this.subscriptionStartDate,
    this.address,
    this.phoneNumber,
    this.profileImage,
    this.packageType,
  });

  Data copyWith({
    String? id,
    AuthId? authId,
    String? name,
    String? email,
    bool? isSubscribed,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? v,
    DateTime? subscriptionEndDate,
    SubscriptionPlan? subscriptionPlan,
    DateTime? subscriptionStartDate,
    String? address,
    String? phoneNumber,
    String? profileImage,
    String? packageType,
  }) =>
      Data(
        id: id ?? this.id,
        authId: authId ?? this.authId,
        name: name ?? this.name,
        email: email ?? this.email,
        isSubscribed: isSubscribed ?? this.isSubscribed,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        v: v ?? this.v,
        subscriptionEndDate: subscriptionEndDate ?? this.subscriptionEndDate,
        subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
        subscriptionStartDate: subscriptionStartDate ?? this.subscriptionStartDate,
        address: address ?? this.address,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        profileImage: profileImage ?? this.profileImage,
        packageType: packageType ?? this.packageType,
      );

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    id: json["_id"],
    authId: json["authId"] == null ? null : AuthId.fromJson(json["authId"]),
    name: json["name"],
    email: json["email"],
    isSubscribed: json["isSubscribed"],
    createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
    updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
    v: json["__v"],
    subscriptionEndDate: json["subscriptionEndDate"] == null ? null : DateTime.parse(json["subscriptionEndDate"]),
    subscriptionPlan: json["subscriptionPlan"] == null ? null : SubscriptionPlan.fromJson(json["subscriptionPlan"]),
    subscriptionStartDate: json["subscriptionStartDate"] == null ? null : DateTime.parse(json["subscriptionStartDate"]),
    address: json["address"],
    phoneNumber: json["phoneNumber"],
    profileImage: json["profile_image"],
    packageType: json["packageType"],
  );

  Map<String, dynamic> toJson() => {
    "_id": id,
    "authId": authId?.toJson(),
    "name": name,
    "email": email,
    "isSubscribed": isSubscribed,
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
    "__v": v,
    "subscriptionEndDate": subscriptionEndDate?.toIso8601String(),
    "subscriptionPlan": subscriptionPlan?.toJson(),
    "subscriptionStartDate": subscriptionStartDate?.toIso8601String(),
    "address": address,
    "phoneNumber": phoneNumber,
    "profile_image": profileImage,
    "packageType": packageType,
  };
}

class AuthId {
  final String? id;
  final String? name;
  final String? email;
  final String? role;
  final bool? isBlocked;
  final bool? isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? v;

  AuthId({
    this.id,
    this.name,
    this.email,
    this.role,
    this.isBlocked,
    this.isActive,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  AuthId copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    bool? isBlocked,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? v,
  }) =>
      AuthId(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        role: role ?? this.role,
        isBlocked: isBlocked ?? this.isBlocked,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        v: v ?? this.v,
      );

  factory AuthId.fromJson(Map<String, dynamic> json) => AuthId(
    id: json["_id"],
    name: json["name"],
    email: json["email"],
    role: json["role"],
    isBlocked: json["isBlocked"],
    isActive: json["isActive"],
    createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
    updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
    v: json["__v"],
  );

  Map<String, dynamic> toJson() => {
    "_id": id,
    "name": name,
    "email": email,
    "role": role,
    "isBlocked": isBlocked,
    "isActive": isActive,
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
    "__v": v,
  };
}

class SubscriptionPlan {
  final String? id;
  final String? subscriptionType;
  final List<String>? features;
  final double? price;
  final String? duration;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? v;

  SubscriptionPlan({
    this.id,
    this.subscriptionType,
    this.features,
    this.price,
    this.duration,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  SubscriptionPlan copyWith({
    String? id,
    String? subscriptionType,
    List<String>? features,
    double? price,
    String? duration,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? v,
  }) =>
      SubscriptionPlan(
        id: id ?? this.id,
        subscriptionType: subscriptionType ?? this.subscriptionType,
        features: features ?? this.features,
        price: price ?? this.price,
        duration: duration ?? this.duration,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        v: v ?? this.v,
      );

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) => SubscriptionPlan(
    id: json["_id"],
    subscriptionType: json["subscriptionType"],
    features: json["features"] == null ? [] : List<String>.from(json["features"]!.map((x) => x)),
    price: json["price"]?.toDouble(),
    duration: json["duration"],
    createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
    updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
    v: json["__v"],
  );

  Map<String, dynamic> toJson() => {
    "_id": id,
    "subscriptionType": subscriptionType,
    "features": features == null ? [] : List<dynamic>.from(features!.map((x) => x)),
    "price": price,
    "duration": duration,
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
    "__v": v,
  };
}
