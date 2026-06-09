import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ExpenseCalendarScreen extends StatefulWidget {
  const ExpenseCalendarScreen({super.key});

  @override
  State<ExpenseCalendarScreen> createState() => _ExpenseCalendarScreenState();
}

class _ExpenseCalendarScreenState extends State<ExpenseCalendarScreen> {
  int _year = 2026;
  final _years = List.generate(21, (i) => 2026 + i);
  Map<String, Map<String, dynamic>> _summaries = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await DatabaseService.getYearSummaries(_year);
    final map = <String, Map<String, dynamic>>{};
    for (final r in rows) {
      map[r['month'] as String] = r;
    }
    setState(() => _summaries = map);
  }

  Future<void> _saveMonth(String month, double expense, double saving, String note) async {
    await DatabaseService.saveYearlySummary(_year, month, expense, saving, note);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved $month $_year'),
          backgroundColor: AppTheme.accent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: PageHeader(
                title: '💰 Expense Manager',
                subtitle: 'Yearly calendar 2026–2046 for monthly expense & saving',
                onBack: () => Navigator.pop(context),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _years.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final y = _years[i];
                    final active = y == _year;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _year = y);
                        _load();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          color: active ? AppTheme.accent : Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Text(
                          '$y',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: active ? Colors.white : Colors.grey.shade800,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: MediaQuery.of(context).size.width > 600 ? 2 : 1,
                  mainAxisExtent: 280,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _MonthCard(
                    month: DatabaseService.months[i],
                    year: _year,
                    data: _summaries[DatabaseService.months[i]],
                    onSave: _saveMonth,
                  ),
                  childCount: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthCard extends StatefulWidget {
  final String month;
  final int year;
  final Map<String, dynamic>? data;
  final Future<void> Function(String, double, double, String) onSave;

  const _MonthCard({
    required this.month,
    required this.year,
    this.data,
    required this.onSave,
  });

  @override
  State<_MonthCard> createState() => _MonthCardState();
}

class _MonthCardState extends State<_MonthCard> {
  late final TextEditingController _expenseCtrl;
  late final TextEditingController _savingCtrl;
  late final TextEditingController _noteCtrl;

  @override
  void initState() {
    super.initState();
    _expenseCtrl = TextEditingController(
        text: widget.data?['expense']?.toString() ?? '');
    _savingCtrl = TextEditingController(
        text: widget.data?['saving']?.toString() ?? '');
    _noteCtrl =
        TextEditingController(text: widget.data?['note'] as String? ?? '');
  }

  @override
  void didUpdateWidget(_MonthCard old) {
    super.didUpdateWidget(old);
    if (old.data != widget.data) {
      _expenseCtrl.text = widget.data?['expense']?.toString() ?? '';
      _savingCtrl.text = widget.data?['saving']?.toString() ?? '';
      _noteCtrl.text = widget.data?['note'] as String? ?? '';
    }
  }

  @override
  void dispose() {
    _expenseCtrl.dispose();
    _savingCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  double _parse(String s) => double.tryParse(s.replaceAll(',', '')) ?? 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.month,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                      fontSize: 15)),
              Text(widget.month.substring(0, 3).toUpperCase(),
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 10),
          _field('Expense ₹', _expenseCtrl),
          const SizedBox(height: 8),
          _field('Saving ₹', _savingCtrl),
          const SizedBox(height: 8),
          TextField(
            controller: _noteCtrl,
            maxLines: 2,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Note',
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => widget.onSave(
                widget.month,
                _parse(_expenseCtrl.text),
                _parse(_savingCtrl.text),
                _noteCtrl.text,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Save'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl) {
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(label,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
        ),
        Expanded(
          child: TextField(
            controller: ctrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
