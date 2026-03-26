class SubscriptionModel {
  final int? statusCode;
  final bool? success;
  final String? message;
  final Data? data;

  SubscriptionModel({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) => SubscriptionModel(
    statusCode: json["statusCode"],
    success: json["success"],
    message: json["message"],
    data: json["data"] == null ? null : Data.fromJson(json["data"]),
  );
}

class Data {
  final List<SubscriptionPlanItem>? subscriptionPlans;

  Data({
    this.subscriptionPlans,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    subscriptionPlans: json["subscriptionPlans"] == null ? [] : List<SubscriptionPlanItem>.from(json["subscriptionPlans"]!.map((x) => SubscriptionPlanItem.fromJson(x))),
  );
}

class SubscriptionPlanItem {
  final String? id;
  final String? subscriptionType;
  final List<String>? features;
  final num? price;
  final String? duration;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  SubscriptionPlanItem({
    this.id,
    this.subscriptionType,
    this.features,
    this.price,
    this.duration,
    this.createdAt,
    this.updatedAt,
  });

  factory SubscriptionPlanItem.fromJson(Map<String, dynamic> json) => SubscriptionPlanItem(
    id: json["_id"],
    subscriptionType: json["subscriptionType"],
    features: json["features"] == null ? [] : List<String>.from(json["features"]!.map((x) => x)),
    price: json["price"],
    duration: json["duration"],
    createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
    updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
  );

  Map<String, dynamic> toJson() => {
    "_id": id,
    "subscriptionType": subscriptionType,
    "features": features == null ? [] : List<dynamic>.from(features!.map((x) => x)),
    "price": price,
    "duration": duration,
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
  };
}
