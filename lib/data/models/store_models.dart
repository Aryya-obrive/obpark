/// Resolves store image paths from both the backend (`https://api.obpark.in`
/// for `/uploads/...`) and the live OBPARK website (`https://obpark.in` for
/// `/Images/...`), encoding unencoded spaces safely.
String resolveStoreImageUrl(String? rawPath) {
  if (rawPath == null || rawPath.trim().isEmpty) return '';
  final raw = rawPath.trim().replaceAll('\\', '/');
  String encodeIfNeeded(String url) =>
      url.contains(' ') ? Uri.encodeFull(url) : url;

  if (raw.startsWith('http://') || raw.startsWith('https://')) {
    final uri = Uri.tryParse(raw);
    if (uri != null) {
      final hostLower = uri.host.toLowerCase();
      if (hostLower == 'api.obpark.in' &&
          uri.path.toLowerCase().startsWith('/images/')) {
        final query = uri.hasQuery ? '?${uri.query}' : '';
        return encodeIfNeeded('https://obpark.in${uri.path}$query');
      }
      if (uri.scheme == 'http' &&
          (hostLower == 'obpark.in' ||
              hostLower == 'www.obpark.in' ||
              hostLower == 'api.obpark.in')) {
        return encodeIfNeeded(uri.replace(scheme: 'https').toString());
      }
    }
    return encodeIfNeeded(raw);
  }

  final normalized = raw.startsWith('/') ? raw : '/$raw';
  final lower = normalized.toLowerCase();
  final String host = (lower.startsWith('/images/') ||
          lower.startsWith('/_next/') ||
          lower.startsWith('/assets/'))
      ? 'https://obpark.in'
      : 'https://api.obpark.in';
  return encodeIfNeeded('$host$normalized');
}

class StoreCategoryDto {
  final String id;
  final String name;
  final String slug;
  final String? imagePath;
  final String? shortDescription;
  final bool isB2b;
  final List<StoreCategoryDto> children;

  StoreCategoryDto({
    required this.id,
    required this.name,
    required this.slug,
    this.imagePath,
    this.shortDescription,
    this.isB2b = false,
    this.children = const [],
  });

  bool get isB2bCategory {
    if (isB2b) return true;
    final normSlug = slug.toLowerCase().trim();
    final normName = name.toLowerCase().trim();
    return normSlug.contains('b2b') ||
        normName.contains('b2b') ||
        normSlug == 'smart-parking' ||
        normName == 'smart parking';
  }

