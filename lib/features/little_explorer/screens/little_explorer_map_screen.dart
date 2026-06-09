import 'package:flutter/material.dart';

import '../data/little_explorer_data.dart';
import '../models/explorer_zone.dart';
import 'explorer_zone_detail_screen.dart';

class LittleExplorerMapScreen extends StatefulWidget {
  const LittleExplorerMapScreen({super.key});

  @override
  State<LittleExplorerMapScreen> createState() =>
      _LittleExplorerMapScreenState();
}

class _LittleExplorerMapScreenState extends State<LittleExplorerMapScreen> {
  final List<ExplorerZone> _zones = littleExplorerZones;

  @override
  Widget build(BuildContext context) {
    final completed = _zones.fold<int>(
      0,
      (sum, zone) =>
          sum +
          zone.activities.where((activity) => activity.isCompleted).length,
    );
    final total =
        _zones.fold<int>(0, (sum, zone) => sum + zone.activities.length);
    final progress = total == 0 ? 0.0 : completed / total;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: const Color(0xFFEAF7EF),
      appBar: AppBar(
        title: const Text(
          'පුංචි ගවේෂකයා',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        backgroundColor: const Color(0xFF1B7F5A),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: isLandscape
            ? Row(
                children: [
                  SizedBox(
                    width: 330,
                    child: _ExplorerHeader(
                      completed: completed,
                      total: total,
                      progress: progress,
                    ),
                  ),
                  Expanded(
                      child: _ZoneGrid(zones: _zones, onChanged: _refresh)),
                ],
              )
            : Column(
                children: [
                  _ExplorerHeader(
                    completed: completed,
                    total: total,
                    progress: progress,
                  ),
                  Expanded(
                      child: _ZoneGrid(zones: _zones, onChanged: _refresh)),
                ],
              ),
      ),
    );
  }

  void _refresh() {
    if (mounted) setState(() {});
  }
}

class _ExplorerHeader extends StatelessWidget {
  const _ExplorerHeader({
    required this.completed,
    required this.total,
    required this.progress,
  });

  final int completed;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFB2DFDB), width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            children: [
              Text('🔎', style: TextStyle(fontSize: 48)),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'අපි අද වටපිටාව නිරීක්ෂණය කරමු.',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF124D3B),
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 11,
              backgroundColor: const Color(0xFFE0F2F1),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFF1B7F5A)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ගවේෂණ ප්‍රගතිය: $completed/$total',
            style: const TextStyle(
              color: Color(0xFF1B7F5A),
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoneGrid extends StatelessWidget {
  const _ZoneGrid({required this.zones, required this.onChanged});

  final List<ExplorerZone> zones;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return GridView.builder(
      padding: EdgeInsets.fromLTRB(16, isLandscape ? 16 : 0, 16, 16),
      itemCount: zones.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isLandscape ? 3 : 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        mainAxisExtent: isLandscape ? 178 : 188,
      ),
      itemBuilder: (context, index) {
        final zone = zones[index];
        final color = Color(zone.color);
        return Card(
          elevation: 2,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: color.withValues(alpha: 0.38), width: 3),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ExplorerZoneDetailScreen(zone: zone),
                ),
              );
              onChanged();
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(zone.icon, style: const TextStyle(fontSize: 38)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${(zone.progress * 100).round()}%',
                          style: TextStyle(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Text(
                    zone.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    zone.englishTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF526B62),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: zone.progress,
                      minHeight: 8,
                      backgroundColor: color.withValues(alpha: 0.12),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
