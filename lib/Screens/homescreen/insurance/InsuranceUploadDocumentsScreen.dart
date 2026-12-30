import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'InsuranceAllPlansScreen.dart';
import 'InsurancePaymentScreen.dart';

class InsuranceUploadDocumentsScreen extends StatefulWidget {
  final String carNumber;
  final String customerName;
  final PlanModel? selectedPlan;

  const InsuranceUploadDocumentsScreen({
    super.key,
    this.carNumber = '',
    this.customerName = '',
    this.selectedPlan,
  });

  @override
  State<InsuranceUploadDocumentsScreen> createState() =>
      _InsuranceUploadDocumentsScreenState();
}

class _InsuranceUploadDocumentsScreenState
    extends State<InsuranceUploadDocumentsScreen> {
  String? _panUrl;
  String? _dlUrl;
  String? _rcUrl;
  String? _uploadingDoc;

  final GlobalKey _panKey = GlobalKey();
  final GlobalKey _dlKey = GlobalKey();
  final GlobalKey _rcKey = GlobalKey();

  Future<void> _uploadDoc({
    required String docName,
    required GlobalKey anchorKey,
    required ValueChanged<String> onUploaded,
  }) async {
    setState(() => _uploadingDoc = docName);
    final url = await pickAndUploadDocumentWithGlassMenu(
      context: context,
      anchorKey: anchorKey,
      documentTitle: docName,
    );
    if (!mounted) return;
    setState(() {
      _uploadingDoc = null;
      if (url != null) onUploaded(url);
    });
  }

  void _proceed() {
    if (_panUrl == null || _dlUrl == null || _rcUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload PAN, Driving License, and Vehicle RC.'),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => InsurancePaymentScreen(
          planName: widget.selectedPlan?.planName ?? 'Selected Plan',
          providerName: widget.selectedPlan?.providerName ?? '',
          planAmount: widget.selectedPlan?.priceValue ?? 0,
          addonsAmount: 0,
          vehicleNumber: widget.carNumber,
          customerName: widget.customerName,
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
              title: 'Upload Documents',
              badgeLabel: 'STEP 6 OF 6 • KYC & RC',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Required KYC & Vehicle Documents',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tap any card to capture with Camera or pick from Gallery',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _docCard(
                      keyRef: _panKey,
                      title: 'PAN Card',
                      subtitle: 'Clear photo of owner PAN card',
                      icon: Icons.badge_outlined,
                      uploadedUrl: _panUrl,
                      isUploading: _uploadingDoc == 'PAN Card',
                      onTap: () => _uploadDoc(
                        docName: 'PAN Card',
                        anchorKey: _panKey,
                        onUploaded: (u) => _panUrl = u,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _docCard(
                      keyRef: _dlKey,
                      title: 'Driving License',
                      subtitle: 'Valid front copy of Driving License',
                      icon: Icons.credit_card_outlined,
                      uploadedUrl: _dlUrl,
                      isUploading: _uploadingDoc == 'Driving License',
                      onTap: () => _uploadDoc(
                        docName: 'Driving License',
                        anchorKey: _dlKey,
                        onUploaded: (u) => _dlUrl = u,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _docCard(
                      keyRef: _rcKey,
                      title: 'Vehicle RC',
                      subtitle: 'Registration Certificate of vehicle',
                      icon: Icons.directions_car_filled_outlined,
                      uploadedUrl: _rcUrl,
                      isUploading: _uploadingDoc == 'Vehicle RC',
                      onTap: () => _uploadDoc(
                        docName: 'Vehicle RC',
                        anchorKey: _rcKey,
                        onUploaded: (u) => _rcUrl = u,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: UtilityPrimaryButton(
                label: 'Continue to Payment',
                onPressed: _proceed,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _docCard({
    required GlobalKey keyRef,
    required String title,
    required String subtitle,
    required IconData icon,
    required String? uploadedUrl,
    required bool isUploading,
    required VoidCallback onTap,
  }) {
    final uploaded = uploadedUrl != null;
    return Pressable(
      onTap: isUploading ? () {} : onTap,
      child: Container(
        key: keyRef,
        padding: const EdgeInsets.all(16),
        decoration: uploaded
            ? AppColors.frostedDecoration(selected: true, borderRadius: 12)
            : AppColors.neumorphicDecoration(borderRadius: 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: AppColors.flatIconBadgeDecoration(borderRadius: 10),
              child: Icon(icon, color: AppColors.brandContrast, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    uploaded ? 'Uploaded and verified' : subtitle,
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 12,
                      color: uploaded
                          ? AppColors.success
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isUploading)
              const ObparkLoader(size: 22)
            else
              Icon(
                uploaded
                    ? Icons.check_circle_rounded
                    : Icons.cloud_upload_outlined,
                color: uploaded ? AppColors.success : AppColors.brandContrast,
              ),
          ],
        ),
      ),
    );
  }
}
