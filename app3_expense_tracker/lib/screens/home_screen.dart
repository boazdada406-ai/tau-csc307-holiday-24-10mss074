import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../utils/format.dart';
import '../widgets/summary_card.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Transaction> _transactions = [];
  TransactionType? _typeFilter; // null means all types
  String? _categoryFilter; // null means all categories

  double _total(TransactionType type) => _transactions
      .where((t) => t.type == type)
      .fold(0.0, (sum, t) => sum + t.amount);

  List<Transaction> get _filtered => _transactions.where((t) {
        final typeOk = _typeFilter == null || t.type == _typeFilter;
        final categoryOk =
            _categoryFilter == null || t.category == _categoryFilter;
        return typeOk && categoryOk;
      }).toList();

  Future<void> _addTransaction() async {
    final result = await Navigator.push<Transaction>(
      context,
      MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
    );
    if (result == null || !mounted) return;
    setState(() {
      _transactions.add(result);
      _transactions.sort((a, b) => b.date.compareTo(a.date));
    });
  }

  void _delete(Transaction transaction) {
    final index = _transactions.indexOf(transaction);
    setState(() => _transactions.removeAt(index));

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted "${transaction.title}"'),
        showCloseIcon: true,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            if (!mounted) return;
            setState(() {
              final position = index.clamp(0, _transactions.length);
              _transactions.insert(position, transaction);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _filtered;

    return Scaffold(
      appBar: AppBar(title: const Text('Holiday Spending')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTransaction,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      // The header is item 0, so the whole screen scrolls and never overflows.
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: visible.isEmpty ? 2 : visible.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) return _buildHeader();
          if (visible.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('No transactions to show.')),
            );
          }
          return _buildTile(visible[index - 1]);
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        SummaryCard(
          income: _total(TransactionType.income),
          expense: _total(TransactionType.expense),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _typeChip('All', null),
              _typeChip('Income', TransactionType.income),
              _typeChip('Expense', TransactionType.expense),
              DropdownButton<String?>(
                value: _categoryFilter,
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('All categories'),
                  ),
                  for (final c in categories)
                    DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (value) => setState(() => _categoryFilter = value),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _typeChip(String label, TransactionType? type) {
    return ChoiceChip(
      label: Text(label),
      selected: _typeFilter == type,
      onSelected: (_) => setState(() => _typeFilter = type),
    );
  }

  Widget _buildTile(Transaction t) {
    final color = t.isIncome ? Colors.green : Colors.red;

    return Dismissible(
      key: ValueKey(t.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _delete(t),
      child: ListTile(
        leading: Icon(
          t.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
          color: color,
        ),
        title: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${t.category} • ${formatDate(t.date)}'),
        trailing: Text(
          '${t.isIncome ? '+' : '-'}${formatMoney(t.amount)}',
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
