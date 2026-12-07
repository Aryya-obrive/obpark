class StoreCategoryDto {
  final String id;
  final String name;
  final String slug;
  final String? imagePath;
  final String? shortDescription;

  StoreCategoryDto({
    required this.id,
    required this.name,
    required this.slug,
    this.imagePath,
    this.shortDescription,
  });

  factory StoreCategoryDto.fromJson(Map<String, dynamic> json) {
    return StoreCategoryDto(
      id: json['id']?.toString() ?? json['slug']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      imagePath: json['imagePath']?.toString(),
      shortDescription: json['shortDescription']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'imagePath': imagePath,
      'shortDescription': shortDescription,
    };
  }
}

class StoreProductDto {
  final int id;
  final String productId;
  final String productHeading;
  final String productName;
  final String? productDescription;
  final double productRating;
  final List<String> productFeatures;
  final double productCost;
  final double platformCharges;
  final double gst;
  final String? discountCoupon;
  final String? shippingInformation;
  final String? longDescription;
  final String? categorySlug;
  final String? categoryName;
  final String? imagePath;
  final List<String> galleryImages;

  StoreProductDto({
    required this.id,
    required this.productId,
    required this.productHeading,
    required this.productName,
    this.productDescription,
    this.productRating = 4.5,
    this.productFeatures = const [],
    required this.productCost,
    this.platformCharges = 0,
    this.gst = 0,
    this.discountCoupon,
    this.shippingInformation,
    this.longDescription,
    this.categorySlug,
    this.categoryName,
    this.imagePath,
    this.galleryImages = const [],
  });

  factory StoreProductDto.fromJson(Map<String, dynamic> json) {
    final cat = json['category'];
    String? cSlug;
    String? cName;
    if (cat is Map<String, dynamic>) {
      cSlug = cat['slug']?.toString();
      cName = cat['name']?.toString();
    } else if (cat is String) {
      cSlug = cat;
      cName = cat;
    }

    final rawFeatures = json['productFeatures'];
    List<String> features = [];
    if (rawFeatures is List) {
      features = rawFeatures.map((e) => e.toString()).toList();
    }

    final rawGallery = json['galleryImages'] ?? json['images'];
    List<String> gallery = [];
    if (rawGallery is List) {
      gallery = rawGallery.map((e) => e.toString()).toList();
    }

    final cost = (json['productCost'] ?? json['price'] ?? 0);
    final rating = json['productRating'] ?? 4.5;
    final pCharges = json['platformCharges'] ?? 0;
    final pGst = json['gst'] ?? 0;

    double parseNum(dynamic val, [double fallback = 0.0]) {
      if (val is num) return val.toDouble();
      if (val is String) return double.tryParse(val.trim()) ?? fallback;
      return fallback;
    }

    return StoreProductDto(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      productId: json['productId']?.toString() ?? json['id']?.toString() ?? '',
      productHeading: json['productHeading']?.toString() ?? json['title']?.toString() ?? json['name']?.toString() ?? '',
      productName: json['productName']?.toString() ?? json['name']?.toString() ?? json['title']?.toString() ?? '',
      productDescription: json['productDescription']?.toString() ?? json['shortDescription']?.toString(),
      productRating: parseNum(rating, 4.5),
      productFeatures: features,
      productCost: parseNum(cost),
      platformCharges: parseNum(pCharges),
      gst: parseNum(pGst),
      discountCoupon: json['discountCoupon']?.toString(),
      shippingInformation: json['shippingInformation']?.toString(),
      longDescription: json['longDescription']?.toString(),
      categorySlug: cSlug,
      categoryName: cName,
      imagePath: (json['imagePath'] ??
              json['imageUrl'] ??
              json['image'] ??
              json['thumbnail'])
          ?.toString() ??
          (gallery.isNotEmpty ? gallery.first : null),
      galleryImages: gallery,
    );
  }

