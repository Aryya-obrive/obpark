import 'package:flutter/material.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../providers/user_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/profile_menu_item.dart';
import '../login/Loginpage.dart';
import 'AddVehicleScreen.dart';
import 'MyRewardsScreen.dart';
import 'ObparkPremiumScreen.dart';
import 'PersonalDetailScreen.dart';
import 'MyOrdersScreen.dart';
import 'SavedAddressScreen.dart';
import 'PaymentMethodsScreen.dart';
import 'SettingsScreen.dart';
import '../bookings/MyBookingsScreen.dart';
import '../homescreen/notifications/NotificationScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(userProvider);
    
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
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              // Avatar
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const PersonalDetailScreen()),
                  );
                },
                child: Stack(
                  alignment: Alignment.bottomRight,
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
                      // Letter placeholder always renders underneath; the photo
                      // (if any) paints on top of it. If the image file/URL fails
                      // to load, the letter stays visible instead of a blank circle.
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
                            child: userState.profileImage != null
                                ? Image(
                                    image: FileImage(userState.profileImage!),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                                  )
                                : (userState.user.profilePhoto.isNotEmpty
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
                    child: const Icon(Icons.edit, size: 15, color: AppColors.brandContrast),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
              // Name
              Text(
                userState.name.isNotEmpty ? userState.name : 'User',
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 24),
              // Two buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Pressable(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddVehicleScreen(),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: AppColors.claymorphicDecoration(borderRadius: 22),
                        alignment: Alignment.center,
                        child: const Text(
                          "Vehicle Info",
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Pressable(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MyRewardsScreen(),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: AppColors.claymorphicDecoration(borderRadius: 22),
                        alignment: Alignment.center,
                        child: const Text(
                          "Refer & Earn",
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Claymorphic Menu Card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: AppColors.claymorphicDecoration(borderRadius: 28),
                child: Column(
                  children: [
                    ProfileMenuItem(icon: Icons.workspace_premium_outlined, title: "Obpark Premium", isCustomIcon: true, onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const ObparkPremiumScreen()));
                    }),
                    ProfileMenuItem(icon: Icons.directions_car_outlined, title: "My Bookings", onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const MyBookingsScreen()));
                    }),
                    ProfileMenuItem(icon: Icons.notifications_outlined, title: "Alert & Notification", onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationScreen()));
                    }),
                    ProfileMenuItem(
                      icon: Icons.receipt_long_outlined,
                      title: "My order",
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const MyOrdersScreen()));
                      },
                    ),
                    ProfileMenuItem(
                      icon: Icons.bookmark_border,
                      title: "Saved Address",
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const SavedAddressScreen()));
                      },
                    ),
                    ProfileMenuItem(
                      icon: Icons.credit_card_outlined,
                      title: "Payment Methods",
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const PaymentMethodsScreen()));
                      },
                    ),
                    ProfileMenuItem(
                      icon: Icons.settings_outlined,
                      title: "Settings",
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
                      },
                    ),
                    ProfileMenuItem(icon: Icons.info_outline_rounded, title: "About Us", showTrailing: false, onTap: () {
                      launchUrl(Uri.parse('https://obpark.in/about'), mode: LaunchMode.externalApplication);
                    }),
                    ProfileMenuItem(icon: Icons.privacy_tip_outlined, title: "Privacy Policy", showTrailing: false, showDivider: false, onTap: () {
                      launchUrl(Uri.parse('https://obpark.in/privacy-policy'), mode: LaunchMode.externalApplication);
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Expandable Neumorphic Log Out Card
              const _ExpandableLogoutCard(),
              const SizedBox(height: 40),
              // Delete Account
              GestureDetector(
                onTap: () => _showDeleteAccountDialog(context, ref),
                child: const Text(
                  'Delete Account',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.red,
                    decoration: TextDecoration.underline,
                    decorationColor: Colors.red,
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context, WidgetRef ref) {
    showLiquidGlassBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 48),
              const SizedBox(height: 12),
              const Text(
                "Delete Account?",
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: Colors.red,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                "This action is permanent and cannot be undone. All your data, bookings, and rewards will be deleted.",
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                  color: Colors.black54,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.transparent),
                        backgroundColor: AppColors.background,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        "Cancel",
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        try {
                          await FirebaseAuth.instance.currentUser?.delete();
                        } catch (_) {}
                        await ref.read(authProvider.notifier).logout();
                        if (context.mounted) {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ObparkLoginScreen(),
                            ),
                            (Route<dynamic> route) => false,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                      ),
                      child: const Text(
                        "Delete",
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}

class _ExpandableLogoutCard extends ConsumerStatefulWidget {
  const _ExpandableLogoutCard();

  @override
  ConsumerState<_ExpandableLogoutCard> createState() =>
      _ExpandableLogoutCardState();
}

class _ExpandableLogoutCardState extends ConsumerState<_ExpandableLogoutCard> {
  bool _isExpanded = false;
  bool _isLoggingOut = false;

  Future<void> _confirmLogout() async {
    if (_isLoggingOut) return;
    setState(() => _isLoggingOut = true);
    try {
      await ref.read(authProvider.notifier).logout();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const ObparkLoginScreen()),
        (Route<dynamic> route) => false,
      );
    } catch (_) {
      if (mounted) setState(() => _isLoggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: AppColors.claymorphicDecoration(borderRadius: 22),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Pressable(
              onTap: _isLoggingOut
                  ? null
                  : () => setState(() => _isExpanded = !_isExpanded),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 18),
                alignment: Alignment.center,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.logout_rounded,
                        size: 18, color: AppColors.error),
                    SizedBox(width: 8),
                    Text(
                      "Log Out",
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_isExpanded) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
                child: Column(
                  children: [
                    const Text(
                      "Are you sure you want to logout?",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isLoggingOut
                                ? null
                                : () => setState(() => _isExpanded = false),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.border),
                              backgroundColor: AppColors.formCard,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text(
                              "Cancel",
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isLoggingOut ? null : _confirmLogout,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.error,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: _isLoggingOut
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    "Yes Logout",
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
