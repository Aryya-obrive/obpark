import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/repositories/user_repository_impl.dart';
import '../domain/entities/user_entity.dart';
import '../domain/repositories/i_user_repository.dart';

final userRepositoryProvider = Provider<IUserRepository>((ref) {
  return UserRepositoryImpl();
});

class UserState {
  final UserEntity user;
  final File? profileImage;
  final bool isLoading;

  UserState({
    UserEntity? user,
    this.profileImage,
    this.isLoading = false,
  }) : user = user ?? const UserEntity(id: "");

  String get name => user.fullName;
  String get email => user.email;
  String get phoneNumber => user.phone;
  String get id => user.id;

  UserState copyWith({
    UserEntity? user,
    File? profileImage,
    bool clearProfileImage = false,
    bool? isLoading,
  }) {
    return UserState(
      user: user ?? this.user,
      profileImage: clearProfileImage ? null : (profileImage ?? this.profileImage),
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class UserNotifier extends Notifier<UserState> {
  late final IUserRepository _userRepository;

  @override
  UserState build() {
    _userRepository = ref.read(userRepositoryProvider);
    return UserState();
  }

  Future<void> fetchProfile() async {
    state = state.copyWith(isLoading: true);
    
    // Quick load from cache
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedStr = prefs.getString('cached_profile');
      if (cachedStr != null) {
        final Map<String, dynamic> data = jsonDecode(cachedStr);
        final cachedUser = UserEntity.fromJson(data);
        state = state.copyWith(user: cachedUser, isLoading: false);
      }
      final cachedPhotoPath = prefs.getString('cached_profile_photo_path');
      if (state.profileImage == null &&
          cachedPhotoPath != null &&
          cachedPhotoPath.isNotEmpty) {
        final cachedFile = File(cachedPhotoPath);
        if (cachedFile.existsSync()) {
          state = state.copyWith(profileImage: cachedFile);
        }
      }
    } catch (_) {}

    try {
      final userEntity = await _userRepository.getUserProfile();
      if (userEntity != null) {
        final mergedUser = userEntity.profilePhoto.isEmpty && state.user.profilePhoto.isNotEmpty
            ? userEntity.copyWith(profilePhoto: state.user.profilePhoto)
            : userEntity;
        state = state.copyWith(user: mergedUser, isLoading: false);
      } else {
        _fallbackToFirebaseUser();
      }
    } catch (_) {
      _fallbackToFirebaseUser();
    }

    // /profile may not include the photo — fetch photo details separately.
    try {
      final photo = await _userRepository.fetchProfilePhoto();
      if (photo != null) {
        if (photo.bytes != null && _looksLikeImageBytes(photo.bytes!)) {
          final file = await _bytesToFile(photo.bytes!);
          if (file != null) {
            state = state.copyWith(
              profileImage: file,
              user: state.user.copyWith(profilePhoto: ''),
            );
          }
        } else if (photo.url != null && photo.url!.isNotEmpty) {
          state = state.copyWith(user: state.user.copyWith(profilePhoto: photo.url));
        }
      }
    } catch (e) {
      debugPrint('[USER_PROVIDER] fetchProfilePhoto error: $e');
    }

    // Save to cache
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cached_profile', jsonEncode(state.user.toJson()));
    } catch (_) {}
  }

  void _fallbackToFirebaseUser() {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      final displayName = currentUser.displayName ?? '';
      final parts = displayName.trim().split(' ');
      final fName = parts.isNotEmpty ? parts.first : '';
      final lName = parts.length > 1 ? parts.sublist(1).join(' ') : '';
      final fbUser = UserEntity(
        id: currentUser.uid,
        firstName: fName.isNotEmpty ? fName : state.user.firstName,
        lastName: lName.isNotEmpty ? lName : state.user.lastName,
        email: currentUser.email ?? state.user.email,
        phone: currentUser.phoneNumber ?? state.user.phone,
        profilePhoto: currentUser.photoURL ?? state.user.profilePhoto,
      );
      state = state.copyWith(user: fbUser, isLoading: false);
    } else {
      state = state.copyWith(isLoading: false);
    }
  }

