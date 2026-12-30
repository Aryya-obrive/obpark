import '../../data/models/store_models.dart';

/// Represents a clickable sub-category entry inside an expandable menu group.
class StoreSubCategoryItem {
  final String label;
  final List<String> categorySlugs;
  final String? typeSlug;

  const StoreSubCategoryItem({
    required this.label,
    required this.categorySlugs,
    this.typeSlug,
  });

  String get primarySlug => categorySlugs.isNotEmpty ? categorySlugs.first : '';
}

/// Top-level Store menu section (matching the live OBPARK Store hierarchy).
class StoreCategoryMenuSection {
  final String id;
  final String label;
  final bool isAllProducts;
  final List<StoreSubCategoryItem> children;

  const StoreCategoryMenuSection({
    required this.id,
    required this.label,
    this.isAllProducts = false,
    this.children = const [],
  });

  bool get isExpandable => children.isNotEmpty;
}

/// Sub-category matching rule combining curated productIds and word-boundary keywords.
class StoreTypeRule {
  final Set<String> productIds;
  final List<String> keywords;

  const StoreTypeRule({
    this.productIds = const {},
    this.keywords = const [],
  });
}

/// Normalizes a slug/name token for resilient backend/UI comparison.
String normalizeStoreToken(String value) =>
    value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

/// Backend category slugs already covered by [storeConsumerMenuSections] so
/// they are not shown twice in the extra dynamic backend categories block.
const Set<String> coveredBackendCategorySlugs = {
  'car-accessories',
  'car-care-detailing',
  'electronics-and-smart-gadgets',
  'emergency-and-safety',
  'travel-and-road-safety',
  'family-and-pet-care-products',
  'ev-products',
  'bike-shop',
  'parts-tyres',
  'auto-security',
};

