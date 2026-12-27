import 'package:flutter/material.dart';
import 'BookingDurationScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:ob_park/widgets/pressable.dart';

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
  final String parkingName;
  final int ratePerHour;

  const ParkingLotScreen({
    super.key,
    this.parkingName = 'Phoenix Marketcity',
    this.ratePerHour = 50,
  });

  @override
  State<ParkingLotScreen> createState() => _ParkingLotScreenState();
}

class _ParkingLotScreenState extends State<ParkingLotScreen> {
  final GlobalKey _floorBtnKey = GlobalKey();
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
    Widget themedPicker(BuildContext ctx, Widget? child) {
      return Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.textPrimary,
            onPrimary: Colors.white,
            secondary: AppColors.brandPrimary,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      );
    }

    final TimeOfDay? startTime = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
      helpText: 'Select Start Time',
      builder: themedPicker,
    );
    if (startTime == null) return;

    if (!context.mounted) return;

    final TimeOfDay? endTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: (startTime.hour + 4) % 24, minute: startTime.minute),
      helpText: 'Select End Time',
      builder: themedPicker,
    );
    if (endTime == null) return;

    setState(() {
      final String startStr = '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
      final String endStr = '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';
      _selectedTimeRange = '$startStr - $endStr';
    });
  }

  void _showFloorDropdown() {
    showAnchoredGlassMenu(
      context: context,
      anchorKey: _floorBtnKey,
      minWidth: 190,
      maxHeight: 260,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Text(
                  'Select Floor',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              ..._floors.map((floor) {
                final isSelected = _selectedFloor == floor;
                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    setState(() {
                      _selectedFloor = floor;
                      _selectedSpot = null;
                    });
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.brandPrimary.withValues(alpha: 0.25)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            floor,
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 13.5,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle,
                            size: 16,
                            color: AppColors.brandContrast,
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final layout = _currentLayout;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: const CustomBackButton(),
        title: Column(
          children: [
            const Text(
              'Parking Lot',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              widget.parkingName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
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
                  child: Pressable(
                    onTap: _showFloorDropdown,
                    child: Container(
                      key: _floorBtnKey,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      decoration: AppColors.neumorphicDecoration(borderRadius: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _selectedFloor,
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.brandContrast,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Pressable(
                    onTap: () => _selectTimeRange(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      decoration: AppColors.neumorphicDecoration(borderRadius: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              _selectedTimeRange,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.access_time_filled,
                            size: 16,
                            color: AppColors.brandContrast,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Compact Bay Status Legend
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem(
                  color: Colors.white,
                  borderColor: AppColors.border,
                  label: 'Available',
                ),
                const SizedBox(width: 18),
                _buildLegendItem(
                  color: AppColors.brandPrimary,
                  borderColor: AppColors.brandContrast,
                  label: 'Selected',
                ),
                const SizedBox(width: 18),
                _buildLegendItem(
                  color: const Color(0xFFD5DEDB),
                  borderColor: AppColors.textSecondary,
                  label: 'Occupied',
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
                      children: List.generate(
                        layout.leftBlock.length,
                        (i) => Expanded(
                          child: _buildLeftPair(
                            id: layout.leftBlock[i],
                            carAsset: 'assets/images/Car1-3.png',
                          ),
                        ),
                      ),
                    ),
                  ),

                  // CENTER LEFT: car col + label col (mirrored)
                  Expanded(
                    child: Column(
                      children: List.generate(
                        layout.centerLeft.length,
                        (i) => Expanded(
                          child: _buildRightPair(
                            id: layout.centerLeft[i],
                            carAsset: 'assets/images/Car2-4.png',
                          ),
                        ),
                      ),
                    ),
                  ),

                  // GAP: the driving lane
                  const SizedBox(width: 16),

                  // CENTER RIGHT: label col + car col
                  Expanded(
                    child: Column(
                      children: List.generate(
                        layout.rightBlock.length,
                        (i) => Expanded(
                          child: _buildLeftPair(
                            id: layout.rightBlock[i],
                            carAsset: 'assets/images/Car1-3.png',
                          ),
                        ),
                      ),
                    ),
                  ),

                  // FAR RIGHT: car col + label col (mirrored)
                  Expanded(
                    child: Column(
                      children: List.generate(
                        layout.farRight.length,
                        (i) => Expanded(
                          child: _buildRightPair(
                            id: layout.farRight[i],
                            carAsset: 'assets/images/Car2-4.png',
                          ),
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
    const double angle = -0.7;

    return CustomPaint(
      painter: SlotBorderPainter(isLeft: true),
      child: SizedBox(
        width: double.infinity,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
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
      ),
    );
  }

  // Right pair: [Car | Label/Selected] (mirrored) — label tilted right, dashed slot border
  Widget _buildRightPair({required String? id, required String carAsset}) {
    final bool isEmpty = id != null;
    final bool isSelected = id != null && _selectedSpot == id;
    const double angle = 0.7;

    return CustomPaint(
      painter: SlotBorderPainter(isLeft: false),
      child: SizedBox(
        width: double.infinity,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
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
      ),
    );
  }

  Widget _buildCarImage(String asset) {
    return SizedBox(
      width: 55,
      height: 75,
      child: Image.asset(
        asset,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildLabel(String id, bool isSelected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      constraints: const BoxConstraints(minWidth: 46),
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: isSelected
          ? AppColors.skeuomorphicCtaDecoration(borderRadius: 10)
          : AppColors.neumorphicDecoration(borderRadius: 10),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSelected) ...[
              const Icon(Icons.check_circle, color: AppColors.brandContrast, size: 11),
              const SizedBox(width: 3),
            ],
            Text(
              id,
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: isSelected
                    ? AppColors.brandContrast
                    : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem({
    required Color color,
    required Color borderColor,
    required String label,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: borderColor, width: 1),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.9), width: 1.4),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedSpot != null
                      ? 'Selected Spot $_selectedSpot'
                      : 'Select an Available Spot',
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _selectedSpot != null ? '₹${widget.ratePerHour}' : '₹0',
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 3),
                      child: Text(
                        ' / hour',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Pressable(
              enabled: _selectedSpot != null,
              onTap: _selectedSpot != null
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
                            parkingName: widget.parkingName,
                            ratePerHour: widget.ratePerHour,
                          ),
                        ),
                      );
                    }
                  : null,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                decoration: _selectedSpot != null
                    ? AppColors.skeuomorphicCtaDecoration(borderRadius: 10)
                    : BoxDecoration(
                        color: const Color(0xFFE3E8E6),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                child: Text(
                  'Book Slot',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _selectedSpot != null
                        ? AppColors.brandContrast
                        : AppColors.textSecondary,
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
      ..color = AppColors.border.withValues(alpha: 0.45)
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
