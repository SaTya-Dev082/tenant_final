class Room {
  int? id;
  int? ownerId;
  String? roomNumber;
  String? description;
  String? price;
  String? status;
  String? createdAt;
  String? updatedAt;
  List<Photos>? photos;

  Room({
    this.id,
    this.ownerId,
    this.roomNumber,
    this.description,
    this.price,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.photos,
  });

  Room.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    ownerId = json['owner_id'] ?? 0;
    roomNumber = json['room_number'] ?? "";
    description = json['description'] ?? "";
    price = json['price'] ?? 0.0;
    status = json['status'] ?? "";
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    if (json['photos'] != null) {
      photos = <Photos>[];
      json['photos'].forEach((v) {
        photos!.add(new Photos.fromJson(v));
      });
    }
  }
}

class Photos {
  int? id;
  int? roomId;
  String? photosPath;
  String? createdAt;
  String? updatedAt;

  Photos({
    this.id,
    this.roomId,
    this.photosPath,
    this.createdAt,
    this.updatedAt,
  });

  Photos.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    roomId = json['room_id'] ?? 0;
    photosPath = json['photos_path'] ?? "";
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  String? operator [](String other) {}
}

class Property {
  int? id;
  int? roomId;
  double? roomRent;
  double? water;
  int? electricity;
  double? trash;
  double? parking;
  String? createdAt;
  String? updatedAt;

  Property({
    this.id,
    this.roomId,
    this.roomRent,
    this.water,
    this.electricity,
    this.trash,
    this.parking,
    this.createdAt,
    this.updatedAt,
  });

  Property.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    roomId = json['room_id'] ?? 0;
    roomRent = json['room_rent'] ?? 0.0;
    water = json['water'] ?? 0.0;
    electricity = json['electricity'] ?? 0.0;
    trash = json['trash'] ?? 0.0;
    parking = json['parking'] ?? 0.0;
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
}
