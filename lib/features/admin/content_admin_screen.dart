import 'package:flutter/material.dart';

import '../../core/content/content_flag_service.dart';

/// Super-admin control panel: switch any activity / story / theme on or off for
/// every user. The list comes from the backend catalog; flipping a switch
/// persists the flag (PATCH /content/flags/:key) so every app hides or shows
/// that content on its next launch/refresh.
class ContentAdminScreen extends StatefulWidget {
  const ContentAdminScreen({super.key, ContentFlagService? service})
      : _service = service;

  final ContentFlagService? _service;

  @override
  State<ContentAdminScreen> createState() => _ContentAdminScreenState();
}

class _ContentAdminScreenState extends State<ContentAdminScreen> {
  late final ContentFlagService _service =
      widget._service ?? ContentFlagService();

  List<ContentCatalogGroup> _groups = const [];
  bool _loading = true;
  String? _error;

  /// Keys currently being saved — disables their switch to avoid double taps.
  final Set<String> _saving = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final groups = await _service.fetchCatalog();
      if (!mounted) return;
      setState(() {
        _groups = groups;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _toggle(ContentCatalogItem item, bool enabled) async {
    final previous = item.enabled;
    setState(() {
      item.enabled = enabled; // Optimistic.
      _saving.add(item.key);
    });
    try {
      await _service.setFlag(item.key, enabled);
    } catch (e) {
      if (!mounted) return;
      setState(() => item.enabled = previous); // Roll back.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _saving.remove(item.key));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('අන්තර්ගත පාලනය'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'නැවුම් කරන්න',
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 48),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('නැවත උත්සාහ කරන්න'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'ක්‍රියාකාරකම්, කතා සහ තේමා සක්‍රිය/අක්‍රිය කරන්න. '
            'අක්‍රිය කළ දේ දරුවන්ට පෙනෙන්නේ නැත.',
            style: TextStyle(fontSize: 13, color: Colors.black54),
          ),
        ),
        for (final group in _groups) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              group.group,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0D5C49),
              ),
            ),
          ),
          for (final item in group.items)
            SwitchListTile(
              title: Text(item.label),
              subtitle: Text(
                item.enabled ? 'සක්‍රියයි' : 'අක්‍රියයි',
                style: TextStyle(
                  color: item.enabled
                      ? const Color(0xFF0D8B6F)
                      : const Color(0xFFB45309),
                  fontWeight: FontWeight.w600,
                ),
              ),
              value: item.enabled,
              onChanged: _saving.contains(item.key)
                  ? null
                  : (v) => _toggle(item, v),
            ),
          const Divider(height: 1),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}
