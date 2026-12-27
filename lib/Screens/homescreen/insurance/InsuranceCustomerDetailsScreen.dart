import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/providers/user_provider.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'InsuranceAllPlansScreen.dart';
import 'InsuranceUploadDocumentsScreen.dart';

class InsuranceCustomerDetailsScreen extends ConsumerStatefulWidget {
  final String carNumber;
  final PlanModel? selectedPlan;

  const InsuranceCustomerDetailsScreen({
    super.key,
    this.carNumber = '',
    this.selectedPlan,
  });

  @override
  ConsumerState<InsuranceCustomerDetailsScreen> createState() =>
      _InsuranceCustomerDetailsScreenState();
}

class _InsuranceCustomerDetailsScreenState
    extends ConsumerState<InsuranceCustomerDetailsScreen> {
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  bool _agreed = true;
  final GlobalKey _termsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = ref.read(userProvider);
      if (_nameController.text.isEmpty && user.name.trim().isNotEmpty) {
        _nameController.text = user.name.trim();
      }
      if (_mobileController.text.isEmpty &&
          user.phoneNumber.trim().isNotEmpty) {
        _mobileController.text = user.phoneNumber.trim();
      }
      if (_emailController.text.isEmpty && user.email.trim().isNotEmpty) {
        _emailController.text = user.email.trim();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _continue() {
    if (_nameController.text.trim().isEmpty ||
        _mobileController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter full name, phone number, and email.'),
        ),
      );
      return;
    }
    if (!_agreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please agree to the policy declaration to proceed.'),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => InsuranceUploadDocumentsScreen(
          carNumber: widget.carNumber,
          customerName: _nameController.text.trim(),
          selectedPlan: widget.selectedPlan,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Proposer Details',
              badgeLabel: 'STEP 5 OF 6 • OWNER INFORMATION',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Enter Proposer Details',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Used on your official policy certificate',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _field(
                        controller: _nameController,
                        label: 'Full Name',
                        hint: 'Enter full name',
                        icon: Icons.person_outline_rounded,
                      ),
                      const SizedBox(height: 14),
                      _field(
                        controller: _mobileController,
                        label: 'Mobile Number',
                        hint: 'Enter 10-digit mobile number',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 14),
                      _field(
                        controller: _emailController,
                        label: 'Email Address',
                        hint: 'Enter email for policy copy',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Checkbox(
                            value: _agreed,
                            activeColor: AppColors.brandContrast,
                            onChanged: (v) =>
                                setState(() => _agreed = v ?? false),
                          ),
                          Expanded(
                            child: Pressable(
                              onTap: () => showAnchoredSupportMenu(
                                context: context,
                                anchorKey: _termsKey,
                                title: 'Policy Declaration',
                                body:
                                    'I confirm the vehicle registration and owner contact information provided are accurate and authorize verification for policy issuance.',
                              ),
                              child: Text(
                                key: _termsKey,
                                'I agree to the Terms & Policy Declaration (tap to view)',
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: UtilityPrimaryButton(
                label: 'Continue to Documents',
                onPressed: _continue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: AppColors.tactileTileDecoration(borderRadius: 10),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 13.5,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, size: 18, color: AppColors.brandContrast),
              hintText: hint,
              hintStyle: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    );
  }
}
