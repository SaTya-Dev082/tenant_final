class MonthModel {
  int? id;
  String? month;
  MonthModel({required this.id, required this.month});
  MonthModel.fromJson(Map<String, dynamic> json) {
    id = json["id"];
    month = json["name"];
  }
}
