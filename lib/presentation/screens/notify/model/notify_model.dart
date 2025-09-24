class NotificationModel {
  final int? statusCode;
  final bool? success;
  final String? message;
  final Data? data;

  NotificationModel({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  NotificationModel copyWith({
    int? statusCode,
    bool? success,
    String? message,
    Data? data,
  }) =>
      NotificationModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        message: message ?? this.message,
        data: data ?? this.data,
      );

  factory NotificationModel.fromJson(Map<String, dynamic> json) => NotificationModel(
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
  final List<NotificationItem>? notification;

  Data({
    this.meta,
    this.notification,
  });

  Data copyWith({
    Meta? meta,
    List<NotificationItem>? notification,
  }) =>
      Data(
        meta: meta ?? this.meta,
        notification: notification ?? this.notification,
      );

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]),
    notification: json["notification"] == null ? [] : List<NotificationItem>.from(json["notification"]!.map((x) => NotificationItem.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "meta": meta?.toJson(),
    "notification": notification == null ? [] : List<dynamic>.from(notification!.map((x) => x.toJson())),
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

class NotificationItem {
  final String? id;
  final String? toId;
  final String? title;
  final String? message;
  final bool? isRead;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  NotificationItem({
    this.id,
    this.toId,
    this.title,
    this.message,
    this.isRead,
    this.createdAt,
    this.updatedAt,
  });

  NotificationItem copyWith({
    String? id,
    String? toId,
    String? title,
    String? message,
    bool? isRead,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      NotificationItem(
        id: id ?? this.id,
        toId: toId ?? this.toId,
        title: title ?? this.title,
        message: message ?? this.message,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  factory NotificationItem.fromJson(Map<String, dynamic> json) => NotificationItem(
    id: json["_id"],
    toId: json["toId"],
    title: json["title"],
    message: json["message"],
    isRead: json["isRead"],
    createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
    updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
  );

  Map<String, dynamic> toJson() => {
    "_id": id,
    "toId": toId,
    "title": title,
    "message": message,
    "isRead": isRead,
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
  };
}
