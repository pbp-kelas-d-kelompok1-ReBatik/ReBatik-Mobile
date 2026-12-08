import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/widgets/primary_action_button.dart';

import '../marketplace_style.dart';
import '../models/dropoff_point.dart';
import '../services/marketplace_service.dart';
import 'async_states.dart';

// Bottom sheet pilih lokasi Drop-off Point untuk checkout. Semua lokasi
// dimuat sekali, lalu pencarian dan filter kota berjalan di perangkat.
Future<DropOffPoint?> showDropOffPicker(
  BuildContext context, {
  required MarketplaceService service,
  DropOffPoint? selected,
}) {
  return showModalBottomSheet<DropOffPoint>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _DropOffPickerSheet(service: service, selected: selected),
  );
}

class _DropOffPickerSheet extends StatefulWidget {
  const _DropOffPickerSheet({required this.service, this.selected});

  final MarketplaceService service;
  final DropOffPoint? selected;

  @override
  State<_DropOffPickerSheet> createState() => _DropOffPickerSheetState();
}

class _DropOffPickerSheetState extends State<_DropOffPickerSheet> {
  late Future<List<DropOffPoint>> _future = widget.service.fetchDropOffPoints();
  late DropOffPoint? _picked = widget.selected;
  String _query = '';
  String _city = '';

  bool _match(DropOffPoint point) {
    final q = _query.trim().toLowerCase();
    final inCity = _city.isEmpty || point.city == _city;
    final inQuery =
        q.isEmpty ||
        point.name.toLowerCase().contains(q) ||
        point.address.toLowerCase().contains(q);
    return inCity && inQuery;
  }

  Widget _buildList(
    AsyncSnapshot<List<DropOffPoint>> snapshot,
    List<DropOffPoint> shown,
  ) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot.hasError) {
      return ErrorRetry(
        message: snapshot.error.toString(),
        onRetry: () => setState(() {
          _future = widget.service.fetchDropOffPoints();
        }),
      );
    }
    if (shown.isEmpty) {
      return const EmptyState(
        icon: Icons.location_off_outlined,
        message: 'Tidak ada Drop-off Point yang cocok.',
      );
    }
    return ListView.separated(
      itemCount: shown.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, i) => _PointTile(
        point: shown[i],
        selected: shown[i].id == _picked?.id,
        onTap: () => setState(() => _picked = shown[i]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.85;
    return Container(
      height: height,
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: MarketplaceColors.summary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: MarketplaceColors.sheetBorder, width: 2),
        ),
      ),
      child: FutureBuilder<List<DropOffPoint>>(
        future: _future,
        builder: (context, snapshot) {
          final points = snapshot.data ?? const <DropOffPoint>[];
          final cities = {for (final p in points) p.city}.toList()..sort();
          final shown = points.where(_match).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.shareDragHandle,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pilih Drop-off Point',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: AppColors.navbarInk,
                          ),
                        ),
                        Text(
                          '${points.length} lokasi ReBatik tersedia',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.brownMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: AppColors.brown),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Cari nama lokasi atau alamat',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: AppColors.upcyclingSurface,
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: const BorderSide(
                      color: MarketplaceColors.surfaceBorder,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: const BorderSide(
                      color: MarketplaceColors.surfaceBorder,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final city in ['', ...cities]) ...[
                      ChoiceChip(
                        label: Text(city.isEmpty ? 'Semua' : city),
                        selected: _city == city,
                        onSelected: (_) => setState(() => _city = city),
                        showCheckmark: false,
                        shape: const StadiumBorder(),
                        side: BorderSide(
                          color: _city == city
                              ? MarketplaceColors.sheetBorder
                              : MarketplaceColors.surfaceBorder,
                        ),
                        backgroundColor: AppColors.upcyclingSurface,
                        selectedColor: AppColors.navbarInk,
                        labelStyle: TextStyle(
                          fontSize: 15,
                          fontWeight: _city == city
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: _city == city
                              ? AppColors.creamLight
                              : AppColors.brown,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(child: _buildList(snapshot, shown)),
              const SizedBox(height: 14),
              PrimaryActionButton(
                label: 'Pilih Lokasi Ini',
                trailingIcon: Icons.arrow_forward,
                expand: true,
                padding: const EdgeInsets.symmetric(vertical: 16),
                onPressed: _picked == null
                    ? null
                    : () => Navigator.pop(context, _picked),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PointTile extends StatelessWidget {
  const _PointTile({
    required this.point,
    required this.selected,
    required this.onTap,
  });

  final DropOffPoint point;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? MarketplaceColors.selected : AppColors.upcyclingSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected
              ? AppColors.navbarCopper
              : MarketplaceColors.surfaceBorder,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          point.name,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.w600,
                            color: AppColors.navbarInk,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.upcyclingSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            point.city,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.brownDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      point.address,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.3,
                        color: AppColors.brownDark,
                      ),
                    ),
                    if (point.operatingHours.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule,
                            size: 14,
                            color: AppColors.brownMuted,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            point.operatingHours,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.brownMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? AppColors.navbarInk : AppColors.brownMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