/// Consumer Store category & sub-list hierarchy aligned with the live OBPARK website.
const List<StoreCategoryMenuSection> storeConsumerMenuSections = [
  StoreCategoryMenuSection(
    id: 'latest-products',
    label: 'LATEST PRODUCTS',
    isAllProducts: true,
  ),
  StoreCategoryMenuSection(
    id: 'car-gear',
    label: 'CAR GEAR',
    children: [
      StoreSubCategoryItem(
        label: 'ALL CAR ACCESSORIES',
        categorySlugs: ['car-accessories'],
      ),
      StoreSubCategoryItem(
        label: 'INTERIOR ACCESSORIES',
        categorySlugs: ['car-accessories'],
        typeSlug: 'interior-accessories',
      ),
      StoreSubCategoryItem(
        label: 'EXTERIOR ACCESSORIES',
        categorySlugs: ['car-accessories'],
        typeSlug: 'exterior-accessories',
      ),
      StoreSubCategoryItem(
        label: 'SEAT COVERS & FLOOR MATS',
        categorySlugs: ['car-accessories'],
        typeSlug: 'seat-covers-floor-mats',
      ),
      StoreSubCategoryItem(
        label: 'CAR ORGANISERS',
        categorySlugs: ['car-accessories'],
        typeSlug: 'car-organisers',
      ),
      StoreSubCategoryItem(
        label: 'PHONE HOLDERS & CHARGERS',
        categorySlugs: ['car-accessories'],
        typeSlug: 'phone-holders-chargers',
      ),
      StoreSubCategoryItem(
        label: 'SUNSHADES & CAR COVERS',
        categorySlugs: ['car-accessories'],
        typeSlug: 'sunshades-car-covers',
      ),
      StoreSubCategoryItem(
        label: 'ALLOY WHEELS & STYLING',
        categorySlugs: ['parts-tyres'],
        typeSlug: 'alloy-wheels-styling',
      ),
      StoreSubCategoryItem(
        label: 'ROOF RACKS & CARRIERS',
        categorySlugs: ['travel-and-road-safety'],
        typeSlug: 'roof-racks-carriers',
      ),
    ],
  ),
  StoreCategoryMenuSection(
    id: 'car-care',
    label: 'CAR CARE',
    children: [
      StoreSubCategoryItem(
        label: 'ALL CAR CARE & DETAILING',
        categorySlugs: ['car-care-detailing'],
      ),
      StoreSubCategoryItem(
        label: 'CAR SHAMPOO & FOAM WASH',
        categorySlugs: ['car-care-detailing'],
        typeSlug: 'car-shampoo-foam-wash',
      ),
      StoreSubCategoryItem(
        label: 'CAR WAX & POLISH',
        categorySlugs: ['car-care-detailing'],
        typeSlug: 'car-wax-polish',
      ),
      StoreSubCategoryItem(
        label: 'CERAMIC & GRAPHENE COATING',
        categorySlugs: ['car-care-detailing'],
        typeSlug: 'ceramic-graphene-coating',
      ),
      StoreSubCategoryItem(
        label: 'INTERIOR CLEANERS',
        categorySlugs: ['car-care-detailing'],
        typeSlug: 'interior-cleaners',
      ),
      StoreSubCategoryItem(
        label: 'DASHBOARD POLISH',
        categorySlugs: ['car-care-detailing'],
        typeSlug: 'dashboard-polish',
      ),
      StoreSubCategoryItem(
        label: 'MICROFIBER CLOTHS',
        categorySlugs: ['car-care-detailing'],
        typeSlug: 'microfiber-cloths',
      ),
      StoreSubCategoryItem(
        label: 'CLEANING BRUSHES',
        categorySlugs: ['car-care-detailing'],
        typeSlug: 'cleaning-brushes',
      ),
      StoreSubCategoryItem(
        label: 'VACUUM CLEANERS',
        categorySlugs: ['car-care-detailing'],
        typeSlug: 'vacuum-cleaners',
      ),
      StoreSubCategoryItem(
        label: 'PRESSURE WASHERS',
        categorySlugs: ['car-care-detailing'],
        typeSlug: 'pressure-washers',
      ),
      StoreSubCategoryItem(
        label: 'AIR FRESHENERS',
        categorySlugs: ['car-accessories'],
        typeSlug: 'air-fresheners',
      ),
    ],
  ),
  StoreCategoryMenuSection(
    id: 'auto-tech',
    label: 'AUTO TECH',
    children: [
      StoreSubCategoryItem(
        label: 'ALL AUTOMOTIVE ELECTRONICS & SMART TECH',
        categorySlugs: ['electronics-and-smart-gadgets'],
      ),
      StoreSubCategoryItem(
        label: 'DASH CAMERAS',
        categorySlugs: ['electronics-and-smart-gadgets'],
        typeSlug: 'dash-cameras',
      ),
      StoreSubCategoryItem(
        label: 'GPS TRACKERS',
        categorySlugs: ['electronics-and-smart-gadgets'],
        typeSlug: 'gps-trackers',
      ),
      StoreSubCategoryItem(
        label: 'ANDROID INFOTAINMENT SYSTEMS',
        categorySlugs: ['electronics-and-smart-gadgets'],
        typeSlug: 'android-infotainment-systems',
      ),
      StoreSubCategoryItem(
        label: 'REVERSE CAMERAS',
        categorySlugs: ['electronics-and-smart-gadgets'],
        typeSlug: 'reverse-cameras',
      ),
      StoreSubCategoryItem(
        label: '360° CAMERAS',
        categorySlugs: ['electronics-and-smart-gadgets'],
        typeSlug: '360-cameras',
      ),
      StoreSubCategoryItem(
        label: 'PARKING SENSORS',
        categorySlugs: ['electronics-and-smart-gadgets'],
        typeSlug: 'parking-sensors',
      ),
      StoreSubCategoryItem(
        label: 'TPMS',
        categorySlugs: ['electronics-and-smart-gadgets'],
        typeSlug: 'tpms',
      ),
      StoreSubCategoryItem(
        label: 'OBD2 SCANNERS',
        categorySlugs: ['electronics-and-smart-gadgets'],
        typeSlug: 'obd2-scanners',
      ),
      StoreSubCategoryItem(
        label: 'CAR AUDIO SYSTEMS',
        categorySlugs: ['electronics-and-smart-gadgets'],
        typeSlug: 'car-audio-systems',
      ),
      StoreSubCategoryItem(
        label: 'SMART CAR CHARGERS',
        categorySlugs: ['electronics-and-smart-gadgets'],
        typeSlug: 'smart-car-chargers',
      ),
    ],
  ),
  StoreCategoryMenuSection(
    id: 'road-safety',
    label: 'ROAD SAFETY',
    children: [
      StoreSubCategoryItem(
        label: 'ALL SAFETY & EMERGENCY',
        categorySlugs: ['emergency-and-safety'],
      ),
      StoreSubCategoryItem(
        label: 'FIRST AID KITS',
        categorySlugs: ['emergency-and-safety'],
        typeSlug: 'first-aid-kits',
      ),
      StoreSubCategoryItem(
        label: 'FIRE EXTINGUISHERS',
        categorySlugs: ['emergency-and-safety'],
        typeSlug: 'fire-extinguishers',
      ),
      StoreSubCategoryItem(
        label: 'EMERGENCY TOOL KITS',
        categorySlugs: ['emergency-and-safety'],
        typeSlug: 'emergency-tool-kits',
      ),
      StoreSubCategoryItem(
        label: 'TYRE INFLATORS',
        categorySlugs: ['emergency-and-safety'],
        typeSlug: 'tyre-inflators',
      ),
      StoreSubCategoryItem(
        label: 'JUMP STARTERS',
        categorySlugs: ['emergency-and-safety'],
        typeSlug: 'jump-starters',
      ),
      StoreSubCategoryItem(
        label: 'PUNCTURE REPAIR KITS',
        categorySlugs: ['emergency-and-safety'],
        typeSlug: 'puncture-repair-kits',
      ),
      StoreSubCategoryItem(
        label: 'TOW ROPES',
        categorySlugs: ['emergency-and-safety'],
        typeSlug: 'tow-ropes',
      ),
      StoreSubCategoryItem(
        label: 'REFLECTIVE SAFETY TRIANGLES',
        categorySlugs: ['emergency-and-safety'],
        typeSlug: 'reflective-safety-triangles',
      ),
      StoreSubCategoryItem(
        label: 'SAFETY VESTS',
        categorySlugs: ['emergency-and-safety'],
        typeSlug: 'safety-vests',
      ),
      StoreSubCategoryItem(
        label: 'EMERGENCY LIGHTS',
        categorySlugs: ['emergency-and-safety'],
        typeSlug: 'emergency-lights',
      ),
    ],
  ),
  StoreCategoryMenuSection(
    id: 'ev-store',
    label: 'EV STORE',
    children: [
      StoreSubCategoryItem(
        label: 'ALL EV PRODUCTS & ACCESSORIES',
        categorySlugs: ['ev-products'],
      ),
      StoreSubCategoryItem(
        label: 'HOME EV CHARGERS',
        categorySlugs: ['ev-products'],
        typeSlug: 'home-ev-chargers',
      ),
      StoreSubCategoryItem(
        label: 'PORTABLE EV CHARGERS',
        categorySlugs: ['ev-products'],
        typeSlug: 'portable-ev-chargers',
      ),
      StoreSubCategoryItem(
        label: 'CHARGING CABLES',
        categorySlugs: ['ev-products'],
        typeSlug: 'charging-cables',
      ),
      StoreSubCategoryItem(
        label: 'CHARGING CONNECTORS',
        categorySlugs: ['ev-products'],
        typeSlug: 'charging-connectors',
      ),
      StoreSubCategoryItem(
        label: 'CHARGING ADAPTERS',
        categorySlugs: ['ev-products'],
        typeSlug: 'charging-adapters',
      ),
      StoreSubCategoryItem(
        label: 'CHARGING GUN HOLDERS',
        categorySlugs: ['ev-products'],
        typeSlug: 'charging-gun-holders',
      ),
      StoreSubCategoryItem(
        label: 'EV CABLE ORGANISERS',
        categorySlugs: ['ev-products'],
        typeSlug: 'ev-cable-organisers',
      ),
      StoreSubCategoryItem(
        label: 'ELECTRIC SCOOTER ACCESSORIES',
        categorySlugs: ['ev-products'],
        typeSlug: 'electric-scooter-accessories',
      ),
      StoreSubCategoryItem(
        label: 'ELECTRIC BIKE ACCESSORIES',
        categorySlugs: ['ev-products'],
        typeSlug: 'electric-bike-accessories',
      ),
    ],
  ),
  StoreCategoryMenuSection(
    id: 'parts-tyres',
    label: 'PARTS & TYRES',
    children: [
      StoreSubCategoryItem(
        label: 'ALL TYRES, BATTERIES & SPARE PARTS',
        categorySlugs: ['parts-tyres'],
      ),
      StoreSubCategoryItem(
        label: 'CAR TYRES',
        categorySlugs: ['parts-tyres'],
        typeSlug: 'car-tyres',
      ),
      StoreSubCategoryItem(
        label: 'BIKE TYRES',
        categorySlugs: ['parts-tyres'],
        typeSlug: 'bike-tyres',
      ),
      StoreSubCategoryItem(
        label: 'ALLOY WHEELS',
        categorySlugs: ['parts-tyres'],
        typeSlug: 'alloy-wheels',
      ),
      StoreSubCategoryItem(
        label: 'CAR BATTERIES',
        categorySlugs: ['parts-tyres'],
        typeSlug: 'car-batteries',
      ),
      StoreSubCategoryItem(
        label: 'BIKE BATTERIES',
        categorySlugs: ['parts-tyres'],
        typeSlug: 'bike-batteries',
      ),
      StoreSubCategoryItem(
        label: 'ENGINE OILS & LUBRICANTS',
        categorySlugs: ['parts-tyres'],
        typeSlug: 'engine-oils-lubricants',
      ),
      StoreSubCategoryItem(
        label: 'AIR & OIL FILTERS',
        categorySlugs: ['parts-tyres'],
        typeSlug: 'air-oil-filters',
      ),
      StoreSubCategoryItem(
        label: 'BRAKE PADS & DISCS',
        categorySlugs: ['parts-tyres'],
        typeSlug: 'brake-pads-discs',
      ),
      StoreSubCategoryItem(
        label: 'WIPER BLADES',
        categorySlugs: ['parts-tyres'],
        typeSlug: 'wiper-blades',
      ),
      StoreSubCategoryItem(
        label: 'HEADLIGHTS & TAIL LAMPS',
        categorySlugs: ['parts-tyres'],
        typeSlug: 'headlights-tail-lamps',
      ),
      StoreSubCategoryItem(
        label: 'COOLANTS',
        categorySlugs: ['parts-tyres'],
        typeSlug: 'coolants',
      ),
      StoreSubCategoryItem(
        label: 'SPARK PLUGS',
        categorySlugs: ['parts-tyres'],
        typeSlug: 'spark-plugs',
      ),
    ],
  ),
  StoreCategoryMenuSection(
    id: 'travel-gear',
    label: 'TRAVEL GEAR',
    children: [
      StoreSubCategoryItem(
        label: 'ALL TRAVEL, FAMILY & PET ESSENTIALS',
        categorySlugs: [
          'travel-and-road-safety',
          'family-and-pet-care-products',
        ],
      ),
      StoreSubCategoryItem(
        label: 'ROOF CARRIERS & ROOF BOXES',
        categorySlugs: ['travel-and-road-safety'],
        typeSlug: 'roof-carriers-roof-boxes',
      ),
      StoreSubCategoryItem(
        label: 'TRAVEL ORGANISERS',
        categorySlugs: ['travel-and-road-safety'],
        typeSlug: 'travel-organisers',
      ),
      StoreSubCategoryItem(
        label: 'CAR BOOT ORGANISERS',
        categorySlugs: ['travel-and-road-safety'],
        typeSlug: 'car-boot-organisers',
      ),
      StoreSubCategoryItem(
        label: 'TRAVEL PILLOWS',
        categorySlugs: ['travel-and-road-safety'],
        typeSlug: 'travel-pillows',
      ),
      StoreSubCategoryItem(
        label: 'PORTABLE CAR FRIDGES',
        categorySlugs: ['travel-and-road-safety'],
        typeSlug: 'portable-car-fridges',
      ),
      StoreSubCategoryItem(
        label: 'BABY CAR SEATS',
        categorySlugs: ['family-and-pet-care-products'],
        typeSlug: 'baby-car-seats',
      ),
      StoreSubCategoryItem(
        label: 'BACKSEAT ORGANISERS',
        categorySlugs: ['family-and-pet-care-products'],
        typeSlug: 'backseat-organisers',
      ),
      StoreSubCategoryItem(
        label: 'PET CAR SEATS',
        categorySlugs: ['family-and-pet-care-products'],
        typeSlug: 'pet-car-seats',
      ),
      StoreSubCategoryItem(
        label: 'PET SAFETY HARNESSES',
        categorySlugs: ['family-and-pet-care-products'],
        typeSlug: 'pet-safety-harnesses',
      ),
      StoreSubCategoryItem(
        label: 'CAMPING ACCESSORIES',
        categorySlugs: ['travel-and-road-safety'],
        typeSlug: 'camping-accessories',
      ),
    ],
  ),
  StoreCategoryMenuSection(
    id: 'bike-gear',
    label: 'BIKE GEAR',
    children: [
      StoreSubCategoryItem(
        label: 'ALL BIKE ACCESSORIES',
        categorySlugs: ['bike-shop'],
      ),
      StoreSubCategoryItem(
        label: 'HELMETS',
        categorySlugs: ['bike-shop'],
        typeSlug: 'helmets',
      ),
      StoreSubCategoryItem(
        label: 'RIDING JACKETS & GLOVES',
        categorySlugs: ['bike-shop'],
        typeSlug: 'riding-jackets-gloves',
      ),
      StoreSubCategoryItem(
        label: 'BIKE COVERS',
        categorySlugs: ['bike-shop'],
        typeSlug: 'bike-covers',
      ),
      StoreSubCategoryItem(
        label: 'MOBILE HOLDERS',
        categorySlugs: ['bike-shop'],
        typeSlug: 'mobile-holders',
      ),
      StoreSubCategoryItem(
        label: 'SADDLEBAGS & TANK BAGS',
        categorySlugs: ['bike-shop'],
        typeSlug: 'saddlebags-tank-bags',
      ),
      StoreSubCategoryItem(
        label: 'RIDING PROTECTION GEAR',
        categorySlugs: ['bike-shop'],
        typeSlug: 'riding-protection-gear',
      ),
      StoreSubCategoryItem(
        label: 'LED LIGHTS',
        categorySlugs: ['bike-shop'],
        typeSlug: 'led-lights',
      ),
      StoreSubCategoryItem(
        label: 'BIKE STYLING ACCESSORIES',
        categorySlugs: ['bike-shop'],
        typeSlug: 'bike-styling-accessories',
      ),
    ],
  ),
  StoreCategoryMenuSection(
    id: 'auto-security',
    label: 'AUTO SECURITY',
    children: [
      StoreSubCategoryItem(
        label: 'ALL VEHICLE SECURITY & PROTECTION',
        categorySlugs: [
          'auto-security',
          'car-accessories',
          'electronics-and-smart-gadgets',
          'car-care-detailing',
        ],
        typeSlug: 'vehicle-security-protection',
      ),
      StoreSubCategoryItem(
        label: 'STEERING WHEEL LOCKS',
        categorySlugs: ['auto-security', 'car-accessories'],
        typeSlug: 'steering-wheel-locks',
      ),
      StoreSubCategoryItem(
        label: 'GEAR LOCKS',
        categorySlugs: ['auto-security', 'car-accessories'],
        typeSlug: 'gear-locks',
      ),
      StoreSubCategoryItem(
        label: 'WHEEL LOCKS',
        categorySlugs: ['auto-security', 'car-accessories'],
        typeSlug: 'wheel-locks',
      ),
      StoreSubCategoryItem(
        label: 'ANTI-THEFT ALARMS',
        categorySlugs: ['auto-security', 'electronics-and-smart-gadgets'],
        typeSlug: 'anti-theft-alarms',
      ),
      StoreSubCategoryItem(
        label: 'CENTRAL LOCKING SYSTEMS',
        categorySlugs: ['auto-security', 'electronics-and-smart-gadgets'],
        typeSlug: 'central-locking-systems',
      ),
      StoreSubCategoryItem(
        label: 'GPS SECURITY DEVICES',
        categorySlugs: ['auto-security', 'electronics-and-smart-gadgets'],
        typeSlug: 'gps-security-devices',
      ),
      StoreSubCategoryItem(
        label: 'IMMOBILISERS',
        categorySlugs: ['auto-security', 'electronics-and-smart-gadgets'],
        typeSlug: 'immobilisers',
      ),
      StoreSubCategoryItem(
        label: 'CAR SECURITY CAMERAS',
        categorySlugs: ['auto-security', 'electronics-and-smart-gadgets'],
        typeSlug: 'car-security-cameras',
      ),
      StoreSubCategoryItem(
        label: 'PAINT PROTECTION FILM (PPF)',
        categorySlugs: ['auto-security', 'car-care-detailing'],
        typeSlug: 'paint-protection-film-ppf',
      ),
      StoreSubCategoryItem(
        label: 'WINDOW FILMS',
        categorySlugs: ['auto-security', 'car-care-detailing'],
        typeSlug: 'window-films',
      ),
      StoreSubCategoryItem(
        label: 'CERAMIC PROTECTION KITS',
        categorySlugs: ['auto-security', 'car-care-detailing'],
        typeSlug: 'ceramic-protection-kits',
      ),
    ],
  ),
];

