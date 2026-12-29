class Profile {
  final String name;
  final String phone;
  final String? location;
  final String? paymentInfo;
  final String? createdAt;

  Profile.fromJson(Map data)
    : name = data['name'],
      phone = data['phone'],
      location = data['location']?.toString(),
      paymentInfo = data['payment info']?.toString(),
      createdAt = data['created at']?.toString().split(RegExp('[T ]')).first;
}
