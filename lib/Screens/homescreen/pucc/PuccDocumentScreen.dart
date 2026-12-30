import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'PuccPaymentScreen.dart';

class PuccDocumentScreen extends StatefulWidget {
  final String amount;
  final String vehicleNumber;

  const PuccDocumentScreen({
    super.key,
    required this.amount,
    required this.vehicleNumber,
  });

  @override
  State<PuccDocumentScreen> createState() => _PuccDocumentScreenState();
}

class _PuccDocumentScreenState extends State<PuccDocumentScreen> {
  String? _rcUrl;
  String? _insuranceUrl;
  String? _idUrl;
  String? _uploadingDoc;

  final GlobalKey _rcKey = GlobalKey();
  final GlobalKey _insKey = GlobalKey();
  final GlobalKey _idKey = GlobalKey();

  Future<void> _upload({
    required String title,
    required GlobalKey anchorKey,
    required ValueChanged<String> onUploaded,
  }) async {
    setState(() => _uploadingDoc = title);
    final url = await pickAndUploadDocumentWithGlassMenu(
      context: context,
      anchorKey: anchorKey,
      documentTitle: title,
    );
    if (!mounted) return;
    setState(() {
      _uploadingDoc = null;
      if (url != null) onUploaded(url);
    });
  }

  void _submitAndProceed() {
    if (_rcUrl == null || _insuranceUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload mandatory documents (RC & Insurance).'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PuccPaymentScreen(
          amount: widget.amount,
          vehicleNumber: widget.vehicleNumber,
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
            UtilityAppBar(
              title: 'Upload Documents',
              badgeLabel: widget.vehicleNumber.toUpperCase(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Required for PUC Testing',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _docCard(
                      keyRef: _rcKey,
                      title: 'Vehicle RC',
                      subtitle: 'Mandatory registration certificate photo',
                      icon: Icons.directions_car_filled_outlined,
                      uploadedUrl: _rcUrl,
                      isUploading: _uploadingDoc == 'Vehicle RC',
                      onTap: () => _upload(
                        title: 'Vehicle RC',
                        anchorKey: _rcKey,
                        onUploaded: (u) => _rcUrl = u,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _docCard(
                      keyRef: _insKey,
                      title: 'Insurance Copy',
                      subtitle: 'Mandatory valid insurance document',
                      icon: Icons.shield_outlined,
                      uploadedUrl: _insuranceUrl,
                      isUploading: _uploadingDoc == 'Insurance Copy',
                      onTap: () => _upload(
                        title: 'Insurance Copy',
                        anchorKey: _insKey,
                        onUploaded: (u) => _insuranceUrl = u,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _docCard(
                      keyRef: _idKey,
                      title: 'Owner ID (Optional)',
                      subtitle: 'Optional ID proof for center check-in',
                      icon: Icons.badge_outlined,
                      uploadedUrl: _idUrl,
                      isUploading: _uploadingDoc == 'Owner ID',
                      onTap: () => _upload(
                        title: 'Owner ID',
                        anchorKey: _idKey,
                        onUploaded: (u) => _idUrl = u,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: UtilityPrimaryButton(
                label: 'Proceed to Payment',
                onPressed: _submitAndProceed,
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
                    uploaded ? 'Uploaded & verified' : subtitle,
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
