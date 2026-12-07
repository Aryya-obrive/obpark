import 'package:flutter/material.dart';
import 'BookingDurationScreen.dart';

class FloorLayout {
  final List<String?> leftBlock;
  final List<String?> centerLeft;
  final List<String?> rightBlock;
  final List<String?> farRight;

  const FloorLayout({
    required this.leftBlock,
    required this.centerLeft,
    required this.rightBlock,
    required this.farRight,
  });
}

class ParkingLotScreen extends StatefulWidget {
  const ParkingLotScreen({super.key});

  @override
  State<ParkingLotScreen> createState() => _ParkingLotScreenState();
}

class _ParkingLotScreenState extends State<ParkingLotScreen> {
  String _selectedFloor = 'Ground';
  final List<String> _floors = [
    'Ground',
    '1st Floor',
    '2nd Floor',
    '3rd Floor'
  ];
  String? _selectedSpot;
  String _selectedTimeRange = '10:00 - 14:00';

  // Distinct parking layouts for each floor
  final Map<String, FloorLayout> _floorLayouts = {
    'Ground': const FloorLayout(
      leftBlock: ['G1', null, null, 'G4', null, 'G6'],
      centerLeft: [null, 'G8', null, null, 'G11', null],
      rightBlock: [null, 'G14', 'G15', null, null, 'G18'],
      farRight: ['G20', null, null, 'G23', 'G24', null],
    ),
    '1st Floor': const FloorLayout(
      leftBlock: [null, 'B2', 'B3', null, 'B5', null],
      centerLeft: ['B7', null, null, 'B10', null, 'B12'],
      rightBlock: ['B14', null, 'B16', 'B17', null, null],
      farRight: [null, null, 'B21', null, 'B23', 'B24'],
    ),
    '2nd Floor': const FloorLayout(
      leftBlock: ['A1', null, null, null, 'A5', 'A6'],
      centerLeft: [null, null, null, null, 'A12', 'A13'],
      rightBlock: ['A15', 'A16', null, 'A18', 'A25', 'A26'],
      farRight: [null, null, null, null, null, null],
    ),
    '3rd Floor': const FloorLayout(
      leftBlock: ['C1', 'C2', null, null, 'C5', null],
      centerLeft: [null, 'C8', 'C9', null, null, 'C12'],
      rightBlock: [null, null, 'C15', 'C16', 'C17', null],
      farRight: ['C19', null, null, 'C22', null, 'C24'],
    ),
  };

  FloorLayout get _currentLayout => _floorLayouts[_selectedFloor] ?? _floorLayouts['Ground']!;

  Future<void> _selectTimeRange(BuildContext context) async {
    final TimeOfDay? startTime = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
      helpText: 'Select Start Time',
    );
    if (startTime == null) return;

    if (!context.mounted) return;

