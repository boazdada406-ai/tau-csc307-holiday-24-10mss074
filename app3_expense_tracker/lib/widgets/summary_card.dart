import 'package:material_ui/material_ui.dart';

import '../utils/format.dart';

class SummaryCard extends StatelessWidget {
  final double income;
  final double expense;

  const SummaryCard({super.key, required this.income, required this.expense});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Remaining balance'),
            FittedBox(
              child: Text(
                formatMoney(income - expense),
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _total('Income', income, Colors.green),
                const SizedBox(width: 12),
                _total('Expenses', expense, Colors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _total(String label, double value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(label),
          FittedBox(
            child: Text(
              formatMoney(value),
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
