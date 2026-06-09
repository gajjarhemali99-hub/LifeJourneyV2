import 'dart:convert';
import 'package:http/http.dart' as http;

class CurrencyService {
  static const currencies = [
    ('USD', 'US Dollar'),
    ('EUR', 'Euro'),
    ('GBP', 'British Pound'),
    ('JPY', 'Japanese Yen'),
    ('AUD', 'Australian Dollar'),
    ('CAD', 'Canadian Dollar'),
    ('SGD', 'Singapore Dollar'),
    ('AED', 'UAE Dirham'),
    ('CHF', 'Swiss Franc'),
    ('CNY', 'Chinese Yuan'),
    ('HKD', 'Hong Kong Dollar'),
    ('NZD', 'New Zealand Dollar'),
    ('THB', 'Thai Baht'),
    ('MYR', 'Malaysian Ringgit'),
    ('SAR', 'Saudi Riyal'),
    ('QAR', 'Qatari Riyal'),
    ('KRW', 'South Korean Won'),
    ('IDR', 'Indonesian Rupiah'),
    ('PHP', 'Philippine Peso'),
    ('VND', 'Vietnamese Dong'),
  ];

  static Future<({double rate, String date})> fetchRate(String from) async {
    final url = Uri.parse(
        'https://api.frankfurter.app/latest?from=$from&to=INR');
    final response = await http.get(
      url,
      headers: {'User-Agent': 'LifeJourney/1.0'},
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch rates');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final rate = (data['rates'] as Map<String, dynamic>)['INR'] as num;
    return (rate: rate.toDouble(), date: data['date'] as String);
  }
}
