import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class TravelPlannerScreen extends StatefulWidget {
  const TravelPlannerScreen({super.key});

  @override
  State<TravelPlannerScreen> createState() => _TravelPlannerScreenState();
}

class _TravelPlannerScreenState extends State<TravelPlannerScreen>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> _india = [];
  List<Map<String, dynamic>> _foreign = [];
  Map<String, dynamic>? _selected;
  int _tabIndex = 0;
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 6, vsync: this);
    _load();
  }

  Future<void> _load() async {
    final india = await DatabaseService.getDestinations('India');
    final foreign = await DatabaseService.getDestinations('Foreign');
    setState(() {
      _india = india;
      _foreign = foreign;
    });
    if (_selected != null) {
      final updated = await DatabaseService.getDestination(_selected!['id'] as int);
      setState(() => _selected = updated);
    }
  }

  Future<void> _addDestination(String region) async {
    final nameCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Add $region Destination'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(hintText: 'Place name')),
            const SizedBox(height: 12),
            TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(hintText: 'Note')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      await DatabaseService.addDestination(
          nameCtrl.text.trim(), region, noteCtrl.text.trim());
      _load();
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SafeArea(
        child: _selected == null ? _listView() : _detailView(),
      ),
    );
  }

  Widget _listView() {
    return ListView(
      padding: const EdgeInsets.only(bottom: 30),
      children: [
        PageHeader(
          title: '✈️ Travel Planner',
          subtitle: 'India & Foreign trips with expense tracking',
          onBack: () => Navigator.pop(context),
        ),
        _regionSection('India', _india, AppTheme.accent),
        _regionSection('Foreign', _foreign, AppTheme.secondary),
      ],
    );
  }

  Widget _regionSection(
      String region, List<Map<String, dynamic>> items, Color color) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(region,
                  style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: color)),
              ElevatedButton.icon(
                onPressed: () => _addDestination(region),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            Text('No destinations yet',
                style: TextStyle(color: Colors.grey.shade500)),
          ...items.map((d) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.15),
                  child: Icon(Icons.place, color: color, size: 20),
                ),
                title: Text(d['name'],
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: (d['note'] as String?)?.isNotEmpty == true
                    ? Text(d['note'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis)
                    : null,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => setState(() {
                  _selected = d;
                  _tabIndex = 0;
                  _tabCtrl.index = 0;
                }),
              )),
        ],
      ),
    );
  }

  Widget _detailView() {
    final id = _selected!['id'] as int;
    return Column(
      children: [
        PageHeader(
          title: _selected!['name'] as String,
          subtitle: _selected!['region'] as String,
          onBack: () => setState(() => _selected = null),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: TabBar(
            controller: _tabCtrl,
            isScrollable: true,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.grey.shade600,
            indicator: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            onTap: (i) => setState(() => _tabIndex = i),
            tabs: const [
              Tab(text: '📝 Notes'),
              Tab(text: '🗺️ Places'),
              Tab(text: '💰 Expenses'),
              Tab(text: '📊 Budget'),
              Tab(text: '🎒 Packing'),
              Tab(text: '📌 Others'),
            ],
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _tabIndex,
            children: [
              _NotesTab(destId: id, note: _selected!['note'] as String? ?? '', onSaved: _load),
              _PlacesTab(destId: id),
              _ExpensesTab(destId: id),
              _BudgetTab(destId: id),
              _PackingTab(destId: id),
              _OthersTab(destId: id),
            ],
          ),
        ),
      ],
    );
  }
}

class _NotesTab extends StatefulWidget {
  final int destId;
  final String note;
  final VoidCallback onSaved;

  const _NotesTab(
      {required this.destId, required this.note, required this.onSaved});

  @override
  State<_NotesTab> createState() => _NotesTabState();
}

class _NotesTabState extends State<_NotesTab> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.note);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          controller: _ctrl,
          maxLines: 8,
          decoration: const InputDecoration(hintText: 'Trip notes...'),
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          label: 'Save Notes',
          onPressed: () async {
            await DatabaseService.updateDestinationNotes(widget.destId, _ctrl.text);
            widget.onSaved();
          },
        ),
      ],
    );
  }
}

class _PlacesTab extends StatefulWidget {
  final int destId;
  const _PlacesTab({required this.destId});

  @override
  State<_PlacesTab> createState() => _PlacesTabState();
}

class _PlacesTabState extends State<_PlacesTab> {
  List<Map<String, dynamic>> _items = [];
  final _nameCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _items = await DatabaseService.getTripPlaces(widget.destId);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return _ListTab(
      addHint: 'Place name',
      controller: _nameCtrl,
      onAdd: () async {
        if (_nameCtrl.text.trim().isEmpty) return;
        await DatabaseService.addTripPlace(
            widget.destId, _nameCtrl.text.trim(), '');
        _nameCtrl.clear();
        _load();
      },
      items: _items,
      titleKey: 'name',
      checkedKey: 'visited',
      onToggle: (id, v) async {
        await DatabaseService.toggleVisited(id, v);
        _load();
      },
      onDelete: (id) async {
        await DatabaseService.deleteTripPlace(id);
        _load();
      },
    );
  }
}

class _ExpensesTab extends StatefulWidget {
  final int destId;
  const _ExpensesTab({required this.destId});

  @override
  State<_ExpensesTab> createState() => _ExpensesTabState();
}

