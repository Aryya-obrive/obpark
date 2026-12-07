import 'dart:io';
import '../entities/user_entity.dart';
import '../../data/services/user_remote_service.dart';

abstract class IUserRepository {
  Future<UserEntity?> getUserProfile();
  Future<String?> updateUserProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? address,
    String? city,
    String? dob,
    String? gender,
  });
  Future<String?> sendPhoneOtp({
    required String newPhoneNumber,
    String channel = 'WHATSAPP',
  });
  Future<String?> verifyAndUpdatePhone({
    required String newPhoneNumber,
    required String channel,
    String? otp,
    String? firebaseIdToken,
  });
  Future<String?> sendEmailOtp({required String newEmail});
  Future<String?> verifyAndUpdateEmail({
    required String newEmail,
    required String otp,
  });
  Future<String?> uploadProfilePhoto(File photo);
  Future<bool> deleteProfilePhoto();
  Future<ProfilePhoto?> fetchProfilePhoto();
}
