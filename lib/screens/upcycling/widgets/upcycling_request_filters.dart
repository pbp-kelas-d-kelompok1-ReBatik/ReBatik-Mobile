import 'package:flutter/material.dart';

import '../../../core/widgets/primary_action_button.dart';
import '../models/upcycling_request.dart';

enum RequestSort {
  newest('Terbaru'),
  oldest('Terlama'),
  quantity('Jumlah terbanyak');

  const RequestSort(this.label);

  final String label;

  int compare(UpcyclingRequest left, UpcyclingRequest right) => switch (this) {
    newest => right.createdAt.compareTo(left.createdAt),
    oldest => left.createdAt.compareTo(right.createdAt),
    quantity => right.quantity.compareTo(left.quantity),
  };
}

typedef RequestFilters = ({String query, String category, RequestSort sort});

const defaultRequestFilters = (
  query: '',
  category: '',
  sort: RequestSort.newest,
);

class UpcyclingRequestFiltersSheet extends StatefulWidget {
  const UpcyclingRequestFiltersSheet({
    required this.filters,
    required this.categories,
    super.key,
  });

  final RequestFilters filters;
  final List<String> categories;

  @override
  State<UpcyclingRequestFiltersSheet> createState() =>
      _UpcyclingRequestFiltersSheetState();
}

class _UpcyclingRequestFiltersSheetState
    extends State<UpcyclingRequestFiltersSheet> {
  late final _query = TextEditingController(text: widget.filters.query);
  late String _category = widget.filters.category;
  late RequestSort _sort = widget.filters.sort;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.categories;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Filter lainnya',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _query,
              decoration: const InputDecoration(
                labelText: 'Cari permintaan',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: categories.contains(_category) ? _category : '',
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: [
                const DropdownMenuItem(
                  value: '',
                  child: Text('Semua kategori'),
                ),
                for (final item in categories)
                  DropdownMenuItem(value: item, child: Text(item)),
              ],
              onChanged: (value) => _category = value ?? '',
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<RequestSort>(
              initialValue: _sort,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Urutan'),
              items: [
                for (final item in RequestSort.values)
                  DropdownMenuItem(value: item, child: Text(item.label)),
              ],
              onChanged: (value) => _sort = value ?? RequestSort.newest,
            ),
            const SizedBox(height: 16),
            PrimaryActionButton(
              label: 'Terapkan',
              onPressed: () => Navigator.pop<RequestFilters>(context, (
                query: _query.text.trim(),
                category: _category,
                sort: _sort,
              )),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, defaultRequestFilters),
              child: const Text('Reset filter'),
            ),
          ],
        ),
      ),
    );
  }
}
