import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatSettingsScreen extends StatefulWidget {
  const ChatSettingsScreen({super.key});

  @override
  State<ChatSettingsScreen> createState() => _ChatSettingsScreenState();
}

class _ChatSettingsScreenState extends State<ChatSettingsScreen> {
  bool _enterIsSend = false;
  bool _mediaAutoDownload = true;
  bool _readReceipts = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _enterIsSend = prefs.getBool('chat_enter_is_send') ?? false;
      _mediaAutoDownload = prefs.getBool('chat_media_auto_download') ?? true;
      _readReceipts = prefs.getBool('chat_read_receipts') ?? true;
      _loading = false;
    });
  }

  Future<void> _saveBoolSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Modern dark background
      appBar: AppBar(
        title: const Text('Chat Settings', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8)))
          : ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                // Settings card
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Enter is send', style: TextStyle(color: Colors.white)),
                        subtitle: const Text('Enter key will send your message', style: TextStyle(color: Colors.grey)),
                        value: _enterIsSend,
                        activeColor: const Color(0xFF38BDF8),
                        onChanged: (value) {
                          setState(() => _enterIsSend = value);
                          _saveBoolSetting('chat_enter_is_send', value);
                        },
                      ),
                      const Divider(color: Colors.white10, height: 1),
                      SwitchListTile(
                        title: const Text('Media auto-download', style: TextStyle(color: Colors.white)),
                        subtitle: const Text('Automatically download photos and videos', style: TextStyle(color: Colors.grey)),
                        value: _mediaAutoDownload,
                        activeColor: const Color(0xFF38BDF8),
                        onChanged: (value) {
                          setState(() => _mediaAutoDownload = value);
                          _saveBoolSetting('chat_media_auto_download', value);
                        },
                      ),
                      const Divider(color: Colors.white10, height: 1),
                      SwitchListTile(
                        title: const Text('Read receipts', style: TextStyle(color: Colors.white)),
                        subtitle: const Text('Show ticks when messages are read', style: TextStyle(color: Colors.grey)),
                        value: _readReceipts,
                        activeColor: const Color(0xFF38BDF8),
                        onChanged: (value) {
                          setState(() => _readReceipts = value);
                          _saveBoolSetting('chat_read_receipts', value);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
