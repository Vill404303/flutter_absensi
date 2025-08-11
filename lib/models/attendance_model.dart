class AttendanceModel {
  final String? id;
  final String userId;
  String? checkInPhotoUrl;
  String? checkOutPhotoUrl;
  String? checkInStatus;
  String? checkOutStatus;
  DateTime? checkInAt;
  DateTime? checkOutAt;
  final DateTime createdAt;

  AttendanceModel({
    this.id,
    required this.userId,
    this.checkInPhotoUrl,
    this.checkOutPhotoUrl,
    this.checkInStatus,
    this.checkOutStatus,
    this.checkInAt,
    this.checkOutAt,
    required this.createdAt,
  });
  
  Map<String, dynamic> toInsertJson() {
    return {
      'user_id': userId,
      'check_in_at': checkInAt?.toIso8601String(),
      'check_in_status': checkInStatus,
      'created_at': "${createdAt.year}-${createdAt.month.toString().padLeft(2, '0')}-${createdAt.day.toString().padLeft(2, '0')}",
    };
  }
  
  Map<String, dynamic> toUpdateJson() {
    return {
      'check_out_at': checkOutAt?.toIso8601String(),
      'check_out_status': checkOutStatus,
    };
  }
}