  String get fullImageUrl {
    if (imagePath == null || imagePath!.trim().isEmpty) return '';
    final raw = imagePath!.trim();
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }
    const baseUrl = 'https://api.obpark.in';
    final normalized = raw.startsWith('/') ? raw : '/$raw';
    return '$baseUrl$normalized';
  }
}

class StoreCartItemDto {
  final String id;
  final String productId;
  final int quantity;
  final String? color;
  final String? size;
  final StoreProductDto? product;

  StoreCartItemDto({
    required this.id,
    required this.productId,
    required this.quantity,
    this.color,
    this.size,
    this.product,
  });

  factory StoreCartItemDto.fromJson(Map<String, dynamic> json) {
    StoreProductDto? prod;
    if (json['product'] is Map<String, dynamic>) {
      prod = StoreProductDto.fromJson(json['product'] as Map<String, dynamic>);
    }
    return StoreCartItemDto(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      productId: json['productId']?.toString() ?? prod?.productId ?? '',
      quantity: json['quantity'] is int ? json['quantity'] : int.tryParse(json['quantity']?.toString() ?? '1') ?? 1,
      color: json['color']?.toString(),
      size: json['size']?.toString(),
      product: prod,
    );
  }
}

class StoreCartDto {
  final String? id;
  final List<StoreCartItemDto> items;
  final double subtotal;
  final double gst;
  final double shipping;
  final double platformFee;
  final double total;
  final String? appliedCoupon;

  StoreCartDto({
    this.id,
    this.items = const [],
    this.subtotal = 0,
    this.gst = 0,
    this.shipping = 0,
    this.platformFee = 0,
    this.total = 0,
    this.appliedCoupon,
  });

  static double _parseNum(dynamic val) {
    if (val is num) return val.toDouble();
    if (val is String) return double.tryParse(val.trim()) ?? 0.0;
    return 0.0;
  }

  factory StoreCartDto.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;
    final rawItems = data['items'] ?? data['cartItems'] ?? [];
    List<StoreCartItemDto> parsedItems = [];
    if (rawItems is List) {
      parsedItems = rawItems
          .whereType<Map<String, dynamic>>()
          .map((item) => StoreCartItemDto.fromJson(item))
          .toList();
    }

    final sub = data['subtotal'] ?? data['totalMRP'] ?? 0;
    final gst = data['gst'] ?? data['taxAmount'] ?? data['totalGst'] ?? 0;
    final ship = data['shipping'] ?? data['shippingFee'] ?? data['deliveryFee'] ?? 0;
    final plat = data['platformFee'] ?? data['platformCharges'] ?? 0;
    final tot = data['totalAmount'] ?? data['total'] ?? data['grandTotal'] ?? 0;

    return StoreCartDto(
      id: data['id']?.toString() ?? data['_id']?.toString(),
      items: parsedItems,
      subtotal: _parseNum(sub),
      gst: _parseNum(gst),
      shipping: _parseNum(ship),
      platformFee: _parseNum(plat),
      total: _parseNum(tot),
      appliedCoupon: data['appliedCoupon']?.toString(),
    );
  }
}

class CreateBillingDetailsDto {
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String email;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String? state;
  final String zipCode;
  final String country;
  final bool isDefault;
  final bool updates;

  CreateBillingDetailsDto({
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.email,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    this.state,
    required this.zipCode,
    this.country = 'India',
    this.isDefault = false,
    this.updates = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phoneNumber,
      'email': email,
      'addressLine1': addressLine1,
      if (addressLine2 != null && addressLine2!.isNotEmpty) 'addressLine2': addressLine2,
      'city': city,
      if (state != null && state!.isNotEmpty) 'state': state,
      'zipCode': zipCode,
      'country': country,
      'isDefault': isDefault,
      'updates': updates,
    };
  }

  factory CreateBillingDetailsDto.fromJson(Map<String, dynamic> json) {
    return CreateBillingDetailsDto(
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      addressLine1: json['addressLine1']?.toString() ?? '',
      addressLine2: json['addressLine2']?.toString(),
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString(),
      zipCode: json['zipCode']?.toString() ?? '',
      country: json['country']?.toString() ?? 'India',
      isDefault: json['isDefault'] == true,
      updates: json['updates'] == true,
    );
  }
}

