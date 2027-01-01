import 'package:flutter/material.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import 'WalletScreen.dart';
import 'AddCardScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final CustomerGarageService _garageService = CustomerGarageService();
  List<CustomerCardDto> _savedCards = [];
  bool _loadingCards = true;

  @override
  void initState() {
    super.initState();
    _loadSavedCards();
  }

  Future<void> _loadSavedCards() async {
    try {
      final cards = await _garageService.getCards();
      if (!mounted) return;
      setState(() {
        _savedCards = cards;
        _loadingCards = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingCards = false);
    }
  }

  final List<Map<String, dynamic>> _savedUpi = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: const CustomBackButton(),
        title: const Text(
          'Payment Methods',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Wallet Card
            Pressable(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const WalletScreen()));
              },
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: AppColors.claymorphicDecoration(borderRadius: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'OBPARK Wallet',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 14,
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '₹0.00',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.account_balance_wallet, color: AppColors.brandContrast),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            
            // Saved Cards
            const Text(
              'Saved Cards',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            if (_loadingCards)
              const Column(
                children: [
                  ObparkShimmerCard(height: 76),
                  SizedBox(height: 12),
                  ObparkShimmerCard(height: 76),
                ],
              )
            else if (_savedCards.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'No saved cards yet.',
                  style: TextStyle(fontFamily: 'HelveticaNeue', fontSize: 13, color: Colors.grey),
                ),
              )
            else
              ..._savedCards.map((card) => _buildMethodTile(
                    Icons.credit_card,
                    '${card.cardBrand}${card.isDefault ? ' • DEFAULT' : ''}',
                    '${card.maskedNumber} (Exp ${card.formattedExpiry})',
                    () async {
                      try {
                        await _garageService.deleteCard(card.id);
                        await _loadSavedCards();
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(content: Text(e.toString())),
                        );
                      }
                    },
                    onSetDefault: card.isDefault
                        ? null
                        : () async {
                            try {
                              await _garageService.setDefaultCard(card.id);
                              await _loadSavedCards();
                            } catch (e) {
                              if (!mounted) return;
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            }
                          },
                  )),
            _buildAddOption(Icons.add, 'Add Card', () async {
              final created = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddCardScreen()),
              );
              if (created != null) {
                await _loadSavedCards();
              }
            }),
            const SizedBox(height: 24),
            
            // UPI
            const Text(
              'UPI',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            if (_savedUpi.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'No UPI IDs added yet.',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
              )
            else
              ..._savedUpi.map((upi) => _buildMethodTile(upi['icon'], upi['type'], upi['id'], () {
                setState(() {
                  _savedUpi.remove(upi);
                });
              })),
            _buildAddOption(Icons.add, 'Add UPI', () {
              _showAddUpiDialog();
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onDelete, {
    VoidCallback? onSetDefault,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: AppColors.claymorphicDecoration(borderRadius: 20),
      child: Row(
        children: [
          Icon(icon, color: AppColors.brandContrast),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          if (onSetDefault != null)
            TextButton(
              onPressed: onSetDefault,
              child: const Text(
                'Default',
                style: TextStyle(fontSize: 11, color: AppColors.textPrimary),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: onDelete,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildAddOption(IconData icon, String title, VoidCallback onTap) {
    return Pressable(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: AppColors.claymorphicDecoration(borderRadius: 20),
        child: Row(
          children: [
            Icon(icon, color: AppColors.brandContrast),
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddUpiDialog() {
    final TextEditingController upiController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Add UPI ID', style: TextStyle(fontFamily: 'HelveticaNeue', color: AppColors.textPrimary, fontSize: 18)),
          content: TextField(
            controller: upiController,
            decoration: InputDecoration(
              hintText: 'e.g. name@bank',
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                if (upiController.text.isNotEmpty) {
                  setState(() {
                    _savedUpi.add({
                      'type': 'UPI',
                      'id': upiController.text,
                      'icon': Icons.account_balance_wallet,
                    });
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('UPI Added successfully!')));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.darkBackground,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Add', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    ).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 300), upiController.dispose);
    });
  }
}
