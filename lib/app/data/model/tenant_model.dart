class TenantModel {
  int? id;
  int? roomId;
  String? name;
  String? email;
  String? phoneNumber;
  String? startDate;
  String? endDate;
  String? imagePath;
  String? createdAt;
  String? updatedAt;

  TenantModel({
    this.id,
    this.roomId,
    this.name,
    this.email,
    this.phoneNumber,
    this.startDate,
    this.endDate,
    this.imagePath,
    this.createdAt,
    this.updatedAt,
  });

  TenantModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    roomId = json['room_id'];
    name = json['name'];
    email = json['email'];
    phoneNumber = json['phone_number'];
    startDate = json['start_date'];
    endDate = json['end_date'];
    imagePath = json['image_path'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
}
