class UserEntity {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String dob;
  final String gender;
  final String profilePhoto;

  const UserEntity({
    required this.id,
    this.firstName = "",
    this.lastName = "",
    this.email = "",
    this.phone = "",
    this.address = "",
    this.city = "",
    this.dob = "",
    this.gender = "",
    this.profilePhoto = "",
  });

  String get fullName {
    final name = '$firstName $lastName'.trim();
    return name;
  }

  UserEntity copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? address,
    String? city,
    String? dob,
    String? gender,
    String? profilePhoto,
  }) {
    return UserEntity(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      city: city ?? this.city,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      profilePhoto: profilePhoto ?? this.profilePhoto,
    );
  }

  factory UserEntity.fromJson(Map<String, dynamic> json) {
    return UserEntity(
      id: json['id'] ?? "",
      firstName: json['firstName'] ?? "",
      lastName: json['lastName'] ?? "",
      email: json['email'] ?? "",
      phone: json['phone'] ?? "",
      address: json['address'] ?? "",
      city: json['city'] ?? "",
      dob: json['dob'] ?? "",
      gender: json['gender'] ?? "",
      profilePhoto: json['profilePhoto'] ?? json['photo'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'address': address,
      'city': city,
      'dob': dob,
      'gender': gender,
      'profilePhoto': profilePhoto,
    };
  }
}
