import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  List<Map<String, dynamic>> _needs = [];
  List<Map<String, dynamic>> _wants = [];
  String _activeTab = 'Need';
  final _nameCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final needs = await DatabaseService.getExpenses('Need');
    final wants = await DatabaseService.getExpenses('Want');
    setState(() {
      _needs = needs;
      _wants = wants;
    });
  }

  Future<void> _add() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    await DatabaseService.addExpense(
      _nameCtrl.text.trim(),
      _activeTab,
      _noteCtrl.text.trim(),
    );
    _nameCtrl.clear();
    _noteCtrl.clear();
    _load();
  }

  Future<void> _delete(int id) async {
    await DatabaseService.deleteExpense(id);
    _load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _activeTab == 'Need' ? _needs : _wants;

    return GradientScaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 30),
          children: [
            PageHeader(
              title: '🛍️ Want vs Need Shopping',
              subtitle: 'Decide if shopping is really needed',
              onBack: () => Navigator.pop(context),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  _tabBtn('Need', const Color(0xFF61C8FF)),
                  const SizedBox(width: 12),
                  _tabBtn('Want', const Color(0xFFFF6B9D)),
                ],
              ),
            ),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      hintText: 'Item name',
                      prefixIcon: Icon(Icons.shopping_bag_outlined,
                          color: _activeTab == 'Need'
                              ? AppTheme.accent
                              : AppTheme.secondary),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _noteCtrl,
                    decoration: const InputDecoration(hintText: 'Note (optional)'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Add to $_activeTab',
                    color: _activeTab == 'Need'
                        ? AppTheme.accent
                        : AppTheme.secondary,
                    onPressed: _add,
                  ),
                ],
              ),
            ),
            ...items.map((item) => _itemCard(item)),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(
                  child: Text('No items yet',
                      style: TextStyle(color: Colors.grey)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _tabBtn(String label, Color color) {
    final active = _activeTab == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: active ? color : Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
              ),
            ],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: active ? Colors.white : Colors.grey.shade700,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _itemCard(Map<String, dynamic> item) {
    return SectionCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: (item['expense_type'] == 'Need'
                      ? AppTheme.accent
                      : AppTheme.secondary)
                  .withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.shopping_bag_rounded,
              color: item['expense_type'] == 'Need'
                  ? AppTheme.accent
                  : AppTheme.secondary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['name'],
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                if ((item['note'] as String?)?.isNotEmpty == true)
                  Text(item['note'],
                      style: TextStyle(
                          color: Colors.grey.shade600, fontSize: 13)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _delete(item['id'] as int),
          ),
        ],
      ),
    );
  }
}
