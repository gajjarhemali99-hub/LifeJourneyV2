import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/currency_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class CurrencyConverterScreen extends StatefulWidget {
  const CurrencyConverterScreen({super.key});

  @override
  State<CurrencyConverterScreen> createState() =>
      _CurrencyConverterScreenState();
}

class _CurrencyConverterScreenState extends State<CurrencyConverterScreen> {
  final _amountCtrl = TextEditingController();
  String _currency = 'USD';
  String? _converted;
  String? _rate;
  String? _rateDate;
  String? _error;
  bool _loading = false;

  Future<void> _convert() async {
    final raw = _amountCtrl.text.trim();
    final amount = double.tryParse(raw);
    if (amount == null || amount < 0) {
      setState(() => _error = 'Please enter a valid positive amount.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _converted = null;
    });

    try {
      final result = await CurrencyService.fetchRate(_currency);
      final converted = amount * result.rate;
      setState(() {
        _converted = NumberFormat('#,##0.00').format(converted);
        _rate = result.rate
            .toStringAsFixed(4)
            .replaceAll(RegExp(r'0+$'), '')
            .replaceAll(RegExp(r'\.$'), '');
        _rateDate = result.date;
      });
    } catch (_) {
      setState(() =>
          _error = 'Could not fetch exchange rates. Please try again later.');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 30),
          children: [
            PageHeader(
              title: '💱 Currency Converter',
              subtitle:
                  'Convert any currency to Indian Rupees (INR) using live exchange rates',
              onBack: () => Navigator.pop(context),
            ),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Amount',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _amountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      hintText: 'Enter amount',
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text('From Currency',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _currency,
                    decoration: const InputDecoration(),
                    items: CurrencyService.currencies
                        .map((c) => DropdownMenuItem(
                              value: c.$1,
                              child: Text('${c.$1} – ${c.$2}'),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _currency = v!),
                  ),
                  const SizedBox(height: 22),
                  PrimaryButton(
                    label: _loading ? 'Converting...' : 'Convert to ₹ INR',
                    onPressed: _loading ? null : _convert,
                  ),
                  if (_converted != null) ...[
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFFFFF5F9),
                            const Color(0xFFF0F8FF),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        children: [
                          Text('Converted Amount',
                              style: TextStyle(color: Colors.grey.shade600)),
                          const SizedBox(height: 6),
                          Text(
                            '₹ $_converted',
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '1 $_currency = ₹ $_rate INR'
                            '${_rateDate != null ? ' (as of $_rateDate)' : ''}',
                            style: TextStyle(
                                color: Colors.grey.shade600, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0F0),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(_error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red)),
                    ),
                  ],
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Rates provided by Frankfurter API • Updated daily',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
