import 'dart:convert';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final List<double>? faceEmbedding;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.faceEmbedding,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    List<double>? embedding;
    if (json['face_embedding'] != null) {
      // Konversi dari List<dynamic> ke List<double>
      embedding = (json['face_embedding'] as List).map((item) => (item as num).toDouble()).toList();
    }

    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'],
      faceEmbedding: embedding,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'face_embedding': faceEmbedding,
    };
  }
}