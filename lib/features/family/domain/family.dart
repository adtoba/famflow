import 'package:cloud_firestore/cloud_firestore.dart';

class Family {
  Family({
    required this.id,
    required this.name,
    required this.createdBy,
    required this.inviteCode,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String createdBy;
  final String inviteCode;
  final FieldValue createdAt;

  factory Family.fromJson(Map<String, dynamic> json, String id) {
    return Family(
      id: id,
      name: json['name'],
      createdBy: json['created_by'],
      inviteCode: json['invite_code'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'created_by': createdBy,
      'invite_code': inviteCode,
      'created_at': createdAt,
    };
  }
}


class FamilyMember {
  FamilyMember({
    required this.userId,
    required this.role,
    this.name,
    this.photoUrl,
    this.email,
    required this.joinedAt,
    this.relationshipLabel,
  });

  final String userId;
  final String role;
  final String? name;
  final String? photoUrl;
  final String? email;
  final FieldValue joinedAt;
  final String? relationshipLabel;

  factory FamilyMember.fromJson(Map<String, dynamic> json) {
    return FamilyMember(
      userId: json['user_id'],
      role: json['role'],
      name: json['name'],
      photoUrl: json['photo_url'],
      email: json['email'],
      joinedAt: json['joined_at'],
      relationshipLabel: json['relationship_label'],
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'role': role,
      'joined_at': joinedAt,
      'relationship_label': relationshipLabel,
    };
  }
}