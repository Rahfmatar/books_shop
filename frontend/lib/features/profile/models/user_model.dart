// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class UserModel {
  final int id;
  final String name;
  final String phone;
  final String? location;
  final String? paymentInfo;
  final String role;
  UserModel({
    required this.id,
    required this.name,
    required this.phone,
    this.location,
    this.paymentInfo,
    required this.role,
  });

  UserModel copyWith({
    int? id,
    String? name,
    String? phone,
    String? location,
    String? paymentInfo,
    String? role,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      paymentInfo: paymentInfo ?? this.paymentInfo,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'phone': phone,
      'location': location,
      'paymentInfo': paymentInfo,
      'role': role,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int,
      name: map['name'] as String,
      phone: map['phone'] as String,
      location: map['location'] != null ? map['location'] as String : null,
      paymentInfo: map['paymentInfo'] != null
          ? map['paymentInfo'] as String
          : null,
      role: map['role'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, phone: $phone, location: $location, paymentInfo: $paymentInfo, role: $role)';
  }

  @override
  bool operator ==(covariant UserModel other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.name == name &&
        other.phone == phone &&
        other.location == location &&
        other.paymentInfo == paymentInfo &&
        other.role == role;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        phone.hashCode ^
        location.hashCode ^
        paymentInfo.hashCode ^
        role.hashCode;
  }
}
