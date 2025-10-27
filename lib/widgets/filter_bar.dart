import 'package:flutter/material.dart';

enum TransactionFilterType { all, income, expense }

class FilterBar extends StatelessWidget {

  const FilterBar({
    Key? key,
    required this.selectedType,
    required this.onTypeChanged,
    this.categories = const [],
    required this.onCategorySelected,
  }) : super(key: key);
  final TransactionFilterType selectedType;
  final ValueChanged<TransactionFilterType> onTypeChanged;
  final List<String> categories;
  final ValueChanged<String?> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ChoiceChip(
              label: const Text('All'),
              selected: selectedType == TransactionFilterType.all,
              onSelected: (_) => onTypeChanged(TransactionFilterType.all),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Income'),
              selected: selectedType == TransactionFilterType.income,
              onSelected: (_) => onTypeChanged(TransactionFilterType.income),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Expense'),
              selected: selectedType == TransactionFilterType.expense,
              onSelected: (_) => onTypeChanged(TransactionFilterType.expense),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () {},
              tooltip: 'More filters',
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              final cat = categories[index];
              return ActionChip(
                label: Text(cat),
                onPressed: () => onCategorySelected(cat),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemCount: categories.length,
          ),
        ),
      ],
    );
  }
}