  bool _looksLikeImageBytes(Uint8List bytes) {
    if (bytes.length < 12) return false;
    // JPEG: FF D8 FF
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) return true;
    // PNG: 89 50 4E 47
    if (bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47) return true;
    // GIF: 47 49 46
    if (bytes[0] == 0x47 && bytes[1] == 0x49 && bytes[2] == 0x46) return true;
    // WEBP: RIFF....WEBP
    if (bytes[0] == 0x52 && bytes[1] == 0x49 && bytes[2] == 0x46 && bytes[3] == 0x46 &&
        bytes[8] == 0x57 && bytes[9] == 0x45 && bytes[10] == 0x42 && bytes[11] == 0x50) {
      return true;
    }
    return false;
  }

  /// Writes image bytes to a unique persistent file, evicts stale cache entries,
  /// and saves the path so the photo survives restarts even if remote URL fails.
  Future<File?> _bytesToFile(Uint8List bytes) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final prefix = 'obpark_profile_photo_';
      try {
        for (final entity in dir.listSync()) {
          if (entity is File && entity.uri.pathSegments.last.startsWith(prefix)) {
            await FileImage(entity).evict();
            await entity.delete();
          }
        }
      } catch (_) {}
      final file = File('${dir.path}/$prefix${DateTime.now().millisecondsSinceEpoch}.jpg');
      await file.writeAsBytes(bytes, flush: true);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cached_profile_photo_path', file.path);
      return file;
    } catch (_) {
      return null;
    }
  }

  /// Returns null on success, or an error message on failure.
  Future<String?> updateProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? address,
    String? city,
    String? dob,
    String? gender,
  }) async {
    state = state.copyWith(isLoading: true);
    final errorMessage = await _userRepository.updateUserProfile(
      firstName: firstName,
      lastName: lastName,
      email: email,
      address: address,
      city: city,
      dob: dob,
      gender: gender,
    );

    if (errorMessage == null) {
      final updatedUser = state.user.copyWith(
        firstName: firstName,
        lastName: lastName,
        email: email,
        address: address,
        city: city,
        dob: dob,
        gender: gender,
      );
      state = state.copyWith(user: updatedUser, isLoading: false);

      // Update cache only after HTTP 200/201
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_profile', jsonEncode(updatedUser.toJson()));
      } catch (_) {}
    } else {
      state = state.copyWith(isLoading: false);
    }
    return errorMessage;
  }

  Future<String?> sendPhoneOtp({
    required String newPhoneNumber,
    String channel = 'WHATSAPP',
  }) {
    return _userRepository.sendPhoneOtp(
      newPhoneNumber: newPhoneNumber,
      channel: channel,
    );
  }

  Future<String?> verifyAndUpdatePhone({
    required String newPhoneNumber,
    required String channel,
    String? otp,
    String? firebaseIdToken,
  }) async {
    state = state.copyWith(isLoading: true);
    final err = await _userRepository.verifyAndUpdatePhone(
      newPhoneNumber: newPhoneNumber,
      channel: channel,
      otp: otp,
      firebaseIdToken: firebaseIdToken,
    );
    if (err == null) {
      await fetchProfile();
    } else {
      state = state.copyWith(isLoading: false);
    }
    return err;
  }

  Future<String?> sendEmailOtp({required String newEmail}) {
    return _userRepository.sendEmailOtp(newEmail: newEmail);
  }

  Future<String?> verifyAndUpdateEmail({
    required String newEmail,
    required String otp,
  }) async {
    state = state.copyWith(isLoading: true);
    final err = await _userRepository.verifyAndUpdateEmail(
      newEmail: newEmail,
      otp: otp,
    );
    if (err == null) {
      await fetchProfile();
    } else {
      state = state.copyWith(isLoading: false);
    }
    return err;
  }

  void updatePhoneNumber(String phone) {
    state = state.copyWith(user: state.user.copyWith(phone: phone));
  }

  void updateProfileImage(File? file) {
    state = state.copyWith(profileImage: file);
  }

  void updateName(String newName) {
    final parts = newName.trim().split(' ');
    final fName = parts.isNotEmpty ? parts.first : '';
    final lName = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    state = state.copyWith(user: state.user.copyWith(firstName: fName, lastName: lName));
  }

  Future<String?> uploadProfileImage(File file) async {
    final previousImage = state.profileImage;
    state = state.copyWith(isLoading: true, profileImage: file);
    try {
      final errorMsg = await _userRepository.uploadProfilePhoto(file);
      if (errorMsg != null) {
        state = state.copyWith(
          isLoading: false,
          profileImage: previousImage,
          clearProfileImage: previousImage == null,
        );
      } else {
        // Persist a durable copy locally so it survives restarts even if /uploads fails.
        try {
          final bytes = await file.readAsBytes();
          final persisted = await _bytesToFile(bytes);
          if (persisted != null) {
            state = state.copyWith(profileImage: persisted);
          }
        } catch (_) {}
        await fetchProfile();
      }
      return errorMsg;
    } catch (e) {
      debugPrint('[UPLOAD PROVIDER] EXCEPTION: $e');
      state = state.copyWith(
        isLoading: false,
        profileImage: previousImage,
        clearProfileImage: previousImage == null,
      );
      return 'Exception: $e';
    }
  }

  /// Clears in-memory profile state and cached avatar files on logout.
  Future<void> clearOnLogout() async {
    state = UserState();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('cached_profile');
      await prefs.remove('cached_profile_photo_path');
    } catch (_) {}
    try {
      final dir = await getApplicationDocumentsDirectory();
      const prefix = 'obpark_profile_photo_';
      for (final entity in dir.listSync()) {
        if (entity is File && entity.uri.pathSegments.last.startsWith(prefix)) {
          await FileImage(entity).evict();
          await entity.delete();
        }
      }
    } catch (_) {}
  }

  Future<bool> deleteProfileImage() async {
    state = state.copyWith(isLoading: true);
    final success = await _userRepository.deleteProfilePhoto();
    if (success) {
      state = state.copyWith(
        isLoading: false,
        clearProfileImage: true,
        user: state.user.copyWith(profilePhoto: ''),
      );
      // Update cache
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('cached_profile_photo_path');
        await prefs.setString('cached_profile', jsonEncode(state.user.toJson()));
      } catch (_) {}
    } else {
      state = state.copyWith(isLoading: false);
    }
    return success;
  }
}

final userProvider = NotifierProvider<UserNotifier, UserState>(() {
  return UserNotifier();
});