  factory StoreCategoryDto.fromJson(Map<String, dynamic> json) {
    final rawChildren = json['children'] ?? json['subCategories'] ?? json['subcategories'];
    final parsedChildren = <StoreCategoryDto>[];
    if (rawChildren is List) {
      for (final item in rawChildren) {
        if (item is Map) {
          parsedChildren.add(
            StoreCategoryDto.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return StoreCategoryDto(
      id: json['id']?.toString() ?? json['slug']?.toString() ?? '',
      name: (json['name'] ?? json['categoryName'])?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      imagePath: json['imagePath']?.toString(),
      shortDescription: json['shortDescription']?.toString(),
      isB2b: json['isB2b'] == true ||
          json['b2bOnly'] == true ||
          (json['audience']?.toString().toUpperCase() == 'B2B'),
      children: parsedChildren,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'imagePath': imagePath,
      'shortDescription': shortDescription,
      'isB2b': isB2b,
      if (children.isNotEmpty)
        'children': children.map((c) => c.toJson()).toList(),
    };
  }
}

class StoreProductEditionDto {
  final String id;
  final String name;
  final double? price;
  final String? imagePath;

  const StoreProductEditionDto({
    required this.id,
    required this.name,
    this.price,
    this.imagePath,
  });

  factory StoreProductEditionDto.fromJson(Map<String, dynamic> json) {
    double? parseOptionalNum(dynamic val) {
      if (val == null) return null;
      if (val is num) return val.toDouble();
      if (val is String) return double.tryParse(val.trim());
      return null;
    }

    final resolvedName = (json['name'] ??
            json['title'] ??
            json['label'] ??
            json['editionName'] ??
            json['variantName'] ??
            '')
        .toString()
        .trim();

    return StoreProductEditionDto(
      id: (json['id'] ?? json['sku'] ?? resolvedName).toString(),
      name: resolvedName,
      price: parseOptionalNum(
        json['price'] ?? json['productCost'] ?? json['cost'],
      ),
      imagePath: (json['imagePath'] ?? json['imageUrl'] ?? json['image'])
          ?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (price != null) 'price': price,
        if (imagePath != null) 'imagePath': imagePath,
      };

  String get fullImageUrl => resolveStoreImageUrl(imagePath);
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
  final String? categoryId;
  final String? categorySlug;
  final String? categoryName;
  final String? subCategorySlug;
  final String? imagePath;
  final List<String> galleryImages;
  final List<StoreProductEditionDto> editions;
  final DateTime? createdAt;
  final bool isB2b;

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
    this.categoryId,
    this.categorySlug,
    this.categoryName,
    this.subCategorySlug,
    this.imagePath,
    this.galleryImages = const [],
    this.editions = const [],
    this.createdAt,
    this.isB2b = false,
  });

  factory StoreProductDto.fromJson(Map<String, dynamic> json) {
    final cat = json['category'];
    String? cId = json['categoryId']?.toString();
    String? cSlug = json['categorySlug']?.toString();
    String? cName = json['categoryName']?.toString();
    if (cat is Map<String, dynamic>) {
      cId ??= cat['id']?.toString();
      cSlug ??= cat['slug']?.toString();
      cName ??= (cat['name'] ?? cat['categoryName'])?.toString();
    } else if (cat is String && cat.trim().isNotEmpty) {
      cSlug ??= cat.trim();
      cName ??= cat.trim();
    }

    String? subSlug = (json['subCategorySlug'] ??
            json['subcategorySlug'] ??
            json['productType'] ??
            json['type'])
        ?.toString();
    final rawSub = json['subCategory'] ?? json['subcategory'];
    if (rawSub is Map) {
      subSlug ??= (rawSub['slug'] ?? rawSub['id'])?.toString();
    } else if (rawSub is String && rawSub.trim().isNotEmpty) {
      subSlug ??= rawSub.trim();
    }

    final rawFeatures = json['productFeatures'] ?? json['specifications'];
    List<String> features = [];
    if (rawFeatures is List) {
      features = rawFeatures
          .map((e) => e.toString().trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }

    final rawGallery = json['galleryImages'] ?? json['images'];
    List<String> gallery = [];
    if (rawGallery is List) {
      gallery = rawGallery
          .map((e) => e.toString().trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }

    final rawEditions = json['editions'] ??
        json['productEditions'] ??
        json['variants'] ??
        json['options'];
    final List<StoreProductEditionDto> parsedEditions = [];
    if (rawEditions is List) {
      for (final entry in rawEditions) {
        if (entry is Map) {
          final dto = StoreProductEditionDto.fromJson(
            Map<String, dynamic>.from(entry),
          );
          if (dto.name.isNotEmpty) {
            parsedEditions.add(dto);
          }
        } else if (entry is String && entry.trim().isNotEmpty) {
          parsedEditions.add(
            StoreProductEditionDto(
              id: entry.trim(),
              name: entry.trim(),
            ),
          );
        }
      }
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
      categoryId: cId,
      categorySlug: cSlug,
      categoryName: cName,
      subCategorySlug: subSlug,
      imagePath: (json['imagePath'] ??
              json['imageUrl'] ??
              json['image'] ??
              json['thumbnail'])
          ?.toString() ??
          (gallery.isNotEmpty ? gallery.first : null),
      galleryImages: gallery,
      editions: parsedEditions,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      isB2b: json['isB2b'] == true ||
          json['b2bOnly'] == true ||
          (cSlug?.toLowerCase().contains('b2b') ?? false) ||
          (cName?.toLowerCase().contains('b2b') ?? false),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'productHeading': productHeading,
      'productName': productName,
      if (productDescription != null) 'productDescription': productDescription,
      'productRating': productRating,
      'productFeatures': productFeatures,
      'productCost': productCost,
      'platformCharges': platformCharges,
      'gst': gst,
      if (discountCoupon != null) 'discountCoupon': discountCoupon,
      if (shippingInformation != null) 'shippingInformation': shippingInformation,
      if (longDescription != null) 'longDescription': longDescription,
      if (categoryId != null) 'categoryId': categoryId,
      if (categorySlug != null) 'categorySlug': categorySlug,
      if (categoryName != null) 'categoryName': categoryName,
      if (subCategorySlug != null) 'subCategorySlug': subCategorySlug,
      if (imagePath != null) 'imagePath': imagePath,
      'galleryImages': galleryImages,
      if (editions.isNotEmpty)
        'editions': editions.map((e) => e.toJson()).toList(),
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      'isB2b': isB2b,
    };
  }

  String get fullImageUrl => resolveStoreImageUrl(imagePath);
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
  final Map<String, dynamic>? shippingAddress;

  CreatePaymentOrderDto({
    this.productId,
    this.quantity,
    this.items,
    this.expectedAmount,
    this.gateway = 'RAZORPAY',
    this.couponCode,
    this.shippingAddress,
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
      if (shippingAddress != null && shippingAddress!.isNotEmpty)
        'shippingAddress': shippingAddress,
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
    final candidates = <Map<String, dynamic>>[json];
    void collectNested(Map<String, dynamic> source) {
      for (final nestedKey in const [
        'data',
        'order',
        'payment',
        'gatewayPayload',
        'razorpay',
        'config',
        'checkout',
      ]) {
        final child = source[nestedKey];
        if (child is Map) {
          final map = Map<String, dynamic>.from(child);
          candidates.add(map);
        }
      }
    }

    collectNested(json);
    if (json['data'] is Map) {
      collectNested(Map<String, dynamic>.from(json['data'] as Map));
    }

    String? pickString(List<String> keys, {bool Function(String)? predicate}) {
      for (final key in keys) {
        for (final map in candidates) {
          final rawVal = map[key]?.toString().trim();
          if (rawVal != null &&
              rawVal.isNotEmpty &&
              rawVal != 'null' &&
              (predicate == null || predicate(rawVal))) {
            return rawVal;
          }
        }
      }
      return null;
    }

    dynamic pickFirst(List<String> keys) {
      for (final key in keys) {
        for (final map in candidates) {
          if (map[key] != null) return map[key];
        }
      }
      return null;
    }

    final amt = pickFirst(const [
          'amountInPaise',
          'amount_in_paise',
          'amount',
          'totalAmount',
          'total',
        ]) ??
        0;
    final rzpOrderId = pickString(const [
          'razorpayOrderId',
          'razorpay_order_id',
          'order_id',
        ]) ??
        pickString(
          const ['orderId', 'id'],
          predicate: (v) => v.startsWith('order_'),
        ) ??
        pickString(const ['orderId', 'id']) ??
        '';

    final kId = pickString(const [
      'keyId',
      'razorpayKeyId',
      'razorpay_key_id',
      'key_id',
      'key',
      'razorpayKey',
      'razorpay_key',
      'publicKey',
      'publishableKey',
    ]);

    final currency = pickString(const ['currency']) ?? 'INR';

    return PaymentOrderResponseDto(
      orderId: rzpOrderId,
      amount: amt is num ? amt.toDouble() : double.tryParse(amt.toString()) ?? 0.0,
      currency: currency,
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

class StoreOrderItemDto {
  final String id;
  final String productId;
  final String name;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? imageUrl;
  final String? variant;

  const StoreOrderItemDto({
    required this.id,
    required this.productId,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.imageUrl,
    this.variant,
  });

  String get fullImageUrl => resolveStoreImageUrl(imageUrl);

  factory StoreOrderItemDto.fromJson(Map<String, dynamic> json) {
    final prodMap = json['product'] is Map
        ? Map<String, dynamic>.from(json['product'] as Map)
        : null;

    double parseDouble(dynamic val, [double fallback = 0.0]) {
      if (val is num) return val.toDouble();
      if (val != null) return double.tryParse(val.toString()) ?? fallback;
      return fallback;
    }

    int parseInt(dynamic val, [int fallback = 1]) {
      if (val is int) return val;
      if (val is num) return val.toInt();
      if (val != null) return int.tryParse(val.toString()) ?? fallback;
      return fallback;
    }

    final qty = parseInt(json['quantity'] ?? json['qty'], 1).clamp(1, 999);
    final rawUnit = parseDouble(
      json['unitPrice'] ??
          json['price'] ??
          json['productCost'] ??
          prodMap?['productCost'] ??
          prodMap?['price'],
      0.0,
    );
    final rawTotal = parseDouble(
      json['totalPrice'] ?? json['total'] ?? json['subtotal'],
      rawUnit * qty,
    );
    final effectiveUnit = rawUnit > 0 ? rawUnit : (qty > 0 ? rawTotal / qty : 0.0);

    final rawImage = json['imageUrl']?.toString() ??
        json['image']?.toString() ??
        prodMap?['productImage']?.toString() ??
        prodMap?['image']?.toString() ??
        prodMap?['imageUrl']?.toString();

    return StoreOrderItemDto(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      productId: (json['productId'] ?? prodMap?['productId'] ?? prodMap?['id'] ?? '').toString(),
      name: (json['productName'] ??
              json['name'] ??
              json['title'] ??
              prodMap?['productName'] ??
              prodMap?['productHeading'] ??
              'Store Item')
          .toString(),
      quantity: qty,
      unitPrice: effectiveUnit,
      totalPrice: rawTotal > 0 ? rawTotal : effectiveUnit * qty,
      imageUrl: rawImage,
      variant: json['variant']?.toString() ??
          json['size']?.toString() ??
          json['color']?.toString(),
    );
  }
}

class StoreOrderDto {
  final String id;
  final String orderCode;
  final String? razorpayOrderId;
  final String? paymentId;
  final String status;
  final String paymentStatus;
  final double totalAmount;
  final double subtotal;
  final double discount;
  final double shipping;
  final String? couponCode;
  final DateTime? createdAt;
  final String shippingSummary;
  final List<StoreOrderItemDto> items;
  final bool isSamplePreview;

  const StoreOrderDto({
    required this.id,
    required this.orderCode,
    this.razorpayOrderId,
    this.paymentId,
    required this.status,
    required this.paymentStatus,
    required this.totalAmount,
    this.subtotal = 0.0,
    this.discount = 0.0,
    this.shipping = 0.0,
    this.couponCode,
    this.createdAt,
    this.shippingSummary = '',
    this.items = const [],
    this.isSamplePreview = false,
  });

  bool get isPaid {
    final p = paymentStatus.toUpperCase().replaceAll(' ', '_');
    final s = status.toUpperCase().replaceAll(' ', '_');
    if (p == 'PENDING' ||
        p == 'UNPAID' ||
        p == 'FAILED' ||
        p == 'CANCELLED' ||
        p == 'CANCELED') {
      return false;
    }
    if (p == 'PAID' ||
        p == 'SUCCESS' ||
        p == 'COMPLETED' ||
        p == 'CAPTURED' ||
        p == 'REFUNDED') {
      return true;
    }
    if (s == 'PENDING' ||
        s == 'CREATED' ||
        s == 'FAILED' ||
        s == 'CANCELLED' ||
        s == 'CANCELED') {
      return false;
    }
    const paidFulfillmentStatuses = {
      'CONFIRMED',
      'PAID',
      'PACKED',
      'PROCESSING',
      'READY_TO_SHIP',
      'SHIPPED',
      'IN_TRANSIT',
      'DISPATCHED',
      'OUT_FOR_DELIVERY',
      'DELIVERED',
      'RETURN_REQUESTED',
      'RETURN_INITIATED',
      'RETURNED',
      'REFUNDED',
    };
    return paidFulfillmentStatuses.contains(s) ||
        (paymentId != null && paymentId!.trim().isNotEmpty);
  }

  factory StoreOrderDto.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic val, [double fallback = 0.0]) {
      if (val is num) return val.toDouble();
      if (val != null) return double.tryParse(val.toString()) ?? fallback;
      return fallback;
    }

    final rawItems = json['items'] ??
        json['orderItems'] ??
        json['products'] ??
        const <dynamic>[];
    final parsedItems = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map((e) => StoreOrderItemDto.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <StoreOrderItemDto>[];

    final rawId = (json['id'] ?? json['_id'] ?? '').toString();
    final rawCode = (json['orderNumber'] ??
            json['orderCode'] ??
            json['orderId'] ??
            json['razorpayOrderId'] ??
            rawId)
        .toString();

    final rawCreated = json['createdAt'] ?? json['orderDate'] ?? json['updatedAt'];
    final createdAt =
        rawCreated != null ? DateTime.tryParse(rawCreated.toString()) : null;

    String addressText = '';
    final addr = json['shippingAddress'] ?? json['address'] ?? json['billingAddress'];
    if (addr is Map) {
      final parts = [
        addr['address'] ?? addr['addressLine1'],
        addr['city'],
        addr['state'],
        addr['postalCode'] ?? addr['zipCode'],
      ]
          .map((e) => e?.toString().trim() ?? '')
          .where((s) => s.isNotEmpty)
          .toList();
      addressText = parts.join(', ');
    } else if (addr is String) {
      addressText = addr.trim();
    }

    final itemsSum = parsedItems.fold<double>(
      0.0,
      (sum, item) => sum + item.totalPrice,
    );
    final rawTotal = parseDouble(
      json['totalAmount'] ??
          json['grandTotal'] ??
          json['finalAmount'] ??
          json['total'] ??
          json['amount'],
      itemsSum,
    );

    String? pickNonEmpty(List<dynamic> candidates) {
      for (final c in candidates) {
        final v = c?.toString().trim() ?? '';
        if (v.isNotEmpty && v.toLowerCase() != 'null') return v;
      }
      return null;
    }

    final rawStatus = pickNonEmpty([
          json['deliveryStatus'],
          json['shipmentStatus'],
          json['fulfillmentStatus'],
          json['status'],
          json['orderStatus'],
        ]) ??
        'PENDING';
    final rawPaymentStatus = pickNonEmpty([
          json['paymentStatus'],
          json['payment_status'],
        ]) ??
        rawStatus;

    return StoreOrderDto(
      id: rawId.isNotEmpty ? rawId : rawCode,
      orderCode: rawCode.isNotEmpty ? rawCode : rawId,
      razorpayOrderId:
          json['razorpayOrderId']?.toString() ?? json['razorpay_order_id']?.toString(),
      paymentId: json['razorpayPaymentId']?.toString() ??
          json['razorpay_payment_id']?.toString() ??
          json['paymentId']?.toString(),
      status: rawStatus,
      paymentStatus: rawPaymentStatus,
      totalAmount: rawTotal > 0 ? rawTotal : itemsSum,
      subtotal: parseDouble(json['subtotal'] ?? json['mrp'], itemsSum),
      discount: parseDouble(json['discount'] ?? json['totalDiscount'], 0.0),
      shipping: parseDouble(
        json['shipping'] ?? json['deliveryCharges'] ?? json['shippingFee'],
        0.0,
      ),
      couponCode: json['couponCode']?.toString(),
      createdAt: createdAt,
      shippingSummary: addressText,
      items: parsedItems,
    );
  }
}

class StoreCouponDto {
  final String id;
  final String code;
  final String title;
  final String description;
  final String discountType;
  final double discountValue;
  final double minOrderAmount;
  final double? maxDiscountAmount;
  final bool isActive;
  final DateTime? expiresAt;

  const StoreCouponDto({
    required this.id,
    required this.code,
    this.title = '',
    this.description = '',
    required this.discountType,
    required this.discountValue,
    this.minOrderAmount = 0.0,
    this.maxDiscountAmount,
    this.isActive = true,
    this.expiresAt,
  });

  bool get isPercentage {
    final t = discountType.toUpperCase();
    return t.contains('PERCENT') || t == '%';
  }

  bool get isValidNow {
    if (!isActive || code.trim().isEmpty || discountValue <= 0) return false;
    if (expiresAt != null && expiresAt!.isBefore(DateTime.now())) return false;
    return true;
  }

  double calculateDiscount(double subtotal) {
    if (!isValidNow || subtotal <= 0 || subtotal < minOrderAmount) return 0.0;
    double raw = isPercentage
        ? (subtotal * (discountValue / 100.0))
        : discountValue;
    if (isPercentage &&
        maxDiscountAmount != null &&
        maxDiscountAmount! > 0 &&
        raw > maxDiscountAmount!) {
      raw = maxDiscountAmount!;
    }
    return raw.clamp(0.0, subtotal);
  }

  String get discountSummaryText {
    if (isPercentage) {
      final pct = discountValue % 1 == 0
          ? discountValue.toInt().toString()
          : discountValue.toStringAsFixed(1);
      final cap = (maxDiscountAmount != null && maxDiscountAmount! > 0)
          ? ' (up to ₹${maxDiscountAmount!.toStringAsFixed(0)})'
          : '';
      return 'Save $pct%$cap';
    }
    return 'Save ₹${discountValue.toStringAsFixed(0)}';
  }

  factory StoreCouponDto.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic val, [double fallback = 0.0]) {
      if (val is num) return val.toDouble();
      if (val != null) return double.tryParse(val.toString()) ?? fallback;
      return fallback;
    }

    final rawMax = json['maxDiscountAmount'] ??
        json['maxDiscount'] ??
        json['max_discount'];
    final maxDiscount = rawMax != null ? parseDouble(rawMax, 0.0) : null;

    final rawExp = json['expiresAt'] ??
        json['validUntil'] ??
        json['expiryDate'] ??
        json['endDate'];
    final expiresAt =
        rawExp != null ? DateTime.tryParse(rawExp.toString()) : null;

    final activeRaw = json['isActive'] ?? json['active'];
    final isActive = activeRaw is bool
        ? activeRaw
        : (activeRaw?.toString().toLowerCase() != 'false');

    final code = (json['code'] ?? json['couponCode'] ?? '')
        .toString()
        .trim()
        .toUpperCase();

    return StoreCouponDto(
      id: (json['id'] ?? json['_id'] ?? code).toString(),
      code: code,
      title: (json['title'] ?? json['name'] ?? '').toString().trim(),
      description: (json['description'] ?? json['subtitle'] ?? '').toString().trim(),
      discountType: (json['discountType'] ??
              json['type'] ??
              (json['percentage'] != null ? 'PERCENTAGE' : 'FLAT'))
          .toString(),
      discountValue: parseDouble(
        json['discountValue'] ??
            json['value'] ??
            json['discount'] ??
            json['amount'] ??
            json['percentage'],
        0.0,
      ),
      minOrderAmount: parseDouble(
        json['minOrderValue'] ??
            json['minOrderAmount'] ??
            json['minCartValue'] ??
            json['minimumAmount'] ??
            json['minAmount'],
        0.0,
      ),
      maxDiscountAmount:
          (maxDiscount != null && maxDiscount > 0) ? maxDiscount : null,
      isActive: isActive,
      expiresAt: expiresAt,
    );
  }
}
