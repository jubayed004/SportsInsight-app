class SearchUniqueModel {
  final int? statusCode;
  final bool? success;
  final String? message;
  final Data? data;

  SearchUniqueModel({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  factory SearchUniqueModel.fromJson(Map<String, dynamic> json) => SearchUniqueModel(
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
  final List<String>? sportTypes;
  final List<String>? predictionTypes;

  Data({
    this.sportTypes,
    this.predictionTypes,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    sportTypes: json["sportTypes"] == null ? [] : List<String>.from(json["sportTypes"]!.map((x) => x)),
    predictionTypes: json["predictionTypes"] == null ? [] : List<String>.from(json["predictionTypes"]!.map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "sportTypes": sportTypes == null ? [] : List<dynamic>.from(sportTypes!.map((x) => x)),
    "predictionTypes": predictionTypes == null ? [] : List<dynamic>.from(predictionTypes!.map((x) => x)),
  };
}
