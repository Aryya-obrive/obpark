import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';

class BookingFilterScreen extends StatefulWidget {
  const BookingFilterScreen({super.key});

  @override
  State<BookingFilterScreen> createState() => _BookingFilterScreenState();
}

class _BookingFilterScreenState extends State<BookingFilterScreen> {
  double _priceRange = 50;
  String _selectedReview = '4.5 and Above';
  String _selectedSortBy = 'All';
  String? _selectedLocation;
  
  final List<String> _indianCities = [
    'Ahmedabad',
    'Bengaluru',
    'Chennai',
    'Delhi',
    'Hyderabad',
    'Jaipur',
    'Kolkata',
    'Lucknow',
    'Mumbai',
    'Pune',
    'Surat',
  ];
  List<String> _selectedFacilities = ['All'];

  final List<String> _sortByOptions = ['All', 'Slot Availble', 'Lower price', 'Account'];
  final List<String> _facilitiesOptions = ['All', 'CCTV', 'Elevator', 'Guarded'];

  void _resetFilters() {
    setState(() {
      _priceRange = 50;
      _selectedReview = '4.5 and Above';
      _selectedSortBy = 'All';
      _selectedFacilities = ['All'];
      _selectedLocation = null;
    });
  }

  void _applyFilters() {
    Navigator.pop(context);
  }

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
          'Filter',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF00392F),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Location'),
                  const SizedBox(height: 10),
                  _buildLocationDropdown(),
                  
                  const SizedBox(height: 24),
                  _buildSectionTitle('Price Range (Hourly)'),
                  const SizedBox(height: 16),
                  _buildPriceSlider(),
                  
                  const SizedBox(height: 24),
                  _buildSectionTitle('Reviews'),
                  const SizedBox(height: 16),
                  _buildReviews(),
                  
                  const SizedBox(height: 24),
                  _buildSectionTitle('Sortby'),
                  const SizedBox(height: 12),
                  _buildChoiceChips(_sortByOptions, _selectedSortBy, (val) {
                    setState(() => _selectedSortBy = val);
                  }),
                  
                  const SizedBox(height: 24),
                  _buildSectionTitle('Facilities'),
                  const SizedBox(height: 12),
                  _buildChoiceChipsList(_facilitiesOptions, _selectedFacilities, (val) {
                    setState(() {
                      if (_selectedFacilities.contains(val)) {
                        if (_selectedFacilities.length > 1) {
                          _selectedFacilities.remove(val);
                        }
                      } else {
                        if (val == 'All') {
                          _selectedFacilities = ['All'];
                        } else {
                          _selectedFacilities.remove('All');
                          _selectedFacilities.add(val);
                        }
                      }
                    });
                  }),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          _buildBottomButtons(),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Microgramma',
        fontSize: 16,
        color: Color(0xFF00392F),
      ),
    );
  }

  Widget _buildLocationDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9FDFB),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonFormField<String>(
        value: _selectedLocation,
        hint: const Text(
          'Location',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 14,
            color: Color(0xFF757575),
          ),
        ),
        icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFFA2A2A2)),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.transparent,
        ),
        dropdownColor: Colors.white,
        items: _indianCities.map((String city) {
          return DropdownMenuItem<String>(
            value: city,
            child: Text(
              city,
              style: const TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 14,
                color: Color(0xFF00392F),
              ),
            ),
          );
        }).toList(),
        onChanged: (String? newValue) {
          setState(() {
            _selectedLocation = newValue;
          });
        },
      ),
    );
  }

  Widget _buildPriceSlider() {
    return Column(
      children: [
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 6,
            activeTrackColor: const Color(0xFF00392F),
            inactiveTrackColor: const Color(0xFFE0E0E0),
            thumbColor: const Color(0xFF00392F),
            overlayColor: const Color(0xFF00392F).withValues(alpha: 0.1),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
          ),
          child: Slider(
            value: _priceRange,
            min: 20,
            max: 60,
            divisions: 4,
            onChanged: (value) {
              setState(() {
                _priceRange = value;
              });
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildPriceLabel(20),
            _buildPriceLabel(30),
            _buildPriceLabel(40),
            _buildPriceLabel(50),
            _buildPriceLabel(60),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceLabel(int value) {
    final isSelected = value == _priceRange.toInt();
    return Text(
      '\$$value',
      style: TextStyle(
        fontFamily: 'Microgramma',
        fontSize: 14,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        color: isSelected ? const Color(0xFF00392F) : const Color(0xFFBDBDBD),
      ),
    );
  }

  Widget _buildReviews() {
    final reviews = [
      {'label': '4.5 and Above', 'stars': 4.5},
      {'label': '4.0 - 4.5', 'stars': 4.0},
      {'label': '3.5 - 4.0', 'stars': 3.5},
      {'label': '3.0 - 3.5', 'stars': 3.0},
      {'label': '2.5 - 3.0', 'stars': 2.5},
    ];

    return Column(
      children: reviews.map((review) {
        final double stars = review['stars'] as double;
        final String label = review['label'] as String;
        final bool isSelected = _selectedReview == label;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selectedReview = label;
              });
            },
            child: Row(
              children: [
                Row(
                  children: List.generate(5, (index) {
                    if (index < stars.floor()) {
                      return const Icon(Icons.star, color: Color(0xFFFFD700), size: 20);
                    } else if (index == stars.floor() && stars - stars.floor() > 0) {
                      return const Icon(Icons.star_half, color: Color(0xFFFFD700), size: 20);
                    } else {
                      return const Icon(Icons.star_border, color: Color(0xFFFFD700), size: 20);
                    }
                  }),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 14,
                      color: Color(0xFF424242),
                    ),
                  ),
                ),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? const Color(0xFF00392F) : const Color(0xFF00392F),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: isSelected
                      ? Center(
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF00392F),
                            ),
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildChoiceChips(List<String> options, String selectedValue, Function(String) onSelect) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: options.map((option) {
        final isSelected = selectedValue == option;
        return GestureDetector(
          onTap: () => onSelect(option),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF00392F) : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? const Color(0xFF00392F) : const Color(0xFFE0E0E0),
              ),
            ),
            child: Text(
              option,
              style: TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 12,
                color: isSelected ? Colors.white : const Color(0xFFBDBDBD),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildChoiceChipsList(List<String> options, List<String> selectedValues, Function(String) onSelect) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: options.map((option) {
        final isSelected = selectedValues.contains(option);
        return GestureDetector(
          onTap: () => onSelect(option),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF00392F) : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? const Color(0xFF00392F) : const Color(0xFFE0E0E0),
              ),
            ),
            child: Text(
              option,
              style: TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 12,
                color: isSelected ? Colors.white : const Color(0xFFBDBDBD),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBottomButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: _resetFilters,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Center(
                    child: Text(
                      'Reset Filter',
                      style: TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 16,
                        color: Color(0xFF757575),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: GestureDetector(
                onTap: _applyFilters,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00392F),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Center(
                    child: Text(
                      'Apply',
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
            ),
          ],
        ),
      ),
    );
  }
}
