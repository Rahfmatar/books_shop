// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class UserModel {
  final String name;
  final String phone;
  final String? location;
  final String? paymentInfo;
  final String? createdAt;
  UserModel({
    required this.name,
    required this.phone,
    this.location,
    this.paymentInfo,
    this.createdAt,
  });

  UserModel copyWith({
    String? name,
    String? phone,
    String? location,
    String? paymentInfo,
    String? createdAt,
  }) {
    return UserModel(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      paymentInfo: paymentInfo ?? this.paymentInfo,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'phone': phone,
      'location': location,
      'paymentInfo': paymentInfo,
      'createdAt': createdAt,
    };
  }

  // factory UserModel.fromMap(Map<String, dynamic> map) {
  //   return UserModel(
  //     name: map['name'] as String,
  //     phone: map['phone'] as String,
  //     location: map['location'] != null ? map['location'] as String : null,
  //     paymentInfo: map['payment info'] != null
  //         ? map['paymentInfo'] as String
  //         : null,
  //     createdAt: map['created at'] != null ? map['createdAt'] as String : null,
  //   );
  // }
  factory UserModel.fromMap(Map<String, dynamic> map) {
    final rawPayment =
        map['payment info'] ?? map['payment_info'] ?? map['paymentInfo'];
    final rawCreatedAt =
        map['created at'] ?? map['created_at'] ?? map['createdAt'];

    return UserModel(
      name: map['name']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      location: map['location']?.toString(),
      paymentInfo: rawPayment?.toString(),
      createdAt: rawCreatedAt?.toString(),
    );
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'UserModel(name: $name, phone: $phone, location: $location, paymentInfo: $paymentInfo, createdAt: $createdAt)';
  }

  @override
  bool operator ==(covariant UserModel other) {
    if (identical(this, other)) return true;

    return other.name == name &&
        other.phone == phone &&
        other.location == location &&
        other.paymentInfo == paymentInfo &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return name.hashCode ^
        phone.hashCode ^
        location.hashCode ^
        paymentInfo.hashCode ^
        createdAt.hashCode;
  }
}
