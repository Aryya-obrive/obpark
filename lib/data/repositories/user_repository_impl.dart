import 'dart:io';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/i_user_repository.dart';
import '../services/user_remote_service.dart';

class UserRepositoryImpl implements IUserRepository {
  final UserRemoteService _remoteService;

  UserRepositoryImpl({UserRemoteService? remoteService})
      : _remoteService = remoteService ?? UserRemoteService();

  @override
  Future<UserEntity?> getUserProfile() async {
    final dto = await _remoteService.fetchUserProfile();
    return dto?.toDomain();
  }

  @override
  Future<String?> updateUserProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? address,
    String? city,
    String? dob,
    String? gender,
  }) async {
    return await _remoteService.updateUserProfile(
      firstName: firstName,
      lastName: lastName,
      email: email,
      address: address,
      city: city,
      dob: dob,
      gender: gender,
    );
  }

  @override
  Future<String?> sendPhoneOtp({
    required String newPhoneNumber,
    String channel = 'WHATSAPP',
  }) {
    return _remoteService.sendPhoneOtp(
      newPhoneNumber: newPhoneNumber,
      channel: channel,
    );
  }

  @override
  Future<String?> verifyAndUpdatePhone({
    required String newPhoneNumber,
    required String channel,
    String? otp,
    String? firebaseIdToken,
  }) {
    return _remoteService.verifyAndUpdatePhone(
      newPhoneNumber: newPhoneNumber,
      channel: channel,
      otp: otp,
      firebaseIdToken: firebaseIdToken,
    );
  }

  @override
  Future<String?> sendEmailOtp({required String newEmail}) {
    return _remoteService.sendEmailOtp(newEmail: newEmail);
  }

  @override
  Future<String?> verifyAndUpdateEmail({
    required String newEmail,
    required String otp,
  }) {
    return _remoteService.verifyAndUpdateEmail(
      newEmail: newEmail,
      otp: otp,
    );
  }

  @override
  Future<String?> uploadProfilePhoto(File photo) async {
    return await _remoteService.uploadProfilePhoto(photo);
  }

  @override
  Future<bool> deleteProfilePhoto() async {
    return await _remoteService.deleteProfilePhoto();
  }

  @override
  Future<ProfilePhoto?> fetchProfilePhoto() async {
    return await _remoteService.fetchProfilePhoto();
  }
}
