import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'expense_calendar_screen.dart';
import 'expenses_screen.dart';
import 'monthly_notes_screen.dart';
import 'travel_planner_screen.dart';
import 'currency_converter_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _modules = [
    (
      icon: '💰',
      title: 'Expense Manager',
      description: 'Yearly calendar 2026–2046 for monthly expense & saving',
      route: ExpenseCalendarScreen(),
    ),
    (
      icon: '🛍️',
      title: 'Want vs Need Shopping',
      description: 'Decide if shopping is really needed',
      route: ExpensesScreen(),
    ),
    (
      icon: '✈️',
      title: 'Travel Planner',
      description: 'India & Foreign trips with expense tracking',
      route: TravelPlannerScreen(),
    ),
    (
      icon: '📖',
      title: 'Expense Notebook',
      description: 'Daily, Monthly & Yearly notes and expense journal',
      route: MonthlyNotesScreen(),
    ),
    (
      icon: '💱',
      title: 'Currency Converter',
      description: 'Convert foreign currency to Indian Rupees (INR)',
      route: CurrencyConverterScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(28),
                decoration: AppTheme.cardDecoration,
                child: const Column(
                  children: [
                    Text(
                      '✨ LifeJourney',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Live beautifully • Save wisely • Travel freely 🌸',
                      style: TextStyle(color: Colors.grey, fontSize: 15),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              sliver: SliverList.separated(
                itemCount: _modules.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, i) {
                  final m = _modules[i];
                  return ModuleCard(
                    icon: m.icon,
                    title: m.title,
                    description: m.description,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => m.route),
                    ),
                  );
                },
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: 30),
                child: Center(
                  child: Text(
                    '✨ Every small step builds a bigger adventure ✨',
                    style: TextStyle(
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
