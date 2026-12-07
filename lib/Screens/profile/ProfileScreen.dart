import 'package:flutter/material.dart';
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

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(userProvider);
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const CustomBackButton(),
        title: const Text(
          "Profile",
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: Color(0xFF00392F),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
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
                    width: 100,
                    height: 100,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFEAF8F5),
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
                              fontFamily: 'Microgramma',
                              fontSize: 40,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF00392F),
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
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFF00392F),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.edit, size: 16, color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
              // Name
              Text(
                userState.name.isNotEmpty ? userState.name : 'User',
                style: const TextStyle(
                  fontFamily: 'Microgramma',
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
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddVehicleScreen(),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF00392F)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        "Vehicle Info",
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF00392F),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MyRewardsScreen(),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF00392F)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        "Refer & Earn",
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF00392F),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              // Menu List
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
              ProfileMenuItem(icon: Icons.circle, title: "About Us", showTrailing: false, onTap: () {
                launchUrl(Uri.parse('https://obpark.in/about'), mode: LaunchMode.externalApplication);
              }),
              ProfileMenuItem(icon: Icons.headset_mic_outlined, title: "Privacy Policy", showTrailing: false, onTap: () {
                launchUrl(Uri.parse('https://obpark.in/privacy-policy'), mode: LaunchMode.externalApplication);
              }),
              const SizedBox(height: 32),
              // Log Out Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    _showLogoutBottomSheet(context, ref);
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF00392F), width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    "Log Out",
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: Color(0xFF00392F),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              // Delete Account
              GestureDetector(
                onTap: () => _showDeleteAccountDialog(context, ref),
                child: const Text(
                  'Delete Account',
                  style: TextStyle(
                    fontFamily: 'Microgramma',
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

  void _showLogoutBottomSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Are you sure you want to logout?",
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: Colors.black,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context); // Close bottom sheet
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.transparent),
                        backgroundColor: const Color(0xFFF5F5F5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        "Cancel",
                        style: TextStyle(
                          fontFamily: 'Microgramma',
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
                        await ref.read(authProvider.notifier).logout();
                        if (context.mounted) {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (context) => const ObparkLoginScreen()),
                            (Route<dynamic> route) => false,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00392F),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                      ),
                      child: const Text(
                        "Yes Logout",
                        style: TextStyle(
                          fontFamily: 'Microgramma',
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

  void _showDeleteAccountDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 48),
              const SizedBox(height: 12),
              const Text(
                "Delete Account?",
                style: TextStyle(
                  fontFamily: 'Microgramma',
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
                  fontFamily: 'Microgramma',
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
                        backgroundColor: const Color(0xFFF5F5F5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        "Cancel",
                        style: TextStyle(
                          fontFamily: 'Microgramma',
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
                          fontFamily: 'Microgramma',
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