    final TimeOfDay? endTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: startTime.hour + 4, minute: startTime.minute),
      helpText: 'Select End Time',
    );
    if (endTime == null) return;

    setState(() {
      final String startStr = '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
      final String endStr = '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';
      _selectedTimeRange = '$startStr - $endStr';
    });
  }

  @override
  Widget build(BuildContext context) {
    final layout = _currentLayout;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: const Text(
          'Parking Lot',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: Color(0xFF074139),
          ),
        ),
      ),
      body: Column(
        children: [
          // Floor & Time Filters
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedFloor,
                        icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                        isExpanded: true,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          color: Color(0xFF333333),
                        ),
                        items: _floors.map((String floor) {
                          return DropdownMenuItem<String>(
                            value: floor,
                            child: Text(floor),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedFloor = value;
                              _selectedSpot = null; // Reset spot selection on floor change
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectTimeRange(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _selectedTimeRange,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              color: Color(0xFF333333),
                            ),
                          ),
                          const Icon(Icons.access_time_filled, size: 16, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Parking Grid (Up arrow removed)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
              child: Row(
                children: [
                  // LEFT BLOCK: label col + car col
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        layout.leftBlock.length,
                        (i) => _buildLeftPair(
                          id: layout.leftBlock[i],
                          carAsset: 'assets/images/Car1-3.png',
                        ),
                      ),
                    ),
                  ),

                  // CENTER LEFT: car col + label col (mirrored)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        layout.centerLeft.length,
                        (i) => _buildRightPair(
                          id: layout.centerLeft[i],
                          carAsset: 'assets/images/Car2-4.png',
                        ),
                      ),
                    ),
                  ),

                  // GAP: the driving lane
                  const SizedBox(width: 16),

                  // CENTER RIGHT: label col + car col
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        layout.rightBlock.length,
                        (i) => _buildLeftPair(
                          id: layout.rightBlock[i],
                          carAsset: 'assets/images/Car1-3.png',
                        ),
                      ),
                    ),
                  ),

                  // FAR RIGHT: car col + label col (mirrored)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        layout.farRight.length,
                        (i) => _buildRightPair(
                          id: layout.farRight[i],
                          carAsset: 'assets/images/Car2-4.png',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  // Left pair: [Label/Selected | Car] — label tilted left, dashed slot border
  Widget _buildLeftPair({required String? id, required String carAsset}) {
    final bool isEmpty = id != null;
    final bool isSelected = id != null && _selectedSpot == id;
    const double angle = -0.7; // tilt left ~40°

    return CustomPaint(
      painter: SlotBorderPainter(isLeft: true),
      child: SizedBox(
        height: 85,
        width: double.infinity,
        child: Center(
          child: isEmpty
              ? GestureDetector(
                  onTap: () => setState(() => _selectedSpot = id),
                  child: Transform.rotate(
                    angle: angle,
                    child: _buildLabel(id, isSelected),
                  ),
                )
              : _buildCarImage(carAsset),
        ),
      ),
    );
  }

  // Right pair: [Car | Label/Selected] (mirrored) — label tilted right, dashed slot border
  Widget _buildRightPair({required String? id, required String carAsset}) {
    final bool isEmpty = id != null;
    final bool isSelected = id != null && _selectedSpot == id;
    const double angle = 0.7; // tilt right ~40°

    return CustomPaint(
      painter: SlotBorderPainter(isLeft: false),
      child: SizedBox(
        height: 85,
        width: double.infinity,
        child: Center(
          child: isEmpty
              ? GestureDetector(
                  onTap: () => setState(() => _selectedSpot = id),
                  child: Transform.rotate(
                    angle: angle,
                    child: _buildLabel(id, isSelected),
                  ),
                )
              : _buildCarImage(carAsset),
        ),
      ),
    );
  }

  Widget _buildLabel(String id, bool isSelected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      constraints: const BoxConstraints(minWidth: 44),
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 7),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF074139) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSelected) ...[
              const Icon(Icons.check_circle, color: Colors.white, size: 10),
              const SizedBox(width: 3),
            ],
            Text(
              id,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarImage(String asset) {
    return SizedBox(
      width: 55,
      height: 75,
      child: Image.asset(
        asset,
        fit: BoxFit.contain, // show full car, no cropping
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Price',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _selectedSpot != null ? '₹50' : '₹0',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF074139),
                      ),
                    ),
                    const Text(
                      ' / 4 hours',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF074139),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Container(
              decoration: BoxDecoration(
                gradient: _selectedSpot != null
                    ? const LinearGradient(
                        colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      )
                    : null,
                color: _selectedSpot == null ? Colors.grey.shade300 : null,
                borderRadius: BorderRadius.circular(24),
              ),
              child: ElevatedButton(
                onPressed: _selectedSpot != null
                    ? () {
                        final now = DateTime.now();
                        final months = [
                          'Jan',
                          'Feb',
                          'Mar',
                          'Apr',
                          'May',
                          'Jun',
                          'Jul',
                          'Aug',
                          'Sep',
                          'Oct',
                          'Nov',
                          'Dec'
                        ];
                        final dateStr =
                            '${now.day}, ${months[now.month - 1]} ${now.year}';

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BookingDurationScreen(
                              selectedSpot: _selectedSpot ?? 'G1',
                              floorLocation: _selectedFloor,
                              startTime: _selectedTimeRange,
                              currentDate: dateStr,
                            ),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 14,
                  ),
                ),
                child: const Text(
                  'Book Slot',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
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

// Custom painter for parking slot dashed lines
class SlotBorderPainter extends CustomPainter {
  final bool isLeft;

  SlotBorderPainter({required this.isLeft});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const double dashWidth = 4.0;
    const double dashSpace = 4.0;

    // Top horizontal dashed line
    double startX = 0;
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + dashWidth, 0),
        paint,
      );
      startX += dashWidth + dashSpace;
    }

    // Bottom horizontal dashed line
    startX = 0;
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, size.height),
        Offset(startX + dashWidth, size.height),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
