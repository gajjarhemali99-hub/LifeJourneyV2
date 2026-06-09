import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class MonthlyNotesScreen extends StatefulWidget {
  const MonthlyNotesScreen({super.key});

  @override
  State<MonthlyNotesScreen> createState() => _MonthlyNotesScreenState();
}

class _MonthlyNotesScreenState extends State<MonthlyNotesScreen> {
  String _selected = 'January';
  final _noteCtrl = TextEditingController();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNote();
  }

  Future<void> _loadNote() async {
    setState(() => _loading = true);
    final note = await DatabaseService.getMonthlyNote(_selected);
    _noteCtrl.text = note?['note'] as String? ?? '';
    setState(() => _loading = false);
  }

  Future<void> _save() async {
    await DatabaseService.saveMonthlyNote(_selected, _noteCtrl.text);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved note for $_selected'),
          backgroundColor: AppTheme.primary,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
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
              title: '📖 Expense Notebook',
              subtitle: 'Daily, Monthly & Yearly notes and expense journal',
              onBack: () => Navigator.pop(context),
            ),
            SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: DatabaseService.months.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final month = DatabaseService.months[i];
                  final active = month == _selected;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selected = month);
                      _loadNote();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: active ? AppTheme.primaryGradient : null,
                        color: active ? null : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Text(
                        month.substring(0, 3),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: active ? Colors.white : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$_selected Notes',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _noteCtrl,
                          maxLines: 10,
                          decoration: const InputDecoration(
                            hintText: 'Write your monthly expense notes...',
                          ),
                        ),
                        const SizedBox(height: 18),
                        PrimaryButton(label: 'Save Note', onPressed: _save),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
