import 'dart:async';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/user_provider.dart';
import '../../widgets/custom_text_field.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class PersonalDetailScreen extends ConsumerStatefulWidget {
  const PersonalDetailScreen({super.key});

  @override
  ConsumerState<PersonalDetailScreen> createState() => _PersonalDetailScreenState();
}

class _PersonalDetailScreenState extends ConsumerState<PersonalDetailScreen> {
  String? _selectedGender;
  DateTime? _selectedDob;
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(userProvider.notifier).fetchProfile();
      final userState = ref.read(userProvider);
      if (mounted) {
        setState(() {
          _nameController.text = userState.name;
          _emailController.text = userState.email;
          _phoneController.text = userState.phoneNumber;
          _addressController.text = userState.user.address;
          _cityController.text = userState.user.city;
          if (userState.user.gender.isNotEmpty) {
            final g = userState.user.gender.toUpperCase();
            if (g == 'MALE') {
              _selectedGender = 'Male';
            } else if (g == 'FEMALE') {
              _selectedGender = 'Female';
            } else if (g == 'OTHERS' || g == 'OTHER') {
              _selectedGender = 'Others';
            }
          }
          if (userState.user.dob.isNotEmpty) {
            try {
              _selectedDob = DateTime.parse(userState.user.dob);
            } catch (_) {}
          }
        });
      }
    });
    final userState = ref.read(userProvider);
    _phoneController.text = userState.phoneNumber;
    _nameController.text = userState.name;
    _emailController.text = userState.email;
    _addressController.text = userState.user.address;
    _cityController.text = userState.user.city;
    if (userState.user.gender.isNotEmpty) {
      final g = userState.user.gender.toUpperCase();
      if (g == 'MALE') {
        _selectedGender = 'Male';
      } else if (g == 'FEMALE') {
        _selectedGender = 'Female';
      } else if (g == 'OTHERS' || g == 'OTHER') {
        _selectedGender = 'Others';
      }
    }
    if (userState.user.dob.isNotEmpty) {
      try {
        _selectedDob = DateTime.parse(userState.user.dob);
      } catch (_) {}
    }
  }

  String _normalizePhone(String raw) {
    final trimmed = raw.trim().replaceAll(RegExp(r'\s+'), '');
    if (trimmed.startsWith('+')) return trimmed;
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) return '+91$digits';
    if (digits.isNotEmpty) return '+$digits';
    return trimmed;
  }

  Future<void> _showSixDigitOtpVerifyDialog({
    required String title,
    required String subtitle,
    required Future<String?> Function(String otp) onVerify,
    required Future<String?> Function() onResend,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _SixDigitOtpDialog(
        title: title,
        subtitle: subtitle,
        onVerify: onVerify,
        onResend: onResend,
      ),
    );
  }

  Future<void> _showChangePhoneDialog() async {
    final result = await showDialog<({String phone, String channel})>(
      context: context,
      builder: (_) => _ChangePhoneDialog(normalizePhone: _normalizePhone),
    );
    if (result == null || !mounted) return;

    final normalized = result.phone;
    if (result.channel == 'WHATSAPP') {
      final err = await ref.read(userProvider.notifier).sendPhoneOtp(
            newPhoneNumber: normalized,
            channel: 'WHATSAPP',
          );
      if (!mounted) return;
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err), backgroundColor: Colors.red.shade700),
        );
        return;
      }
      await _showSixDigitOtpVerifyDialog(
        title: 'Verify WhatsApp OTP',
        subtitle: 'Enter the 6-digit OTP sent on WhatsApp to $normalized.',
        onResend: () => ref.read(userProvider.notifier).sendPhoneOtp(
              newPhoneNumber: normalized,
              channel: 'WHATSAPP',
            ),
        onVerify: (otp) async {
          final verifyErr = await ref
              .read(userProvider.notifier)
              .verifyAndUpdatePhone(
                newPhoneNumber: normalized,
                channel: 'WHATSAPP',
                otp: otp,
              );
          if (verifyErr == null && mounted) {
            setState(() => _phoneController.text = normalized);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Phone number updated via WhatsApp OTP!')),
            );
          }
          return verifyErr;
        },
      );
      return;
    }

    // Firebase SMS channel
    final completer = Completer<String?>();
    String? capturedVerificationId;
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: normalized,
      verificationCompleted: (credential) async {
        try {
          final userCred = await FirebaseAuth.instance.signInWithCredential(credential);
          final idToken = await userCred.user?.getIdToken();
          if (!completer.isCompleted) completer.complete(idToken);
        } catch (_) {}
      },
      verificationFailed: (e) {
        if (!completer.isCompleted) {
          completer.completeError(e.message ?? 'Firebase SMS failed.');
        }
      },
      codeSent: (verId, _) {
        capturedVerificationId = verId;
        if (!completer.isCompleted) completer.complete(null);
      },
      codeAutoRetrievalTimeout: (verId) {
        capturedVerificationId ??= verId;
      },
    );

    try {
      final autoToken = await completer.future.timeout(const Duration(seconds: 25));
      if (!mounted) return;

      if (autoToken != null && autoToken.isNotEmpty) {
        final err = await ref.read(userProvider.notifier).verifyAndUpdatePhone(
              newPhoneNumber: normalized,
              channel: 'FIREBASE',
              firebaseIdToken: autoToken,
            );
        if (!mounted) return;
        if (err == null) {
          setState(() => _phoneController.text = normalized);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Phone number updated via Firebase SMS!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(err), backgroundColor: Colors.red.shade700),
          );
        }
      } else if (capturedVerificationId != null) {
        await _showSixDigitOtpVerifyDialog(
          title: 'Verify SMS OTP',
          subtitle: 'Enter the 6-digit SMS code sent to $normalized.',
          onResend: () async => 'Please tap Change again to resend Firebase SMS.',
          onVerify: (smsCode) async {
            try {
              final cred = PhoneAuthProvider.credential(
                verificationId: capturedVerificationId!,
                smsCode: smsCode,
              );
              final userCred = await FirebaseAuth.instance.signInWithCredential(cred);
              final idToken = await userCred.user?.getIdToken();
              if (idToken == null || idToken.isEmpty) {
                return 'Failed to get Firebase ID token.';
              }
              final verifyErr = await ref
                  .read(userProvider.notifier)
                  .verifyAndUpdatePhone(
                    newPhoneNumber: normalized,
                    channel: 'FIREBASE',
                    firebaseIdToken: idToken,
                  );
              if (verifyErr == null && mounted) {
                setState(() => _phoneController.text = normalized);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Phone number updated via Firebase SMS!')),
                );
              }
              return verifyErr;
            } catch (e) {
              return e.toString();
            }
          },
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red.shade700),
      );
    }
  }

  Future<void> _showChangeEmailDialog() async {
    final newEmail = await showDialog<String>(
      context: context,
      builder: (_) => _ChangeEmailDialog(initialEmail: _emailController.text.trim()),
    );
    if (newEmail == null || !mounted) return;

    final err = await ref.read(userProvider.notifier).sendEmailOtp(newEmail: newEmail);
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: Colors.red.shade700),
      );
      return;
    }

    await _showSixDigitOtpVerifyDialog(
      title: 'Verify Email OTP',
      subtitle: 'Enter the 6-digit OTP emailed to $newEmail.',
      onResend: () => ref.read(userProvider.notifier).sendEmailOtp(newEmail: newEmail),
      onVerify: (otp) async {
        final verifyErr = await ref
            .read(userProvider.notifier)
            .verifyAndUpdateEmail(newEmail: newEmail, otp: otp);
        if (verifyErr == null && mounted) {
          setState(() => _emailController.text = newEmail);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Account email updated & verified!')),
          );
        }
        return verifyErr;
      },
    );
  }

  Future<void> _pickImage() async {
    // Android uses the System Photo Picker via image_picker (no READ_MEDIA_IMAGES needed).
    if (!Platform.isAndroid) {
      final status = await Permission.photos.request();
      if (!mounted) return;
      if (!status.isGranted && !status.isLimited) {
        if (status.isPermanentlyDenied) {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Permission Required'),
              content: const Text('Photo access is permanently denied. Please enable it in Settings to change your profile photo.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                TextButton(
                  onPressed: () { Navigator.pop(context); openAppSettings(); },
                  child: const Text('Open Settings'),
                ),
              ],
            ),
          );
        }
        return;
      }
    }

    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );
    if (pickedFile == null || !mounted) return;

    final croppedFile = await ImageCropper().cropImage(
      sourcePath: pickedFile.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Profile Photo',
          toolbarColor: AppColors.brandContrast,
          toolbarWidgetColor: Colors.white,
          activeControlsWidgetColor: AppColors.brandPrimary,
          cropStyle: CropStyle.circle,
          lockAspectRatio: true,
          hideBottomControls: false,
          showCropGrid: true,
        ),
        IOSUiSettings(
          title: 'Crop Profile Photo',
          cropStyle: CropStyle.circle,
          aspectRatioLockEnabled: true,
        ),
      ],
    );

    if (croppedFile == null || !mounted) return;

    final errorMsg = await ref.read(userProvider.notifier).uploadProfileImage(File(croppedFile.path));
    if (mounted) {
      if (errorMsg != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $errorMsg'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile photo updated successfully!'),
            backgroundColor: AppColors.darkBackground,
          ),
        );
      }
    }
  }

  void _showPhotoOptions() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
                leading: const Icon(Icons.photo_camera, color: AppColors.brandContrast),
                title: const Text(
                  "Change photo",
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage();
                },
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text(
                  "Remove photo",
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                    color: Colors.red,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  ref.read(userProvider.notifier).deleteProfileImage();
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.brandPrimary,
              onPrimary: AppColors.brandContrast,
              onSurface: AppColors.textPrimary,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.brandContrast,
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDob) {
      setState(() {
        _selectedDob = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasSavedEmail = ref.watch(userProvider).email.trim().isNotEmpty;
    String dobText = "YYYY-MM-DD";
    if (_selectedDob != null) {
      dobText = "${_selectedDob!.year.toString().padLeft(4, '0')}-${_selectedDob!.month.toString().padLeft(2, '0')}-${_selectedDob!.day.toString().padLeft(2, '0')}";
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CustomBackButton(),
        title: const Text(
          "Profile",
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            Center(
              child: GestureDetector(
                onTap: _showPhotoOptions,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Consumer(
                      builder: (context, ref, child) {
                        final userState = ref.watch(userProvider);
                        final profileImage = userState.profileImage;
                        final hasNetworkPhoto = userState.user.profilePhoto.isNotEmpty;
                        
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 108,
                              height: 108,
                              padding: const EdgeInsets.all(4),
                              decoration: AppColors.claymorphicDecoration(isCircle: true),
                              child: Container(
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.background,
                                ),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Center(
                                      child: Text(
                                        userState.name.isNotEmpty ? userState.name[0].toUpperCase() : "?",
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 40,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    ClipOval(
                                      child: profileImage != null
                                          ? Image.file(
                                              profileImage,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                                            )
                                          : (hasNetworkPhoto
                                              ? Image.network(
                                                  userState.user.profilePhoto,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                                                )
                                              : const SizedBox.shrink()),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (userState.isLoading)
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.black.withAlpha(100),
                                ),
                                child: const Center(
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryBannerGradient,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.textPrimary.withValues(alpha: 0.14),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.edit, size: 16, color: AppColors.brandContrast),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: AppColors.claymorphicDecoration(borderRadius: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel("Name"),
            CustomTextField(
              hintText: "Enter your name",
              controller: _nameController,
            ),
            
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildFieldLabel("Phone Number"),
                HoverTextButton(
                  text: "Change",
                  onTap: _showChangePhoneDialog,
                ),
              ],
            ),
            AbsorbPointer(
              child: Opacity(
                opacity: 0.75,
                child: CustomTextField(
                  hintText: "Verified phone number",
                  controller: _phoneController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildFieldLabel("Email"),
                HoverTextButton(
                  text: hasSavedEmail ? "Change via OTP" : "Verify via OTP",
                  onTap: _showChangeEmailDialog,
                ),
              ],
            ),
            hasSavedEmail
                ? AbsorbPointer(
                    child: Opacity(
                      opacity: 0.75,
                      child: CustomTextField(
                        hintText: "Obpark@gmail.com",
                        controller: _emailController,
                      ),
                    ),
                  )
                : CustomTextField(
                    hintText: "Obpark@gmail.com",
                    controller: _emailController,
                  ),
            
            const SizedBox(height: 16),
            _buildFieldLabel("Address"),
            CustomTextField(
              hintText: "Address", 
              maxLines: 3,
              controller: _addressController,
            ),

            const SizedBox(height: 16),
            _buildFieldLabel("City"),
            CustomTextField(
              hintText: "City",
              controller: _cityController,
            ),
            
            const SizedBox(height: 16),
            _buildFieldLabel("DOB"),
            GestureDetector(
              onTap: () => _selectDate(context),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.frostedFieldFill,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE3EAE6)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        dobText,
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          color: _selectedDob == null ? Colors.black38 : Colors.black87,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const Icon(Icons.calendar_month_outlined, color: Colors.black54, size: 20),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            _buildFieldLabel("Gender"),
            _buildGenderDropdown(),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Update Profile Button
            Container(
              width: double.infinity,
              height: 56,
              decoration: _isSaving
                  ? BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(24),
                    )
                  : AppColors.skeuomorphicCtaDecoration(borderRadius: 24),
              child: ElevatedButton(
                onPressed: _isSaving ? null : () async {
                  final newName = _nameController.text.trim();
                  final newEmail = _emailController.text.trim();
                  final parts = newName.isEmpty
                      ? <String>[]
                      : newName.split(RegExp(r'\s+'));
                  final fName = parts.isNotEmpty ? parts.first : '';
                  final lName = parts.length > 1 ? parts.sublist(1).join(' ') : '';
                  final newAddress = _addressController.text.trim();
                  final newCity = _cityController.text.trim();
                  String? formattedDob;
                  if (_selectedDob != null) {
                    formattedDob = "${_selectedDob!.year.toString().padLeft(4, '0')}-${_selectedDob!.month.toString().padLeft(2, '0')}-${_selectedDob!.day.toString().padLeft(2, '0')}";
                  }
                  String? genderVal;
                  if (_selectedGender != null) {
                    genderVal = _selectedGender!.toUpperCase().replaceAll(' ', '_');
                  }

                  setState(() {
                    _isSaving = true;
                  });

                  final messenger = ScaffoldMessenger.of(context);
                  final navigator = Navigator.of(context);
                  final existingEmail = ref.read(userProvider).email.trim();
                  final errorMessage = await ref.read(userProvider.notifier).updateProfile(
                    firstName: fName.isNotEmpty ? fName : null,
                    lastName: lName.isNotEmpty ? lName : null,
                    email: (existingEmail.isEmpty && newEmail.isNotEmpty) ? newEmail : null,
                    address: newAddress.isNotEmpty ? newAddress : null,
                    city: newCity.isNotEmpty ? newCity : null,
                    dob: formattedDob,
                    gender: genderVal,
                  );

                  if (mounted) {
                    setState(() {
                      _isSaving = false;
                    });

                    if (errorMessage == null) {
                      messenger.showSnackBar(
                        const SnackBar(content: Text("Profile updated successfully!")),
                      );
                      navigator.pop();
                    } else {
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(errorMessage),
                          backgroundColor: Colors.red.shade700,
                        ),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  _isSaving ? "Updating..." : "Update Profile",
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: AppColors.brandContrast,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'HelveticaNeue',
          fontWeight: FontWeight.w500,
          fontSize: 14,
          color: Colors.black54,
        ),
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.frostedFieldFill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE3EAE6)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: _selectedGender,
          hint: const Text(
            "Select",
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              color: Colors.black38,
              fontSize: 14,
            ),
          ),
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black87),
          items: ["Male", "Female", "Others"].map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: Colors.black87,
                  fontSize: 14,
                ),
              ),
            );
          }).toList(),
          onChanged: (newValue) {
            setState(() {
              _selectedGender = newValue;
            });
          },
        ),
      ),
    );
  }
}

