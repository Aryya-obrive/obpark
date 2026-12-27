import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.length < oldValue.text.length) {
      var oldText = oldValue.text;
      var newText = newValue.text;
      if (oldText.endsWith(' ') && newText.length == oldText.length - 1) {
        newText = newText.substring(0, newText.length - 1);
      }
      var digits = newText.replaceAll(RegExp(r'\D'), '');
      if (digits.length > 12) digits = digits.substring(0, 12);
      var buffer = StringBuffer();
      for (int i = 0; i < digits.length; i++) {
        buffer.write(digits[i]);
        var nonZeroIndex = i + 1;
        if (nonZeroIndex % 4 == 0 && nonZeroIndex != digits.length) {
          buffer.write(' ');
        }
      }
      var string = buffer.toString();
      return newValue.copyWith(
        text: string,
        selection: TextSelection.collapsed(offset: string.length),
      );
    }

    var text = newValue.text;
    text = text.replaceAll(RegExp(r'\D'), '');
    if (text.length > 12) {
      text = text.substring(0, 12);
    }
    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      var nonZeroIndex = i + 1;
      if (nonZeroIndex % 4 == 0 && nonZeroIndex != text.length) {
        buffer.write(' ');
      }
    }
    var string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}

class CardExpiryInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.length < oldValue.text.length) {
      var oldText = oldValue.text;
      var newText = newValue.text;
      if (oldText.endsWith('/') && newText.length == oldText.length - 1) {
        newText = newText.substring(0, newText.length - 1);
      }
      var digits = newText.replaceAll(RegExp(r'\D'), '');
      if (digits.length > 4) digits = digits.substring(0, 4);
      var buffer = StringBuffer();
      for (int i = 0; i < digits.length; i++) {
        buffer.write(digits[i]);
        var nonZeroIndex = i + 1;
        if (nonZeroIndex == 2 && nonZeroIndex != digits.length) {
          buffer.write('/');
        }
      }
      var string = buffer.toString();
      return newValue.copyWith(
        text: string,
        selection: TextSelection.collapsed(offset: string.length),
      );
    }

    var text = newValue.text;
    text = text.replaceAll(RegExp(r'\D'), '');
    if (text.length > 4) {
      text = text.substring(0, 4);
    }
    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      var nonZeroIndex = i + 1;
      if (nonZeroIndex == 2 && nonZeroIndex != text.length) {
        buffer.write('/');
      }
    }
    var string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}

