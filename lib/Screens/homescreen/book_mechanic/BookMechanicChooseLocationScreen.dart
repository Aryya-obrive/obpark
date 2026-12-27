import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'package:ob_park/data/services/mechanic_service.dart';
import 'package:ob_park/data/services/media_upload_service.dart';
import 'package:ob_park/services/google_maps_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import 'BookMechanicSelectDateTimeScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/pressable.dart';

class BookMechanicChooseLocationScreen extends StatefulWidget {
  final String serviceTitle;
  final String registrationNumber;
  final String vehicleName;
  final String kmDriven;
  final String? initialAddress;
  final double? initialLat;
  final double? initialLng;

  const BookMechanicChooseLocationScreen({
    super.key,
    this.serviceTitle = 'Mechanic Service',
    this.registrationNumber = '',
    this.vehicleName = 'My Vehicle',
    this.kmDriven = '',
    this.initialAddress,
    this.initialLat,
    this.initialLng,
  });

  @override
  State<BookMechanicChooseLocationScreen> createState() =>
      _BookMechanicChooseLocationScreenState();
}

class _BookMechanicChooseLocationScreenState
    extends State<BookMechanicChooseLocationScreen> {
  GoogleMapController? _mapController;
  late final GoogleMapsService _mapsService;
  final CustomerGarageService _garageService = CustomerGarageService();

  static const LatLng _defaultLocation = LatLng(20.5937, 78.9629);
  LatLng _selectedLatLng = _defaultLocation;
  bool _hasResolvedLocation = false;
  MechanicIssueSymptom _selectedSymptom = MechanicIssueSymptom.notSure;

  String _locationType = 'Home'; // 'Home', 'Office', 'Other'
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _instructionsController = TextEditingController();

  bool _isEditingAddress = false;
  bool _showInstructionsField = false;
  bool _isUploadingPhoto = false;
  final List<String> _problemMediaUrls = [];
  List<PlacePrediction> _predictions = [];
  bool _isSearchingPlaces = false;
  String? _sessionToken;
  Timer? _debounce;
  List<CustomerAddressDto> _savedAddresses = [];

  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  static const Color primaryDark = AppColors.textPrimary;

  @override
  void initState() {
    super.initState();
    final envKey = dotenv.isInitialized
        ? (dotenv.maybeGet('MAPS_API_KEY')?.trim() ?? '')
        : '';
    final apiKey = envKey.isNotEmpty
        ? envKey
        : const String.fromEnvironment('MAPS_API_KEY');
    _mapsService = GoogleMapsService(apiKey);
    final hasPrefilledLocation =
        (widget.initialAddress?.trim().isNotEmpty ?? false) ||
        (widget.initialLat != null && widget.initialLng != null);

    if (hasPrefilledLocation) {
      if (widget.initialAddress != null &&
          widget.initialAddress!.trim().isNotEmpty) {
        _addressController.text = widget.initialAddress!.trim();
      }
      if (widget.initialLat != null && widget.initialLng != null) {
        _selectedLatLng = LatLng(widget.initialLat!, widget.initialLng!);
        _hasResolvedLocation = true;
      }
      _locationType = 'Other';
      _setupInitialMapElements(_selectedLatLng);
      _loadSavedAddresses();
    } else {
      _setupInitialMapElements(_defaultLocation);
      _loadSavedAddresses();
      _useCurrentLocation();
    }
  }

  Future<void> _loadSavedAddresses() async {
    try {
      final list = await _garageService.getAddresses();
      if (!mounted) return;
      setState(() => _savedAddresses = list);
    } catch (_) {}
  }

  void _setupInitialMapElements(LatLng target) {
    _selectedLatLng = target;

    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId('user_location'),
          position: target,
          infoWindow: const InfoWindow(title: 'Service Location'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      };
      _polylines = {};
    });
  }

  Future<void> _useCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please turn on GPS / Location Services or search your service address.'),
            ),
          );
        }
        return;
      }

      PermissionStatus status = await Permission.location.status;
      if (status.isDenied) {
        status = await Permission.location.request();
      }
      if (status.isGranted) {
        Position? position;
        try {
          position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 10),
            ),
          );
        } catch (_) {
          position = await Geolocator.getLastKnownPosition();
        }
        if (position == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Could not fetch GPS fix yet. Please search and select your address.'),
              ),
            );
          }
          return;
        }

        final newLatLng = LatLng(position.latitude, position.longitude);
        _hasResolvedLocation = true;

        _setupInitialMapElements(newLatLng);

        _mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: newLatLng, zoom: 16.0),
          ),
        );

        final resolved = await _mapsService.reverseGeocode(newLatLng);
        if (!mounted) return;
        setState(() {
          _predictions = [];
          _addressController.text = (resolved != null && resolved.trim().isNotEmpty)
              ? resolved.trim()
              : 'Current Location (${position!.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)})';
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Updated to current location')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                status.isPermanentlyDenied
                    ? 'Location permission disabled. Enable it in Settings or search your address.'
                    : 'Location permission denied. Please search and select your address.',
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not fetch current location: $e')),
        );
      }
    }
  }

  void _onAddressChanged(String query) {
    _debounce?.cancel();
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      setState(() {
        _predictions = [];
        _isSearchingPlaces = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      if (!mounted) return;
      setState(() => _isSearchingPlaces = true);
      _sessionToken ??= GoogleMapsService.generateSessionToken();
      final results = await _mapsService.autocomplete(
        input: trimmed,
        location: _selectedLatLng,
        sessionToken: _sessionToken,
      );
      if (!mounted) return;
      setState(() {
        _predictions = results;
        _isSearchingPlaces = false;
      });
    });
  }

  Future<void> _selectPrediction(PlacePrediction prediction) async {
    final token = _sessionToken;
    _sessionToken = null;
    setState(() {
      _addressController.text = prediction.description;
      _predictions = [];
      _isEditingAddress = false;
    });
    FocusScope.of(context).unfocus();

    if (prediction.placeId.isNotEmpty) {
      final coords = await _mapsService.getPlaceLatLng(
        prediction.placeId,
        sessionToken: token,
      );
      if (!mounted || coords == null) return;
      _hasResolvedLocation = true;
      _setupInitialMapElements(coords);
      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: coords, zoom: 16.0),
        ),
      );
    }
  }

  void _onLocationTypeSelected(String type) {
    CustomerAddressDto? matched;
    for (final addr in _savedAddresses) {
      if (addr.label.toLowerCase() == type.toLowerCase()) {
        matched = addr;
        break;
      }
    }
    setState(() {
      _locationType = type;
      _predictions = [];
      if (matched != null) {
        _addressController.text = matched.formattedAddress;
        _isEditingAddress = false;
        if (matched.latitude != null && matched.longitude != null) {
          final target = LatLng(matched.latitude!, matched.longitude!);
          _hasResolvedLocation = true;
          _setupInitialMapElements(target);
          _mapController?.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(target: target, zoom: 16.0),
            ),
          );
        }
      } else if (type == 'Other') {
        _isEditingAddress = true;
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _addressController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CustomBackButton(),
        centerTitle: true,
        title: const Text(
          'Choose Location',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 8.0),
              child: Text(
                'Where should we come?',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            // Interactive Google Maps Section
                            Container(
                              height: 220,
                              width: double.infinity,
                              margin: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Stack(
                                  children: [
                                    GoogleMap(
                                      initialCameraPosition: const CameraPosition(
                                        target: _defaultLocation,
                                        zoom: 14.5,
                                      ),
                                      markers: _markers,
                                      polylines: _polylines,
                                      zoomControlsEnabled: false,
                                      myLocationButtonEnabled: false,
                                      onMapCreated: (controller) {
                                        _mapController = controller;
                                      },
                                      onTap: (LatLng position) {
                                        _setupInitialMapElements(position);
                                      },
                                    ),

                                    // Floating "Use Current Location" Button
                                    Positioned(
                                      bottom: 12,
                                      right: 12,
                                      child: Material(
                                        color: AppColors.brandPrimary,
                                        borderRadius: BorderRadius.circular(25),
                                        elevation: 4,
                                        child: InkWell(
                                          onTap: _useCurrentLocation,
                                          borderRadius: BorderRadius.circular(25),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 8,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: const [
                                                Icon(
                                                  Icons.my_location_rounded,
                                                  color: primaryDark,
                                                  size: 18,
                                                ),
                                                SizedBox(width: 8),
                                                Text(
                                                  'Use Current Location',
                                                  style: TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.bold,
                                                    color: primaryDark,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Select Location Type Title
                                  const Text(
                                    'Select Location Type',
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: primaryDark,
                                    ),
                                  ),
                                  const SizedBox(height: 14),

                                  // Location Type Cards Row (Home, Office, Other)
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildLocationTypeCard(
                                          title: 'Home',
                                          subtitle: 'Doorstep Service',
                                          icon: Icons.home_outlined,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _buildLocationTypeCard(
                                          title: 'Office',
                                          subtitle: 'Workplace Service',
                                          icon: Icons.business_outlined,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _buildLocationTypeCard(
                                          title: 'Other',
                                          subtitle: 'Custom Address',
                                          icon: Icons.location_on_outlined,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 24),

                                  // Service Address Heading
                                  const Text(
                                    'Service Address',
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: primaryDark,
                                    ),
                                  ),
                                  const SizedBox(height: 10),

                                  // Service Address Card Container
                                  Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE9EEEC),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.8),
                                        width: 1.0,
                                      ),
                                    ),
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: TextField(
                                            controller: _addressController,
                                            maxLines: 2,
                                            minLines: 1,
                                            onTap: () {
                                              if (!_isEditingAddress) {
                                                setState(() => _isEditingAddress = true);
                                              }
                                            },
                                            onChanged: _onAddressChanged,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black87,
                                            ),
                                            decoration: const InputDecoration(
                                              border: InputBorder.none,
                                              enabledBorder: InputBorder.none,
                                              focusedBorder: InputBorder.none,
                                              filled: false,
                                              isDense: true,
                                              contentPadding: EdgeInsets.zero,
                                              hintText: 'Search or enter service address',
                                            ),
                                          ),
                                        ),
                                        if (_addressController.text.isNotEmpty)
                                          IconButton(
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            onPressed: () {
                                              _addressController.clear();
                                              setState(() {
                                                _predictions = [];
                                                _isEditingAddress = true;
                                              });
                                            },
                                            icon: const Icon(
                                              Icons.close,
                                              color: Colors.grey,
                                              size: 18,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  if (_isSearchingPlaces)
                                    const Padding(
                                      padding: EdgeInsets.only(top: 8),
                                      child: LinearProgressIndicator(
                                        minHeight: 2,
                                        color: primaryDark,
                                      ),
                                    ),
                                  if (_predictions.isNotEmpty)
                                    Container(
                                      margin: const EdgeInsets.only(top: 8),
                                      constraints: const BoxConstraints(maxHeight: 200),
                                      decoration: AppColors.neumorphicDecoration(borderRadius: 10),
                                      child: ListView.separated(
                                        shrinkWrap: true,
                                        itemCount: _predictions.length,
                                        separatorBuilder: (_, __) => Divider(
                                          height: 1,
                                          color: Colors.grey.shade200,
                                        ),
                                        itemBuilder: (context, index) {
                                          final p = _predictions[index];
                                          return ListTile(
                                            dense: true,
                                            leading: const Icon(
                                              Icons.location_on_outlined,
                                              color: primaryDark,
                                              size: 20,
                                            ),
                                            title: Text(
                                              p.mainText.isNotEmpty ? p.mainText : p.description,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            subtitle: p.secondaryText.isNotEmpty
                                                ? Text(
                                                    p.secondaryText,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(fontSize: 12),
                                                  )
                                                : null,
                                            onTap: () => _selectPrediction(p),
                                          );
                                        },
                                      ),
                                    ),

                                  const SizedBox(height: 12),

                                  // Add Instructions (Optional)
                                  if (!_showInstructionsField)
                                    InkWell(
                                      onTap: () {
                                        setState(() {
                                          _showInstructionsField = true;
                                        });
                                      },
                                      child: Row(
                                        children: const [
                                          Icon(
                                            Icons.add,
                                            color: primaryDark,
                                            size: 20,
                                          ),
                                          SizedBox(width: 6),
                                          Text(
                                            'Add Instructions ',
                                            style: TextStyle(
                                              color: primaryDark,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                          Text(
                                            '(Optional)',
                                            style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE9EEEC),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(
                                              color: Colors.white.withValues(alpha: 0.8),
                                              width: 1.0,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          child: TextField(
                                            controller: _instructionsController,
                                            decoration: const InputDecoration(
                                              hintText:
                                                  'e.g. Park near gate 2, call before arriving',
                                              hintStyle: TextStyle(
                                                color: Colors.grey,
                                                fontSize: 13,
                                              ),
                                              border: InputBorder.none,
                                              enabledBorder: InputBorder.none,
                                              focusedBorder: InputBorder.none,
                                              disabledBorder: InputBorder.none,
                                              filled: false,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                  const SizedBox(height: 16),
                                  const Text(
                                    'Breakdown Symptom',
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: primaryDark,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: MechanicIssueSymptom.values.map((s) {
                                      final selected = _selectedSymptom == s;
                                      return ChoiceChip(
                                        label: Text(s.label, style: const TextStyle(fontSize: 11)),
                                        selected: selected,
                                        selectedColor: AppColors.secondarySurface,
                                        onSelected: (_) => setState(() => _selectedSymptom = s),
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      OutlinedButton.icon(
                                        onPressed: _isUploadingPhoto
                                            ? null
                                            : () async {
                                                final picked = await ImagePicker().pickImage(
                                                  source: ImageSource.gallery,
                                                  imageQuality: 85,
                                                );
                                                if (picked == null || !mounted) return;
                                                setState(() => _isUploadingPhoto = true);
                                                try {
                                                  final url = await MediaUploadService()
                                                      .uploadGeneralMedia(File(picked.path));
                                                  if (!mounted) return;
                                                  setState(() {
                                                    _problemMediaUrls.add(url);
                                                    _isUploadingPhoto = false;
                                                  });
                                                } catch (e) {
                                                  if (!mounted) return;
                                                  setState(() => _isUploadingPhoto = false);
                                                  ScaffoldMessenger.of(this.context).showSnackBar(
                                                    SnackBar(content: Text(e.toString())),
                                                  );
                                                }
                                              },
                                        icon: _isUploadingPhoto
                                            ? const SizedBox(
                                                width: 14,
                                                height: 14,
                                                child: CircularProgressIndicator(strokeWidth: 2),
                                              )
                                            : const Icon(Icons.add_a_photo_outlined, size: 16),
                                        label: Text(
                                          _isUploadingPhoto
                                              ? 'Uploading Photo...'
                                              : (_problemMediaUrls.isEmpty
                                                  ? 'Attach Issue Photo (Optional)'
                                                  : 'Photos Attached (${_problemMediaUrls.length}) • Add'),
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Continue Button Pinned at Bottom
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Pressable(
                        onTap: () {
                          final addr = _addressController.text.trim();
                          if (!_hasResolvedLocation) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please enable GPS or pick your service address from search results.',
                                ),
                                backgroundColor: AppColors.darkBackground,
                              ),
                            );
                            return;
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BookMechanicSelectDateTimeScreen(
                                serviceTitle: widget.serviceTitle,
                                registrationNumber: widget.registrationNumber,
                                locationType: _locationType,
                                vehicleName: widget.vehicleName,
                                kmDriven: widget.kmDriven,
                                pickupAddress: addr.isNotEmpty ? addr : _locationType,
                                pickupLat: _selectedLatLng.latitude,
                                pickupLng: _selectedLatLng.longitude,
                                issueSymptom: _selectedSymptom,
                                customerProblemDesc: _instructionsController.text.trim().isNotEmpty
                                    ? _instructionsController.text.trim()
                                    : widget.serviceTitle,
                                problemMediaUrls: _problemMediaUrls.isNotEmpty
                                    ? List<String>.from(_problemMediaUrls)
                                    : null,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          height: 54,
                          decoration: AppColors.skeuomorphicCtaDecoration(
                            borderRadius: 10,
                          ),
                          child: const Center(
                            child: Text(
                              'Continue',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.brandContrast,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationTypeCard({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final bool isSelected = _locationType == title;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _onLocationTypeSelected(title),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: isSelected
              ? AppColors.neumorphicDecoration(borderRadius: 12).copyWith(
                  border: Border.all(color: AppColors.brandContrast, width: 1.5),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.brandPrimary.withValues(alpha: 0.22),
                      const Color(0xFFF3F6F4),
                    ],
                  ),
                )
              : AppColors.neumorphicDecoration(borderRadius: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 26,
                color: primaryDark,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: primaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