class HoverTextButton extends StatefulWidget {
  final String text;
  final VoidCallback onTap;

  const HoverTextButton({super.key, required this.text, required this.onTap});

  @override
  State<HoverTextButton> createState() => _HoverTextButtonState();
}

class _HoverTextButtonState extends State<HoverTextButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Text(
          widget.text,
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            color: _isHovering ? AppColors.brandPrimary : Colors.black54,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _ChangePhoneDialog extends StatefulWidget {
  final String Function(String) normalizePhone;
  const _ChangePhoneDialog({required this.normalizePhone});

  @override
  State<_ChangePhoneDialog> createState() => _ChangePhoneDialogState();
}

class _ChangePhoneDialogState extends State<_ChangePhoneDialog> {
  final TextEditingController _phoneCtrl = TextEditingController();
  String _selectedChannel = 'WHATSAPP';
  String? _errorText;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text(
        'Change Phone Number',
        style: TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              hintText: '+919876543210',
              labelText: 'New Phone Number',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('WhatsApp OTP'),
                selected: _selectedChannel == 'WHATSAPP',
                onSelected: (_) => setState(() => _selectedChannel = 'WHATSAPP'),
              ),
              ChoiceChip(
                label: const Text('Firebase SMS'),
                selected: _selectedChannel == 'FIREBASE',
                onSelected: (_) => setState(() => _selectedChannel = 'FIREBASE'),
              ),
            ],
          ),
          if (_errorText != null) ...[
            const SizedBox(height: 8),
            Text(_errorText!, style: TextStyle(fontSize: 12, color: Colors.red.shade700)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brandPrimary,
            foregroundColor: AppColors.brandContrast,
          ),
          onPressed: () {
            final normalized = widget.normalizePhone(_phoneCtrl.text);
            if (normalized.length < 10) {
              setState(() => _errorText = 'Enter a valid phone number.');
              return;
            }
            Navigator.pop(context, (phone: normalized, channel: _selectedChannel));
          },
          child: const Text('Send OTP'),
        ),
      ],
    );
  }
}

