import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';

class ObparkPremiumScreen extends ConsumerWidget {
  const ObparkPremiumScreen({super.key});

  static const Color primaryDark = Color(0xFF00392F);
  static const Color accentMint = Color(0xFF90F9E8);

  void _showKnowMoreSheet(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required List<String> features,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pull Bar
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title Header
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F7F0),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: primaryDark, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Description
              Text(
                description,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF546E7A),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Key Capabilities:',
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: primaryDark,
                ),
              ),
              const SizedBox(height: 10),

              // Feature list
              ...features.map(
                (f) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check_circle, size: 16, color: Color(0xFF00C853)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          f,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF37474F),
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Request for this service button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _showCallbackSuccessDialog(context, serviceName: title);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Request Solution Quote',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCallbackSuccessDialog(BuildContext context, {String? serviceName}) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8FCEB),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.phone_in_talk, color: primaryDark, size: 32),
              ),
              const SizedBox(height: 16),
              const Text(
                'Request Received!',
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: primaryDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                serviceName != null
                    ? 'Thank you for your interest in $serviceName. Our enterprise expert will call you back within 15 minutes.'
                    : 'Thank you for your request. Our enterprise consultant will call you back shortly with custom pricing and details.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF607D8B),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Got It',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FBF9),
      body: Stack(
        children: [
          // Background Gradient at the top
          Container(
            height: 380,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF8CF4E2), Color(0xFFE6FDF9), Color(0xFFF7FBF9)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 8),
                        const Text(
                          'The best of obpark\nservices for your needs',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: primaryDark,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Over 7,500 societies, 500+ corporates and\n100+ malls use various Obpark services.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 11,
                            color: Color(0xFF455A64),
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 24),

                        const Text(
                          'Our Services',
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: primaryDark,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // 2x2 Grid of Services with no text cutoff
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildServiceCard(
                                context,
                                icon: Icons.apartment,
                                title: 'Residential Societies',
                                description: 'RFID / Camera based entry/exit for visitors and residents',
                                features: [
                                  'Automated boom barrier integration',
                                  'ANPR High-Speed Number Plate Recognition',
                                  'Visitor pre-approval via mobile app',
                                  '24/7 dedicated society support',
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildServiceCard(
                                context,
                                icon: Icons.storefront,
                                title: 'Malls & Retail Centers',
                                description: 'FASTag powered cashless payment with ZERO human touch',
                                features: [
                                  '100% FASTag automated tolling & checkout',
                                  'Dynamic digital slot guidance display',
                                  'Zero queues during peak mall hours',
                                  'Real-time revenue & audit dashboard',
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildServiceCard(
                                context,
                                icon: Icons.business,
                                title: 'Corporate Office',
                                description: 'Smart parking solutions and digital valet services',
                                features: [
                                  'Reserved employee parking allocation',
                                  'VIP & Client guest slot reservations',
                                  'On-demand professional valet drivers',
                                  'Multi-tenant office management',
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildServiceCard(
                                context,
                                icon: Icons.event,
                                title: 'Events & Concerts',
                                description: 'On-demand parking lots near your venue with valet drivers',
                                features: [
                                  'Large-scale crowd traffic marshalling',
                                  'Nearby overflow parking lot tie-ups',
                                  'Live parking capacity monitoring',
                                  'End-to-end event valet management',
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 28),

                        // Request Call Back Button
                        _buildRequestButton(context),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: const [
          CustomBackButton(),
        ],
      ),
    );
  }

  Widget _buildServiceCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required List<String> features,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 220),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5ECE9), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F7F0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 24, color: primaryDark),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: primaryDark,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 9.5,
                  color: Color(0xFF78909C),
                  height: 1.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Working "Know More" Button
          InkWell(
            onTap: () => _showKnowMoreSheet(
              context,
              icon: icon,
              title: title,
              description: description,
              features: features,
            ),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFF4FAF7),
                border: Border.all(color: primaryDark, width: 1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Center(
                child: Text(
                  'know more',
                  style: TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: primaryDark,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: () => _showCallbackSuccessDialog(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00A389),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: const Text(
          'Request a Call Back',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
