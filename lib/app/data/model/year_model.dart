class YearModel {
  int? id;
  int? year;
  YearModel({required this.id, required this.year});
  YearModel.fromJson(Map<String, dynamic> json) {
    id = json["id"];
    year = json["year"];
  }
}