class BillingAddressDto {
  final String id;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String email;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String? state;
  final String zipCode;
  final String country;
  final bool isDefault;
  final bool updates;

  BillingAddressDto({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.email,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    this.state,
    required this.zipCode,
    this.country = 'India',
    this.isDefault = false,
    this.updates = false,
  });

  factory BillingAddressDto.fromJson(Map<String, dynamic> json) {
    return BillingAddressDto(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      addressLine1: json['addressLine1']?.toString() ?? '',
      addressLine2: json['addressLine2']?.toString(),
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString(),
      zipCode: json['zipCode']?.toString() ?? '',
      country: json['country']?.toString() ?? 'India',
      isDefault: json['isDefault'] == true,
      updates: json['updates'] == true,
    );
  }

  String get fullName => '$firstName $lastName'.trim();
  String get fullAddress => [
    addressLine1,
    if (addressLine2 != null && addressLine2!.isNotEmpty) addressLine2,
    city,
    if (state != null && state!.isNotEmpty) state,
    zipCode
  ].join(', ');
}

class CreatePaymentOrderDto {
  final String? productId;
  final int? quantity;
  final List<Map<String, dynamic>>? items;
  final double? expectedAmount;
  final String gateway;
  final String? couponCode;

  CreatePaymentOrderDto({
    this.productId,
    this.quantity,
    this.items,
    this.expectedAmount,
    this.gateway = 'RAZORPAY',
    this.couponCode,
  });

  Map<String, dynamic> toJson() {
    return {
      if (productId != null) 'productId': productId,
      if (quantity != null) 'quantity': quantity,
      if (items != null && items!.isNotEmpty) 'items': items,
      if (expectedAmount != null && expectedAmount! > 0)
        'expectedAmount': expectedAmount,
      'gateway': gateway,
      if (couponCode != null && couponCode!.isNotEmpty) 'couponCode': couponCode,
    };
  }
}

class PaymentOrderResponseDto {
  final String orderId;
  final double amount;
  final String currency;
  final String? keyId;
  final Map<String, dynamic> raw;

  PaymentOrderResponseDto({
    required this.orderId,
    required this.amount,
    required this.currency,
    this.keyId,
    this.raw = const {},
  });

  factory PaymentOrderResponseDto.fromJson(Map<String, dynamic> json) {
    final amt = json['amount'] ?? json['totalAmount'] ?? json['total'] ?? 0;
    final rzpOrderId = json['razorpayOrderId']?.toString() ??
        json['razorpay_order_id']?.toString() ??
        json['order_id']?.toString() ??
        (json['id']?.toString().startsWith('order_') == true ? json['id']?.toString() : null) ??
        json['orderId']?.toString() ??
        json['id']?.toString() ??
        '';

    final kId = json['keyId']?.toString() ??
        json['key_id']?.toString() ??
        json['key']?.toString() ??
        json['razorpayKey']?.toString() ??
        json['razorpay_key']?.toString();

    return PaymentOrderResponseDto(
      orderId: rzpOrderId,
      amount: amt is num ? amt.toDouble() : double.tryParse(amt.toString()) ?? 0.0,
      currency: json['currency']?.toString() ?? 'INR',
      keyId: kId,
      raw: json,
    );
  }
}

class VerifyPaymentDto {
  final String razorpayOrderId;
  final String razorpayPaymentId;
  final String razorpaySignature;

  VerifyPaymentDto({
    required this.razorpayOrderId,
    required this.razorpayPaymentId,
    required this.razorpaySignature,
  });

  Map<String, dynamic> toJson() {
    return {
      'razorpay_order_id': razorpayOrderId,
      'razorpay_payment_id': razorpayPaymentId,
      'razorpay_signature': razorpaySignature,
    };
  }
}