class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  String _cardHolderName = '';
  String _cardNumber = '';
  String _expiryDate = '';
  String _cvv = '';
  bool _saveCard = false;
  String _cardType = 'CREDIT';

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _numberController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.addListener(() {
      setState(() => _cardHolderName = _nameController.text);
    });
    _numberController.addListener(() {
      setState(() => _cardNumber = _numberController.text);
    });
    _expiryController.addListener(() {
      setState(() => _expiryDate = _expiryController.text);
    });
    _cvvController.addListener(() {
      setState(() => _cvv = _cvvController.text);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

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
          'Add Card',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF000000),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCardPreview(),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('Credit Card', style: TextStyle(fontFamily: 'HelveticaNeue', fontSize: 14)),
                      value: 'CREDIT',
                      groupValue: _cardType,
                      activeColor: AppColors.brandContrast,
                      contentPadding: EdgeInsets.zero,
                      onChanged: (value) {
                        setState(() => _cardType = value!);
                      },
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('Debit Card', style: TextStyle(fontFamily: 'HelveticaNeue', fontSize: 14)),
                      value: 'DEBIT',
                      groupValue: _cardType,
                      activeColor: AppColors.brandContrast,
                      contentPadding: EdgeInsets.zero,
                      onChanged: (value) {
                        setState(() => _cardType = value!);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildLabel('Card Holder Name'),
              const SizedBox(height: 8),
              _buildTextField(_nameController, 'Cardholder Name', false),
              const SizedBox(height: 16),
              _buildLabel('Card Number'),
              const SizedBox(height: 8),
              _buildTextField(
                _numberController,
                '4718 5689 1853',
                false,
                keyboardType: TextInputType.number,
                inputFormatters: [CardNumberInputFormatter()],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Expiry Date'),
                        const SizedBox(height: 8),
                        _buildTextField(
                          _expiryController,
                          '12/26',
                          false,
                          keyboardType: TextInputType.number,
                          inputFormatters: [CardExpiryInputFormatter()],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('CVV'),
                        const SizedBox(height: 8),
                        _buildTextField(
                          _cvvController,
                          '587',
                          true,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _saveCard,
                      onChanged: (value) {
                        setState(() {
                          _saveCard = value ?? false;
                        });
                      },
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      activeColor: AppColors.brandContrast,
                      side: BorderSide(color: Colors.grey.shade400),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Save Card',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final digits = _cardNumber.replaceAll(RegExp(r'\D'), '');
                    final holder = _cardHolderName.trim();
                    final expiryParts = _expiryDate.split('/');
                    if (digits.length < 4 ||
                        holder.isEmpty ||
                        expiryParts.length != 2) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Please fill in valid card details')),
                      );
                      return;
                    }

                    final expMonth = int.tryParse(expiryParts[0].trim()) ?? 0;
                    final expYearShort =
                        int.tryParse(expiryParts[1].trim()) ?? 0;
                    final expYear =
                        expYearShort < 100 ? 2000 + expYearShort : expYearShort;
                    if (expMonth < 1 || expMonth > 12 || expYear < 2024) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Invalid expiry date')),
                      );
                      return;
                    }

                    final last4 = digits.substring(digits.length - 4);
                    final brand = digits.startsWith('4')
                        ? 'VISA'
                        : (digits.startsWith('6') ? 'RUPAY' : 'MASTERCARD');

                    try {
                      final saved = await CustomerGarageService().addCard(
                        cardholderName: holder,
                        cardBrand: brand,
                        cardLast4: last4,
                        expiryMonth: expMonth,
                        expiryYear: expYear,
                        isDefault: _saveCard,
                      );
                      if (!mounted) return;
                      Navigator.pop(this.context, saved);
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                            content: Text('Card added successfully!')),
                      );
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(
                          content: Text(e.toString()),
                          backgroundColor: Colors.red.shade700,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkBackground,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: const Text(
                    'Add Card',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'HelveticaNeue',
        fontSize: 14,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint,
    bool isObscure, {
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      obscureText: isObscure,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontFamily: 'HelveticaNeue',
          color: Colors.grey.shade400,
          fontSize: 14,
        ),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      style: const TextStyle(
        fontFamily: 'HelveticaNeue',
        fontSize: 14,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildCardPreview() {
    return Container(
      width: double.infinity,
      height: 200,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF0D3269), Color(0xFF67325F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.account_balance, color: Colors.white, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'FYI BANK',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Text(
                _cardType,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _cardNumber.isEmpty ? '0000 0000 0000' : _cardNumber,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.wifi, color: Colors.white, size: 24),
            ],
          ),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('VALID', style: TextStyle(fontSize: 6, color: Colors.white)),
                  Text('THRU', style: TextStyle(fontSize: 6, color: Colors.white)),
                ],
              ),
              const SizedBox(width: 4),
              Text(
                _expiryDate.isEmpty ? 'MM/YY' : _expiryDate,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 32),
              Text(
                _cvv.isEmpty ? 'CVV' : _cvv,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _cardHolderName.isEmpty ? 'Card Holder' : _cardHolderName.toUpperCase(),
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              // Mastercard Logo simulation
              SizedBox(
                width: 40,
                height: 25,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      child: Container(
                        width: 25,
                        height: 25,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      child: Container(
                        width: 25,
                        height: 25,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.yellow.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
