import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'PaymentMethodScreen.dart';

class CarServiceBookingDetailsScreen extends StatefulWidget {
  final String shopTitle;
  final List<Map<String, dynamic>> selectedServices;

  const CarServiceBookingDetailsScreen({
    super.key,
    required this.shopTitle,
    required this.selectedServices,
  });

  @override
  State<CarServiceBookingDetailsScreen> createState() => _CarServiceBookingDetailsScreenState();
}

class _CarServiceBookingDetailsScreenState extends State<CarServiceBookingDetailsScreen> {
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String _selectedVehicleName = 'Maruti Suzuki Dzire';
  String _selectedVehicleNumber = 'MH01AB1234';

  @override
  Widget build(BuildContext context) {
    int totalAmount = 0;
    for (var service in widget.selectedServices) {
      String priceString = service['price'].replaceAll('₹', '').replaceAll(',', '');
      totalAmount += int.tryParse(priceString) ?? 0;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00392F),
        elevation: 0,
        leading: const CustomBackButton(),
        systemOverlayStyle: SystemUiOverlayStyle.light,
        title: const Text(
          'Booking Details',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 18,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Background Header Card (Matches EvStationFinderScreen style, "biggest" size)
          Container(
            height: 180,
            decoration: const BoxDecoration(
              color: Color(0xFF00392F),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildShopSummaryCard(),
                      const SizedBox(height: 16),
                      _buildSelectedServicesSection(),
                      const SizedBox(height: 16),
                      _buildDateTimeSection(),
                      const SizedBox(height: 16),
                      _buildVehicleSection(),
                      const SizedBox(height: 16),
                      _buildTotalAmountSection(totalAmount),
                    ],
                  ),
                ),
              ),
              _buildBottomActionArea(totalAmount),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShopSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Icon(Icons.car_repair, size: 40, color: Colors.grey),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.shopTitle,
                  style: const TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00392F),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  '0.8 km • Marol, Mumbai',
                  style: TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 12,
                    color: Color(0xFF757575),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Open 24/7',
                  style: TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 12,
                    color: Color(0xFF757575),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  '20% OFF Applied',
                  style: TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00A95D),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedServicesSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Selected Services (${widget.selectedServices.length})',
                style: const TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00392F),
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  'Edit',
                  style: TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00A95D),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...widget.selectedServices.map((service) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    service['title'],
                    style: const TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 14,
                      color: Color(0xFF424242),
                    ),
                  ),
                  Text(
                    service['price'],
                    style: const TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF424242),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDateTimeSection() {
    String dateStr = _selectedDate != null 
        ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}' 
        : 'Tomorrow, 12 May 2025';
    String timeStr = _selectedTime != null
        ? _selectedTime!.format(context)
        : '10:00 AM - 12:00 PM';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Date & Time',
            style: TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00392F),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () async {
              DateTime? pickedDate = await showDatePicker(
                context: context,
                initialDate: DateTime.now().add(const Duration(days: 1)),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (pickedDate != null) {
                TimeOfDay? pickedTime = await showTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 10, minute: 0),
                );
                if (pickedTime != null) {
                  setState(() {
                    _selectedDate = pickedDate;
                    _selectedTime = pickedTime;
                  });
                }
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateStr,
                      style: const TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 14,
                        color: Color(0xFF424242),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeStr,
                      style: const TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 14,
                        color: Color(0xFF424242),
                      ),
                    ),
                  ],
                ),
                const Icon(Icons.calendar_today_outlined, color: Color(0xFF00392F), size: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Vehicle',
            style: TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00392F),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedVehicleName,
                    style: const TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 14,
                      color: Color(0xFF424242),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _selectedVehicleNumber,
                    style: const TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 14,
                      color: Color(0xFF757575),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  _showVehicleSelectionSheet();
                },
                child: const Text(
                  'Change',
                  style: TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00A95D),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showVehicleSelectionSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Vehicle',
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00392F),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Maruti Suzuki Dzire', style: TextStyle(fontFamily: 'Microgramma')),
                subtitle: const Text('MH01AB1234', style: TextStyle(fontFamily: 'Microgramma')),
                onTap: () {
                  setState(() {
                    _selectedVehicleName = 'Maruti Suzuki Dzire';
                    _selectedVehicleNumber = 'MH01AB1234';
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Hyundai i20', style: TextStyle(fontFamily: 'Microgramma')),
                subtitle: const Text('MH02CD5678', style: TextStyle(fontFamily: 'Microgramma')),
                onTap: () {
                  setState(() {
                    _selectedVehicleName = 'Hyundai i20';
                    _selectedVehicleNumber = 'MH02CD5678';
                  });
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTotalAmountSection(int totalAmount) {
    // Basic formatting for dummy total
    String formattedTotal = '₹${totalAmount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Amount',
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00392F),
                ),
              ),
              Text(
                formattedTotal,
                style: const TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00392F),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'You saved ₹480',
            style: TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00A95D),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionArea(int totalAmount) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              spreadRadius: 1,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PaymentMethodScreen(
                      totalAmount: totalAmount,
                      shopTitle: widget.shopTitle,
                      selectedServices: widget.selectedServices,
                    ),
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text(
                    'Proceed to Payment',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline, size: 16, color: Color(0xFF006B56)),
                SizedBox(width: 8),
                Text(
                  'Secure Booking',
                  style: TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF006B56),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(color: Colors.grey.shade200, height: 1);
  }
}