/// Exact sub-category matching rules ported from the live OBPARK Store.
const Map<String, Map<String, StoreTypeRule>> storeTypeRulesByCategory = {
  'car-accessories': {
    'interior-accessories': StoreTypeRule(
      keywords: ['freshener', 'sunshade', 'sun shade'],
      productIds: {
        'evair-car-air-freshener-hanging-diffuser',
        'armor-all-car-interior-cleaning-kit',
        'aromahpure-premium-hanging-car-perfume-pod',
        'adroitz-ergonomic-car-neck-rest-pillow-set-of-2',
        'detachi-sleeping-tj-car-dashboard-figurine',
        'detachi-pu-leather-sun-visor-tissue-holder',
        'neodrift-tissue-master-hard-shell-car-tissue-holder',
        'trendy-auto-close-cup-holder-car-dustbin',
        'soko-carbin-mini-car-trash-can-with-lid',
        'ribbed-flip-top-cup-holder-car-trash-bin',
        'yourkarts-quilted-car-armrest-cushion-pad',
        'yobbo-car-armrest-protector-with-cup-holders',
        'amazon-basics-memory-foam-car-neck-rest',
        'grin-health-orthopedic-memory-foam-car-neck-pillow',
        'memory-foam-car-neck-and-back-pillow-combo',
      },
    ),
    'exterior-accessories': StoreTypeRule(
      keywords: [
        'exterior',
        'bonnet',
        'car cover',
        'body cover',
        'mud flap',
        'bumper',
        'spoiler',
      ],
      productIds: {
        'paraffin-wax-treated-microfiber-duster',
        'car-vacuum-cleaner-and-microfiber-combo',
        'sarte-universal-car-scratch-protector-guard',
        'softspun-multicolor-microfiber-detailing-towels',
        'auto-hub-cordless-digital-tyre-inflator',
        'adjustable-reflective-side-mirror-blind-spot-guard',
        'softspun-multi-purpose-absorbent-microfiber-cloth',
        'glowality-car-exterior-and-interior-detailing-kit',
        'automotive-exterior-care-and-styling-accessory',
        'un1que-portable-tyre-inflator-air-compressor',
        'tekcool-concentrated-windshield-washer-concentrate',
        'kingsway-rain-visor-door-guard-hyundai',
        'exterior-automotive-protection-and-trim-accessory',
      },
    ),
    'seat-covers-floor-mats': StoreTypeRule(
      keywords: ['seat cover', 'floor mat', 'car mat', 'seat cushion'],
      productIds: {
        'hsr-ultra-soft-non-slip-car-seat-cover',
        'aircomfirt-universal-italian-seat-cover',
        'lukrain-wooden-beads-acupressure-seat-cover',
        'heezox-universal-breathable-seat-cushion',
        'sthira-cooling-breathable-ventilated-seat-pad',
        'aurafresh-airbag-friendly-seat-protector-set',
        'kvd-autozone-fronx-seat-cover-and-neckrest-set',
        'polymer-waterproof-all-weather-car-floor-mats',
        'black-and-silver-custom-car-floor-mats',
        'maruti-suzuki-fronx-custom-floor-mats-2023-2026',
        'autofusion-7-seater-waterproof-detachable-mats',
        'continental-duramat-universal-driver-floor-mat',
        'ford-ecosport-decorative-interior-pocket-mats',
        'oto2eye-universal-all-weather-waterproof-mats',
        'kingsway-all-weather-protection-floor-mats',
        'kingsway-universal-complete-waterproof-mats',
        'carigiri-black-universal-carpet-floor-mats',
        'hyundai-polymer-waterproof-floor-mats',
      },
    ),
    'car-organisers': StoreTypeRule(
      keywords: ['organizer', 'organiser', 'storage'],
      productIds: {
        'oceanevo-felt-car-boot-and-trunk-organizer',
        'wapaw-collapsible-multi-compartment-trunk-organizer',
        'seat-master-lite-multi-pocket-backseat-organizer',
        'forestory-multi-pocket-car-storage-organizer',
        'ofky-car-seat-headrest-hanger-hooks',
        'neodrift-seat-master-premium-backseat-organizer',
        'compact-beige-backseat-car-organizer',
      },
    ),
    'sunshades-car-covers': StoreTypeRule(
      keywords: ['sunshade', 'sun shade', 'car cover', 'window shade'],
    ),
    'phone-holders-chargers': StoreTypeRule(
      keywords: ['phone holder', 'mobile holder', 'car charger'],
      productIds: {
        'air-vent-car-phone-mount',
        'retractable-car-charger-with-built-in-cable',
        'zebronics-telescopic-rotatable-car-mount',
        'portronics-shockproof-suction-car-holder',
        'auriglo-rotatable-dashboard-phone-holder',
        'kratos-x2-v3-grip-car-phone-holder',
        'magnetic-wireless-windshield-car-charger-mount',
        'bokilino-adjustable-dashboard-and-glass-holder',
        'universal-car-phone-holder-stand',
        'automotive-smartphone-mount-and-holder',
        'vihomi-retractable-car-charger-iphone-and-android',
        'portronics-fast-car-charger-adapter',
        'agaro-fast-car-charger-for-smartphones-and-iphones',
        'multi-device-car-charger-adapter',
        'in-car-fast-charger-and-power-adapter',
      },
    ),
    'air-fresheners': StoreTypeRule(
      keywords: ['freshener', 'air freshener', 'camphor'],
    ),
    'vehicle-security-protection': StoreTypeRule(
      keywords: ['lock', 'alarm', 'immobiliser', 'immobilizer', 'anti-theft'],
    ),
    'steering-wheel-locks': StoreTypeRule(
      keywords: ['steering lock', 'steering wheel lock'],
    ),
    'gear-locks': StoreTypeRule(
      keywords: ['gear lock'],
    ),
    'wheel-locks': StoreTypeRule(
      keywords: ['wheel lock', 'tyre lock', 'tire lock'],
    ),
  },
  'car-care-detailing': {
    'car-shampoo-foam-wash': StoreTypeRule(
      keywords: ['shampoo', 'foam wash', 'car wash', 'washing'],
    ),
    'car-wax-polish': StoreTypeRule(
      keywords: ['wax', 'polish', 'carnauba'],
    ),
    'ceramic-graphene-coating': StoreTypeRule(
      keywords: ['ceramic', 'graphene', 'hydrophobic', 'coating'],
    ),
    'interior-cleaners': StoreTypeRule(
      keywords: [
        'interior clean',
        'upholstery',
        'interior detailing',
        'multi-surface',
        'cleaner',
      ],
    ),
    'dashboard-polish': StoreTypeRule(
      keywords: ['dashboard'],
    ),
    'microfiber-cloths': StoreTypeRule(
      keywords: ['microfiber cloth', 'microfibre cloth', 'twisted loop'],
    ),
    'cleaning-brushes': StoreTypeRule(
      keywords: ['brush', 'duster', 'detailing tool'],
    ),
    'vacuum-cleaners': StoreTypeRule(
      keywords: ['vacuum'],
    ),
    'pressure-washers': StoreTypeRule(
      keywords: ['pressure washer', 'high pressure'],
    ),
    'paint-protection-film-ppf': StoreTypeRule(
      keywords: ['ppf', 'paint protection film'],
    ),
    'window-films': StoreTypeRule(
      keywords: ['window film', 'tint'],
    ),
    'ceramic-protection-kits': StoreTypeRule(
      keywords: ['ceramic', 'hydrophobic', 'paint protection'],
    ),
    'vehicle-security-protection': StoreTypeRule(
      keywords: ['ppf', 'paint protection', 'window film', 'ceramic', 'hydrophobic'],
    ),
  },
  'electronics-and-smart-gadgets': {
    'dash-cameras': StoreTypeRule(
      keywords: ['dash cam', 'dashcam', 'dash camera'],
    ),
    'gps-trackers': StoreTypeRule(
      keywords: ['gps', 'tracker', 'tracking'],
    ),
    'android-infotainment-systems': StoreTypeRule(
      keywords: ['android', 'carplay', 'infotainment', 'stereo'],
    ),
    'reverse-cameras': StoreTypeRule(
      keywords: [
        'reverse camera',
        'rear camera',
        'reversing camera',
        'parking camera',
      ],
    ),
    '360-cameras': StoreTypeRule(
      keywords: ['360 camera', '360-degree camera', '360°'],
    ),
    'parking-sensors': StoreTypeRule(
      keywords: ['parking sensor', 'reverse sensor'],
    ),
    'tpms': StoreTypeRule(
      keywords: ['tpms', 'tyre pressure monitor', 'tire pressure monitor'],
    ),
    'obd2-scanners': StoreTypeRule(
      keywords: ['obd2', 'obd'],
    ),
    'car-audio-systems': StoreTypeRule(
      keywords: [
        'speaker',
        'subwoofer',
        'amplifier',
        'bluetooth receiver',
        'fm transmitter',
        'car transmitter',
        'audio',
      ],
    ),
    'smart-car-chargers': StoreTypeRule(
      keywords: ['car charger', 'fast charging', 'usb charger'],
    ),
    'anti-theft-alarms': StoreTypeRule(
      keywords: ['alarm', 'anti-theft', 'engine kill', 'remote engine'],
    ),
    'central-locking-systems': StoreTypeRule(
      keywords: ['central locking', 'keyless'],
    ),
    'gps-security-devices': StoreTypeRule(
      keywords: ['gps', 'tracker', 'remote engine'],
    ),
    'immobilisers': StoreTypeRule(
      keywords: ['immobiliser', 'immobilizer', 'engine kill', 'remote engine'],
    ),
    'car-security-cameras': StoreTypeRule(
      keywords: ['dash camera', 'dash cam', 'security camera', 'g-sensor'],
    ),
    'vehicle-security-protection': StoreTypeRule(
      keywords: [
        'alarm',
        'anti-theft',
        'central locking',
        'gps',
        'tracker',
        'immobiliser',
        'immobilizer',
        'engine kill',
        'remote engine',
        'dash camera',
        'dash cam',
        'security camera',
      ],
    ),
  },
  'emergency-and-safety': {
    'first-aid-kits': StoreTypeRule(
      keywords: ['first aid', 'first-aid', 'medical kit'],
    ),
    'fire-extinguishers': StoreTypeRule(
      keywords: ['extinguisher', 'fire stop'],
    ),
    'emergency-tool-kits': StoreTypeRule(
      keywords: [
        'emergency kit',
        'tool kit',
        'window breaker',
        'seatbelt cutter',
        'life-saving',
        'emergency tool',
        'wrench',
        'scissor jack',
      ],
    ),
    'tyre-inflators': StoreTypeRule(
      keywords: ['inflator', 'air compressor', 'tyre pump', 'tire pump'],
    ),
    'jump-starters': StoreTypeRule(
      keywords: ['jump starter', 'jump-starter', 'jumpstarter'],
    ),
    'puncture-repair-kits': StoreTypeRule(
      keywords: ['puncture', 'tyre repair', 'tire repair', 'tire changing'],
    ),
    'tow-ropes': StoreTypeRule(
      keywords: ['tow rope', 'tow strap', 'towing'],
    ),
    'reflective-safety-triangles': StoreTypeRule(
      keywords: ['triangle'],
    ),
    'safety-vests': StoreTypeRule(
      keywords: ['vest'],
    ),
    'emergency-lights': StoreTypeRule(
      keywords: [
        'breakdown light',
        'emergency light',
        'flashing',
        'warning light',
      ],
    ),
  },
  'travel-and-road-safety': {
    'roof-racks-carriers': StoreTypeRule(
      keywords: ['roof', 'cargo carrier', 'luggage carrier'],
    ),
    'roof-carriers-roof-boxes': StoreTypeRule(
      keywords: ['roof', 'cargo carrier', 'roof box'],
    ),
    'travel-organisers': StoreTypeRule(
      keywords: [
        'travel organizer',
        'travel organiser',
        'clothing organizer',
        'organizer',
        'organiser',
      ],
    ),
    'car-boot-organisers': StoreTypeRule(
      keywords: [
        'boot organizer',
        'boot organiser',
        'trunk organizer',
        'trunk organiser',
      ],
    ),
    'travel-pillows': StoreTypeRule(
      keywords: ['pillow'],
    ),
    'portable-car-fridges': StoreTypeRule(
      keywords: ['fridge', 'cooler', 'refrigerator'],
    ),
    'camping-accessories': StoreTypeRule(
      keywords: ['camping', 'mattress', 'tent'],
    ),
  },
  'family-and-pet-care-products': {
    'baby-car-seats': StoreTypeRule(
      keywords: [
        'convertible car seat',
        'booster seat',
        'child seat',
        'baby seat',
        'infant',
      ],
    ),
    'backseat-organisers': StoreTypeRule(
      keywords: [
        'backseat organizer',
        'backseat organiser',
        'back seat organizer',
        'seat organizer',
      ],
    ),
    'pet-car-seats': StoreTypeRule(
      keywords: ['pet seat', 'pet car seat', 'hammock', 'pet seat cover'],
    ),
    'pet-safety-harnesses': StoreTypeRule(
      keywords: ['pet harness', 'dog harness', 'pet safety harness'],
    ),
  },
  'ev-products': {
    'home-ev-chargers': StoreTypeRule(
      keywords: ['wallbox', 'home charger', 'ev charger 7', 'home ev charger'],
    ),
    'portable-ev-chargers': StoreTypeRule(
      keywords: ['portable charger', 'portable ev charger'],
    ),
    'charging-cables': StoreTypeRule(
      keywords: ['charging cable', 'type 2 cable', 'ev cable'],
    ),
    'charging-connectors': StoreTypeRule(
      keywords: ['connector', 'splitter'],
    ),
    'charging-adapters': StoreTypeRule(
      keywords: ['adapter', 'adaptor', 'splitter'],
    ),
    'charging-gun-holders': StoreTypeRule(
      keywords: ['holder', 'cable holder', 'charger holder'],
    ),
    'ev-cable-organisers': StoreTypeRule(
      keywords: [
        'cable management',
        'cable organiser',
        'cable organizer',
        'tangle-free',
        'holder',
      ],
    ),
    'electric-scooter-accessories': StoreTypeRule(
      keywords: ['scooter'],
    ),
    'electric-bike-accessories': StoreTypeRule(
      keywords: ['e-bike', 'electric bike', 'ebike'],
    ),
  },
  'bike-shop': {
    'helmets': StoreTypeRule(
      keywords: ['helmet'],
    ),
    'riding-jackets-gloves': StoreTypeRule(
      keywords: ['jacket', 'gloves'],
    ),
    'bike-covers': StoreTypeRule(
      keywords: ['bike cover'],
    ),
    'mobile-holders': StoreTypeRule(
      keywords: ['phone holder', 'mobile holder'],
    ),
    'saddlebags-tank-bags': StoreTypeRule(
      keywords: ['saddlebag', 'saddle bag', 'tank bag'],
    ),
    'riding-protection-gear': StoreTypeRule(
      keywords: [
        'balaclava',
        'sleeves',
        'knee guard',
        'elbow guard',
        'armour',
        'armor',
        'protection',
      ],
    ),
    'led-lights': StoreTypeRule(
      keywords: ['led light', 'led'],
    ),
    'bike-styling-accessories': StoreTypeRule(
      keywords: ['styling', 'decal', 'sticker'],
    ),
  },
  'parts-tyres': {
    'alloy-wheels-styling': StoreTypeRule(),
    'car-tyres': StoreTypeRule(),
    'bike-tyres': StoreTypeRule(),
    'alloy-wheels': StoreTypeRule(),
    'car-batteries': StoreTypeRule(),
    'bike-batteries': StoreTypeRule(),
    'engine-oils-lubricants': StoreTypeRule(),
    'air-oil-filters': StoreTypeRule(),
    'brake-pads-discs': StoreTypeRule(),
    'wiper-blades': StoreTypeRule(),
    'headlights-tail-lamps': StoreTypeRule(),
    'coolants': StoreTypeRule(),
    'spark-plugs': StoreTypeRule(),
  },
  'auto-security': {
    'vehicle-security-protection': StoreTypeRule(
      keywords: [
        'lock',
        'alarm',
        'immobiliser',
        'immobilizer',
        'anti-theft',
        'gps',
        'tracker',
        'remote engine',
        'dash camera',
        'dash cam',
        'security camera',
        'ppf',
        'paint protection',
        'window film',
        'ceramic',
        'hydrophobic',
      ],
    ),
    'steering-wheel-locks': StoreTypeRule(
      keywords: ['steering lock', 'steering wheel lock'],
    ),
    'gear-locks': StoreTypeRule(
      keywords: ['gear lock'],
    ),
    'wheel-locks': StoreTypeRule(
      keywords: ['wheel lock', 'tyre lock', 'tire lock'],
    ),
    'anti-theft-alarms': StoreTypeRule(
      keywords: ['alarm', 'anti-theft', 'engine kill', 'remote engine'],
    ),
    'central-locking-systems': StoreTypeRule(
      keywords: ['central locking', 'keyless'],
    ),
    'gps-security-devices': StoreTypeRule(
      keywords: ['gps', 'tracker', 'remote engine'],
    ),
    'immobilisers': StoreTypeRule(
      keywords: ['immobiliser', 'immobilizer', 'engine kill', 'remote engine'],
    ),
    'car-security-cameras': StoreTypeRule(
      keywords: ['dash camera', 'dash cam', 'security camera', 'g-sensor'],
    ),
    'paint-protection-film-ppf': StoreTypeRule(
      keywords: ['ppf', 'paint protection film'],
    ),
    'window-films': StoreTypeRule(
      keywords: ['window film', 'tint'],
    ),
    'ceramic-protection-kits': StoreTypeRule(
      keywords: ['ceramic', 'hydrophobic', 'paint protection'],
    ),
  },
};