class _ChangeEmailDialog extends StatefulWidget {
  final String initialEmail;
  const _ChangeEmailDialog({required this.initialEmail});

  @override
  State<_ChangeEmailDialog> createState() => _ChangeEmailDialogState();
}

class _ChangeEmailDialogState extends State<_ChangeEmailDialog> {
  late final TextEditingController _emailCtrl;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text(
        'Update Account Email',
        style: TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'A 6-digit verification OTP will be sent to your new email address via Brevo.',
            style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              hintText: 'user.new@obpark.in',
              labelText: 'New Email Address',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          if (_errorText != null) ...[
            const SizedBox(height: 8),
            Text(_errorText!, style: TextStyle(fontSize: 12, color: Colors.red.shade700)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brandPrimary,
            foregroundColor: AppColors.brandContrast,
          ),
          onPressed: () {
            final newEmail = _emailCtrl.text.trim();
            if (!newEmail.contains('@') || !newEmail.contains('.')) {
              setState(() => _errorText = 'Enter a valid email address.');
              return;
            }
            Navigator.pop(context, newEmail);
          },
          child: const Text('Send OTP'),
        ),
      ],
    );
  }
}

class _SixDigitOtpDialog extends StatefulWidget {
  final String title;
  final String subtitle;
  final Future<String?> Function(String otp) onVerify;
  final Future<String?> Function() onResend;

