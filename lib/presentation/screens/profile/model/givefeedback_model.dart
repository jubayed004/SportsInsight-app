class GiveFeedbackModel {
  final int? statusCode;
  final bool? success;
  final String? message;
  final Data? data;

  GiveFeedbackModel({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  factory GiveFeedbackModel.fromJson(Map<String, dynamic> json) => GiveFeedbackModel(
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
  final String? user;
  final String? subject;
  final String? feedback;
  final String? id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? v;

  Data({
    this.user,
    this.subject,
    this.feedback,
    this.id,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    user: json["user"],
    subject: json["subject"],
    feedback: json["feedback"],
    id: json["_id"],
    createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
    updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
    v: json["__v"],
  );

  Map<String, dynamic> toJson() => {
    "user": user,
    "subject": subject,
    "feedback": feedback,
    "_id": id,
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
    "__v": v,
  };
}