/// Returns whether [product] belongs to the selected category slugs/IDs and
/// optional [typeSlug] sub-category rule, matching live OBPARK website logic.
bool matchesStoreCategoryAndType(
  StoreProductDto product, {
  required List<String> categorySlugs,
  Set<String> categoryIds = const {},
  String? categoryLabel,
  String? typeSlug,
}) {
  if (categorySlugs.isEmpty &&
      categoryIds.isEmpty &&
      (categoryLabel == null || categoryLabel.isEmpty)) {
    return true;
  }

  final normSlugs = categorySlugs.map(normalizeStoreToken).toSet();
  final prodCatSlug =
      product.categorySlug != null ? normalizeStoreToken(product.categorySlug!) : '';
  final prodCatName =
      product.categoryName != null ? normalizeStoreToken(product.categoryName!) : '';
  final prodCatId = product.categoryId?.trim() ?? '';

  final bool categoryMatches =
      (prodCatId.isNotEmpty && categoryIds.contains(prodCatId)) ||
          (prodCatSlug.isNotEmpty && normSlugs.contains(prodCatSlug)) ||
          (prodCatName.isNotEmpty && normSlugs.contains(prodCatName)) ||
          (categorySlugs.isEmpty &&
              categoryLabel != null &&
              categoryLabel.isNotEmpty &&
              (prodCatName == normalizeStoreToken(categoryLabel) ||
                  prodCatSlug == normalizeStoreToken(categoryLabel)));

  if (!categoryMatches) return false;
  if (typeSlug == null || typeSlug.isEmpty) return true;

  // Support explicit backend subcategory/type tagging when provided.
  final prodSubSlug = product.subCategorySlug != null
      ? normalizeStoreToken(product.subCategorySlug!)
      : '';
  if (prodSubSlug.isNotEmpty && prodSubSlug == normalizeStoreToken(typeSlug)) {
    return true;
  }

  // If the backend itself categorizes a product directly under `auto-security`
  // and the user selected "ALL VEHICLE SECURITY & PROTECTION", include it.
  if (typeSlug == 'vehicle-security-protection' &&
      prodCatSlug == normalizeStoreToken('auto-security')) {
    return true;
  }

  // Resolve matching StoreTypeRule under the matched product category slug first,
  // then fall back across requested categorySlugs.
  StoreTypeRule? rule = storeTypeRulesByCategory[product.categorySlug]?[typeSlug];
  if (rule == null) {
    for (final rawSlug in categorySlugs) {
      final candidate = storeTypeRulesByCategory[rawSlug]?[typeSlug];
      if (candidate != null) {
        rule = candidate;
        break;
      }
    }
  }
  if (rule == null) return false;

  if (product.productId.isNotEmpty &&
      rule.productIds.contains(product.productId.trim())) {
    return true;
  }

  if (rule.keywords.isEmpty) return false;

  final searchableText = [
    product.productName,
    ...product.productFeatures,
  ].join(' ').toLowerCase();

  return rule.keywords.any((kw) {
    final escaped = RegExp.escape(kw.toLowerCase());
    final pattern = RegExp('(?<![a-z0-9])$escaped(?:s|es)?(?![a-z0-9])');
    return pattern.hasMatch(searchableText);
  });
}
