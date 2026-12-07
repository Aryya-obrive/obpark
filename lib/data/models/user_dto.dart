import '../../domain/entities/user_entity.dart';

class UserDto {
  final String id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? phone;
  final String? address;
  final String? city;
  final String? dob;
  final String? gender;
  final String? profilePhoto;

  UserDto({
    required this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.address,
    this.city,
    this.dob,
    this.gender,
    this.profilePhoto,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) {
    String? fName = json['firstName'] ?? json['first_name'];
    String? lName = json['lastName'] ?? json['last_name'];
    
    if (fName == null && lName == null && json['name'] != null) {
      final parts = json['name'].toString().trim().split(' ');
      if (parts.isNotEmpty) {
        fName = parts.first;
        if (parts.length > 1) {
          lName = parts.sublist(1).join(' ');
        }
      }
    }

    return UserDto(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      firstName: fName,
      lastName: lName,
      email: json['email'],
      phone: json['phone'] ?? json['phoneNumber'],
      address: json['address'],
      city: json['city'],
      dob: json['dob'],
      gender: json['gender'],
      profilePhoto: json['profileImageUrl'] ?? json['profilePhoto'] ?? json['profileImage'] ?? json['photo'] ?? json['avatar'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (firstName != null) 'firstName': firstName,
      if (lastName != null) 'lastName': lastName,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (address != null) 'address': address,
      if (city != null) 'city': city,
      if (dob != null) 'dob': dob,
      if (gender != null) 'gender': gender,
      if (profilePhoto != null) 'profilePhoto': profilePhoto,
    };
  }

  UserEntity toDomain() {
    return UserEntity(
      id: id,
      firstName: firstName ?? '',
      lastName: lastName ?? '',
      email: email ?? '',
      phone: phone ?? '',
      address: address ?? '',
      city: city ?? '',
      dob: dob ?? '',
      gender: gender ?? '',
      profilePhoto: profilePhoto ?? '',
    );
  }
}