  const _SixDigitOtpDialog({
    required this.title,
    required this.subtitle,
    required this.onVerify,
    required this.onResend,
  });

  @override
  State<_SixDigitOtpDialog> createState() => _SixDigitOtpDialogState();
}

class _SixDigitOtpDialogState extends State<_SixDigitOtpDialog> {
  final TextEditingController _otpCtrl = TextEditingController();
  Timer? _cooldownTimer;
  int _secondsLeft = 60;
  bool _isSubmitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    _secondsLeft = 60;
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        t.cancel();
      }
    });
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final otp = _otpCtrl.text.trim();
    if (otp.length != 6) {
      setState(() => _errorText = 'Please enter the 6-digit OTP.');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });
    final err = await widget.onVerify(otp);
    if (!mounted) return;
    if (err == null) {
      Navigator.pop(context);
    } else {
      setState(() {
        _isSubmitting = false;
        _errorText = err;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        widget.title,
        style: const TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.subtitle,
            style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _otpCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 6,
            textAlign: TextAlign.center,
            style: const TextStyle(
              letterSpacing: 12,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              counterText: "",
              hintText: "------",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          if (_errorText != null) ...[
            const SizedBox(height: 6),
            Text(
              _errorText!,
              style: TextStyle(fontSize: 12, color: Colors.red.shade700),
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: (_secondsLeft > 0 || _isSubmitting)
                  ? null
                  : () async {
                      setState(() => _errorText = null);
                      final resendErr = await widget.onResend();
                      if (!mounted) return;
                      if (resendErr == null) {
                        setState(() => _startCooldown());
                      } else {
                        setState(() => _errorText = resendErr);
                      }
                    },
              child: Text(
                _secondsLeft > 0 ? 'Resend in ${_secondsLeft}s' : 'Resend OTP',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brandPrimary,
            foregroundColor: AppColors.brandContrast,
          ),
          onPressed: _isSubmitting ? null : _submit,
          child: Text(_isSubmitting ? 'Verifying...' : 'Verify & Save'),
        ),
      ],
    );
  }
}