class _ExpensesTabState extends State<_ExpensesTab> {
  List<Map<String, dynamic>> _items = [];
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _items = await DatabaseService.getTravelExpenses(widget.destId);
    setState(() {});
  }

  double get _total =>
      _items.fold(0.0, (s, i) => s + (i['amount'] as num).toDouble());

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
                child: TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(hintText: 'Expense name'))),
            const SizedBox(width: 8),
            SizedBox(
              width: 100,
              child: TextField(
                controller: _amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(hintText: '₹'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        PrimaryButton(
          label: 'Add Expense',
          onPressed: () async {
            if (_nameCtrl.text.trim().isEmpty) return;
            await DatabaseService.addTravelExpense(
              widget.destId,
              _nameCtrl.text.trim(),
              double.tryParse(_amountCtrl.text) ?? 0,
              '',
            );
            _nameCtrl.clear();
            _amountCtrl.clear();
            _load();
          },
        ),
        const SizedBox(height: 16),
        Text('Total: ₹ ${_total.toStringAsFixed(2)}',
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: AppTheme.primary)),
        ..._items.map((i) => _amountTile(i, 'name', () async {
              await DatabaseService.deleteTravelExpense(i['id'] as int);
              _load();
            })),
      ],
    );
  }
}

class _BudgetTab extends StatefulWidget {
  final int destId;
  const _BudgetTab({required this.destId});

  @override
  State<_BudgetTab> createState() => _BudgetTabState();
}

class _BudgetTabState extends State<_BudgetTab> {
  List<Map<String, dynamic>> _items = [];
  final _catCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _items = await DatabaseService.getTravelBudgets(widget.destId);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
                child: TextField(
                    controller: _catCtrl,
                    decoration: const InputDecoration(hintText: 'Category'))),
            const SizedBox(width: 8),
            SizedBox(
              width: 100,
              child: TextField(
                controller: _amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(hintText: '₹'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        PrimaryButton(
          label: 'Add Budget',
          onPressed: () async {
            if (_catCtrl.text.trim().isEmpty) return;
            await DatabaseService.addTravelBudget(
              widget.destId,
              _catCtrl.text.trim(),
              double.tryParse(_amountCtrl.text) ?? 0,
              '',
            );
            _catCtrl.clear();
            _amountCtrl.clear();
            _load();
          },
        ),
        ..._items.map((i) => _amountTile(i, 'category', () async {
              await DatabaseService.deleteTravelBudget(i['id'] as int);
              _load();
            })),
      ],
    );
  }
}

class _PackingTab extends StatefulWidget {
  final int destId;
  const _PackingTab({required this.destId});

  @override
  State<_PackingTab> createState() => _PackingTabState();
}

class _PackingTabState extends State<_PackingTab> {
  List<Map<String, dynamic>> _items = [];
  final _itemCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _items = await DatabaseService.getPackingItems(widget.destId);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return _ListTab(
      addHint: 'Item to pack',
      controller: _itemCtrl,
      onAdd: () async {
        if (_itemCtrl.text.trim().isEmpty) return;
        await DatabaseService.addPackingItem(
            widget.destId, _itemCtrl.text.trim(), '');
        _itemCtrl.clear();
        _load();
      },
      items: _items,
      titleKey: 'item',
      checkedKey: 'packed',
      onToggle: (id, v) async {
        await DatabaseService.togglePacked(id, v);
        _load();
      },
      onDelete: (id) async {
        await DatabaseService.deletePackingItem(id);
        _load();
      },
    );
  }
}

class _OthersTab extends StatefulWidget {
  final int destId;
  const _OthersTab({required this.destId});

  @override
  State<_OthersTab> createState() => _OthersTabState();
}

class _OthersTabState extends State<_OthersTab> {
  List<Map<String, dynamic>> _items = [];
  final _titleCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _items = await DatabaseService.getTripOthers(widget.destId);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(hintText: 'Title')),
        const SizedBox(height: 12),
        PrimaryButton(
          label: 'Add Item',
          onPressed: () async {
            if (_titleCtrl.text.trim().isEmpty) return;
            await DatabaseService.addTripOther(
                widget.destId, _titleCtrl.text.trim(), '');
            _titleCtrl.clear();
            _load();
          },
        ),
        ..._items.map((i) => ListTile(
              title: Text(i['title'] as String),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: () async {
                  await DatabaseService.deleteTripOther(i['id'] as int);
                  _load();
                },
              ),
            )),
      ],
    );
  }
}

Widget _amountTile(
    Map<String, dynamic> item, String key, VoidCallback onDelete) {
  return SectionCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Row(
      children: [
        Expanded(child: Text(item[key] as String)),
        Text('₹ ${(item['amount'] as num).toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          onPressed: onDelete,
        ),
      ],
    ),
  );
}

class _ListTab extends StatelessWidget {
  final String addHint;
  final TextEditingController controller;
  final VoidCallback onAdd;
  final List<Map<String, dynamic>> items;
  final String titleKey;
  final String checkedKey;
  final Future<void> Function(int, bool) onToggle;
  final Future<void> Function(int) onDelete;

  const _ListTab({
    required this.addHint,
    required this.controller,
    required this.onAdd,
    required this.items,
    required this.titleKey,
    required this.checkedKey,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
            controller: controller,
            decoration: InputDecoration(hintText: addHint)),
        const SizedBox(height: 12),
        PrimaryButton(label: 'Add', onPressed: onAdd),
        ...items.map((i) => CheckboxListTile(
              value: (i[checkedKey] as int) == 1,
              onChanged: (v) => onToggle(i['id'] as int, v ?? false),
              title: Text(i[titleKey] as String),
              secondary: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: () => onDelete(i['id'] as int),
              ),
              controlAffinity: ListTileControlAffinity.leading,
            )),
      ],
    );
  }
}
