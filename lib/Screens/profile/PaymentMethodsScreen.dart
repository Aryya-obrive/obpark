import 'package:flutter/material.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'WalletScreen.dart';
import 'AddCardScreen.dart';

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

  final List<Map<String, dynamic>> _savedUpi = [
    {
      'type': 'Google Pay',
      'id': 'esther.howard@okicici',
      'icon': Icons.account_balance_wallet,
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: const CustomBackButton(),
        title: const Text(
          'Payment Methods',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF00392F),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Wallet Card
            GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const WalletScreen()));
              },
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green.shade100),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'OBPARK Wallet',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            color: Color(0xFF00392F),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '₹120.00',
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00392F),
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
                      child: const Icon(Icons.account_balance_wallet, color: Color(0xFF00392F)),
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
                fontFamily: 'Microgramma',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00392F),
              ),
            ),
            const SizedBox(height: 16),
            if (_loadingCards)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_savedCards.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'No saved cards yet.',
                  style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: Colors.grey),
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
                fontFamily: 'Microgramma',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00392F),
              ),
            ),
            const SizedBox(height: 16),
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
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FDFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF00392F)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF00392F),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Inter',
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
                style: TextStyle(fontSize: 11, color: Color(0xFF00392F)),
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF00392F).withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF00392F)),
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF00392F),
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
          title: const Text('Add UPI ID', style: TextStyle(fontFamily: 'Microgramma', color: Color(0xFF00392F), fontSize: 18)),
          content: TextField(
            controller: upiController,
            decoration: InputDecoration(
              hintText: 'e.g. name@bank',
              filled: true,
              fillColor: const Color(0xFFF9FDFB),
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
                backgroundColor: const Color(0xFF00392F),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Add', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
