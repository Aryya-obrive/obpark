import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ob_park/data/services/api_client.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';

class _TestApiClient extends ApiClient {
  _TestApiClient(http.Client mockHttp) : super(client: mockHttp);

  @override
  Future<String?> getAccessToken() async => 'test-customer-token';
}

void main() {
  group('CustomerGarageService Unit Tests', () {
    test('getAddresses and setDefaultAddress parse customer addresses', () async {
      final client = MockClient((req) async {
        if (req.url.path == '/customer/addresses' && req.method == 'GET') {
          return http.Response(
            jsonEncode([
              {
                'id': 'addr-1',
                'firstName': 'Aryya',
                'lastName': 'Saha',
                'streetAddress': 'MG Road',
                'city': 'Dibrugarh',
                'zipCode': '786001',
                'phoneNumber': '9876543210',
                'email': 'a@b.com',
                'label': 'HOME',
                'type': 'HOME',
                'isDefault': false,
              },
            ]),
            200,
          );
        }
        if (req.url.path == '/customer/addresses/addr-1/default' &&
            req.method == 'PATCH') {
          return http.Response(
            jsonEncode({
              'id': 'addr-1',
              'firstName': 'Aryya',
              'lastName': 'Saha',
              'streetAddress': 'MG Road',
              'city': 'Dibrugarh',
              'zipCode': '786001',
              'phoneNumber': '9876543210',
              'email': 'a@b.com',
              'label': 'HOME',
              'type': 'HOME',
              'isDefault': true,
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final service = CustomerGarageService(apiClient: _TestApiClient(client));
      final list = await service.getAddresses();
      expect(list.length, 1);
      expect(list.first.city, 'Dibrugarh');

      final def = await service.setDefaultAddress('addr-1');
      expect(def.isDefault, isTrue);
    });

    test('addVehicle normalizes registrationNumber and getBookingAutoFill parses default vehicle', () async {
      late Map<String, dynamic> sentBody;
      final client = MockClient((req) async {
        if (req.url.path == '/customer/vehicles' && req.method == 'POST') {
          sentBody = jsonDecode(req.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'id': 'veh-1',
              'registrationNumber': 'DL01AB1234',
              'maker': 'Toyota',
              'model': 'Fortuner',
              'isDefault': true,
            }),
            201,
          );
        }
        if (req.url.path == '/customer/vehicles/booking/auto-fill' &&
            req.method == 'GET') {
          return http.Response(
            jsonEncode({
              'data': {
                'id': 'veh-1',
                'registrationNumber': 'DL01AB1234',
                'maker': 'Toyota',
                'model': 'Fortuner',
                'isDefault': true,
              },
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final service = CustomerGarageService(apiClient: _TestApiClient(client));
      final created = await service.addVehicle(
        registrationNumber: 'dl 01 ab 1234',
        maker: 'Toyota',
        model: 'Fortuner',
        isDefault: true,
      );
      expect(sentBody['registrationNumber'], 'DL01AB1234');
      expect(created.id, 'veh-1');

      final autoFill = await service.getBookingAutoFill();
      expect(autoFill, isNotNull);
      expect(autoFill!.id, 'veh-1');
    });

    test('addCard posts masked card fields and getCards lists saved cards', () async {
      late Map<String, dynamic> sentBody;
      final client = MockClient((req) async {
        if (req.url.path == '/customer/cards' && req.method == 'POST') {
          sentBody = jsonDecode(req.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'id': 'card-1',
              'cardholderName': 'Aryya Saha',
              'cardBrand': 'VISA',
              'cardLast4': '4242',
              'expiryMonth': 12,
              'expiryYear': 2028,
              'isDefault': true,
            }),
            201,
          );
        }
        if (req.url.path == '/customer/cards' && req.method == 'GET') {
          return http.Response(
            jsonEncode([
              {
                'id': 'card-1',
                'cardholderName': 'Aryya Saha',
                'cardBrand': 'VISA',
                'cardLast4': '4242',
                'expiryMonth': 12,
                'expiryYear': 2028,
                'isDefault': true,
              },
            ]),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final service = CustomerGarageService(apiClient: _TestApiClient(client));
      final added = await service.addCard(
        cardholderName: 'Aryya Saha',
        cardBrand: 'visa',
        cardLast4: '4242',
        expiryMonth: 12,
        expiryYear: 2028,
        isDefault: true,
      );
      expect(sentBody['cardBrand'], 'VISA');
      expect(sentBody['cardLast4'], '4242');
      expect(added.maskedNumber, '**** **** **** 4242');

      final cards = await service.getCards();
      expect(cards.length, 1);
      expect(cards.first.formattedExpiry, '12/28');
    });

    test('CustomerAddressDto.fromJson parses String Decimal latitude/longitude safely', () {
      final dto = CustomerAddressDto.fromJson({
        'id': 'addr-str',
        'firstName': 'Aryya',
        'lastName': 'Saha',
        'streetAddress': 'MG Road',
        'city': 'Dibrugarh',
        'zipCode': '786001',
        'phoneNumber': '9876543210',
        'email': 'a@b.com',
        'latitude': '27.4516489',
        'longitude': '94.8924275',
      });
      expect(dto.latitude, closeTo(27.4516489, 0.00001));
      expect(dto.longitude, closeTo(94.8924275, 0.00001));
    });
  });
}
