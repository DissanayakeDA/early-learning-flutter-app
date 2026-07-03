import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:ui';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';

import '../../../../core/config/api_config.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../data/services/chat_service.dart';
import '../../models/chat_message.dart';
import '../../models/chat_room.dart';
import '../../models/chat_member.dart';
import '../../data/services/translation_service.dart';
import '../widgets/chat_themes.dart';
import '../widgets/broadcast_message_sheet.dart';
import '../widgets/create_poll_sheet.dart';
import 'chat_settings_screen.dart';
import 'group_info_screen.dart';
import 'browse_themes_screen.dart';
import 'scheduled_messages_screen.dart';
import '../../data/services/quiet_hours_service.dart';
import 'package:early_learning_flutter_app/l10n/app_localizations.dart';
import '../widgets/voice_recorder_button.dart';
import '../widgets/voice_message_bubble.dart';

class ChatRoomScreen extends StatefulWidget {
  const ChatRoomScreen({
    super.key,
    required this.chatRoom,
    required this.currentUser,
    this.highlightMessageId,
  });

  final ChatRoom chatRoom;
  final AuthUser currentUser;
  final String? highlightMessageId;

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final _chatService = ChatService();
  final _translationService = TranslationService();
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  List<ChatMessage> _messages = [];
  late ChatRoom _chatRoom;
  bool _loading = true;
  bool _uploading = false;
  ChatTheme _currentTheme = ChatThemes.availableThemes.first;
  bool _enterIsSend = false;
  double _textSize = 16.0;
  bool _showAttachmentMenu = false;
  bool _isRecording = false;

  // Translation state
  String _preferredLang = 'en';
  final Map<String, TranslationResult> _translatedTexts = {};
  final Set<String> _translatingIds = {};
  final Set<String> _showTranslationIds = {};

  StreamSubscription? _messageSub;
  StreamSubscription? _errorSub;
  StreamSubscription? _messagePinSub;
  StreamSubscription? _messageUnpinSub;
  StreamSubscription? _roomUpdatedSub;

  // New reply & assignment fields
  ChatMessage? _replyingTo;
  AuthUser? _assignedAdmin;
  bool _showMentionSuggestions = false;
  List<AuthUser> _mentionSuggestions = [];
  String? _highlightedMessageId;
  final Map<String, GlobalKey> _bubbleKeys = {};
  String? _userChatNickname;

  // Private targeted message variables
  List<String> _targetedUserIds = [];
  List<ChatMember> _targetedUsers = [];

  // Quiet Hours banner state
  final _quietHoursService = QuietHoursService();
  bool _isTeacherInQH = false;
  bool _quietHoursBannerDismissed = false;

  Future<void> _downloadMedia(String url, String filename) async {
    try {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              ),
              SizedBox(width: 12),
              Text('Downloading file...'),
            ],
          ),
          duration: Duration(seconds: 1),
        ),
      );

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        Directory? dir;
        if (Platform.isAndroid) {
          dir = Directory('/storage/emulated/0/Download');
          if (!await dir.exists()) {
            dir = await getExternalStorageDirectory();
          }
        } else {
          dir = await getApplicationDocumentsDirectory();
        }

        if (dir != null) {
          final filePath = '${dir.path}/$filename';
          final file = File(filePath);
          await file.writeAsBytes(response.bodyBytes);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Saved to Downloads: $filename'),
                backgroundColor: const Color(0xFF0D8B6F),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        } else {
          throw Exception("Could not resolve downloads directory");
        }
      } else {
        throw Exception("Server returned code ${response.statusCode}");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _chatRoom = widget.chatRoom;
    _userChatNickname = widget.currentUser.chatNickname;
    _loadSettings();
    _initChat();
    _textController.addListener(_onTextChanged);
    _checkAndPromptNickname();
    // Load quiet hours status for parent users in DM with a teacher
    if (widget.currentUser.isParent && !_chatRoom.isGroup) {
      _loadTeacherQuietHoursStatus();
    }
  }

  Future<void> _loadTeacherQuietHoursStatus() async {
    final teacherMember = _chatRoom.members
        .where((m) => m.userId != widget.currentUser.id && m.user?.role == 'TEACHER')
        .firstOrNull;
    if (teacherMember == null) return;
    final inQH = await _quietHoursService.isTeacherInQuietHours(teacherMember.userId);
    if (mounted) setState(() => _isTeacherInQH = inQH);
  }

  void _onTextChanged() {
    if (mounted) {
      setState(() {});
    }
    final isUserAdmin = widget.currentUser.role == 'TEACHER' || widget.currentUser.role == 'INSTITUTE_ADMIN';
    if (!isUserAdmin) return;

    final text = _textController.text;
    final selection = _textController.selection;
    
    // Clear assignment state if they cleared the tagged name from input box
    if (_assignedAdmin != null) {
      if (!text.contains('@${_assignedAdmin!.name}')) {
        setState(() {
          _assignedAdmin = null;
        });
      }
    }

    if (selection.baseOffset > 0) {
      final substring = text.substring(0, selection.baseOffset);
      final lastAt = substring.lastIndexOf('@');
      // Verify '@' starts at the beginning or is preceded by space, and is the current word being typed
      if (lastAt != -1 && (lastAt == 0 || substring[lastAt - 1] == ' ')) {
        final query = substring.substring(lastAt + 1);
        final admins = _chatRoom.members
            .where((m) => m.user != null && m.user!.id != widget.currentUser.id && m.user!.role != 'PARENT')
            .map((m) => m.user!)
            .where((user) => user.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
        setState(() {
          _showMentionSuggestions = admins.isNotEmpty;
          _mentionSuggestions = admins;
        });
        return;
      }
    }
    setState(() {
      _showMentionSuggestions = false;
      _mentionSuggestions = [];
    });
  }

  void _selectMention(AuthUser admin) {
    final text = _textController.text;
    final selection = _textController.selection;
    final substring = text.substring(0, selection.baseOffset);
    final lastAt = substring.lastIndexOf('@');
    if (lastAt != -1) {
      final before = text.substring(0, lastAt);
      final after = text.substring(selection.baseOffset);
      final mentionText = '@${admin.name} ';
      
      _textController.text = '$before$mentionText$after';
      _textController.selection = TextSelection.collapsed(offset: lastAt + mentionText.length);
      
      setState(() {
        _assignedAdmin = admin;
        _showMentionSuggestions = false;
      });
    }
  }

  Future<void> _loadSettings() async {
    final theme = await ChatThemes.getThemeForRoom(_chatRoom.id);
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _currentTheme = theme;
        _enterIsSend = prefs.getBool('chat_enter_is_send') ?? false;
        _textSize = prefs.getDouble('chat_text_size') ?? 16.0;
        _preferredLang = prefs.getString('chat_preferred_language') ?? 'en';
      });
    }
  }

  Future<void> _handleTranslate(ChatMessage msg) async {
    if (msg.content == null || msg.content!.isEmpty) return;

    // Toggle off if already showing
    if (_showTranslationIds.contains(msg.id)) {
      setState(() => _showTranslationIds.remove(msg.id));
      return;
    }

    // If already cached, just show
    if (_translatedTexts.containsKey(msg.id)) {
      setState(() => _showTranslationIds.add(msg.id));
      return;
    }

    // Fetch translation
    setState(() => _translatingIds.add(msg.id));
    try {
      final result = await _translationService.translate(
        msg.content!.replaceAll('[RR] ', '').replaceAll('[RO] ', ''),
        _preferredLang,
      );
      if (mounted) {
        setState(() {
          _translatedTexts[msg.id] = result;
          _showTranslationIds.add(msg.id);
          _translatingIds.remove(msg.id);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _translatingIds.remove(msg.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Translation failed: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Future<void> _checkAndPromptNickname() async {
    if (widget.currentUser.role == 'PARENT' && _chatRoom.isGroup) {
      final prefs = await SharedPreferences.getInstance();
      final hasPrompted = prefs.getBool('has_prompted_nickname') ?? false;
      if (!hasPrompted) {
        final currentNickname = _userChatNickname ?? widget.currentUser.chatNickname;
        if (currentNickname == null || currentNickname.trim().isEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showNicknamePromptDialog();
          });
        }
        await prefs.setBool('has_prompted_nickname', true);
      }
    }
  }

  void _showNicknamePromptDialog() {
    final childNameController = TextEditingController();
    
    if (widget.currentUser.children.isNotEmpty) {
      final child = widget.currentUser.children.first;
      childNameController.text = child.nickname ?? child.name;
    }

    String selectedRole = 'Mom';
    bool saving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E293B),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text(
                'Set Nickname • නම ඇතුළත් කරන්න',
                style: TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.bold, fontSize: 18),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Teachers need to know whose parent you are. Please type your child\'s name and select your role.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'ගුරුවරුන්ට ඔබ කවුදැයි හඳුනාගැනීම සඳහා කරුණාකර දරුවාගේ නම සඳහන් කර ඔබ මවද පියාද යන්න තෝරන්න.',
                    style: TextStyle(color: Colors.grey, fontSize: 12, fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: childNameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Child\'s Name • දරුවාගේ නම',
                      labelStyle: const TextStyle(color: Color(0xFF38BDF8)),
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.white24),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Color(0xFF38BDF8)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.black12,
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedRole,
                    dropdownColor: const Color(0xFF1E293B),
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    decoration: InputDecoration(
                      labelText: 'Role • භූමිකාව',
                      labelStyle: const TextStyle(color: Color(0xFF38BDF8)),
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.white24),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Color(0xFF38BDF8)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.black12,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Mom', child: Text('Mother • මව (Mom)')),
                      DropdownMenuItem(value: 'Dad', child: Text('Father • පියා (Dad)')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() {
                          selectedRole = val;
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                if (saving)
                  const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8)))
                else
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF38BDF8),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    onPressed: () async {
                      final childName = childNameController.text.trim();
                      if (childName.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter child\'s name.')),
                        );
                        return;
                      }

                      setModalState(() {
                        saving = true;
                      });

                      final formattedNickname = "$childName's $selectedRole";
                      try {
                        final updatedUser = await _chatService.updateChatNickname(formattedNickname);
                        if (mounted) {
                          setState(() {
                            _userChatNickname = updatedUser.chatNickname;
                          });
                          Navigator.pop(dialogContext);
                        }
                      } catch (e) {
                        setModalState(() {
                          saving = false;
                        });
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to save nickname: $e')),
                          );
                        }
                      }
                    },
                    child: const Text('Save & Continue • සුරකින්න', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _initChat() async {
    try {
      // Mark room as read immediately on entry
      await _markRoomAsReadTimestamp();

      // Fetch latest group details (members, name, etc.)
      if (_chatRoom.isGroup) {
        try {
          final freshRoom = await _chatService.getGroupInfo(_chatRoom.id);
          if (mounted) {
            setState(() {
              _chatRoom = freshRoom;
            });
          }
        } catch (err) {
          debugPrint('Failed to fetch initial group details: $err');
        }
      }

      // 1. Fetch historical messages
      final messages = await _chatService.getGroupMessages(_chatRoom.id);
      
      if (mounted) {
        setState(() {
          _messages = messages;
          _loading = false;
        });

        if (messages.isNotEmpty) {
          final firstMessage = messages.first;
          if (_chatRoom.isPrivateNote && firstMessage.senderId != widget.currentUser.id) {
            _markPrivateNoteAsRead(firstMessage.id);
            if (_chatRoom.seenAt == null) {
              _chatService.markRoomAsSeen(_chatRoom.id);
            }
          }
        }

        if (widget.highlightMessageId != null) {
          _scrollToAndHighlightMessage(widget.highlightMessageId!);
        } else {
          _scrollToBottom();
        }
      }

      // 2. Connect WebSocket
      await _chatService.connect();
      
      // 3. Join room
      _chatService.joinRoom(_chatRoom.id);

      // 4. Listen for new messages
      _messageSub = _chatService.onMessageReceived.listen((message) {
        if (message.chatRoomId == _chatRoom.id) {
          if (mounted) {
            setState(() {
              final idx = _messages.indexWhere((m) => m.id == message.id);
              if (idx != -1) {
                _messages[idx] = message;
              } else {
                _messages.add(message);
                _scrollToBottom();
              }
            });
            
            // Mark room read immediately since user is inside the chat
            _markRoomAsReadTimestamp();

            if (_chatRoom.isPrivateNote && message.senderId != widget.currentUser.id) {
              _markPrivateNoteAsRead(message.id);
              if (_chatRoom.seenAt == null) {
                _chatService.markRoomAsSeen(_chatRoom.id);
              }
            }
          }
        }
      });

      // 5. Listen for room updates (real-time members changes etc.)
      _roomUpdatedSub = _chatService.onRoomUpdated.listen((room) {
        if (room.id == _chatRoom.id) {
          if (mounted) {
            setState(() {
              _chatRoom = room;
            });
          }
        }
      });

      // 5. Listen for errors
      _errorSub = _chatService.onError.listen((errorMsg) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMsg),
              backgroundColor: Colors.red,
            ),
          );
        }
      });

      // 6. Listen for pin events
      _messagePinSub = _chatService.onMessagePinned.listen((pinnedMsg) {
        if (pinnedMsg.chatRoomId == _chatRoom.id && mounted) {
          setState(() {
            final idx = _messages.indexWhere((m) => m.id == pinnedMsg.id);
            if (idx != -1) {
              _messages[idx] = pinnedMsg;
            }
          });
        }
      });

      _messageUnpinSub = _chatService.onMessageUnpinned.listen((unpinnedMsgId) {
        if (mounted) {
          setState(() {
            final idx = _messages.indexWhere((m) => m.id == unpinnedMsgId);
            if (idx != -1) {
              final oldMsg = _messages[idx];
              _messages[idx] = ChatMessage(
                id: oldMsg.id,
                chatRoomId: oldMsg.chatRoomId,
                senderId: oldMsg.senderId,
                content: oldMsg.content,
                messageType: oldMsg.messageType,
                mediaUrl: oldMsg.mediaUrl,
                createdAt: oldMsg.createdAt,
                sender: oldMsg.sender,
                parentMessageId: oldMsg.parentMessageId,
                assignedUserId: oldMsg.assignedUserId,
                parentMessage: oldMsg.parentMessage,
                assignedUser: oldMsg.assignedUser,
                isPinned: false,
                pinnedUntil: null,
              );
            }
          });
        }
      });

    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  /// Mark this room's last-read timestamp in SharedPreferences
  Future<void> _markRoomAsReadTimestamp() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('room_last_read_${_chatRoom.id}', DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> _markPrivateNoteAsRead(String messageId) async {
    final prefs = await SharedPreferences.getInstance();
    final readList = (prefs.getStringList('read_private_notes') ?? []).toSet();
    if (!readList.contains(messageId)) {
      readList.add(messageId);
      await prefs.setStringList('read_private_notes', readList.toList());
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 100, // Extra padding
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _scrollToAndHighlightMessage(String targetId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final key = _bubbleKeys[targetId];
      if (key != null && key.currentContext != null) {
        Scrollable.ensureVisible(
          key.currentContext!,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
        setState(() {
          _highlightedMessageId = targetId;
        });
        Timer(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _highlightedMessageId = null;
            });
          }
        });
      } else {
        // If context isn't ready, retry in a short delay
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) _scrollToAndHighlightMessage(targetId);
        });
      }
    });
  }

  Widget _buildAttachmentMenu() {
    final isStaff = widget.currentUser.role == 'TEACHER' || widget.currentUser.role == 'INSTITUTE_ADMIN';
    if (!isStaff) return const SizedBox.shrink();

    String privateMessageLabel(BuildContext context) {
      final lang = Localizations.localeOf(context).languageCode;
      if (lang == 'si') return 'පුද්ගලික පණිවිඩ';
      if (lang == 'ta') return 'தனிப்பட்ட செய்தி';
      return 'Private Msg';
    }

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: _showAttachmentMenu
          ? Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildAttachmentOption(
                          icon: Icons.insert_drive_file,
                          label: 'Document',
                          color: _currentTheme.quoteAccentColor,
                          onTap: () {
                            setState(() => _showAttachmentMenu = false);
                            _pickAndUploadDocument();
                          },
                        ),
                        _buildAttachmentOption(
                          icon: Icons.poll_rounded,
                          label: 'Poll',
                          color: _currentTheme.quoteAccentColor,
                          onTap: () {
                            setState(() => _showAttachmentMenu = false);
                            _showCreatePollBottomSheet();
                          },
                        ),
                        _buildAttachmentOption(
                          icon: Icons.people_alt_rounded,
                          label: privateMessageLabel(context),
                          color: _currentTheme.quoteAccentColor,
                          onTap: () {
                            setState(() => _showAttachmentMenu = false);
                            _showMemberPickerBottomSheet();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendMessage({String? content, String? mediaUrl, String messageType = 'TEXT'}) async {
    if ((content == null || content.trim().isEmpty) && mediaUrl == null) return;

    _chatService.sendMessage(
      roomId: _chatRoom.id,
      content: content?.trim(),
      messageType: messageType,
      mediaUrl: mediaUrl,
      parentMessageId: _replyingTo?.id,
      assignedUserId: _assignedAdmin?.id,
      visibleTo: _targetedUserIds.isNotEmpty ? _targetedUserIds : null,
    );

    _textController.clear();
    setState(() {
      _replyingTo = null;
      _assignedAdmin = null;
      _showAttachmentMenu = false;
      _targetedUserIds = [];
      _targetedUsers = [];
    });
    _scrollToBottom();
  }

  Future<void> _pickAndUploadMedia() async {
    final picker = ImagePicker();
    // Allow user to pick image or video from gallery
    final XFile? file = await picker.pickMedia();

    if (file == null) return;

    setState(() => _uploading = true);
    try {
      // Read bytes since the backend API takes either bytes or filepath
      // On some platforms (like Web), path might be empty but bytes are available.
      // On mobile, path is usually available.
      final url = await _chatService.uploadMedia(
        filepath: file.path,
        filename: file.name,
      );
      
      // Determine message type
      String msgType = 'IMAGE';
      final ext = file.name.split('.').last.toLowerCase();
      if (['mp4', 'mpeg', 'mov'].contains(ext)) {
        msgType = 'VIDEO';
      }

      await _sendMessage(mediaUrl: url, messageType: msgType);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _pickAndUploadDocument() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );

    if (result == null || result.files.single.path == null) return;

    setState(() => _uploading = true);
    try {
      final url = await _chatService.uploadMedia(
        filepath: result.files.single.path,
        filename: result.files.single.name,
      );
      await _sendMessage(mediaUrl: url, messageType: 'DOCUMENT', content: result.files.single.name);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _showCreatePollBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CreatePollSheet(
        chatService: _chatService,
        roomId: _chatRoom.id,
      ),
    );
  }

  void _showThemePicker() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BrowseThemesScreen(
          roomId: _chatRoom.id,
          initialTheme: _currentTheme,
          onThemeSelected: (theme) {
            setState(() {
              _currentTheme = theme;
            });
          },
        ),
      ),
    );
  }

  void _showTextSizeSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _currentTheme.backgroundColor.withValues(alpha: 0.75),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.15),
                      width: 1.0,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Message text size',
                        style: TextStyle(
                          color: _currentTheme.quoteAccentColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                activeTrackColor: _currentTheme.quoteAccentColor,
                                inactiveTrackColor: Colors.white.withValues(alpha: 0.15),
                                thumbColor: _currentTheme.quoteAccentColor,
                                overlayColor: _currentTheme.quoteAccentColor.withValues(alpha: 0.2),
                                valueIndicatorColor: _currentTheme.appBarColor,
                                valueIndicatorTextStyle: const TextStyle(color: Colors.white),
                              ),
                              child: Slider(
                                value: _textSize,
                                min: 12.0,
                                max: 22.0,
                                divisions: 5,
                                label: _textSize.round().toString(),
                                onChanged: (value) async {
                                  setModalState(() {
                                    _textSize = value;
                                  });
                                  setState(() {
                                    _textSize = value;
                                  });
                                  final prefs = await SharedPreferences.getInstance();
                                  await prefs.setDouble('chat_text_size', value);
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            _textSize.round().toString(),
                            style: TextStyle(
                              color: _currentTheme.quoteAccentColor,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _getRoomDisplayName() {
    if (_chatRoom.isGroup) return _chatRoom.name;
    final otherMembers = _chatRoom.members.where((m) => m.userId != widget.currentUser.id).toList();
    if (otherMembers.isEmpty) return 'Me (Saved Messages)';
    if (_chatRoom.members.any((m) => m.userId == widget.currentUser.id)) {
      final otherUser = otherMembers.first.user;
      return otherUser?.chatNickname ?? otherUser?.name ?? 'Unknown User';
    }
    return _chatRoom.name;
  }

  Widget _getRoomAvatar() {
    if (_chatRoom.isGroup) {
      return CircleAvatar(
        backgroundColor: Colors.white24,
        radius: 18,
        backgroundImage: _chatRoom.profileImageUrl != null
            ? NetworkImage(_chatRoom.profileImageUrl!.startsWith('http')
                ? _chatRoom.profileImageUrl!
                : '${ApiConfig.baseUrl.replaceAll('/api', '')}${_chatRoom.profileImageUrl}')
            : null,
        child: _chatRoom.profileImageUrl == null
            ? const Icon(Icons.group, color: Colors.white, size: 20)
            : null,
      );
    }
    final otherMembers = _chatRoom.members.where((m) => m.userId != widget.currentUser.id).toList();
    final otherUser = otherMembers.isEmpty ? null : otherMembers.first.user;
    final displayName = otherUser?.chatNickname ?? otherUser?.name ?? 'Me';
    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
    if (otherUser?.profileImageUrl != null && otherUser!.profileImageUrl!.isNotEmpty) {
      return CircleAvatar(
        backgroundColor: Colors.white24,
        radius: 18,
        backgroundImage: NetworkImage(otherUser.profileImageUrl!),
      );
    }
    return CircleAvatar(
      backgroundColor: Colors.white24,
      radius: 18,
      child: Text(
        initial,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight + 24),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.15),
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 4),
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () {
                          Navigator.pop(context, _userChatNickname != widget.currentUser.chatNickname);
                        },
                      ),
                      GestureDetector(
                        onTap: _chatRoom.isGroup ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => GroupInfoScreen(
                                chatRoomId: _chatRoom.id,
                                currentUser: widget.currentUser,
                                chatTheme: _currentTheme,
                              ),
                            ),
                          );
                        } : null,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _getRoomAvatar(),
                            const SizedBox(width: 10),
                          ],
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: _chatRoom.isGroup ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => GroupInfoScreen(
                                  chatRoomId: _chatRoom.id,
                                  currentUser: widget.currentUser,
                                  chatTheme: _currentTheme,
                                ),
                              ),
                            );
                          } : null,
                          child: Text(
                            _getRoomDisplayName(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      if (_chatRoom.isGroup && (widget.currentUser.role == 'TEACHER' || widget.currentUser.role == 'INSTITUTE_ADMIN'))
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: SizedBox(
                            width: 36,
                            height: 36,
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) => BroadcastMessageSheet(
                                      chatService: _chatService,
                                      chatRoom: _chatRoom,
                                      currentUser: widget.currentUser,
                                      chatTheme: _currentTheme,
                                    ),
                                  );
                                },
                                child: Center(
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      const Icon(
                                        Icons.chat_bubble_rounded,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                      Positioned(
                                        top: 3,
                                        child: Icon(
                                          Icons.lock_rounded,
                                          color: const Color(0xFF1E293B),
                                          size: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      PopupMenuButton<String>(
                        color: _currentTheme.appBarColor.withValues(alpha: 0.95),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.15),
                            width: 1.0,
                          ),
                        ),
                        child: Container(
                          width: 36,
                          height: 36,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.15),
                              width: 1,
                            ),
                          ),
                          child: const Icon(Icons.more_vert, color: Colors.white, size: 20),
                        ),
                        onSelected: (value) async {
                          if (value == 'info') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => GroupInfoScreen(
                                  chatRoomId: _chatRoom.id,
                                  currentUser: widget.currentUser,
                                  chatTheme: _currentTheme,
                                ),
                              ),
                            );
                          } else if (value == 'scheduled') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ScheduledMessagesScreen(
                                  chatRoom: _chatRoom,
                                  currentUser: widget.currentUser,
                                  chatService: _chatService,
                                  chatTheme: _currentTheme,
                                ),
                              ),
                            );
                          } else if (value == 'themes') {
                            _showThemePicker();
                          } else if (value == 'text_size') {
                            _showTextSizeSelector();
                          } else if (value == 'settings') {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ChatSettingsScreen(
                                  chatTheme: _currentTheme,
                                  currentUser: widget.currentUser,
                                ),
                              ),
                            );
                            _loadSettings();
                          }
                        },
                        itemBuilder: (context) {
                          final isStaff = widget.currentUser.role == 'TEACHER' || widget.currentUser.role == 'INSTITUTE_ADMIN';
                          return [
                            if (_chatRoom.isGroup)
                              PopupMenuItem(
                                value: 'info',
                                child: Text(
                                  AppLocalizations.of(context)!.chatGroupInfo,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            if (isStaff && _chatRoom.isGroup)
                              const PopupMenuItem(
                                value: 'scheduled',
                                child: Text(
                                  'Scheduled Messages',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            const PopupMenuItem(
                              value: 'themes',
                              child: Text(
                                'Themes',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'text_size',
                              child: Text(
                                'Text Size',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'settings',
                              child: Text(
                                'Settings',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ];
                        },
                      ),
                      const SizedBox(width: 4),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: Container(
        color: _currentTheme.backgroundColor,
        child: DoodleBackground(
          themeId: _currentTheme.id,
          child: Column(
            children: [
              SizedBox(height: MediaQuery.of(context).padding.top + kToolbarHeight + 28),
              if (!_loading) _buildPinnedMessagesBanner(),
              // 🌙 Quiet Hours banner for parents messaging a teacher in DM
              if (_isTeacherInQH && !_quietHoursBannerDismissed)
                _buildQuietHoursBanner(),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8)))
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.only(
                          top: 8,
                          bottom: 16,
                          left: 16,
                          right: 16,
                        ),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final msg = _messages[index];
                          final isMe = msg.senderId == widget.currentUser.id;
                          final bubbleWidget = _buildMessageBubble(msg, isMe);

                          // Check if we should show a date separator
                          bool showDateSeparator = false;
                          if (index == 0) {
                            showDateSeparator = true;
                          } else {
                            final prevMsg = _messages[index - 1];
                            final curDate = DateTime(msg.createdAt.year, msg.createdAt.month, msg.createdAt.day);
                            final prevDate = DateTime(prevMsg.createdAt.year, prevMsg.createdAt.month, prevMsg.createdAt.day);
                            if (curDate != prevDate) {
                              showDateSeparator = true;
                            }
                          }

                          final bool canReply = _canParentReply();

                          final itemWidget = canReply
                              ? Dismissible(
                                  key: ValueKey(msg.id),
                                  direction: DismissDirection.startToEnd,
                                  background: Container(
                                    alignment: Alignment.centerLeft,
                                    padding: const EdgeInsets.only(left: 16.0),
                                    child: const Icon(Icons.reply_rounded, color: Color(0xFF38BDF8), size: 24),
                                  ),
                                  confirmDismiss: (direction) async {
                                    setState(() {
                                      _replyingTo = msg;
                                      _assignedAdmin = null;
                                    });
                                    return false; // Stay in list
                                  },
                                  child: bubbleWidget,
                                )
                              : bubbleWidget;

                          if (showDateSeparator) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildDateSeparator(_getDateHeaderString(msg.createdAt)),
                                itemWidget,
                              ],
                            );
                          }

                          return itemWidget;
                        },
                      ),
              ),
              if (_uploading) const LinearProgressIndicator(color: Color(0xFF38BDF8)),
              _buildMentionSuggestions(),
              _buildReplyPreview(),
              _buildInputBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg, bool isMe) {
    final bubbleKey = _bubbleKeys.putIfAbsent(msg.id, () => GlobalKey());
    final isHighlighted = _highlightedMessageId == msg.id;

    final bubbleColor = isHighlighted
        ? const Color(0xFFFEF08A) // Soft yellow highlight
        : (isMe ? null : _currentTheme.receiverBubbleColor);
    final bubbleGradient = isHighlighted
        ? null
        : (isMe ? LinearGradient(
            colors: _currentTheme.senderBubbleGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ) : null);
    final textColor = isHighlighted ? Colors.black87 : (isMe ? _currentTheme.senderTextColor : _currentTheme.textColor);
    final timeColor = isHighlighted
        ? Colors.black54
        : (isMe ? _currentTheme.senderTextColor.withValues(alpha: 0.7) : _currentTheme.textColor.withValues(alpha: 0.5));
    final senderNameColor = isHighlighted
        ? Colors.amber.shade900
        : _currentTheme.quoteAccentColor;

    final uniqueEmojis = msg.reactions.map((r) => r.emoji).toSet().toList();
    final totalCount = msg.reactions.length;

    Widget bubbleWidget = Container(
      key: bubbleKey,
      margin: EdgeInsets.only(top: 4, bottom: msg.reactions.isNotEmpty ? 12 : 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.75,
      ),
      decoration: BoxDecoration(
        color: bubbleColor ?? (isMe ? null : _currentTheme.receiverBubbleColor),
        gradient: bubbleGradient ?? (isMe && !isHighlighted
            ? LinearGradient(
                colors: _currentTheme.senderBubbleGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null),
        border: isHighlighted
            ? Border.all(color: Colors.amber, width: 2)
            : msg.isPrivateTargeted
                ? Border.all(color: _currentTheme.quoteAccentColor, width: 1.5)
                : Border.all(color: Colors.white.withValues(alpha: 0.1), width: 0.5),
        boxShadow: [
          if (!isHighlighted) ...[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: Offset(isMe ? -2 : 2, 4),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: isMe ? 0.2 : 0.05),
              blurRadius: 4,
              offset: Offset(isMe ? 1 : -1, -1),
            ),
          ]
        ],
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft: Radius.circular(isMe ? 20 : 4),
          bottomRight: Radius.circular(isMe ? 4 : 20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (msg.isPrivateTargeted) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  msg.isAutoReply ? Icons.autorenew_rounded : Icons.lock,
                  size: 11,
                  color: isMe
                      ? _currentTheme.senderTextColor.withValues(alpha: 0.8)
                      : _currentTheme.quoteAccentColor,
                ),
                const SizedBox(width: 4),
                Text(
                  msg.isAutoReply
                      ? AppLocalizations.of(context)!.chatAutoReply
                      : AppLocalizations.of(context)!.chatPrivateMessage,
                  style: TextStyle(
                    fontSize: (_textSize - 6 < 8.0) ? 8.0 : _textSize - 6,
                    fontWeight: FontWeight.bold,
                    color: isMe
                        ? _currentTheme.senderTextColor.withValues(alpha: 0.8)
                        : _currentTheme.quoteAccentColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
          if (msg.isCurrentlyPinned) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.push_pin,
                  size: 11,
                  color: isMe
                      ? _currentTheme.senderTextColor.withValues(alpha: 0.8)
                      : _currentTheme.quoteAccentColor,
                ),
                const SizedBox(width: 4),
                Text(
                  AppLocalizations.of(context)!.chatPinnedMessage,
                  style: TextStyle(
                    fontSize: (_textSize - 6 < 8.0) ? 8.0 : _textSize - 6,
                    fontWeight: FontWeight.bold,
                    color: isMe
                        ? _currentTheme.senderTextColor.withValues(alpha: 0.8)
                        : _currentTheme.quoteAccentColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
          if (!isMe && msg.sender != null) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    msg.sender!.chatNickname ?? msg.sender!.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: (_textSize - 4 < 10.0) ? 10.0 : _textSize - 4,
                      color: senderNameColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: msg.sender!.role == 'PARENT' ? Colors.blue.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    msg.sender!.role == 'PARENT' ? 'Member' : 'Admin',
                    style: TextStyle(
                      fontSize: (_textSize - 6 < 8.0) ? 8.0 : _textSize - 6,
                      fontWeight: FontWeight.bold,
                      color: msg.sender!.role == 'PARENT' ? Colors.blue : Colors.orange,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
          ],
          if (msg.parentMessage != null)
            GestureDetector(
              onTap: () => _scrollToAndHighlightMessage(msg.parentMessageId!),
              child: Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: isHighlighted ? Colors.black.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border(
                    left: BorderSide(color: isHighlighted ? Colors.amber.shade900 : _currentTheme.quoteAccentColor, width: 3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      msg.parentMessage!.sender?.chatNickname ?? msg.parentMessage!.sender?.name ?? 'Message',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        color: isHighlighted ? Colors.amber.shade900 : _currentTheme.quoteAccentColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      msg.parentMessage!.messageType == 'TEXT'
                          ? (msg.parentMessage!.content ?? '')
                          : '[${msg.parentMessage!.messageType}] Attachment',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: isHighlighted ? Colors.black54 : Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (msg.messageType == 'VOICE')
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: VoiceMessageBubble(
                message: msg,
                isMe: isMe,
                theme: _currentTheme,
              ),
            ),
          if (msg.messageType == 'IMAGE' && msg.mediaUrl != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Stack(
                alignment: Alignment.topRight,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      msg.mediaUrl!.startsWith('http')
                          ? msg.mediaUrl!
                          : 'http://10.0.2.2:3000${msg.mediaUrl}', // Adjust base URL for emulator
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.download_rounded, color: Colors.white, size: 18),
                        padding: const EdgeInsets.all(6),
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          final url = msg.mediaUrl!.startsWith('http')
                              ? msg.mediaUrl!
                              : '${ApiConfig.baseUrl.replaceAll('/api', '')}${msg.mediaUrl}';
                          final ext = msg.mediaUrl!.split('.').last.split('?').first;
                          final filename = 'IMG_${msg.id}.$ext';
                          _downloadMedia(url, filename);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (msg.messageType == 'VIDEO' && msg.mediaUrl != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Stack(
                alignment: Alignment.topRight,
                children: [
                  Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Icon(Icons.play_circle_fill, size: 48, color: Colors.white),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.download_rounded, color: Colors.white, size: 18),
                        padding: const EdgeInsets.all(6),
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          final url = msg.mediaUrl!.startsWith('http')
                              ? msg.mediaUrl!
                              : '${ApiConfig.baseUrl.replaceAll('/api', '')}${msg.mediaUrl}';
                          final ext = msg.mediaUrl!.split('.').last.split('?').first;
                          final filename = 'VID_${msg.id}.$ext';
                          _downloadMedia(url, filename);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (msg.messageType == 'DOCUMENT' && msg.mediaUrl != null)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.insert_drive_file, color: Colors.redAccent, size: 32),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      msg.content ?? 'Document',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: (_textSize - 2 < 11.0) ? 11.0 : _textSize - 2,
                        color: textColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          if (msg.messageType == 'TEXT' && msg.content != null && msg.content!.isNotEmpty) ...[
            Text(
              msg.content!.replaceAll('[RR] ', '').replaceAll('[RO] ', ''),
              style: TextStyle(fontSize: _textSize, color: textColor),
            ),
            // ── Translation display ──
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: _showTranslationIds.contains(msg.id) && _translatedTexts.containsKey(msg.id)
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 1,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color(0xFF6366F1).withValues(alpha: 0.5),
                                        const Color(0xFF6366F1).withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.translate_rounded, size: 14, color: Color(0xFF6366F1)),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                _translatedTexts[msg.id]!.translatedText,
                                style: TextStyle(
                                  fontSize: _textSize,
                                  color: textColor.withValues(alpha: 0.9),
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Translated from ${TranslationService.sourceLanguageLabel(_translatedTexts[msg.id]!.detectedSourceLang)}',
                          style: TextStyle(
                            fontSize: (_textSize - 6 < 8.0) ? 8.0 : _textSize - 6,
                            color: const Color(0xFF6366F1).withValues(alpha: 0.7),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
            // ── Translate button ──
            if (!isMe)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: _translatingIds.contains(msg.id)
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF6366F1),
                        ),
                      )
                    : GestureDetector(
                        onTap: () => _handleTranslate(msg),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.translate_rounded,
                              size: 13,
                              color: _showTranslationIds.contains(msg.id)
                                  ? const Color(0xFF6366F1)
                                  : textColor.withValues(alpha: 0.5),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              _showTranslationIds.contains(msg.id) ? 'Show Original' : 'Translate',
                              style: TextStyle(
                                fontSize: (_textSize - 5 < 9.0) ? 9.0 : _textSize - 5,
                                color: _showTranslationIds.contains(msg.id)
                                    ? const Color(0xFF6366F1)
                                    : textColor.withValues(alpha: 0.5),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
          ],
          if (msg.messageType == 'POLL')
            _buildPollCard(msg, isMe, textColor),
          if (msg.assignedUser != null)
            Container(
              margin: const EdgeInsets.only(top: 6, bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.assignment_ind_rounded, size: 12, color: Colors.orangeAccent),
                  const SizedBox(width: 4),
                  Text(
                    'Assigned to: ${msg.assignedUser!.name}',
                    style: const TextStyle(
                      color: Colors.orangeAccent,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          if (msg.isPrivateTargeted && isMe) ...[
            const SizedBox(height: 4),
            Text(
              '${AppLocalizations.of(context)!.chatVisibleTo}${msg.visibleTo.map((uid) {
                final member = _chatRoom.members.where((m) => m.userId == uid).firstOrNull;
                return member?.user?.chatNickname ?? member?.user?.name ?? uid;
              }).join(', ')}',
              style: TextStyle(
                fontSize: 10,
                color: isMe
                    ? _currentTheme.senderTextColor.withValues(alpha: 0.7)
                    : _currentTheme.textColor.withValues(alpha: 0.7),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.bottomRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isMe && !_chatRoom.requiresReply && _chatRoom.seenAt != null) ...[
                  const Icon(Icons.done_all, size: 14, color: Colors.greenAccent),
                  const SizedBox(width: 4),
                  Text(
                    '${AppLocalizations.of(context)!.chatSeen} ${_formatTime(_chatRoom.seenAt!)}',
                    style: TextStyle(
                      fontSize: (_textSize - 6 < 8.0) ? 8.0 : _textSize - 6,
                      color: Colors.greenAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  _formatTime(msg.createdAt),
                  style: TextStyle(
                    fontSize: (_textSize - 6 < 8.0) ? 8.0 : _textSize - 6,
                    color: timeColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (msg.reactions.isNotEmpty) {
      bubbleWidget = Stack(
        clipBehavior: Clip.none,
        children: [
          bubbleWidget,
          Positioned(
            bottom: 2,
            right: isMe ? 12 : null,
            left: isMe ? null : 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: _currentTheme.receiverBubbleColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.15),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    uniqueEmojis.join(''),
                    style: const TextStyle(fontSize: 12),
                  ),
                  if (totalCount > 1) ...[
                    const SizedBox(width: 3),
                    Text(
                      '$totalCount',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () => _showMessageOptions(msg),
        child: bubbleWidget,
      ),
    );
  }

  Widget _buildPollCard(ChatMessage msg, bool isMe, Color textColor) {
    final totalVotes = msg.pollVotes.length;
    final voteCounts = <String, int>{};
    for (final opt in msg.pollOptions) {
      voteCounts[opt] = 0;
    }
    for (final vote in msg.pollVotes) {
      if (voteCounts.containsKey(vote.option)) {
        voteCounts[vote.option] = voteCounts[vote.option]! + 1;
      }
    }

    final myVote = msg.pollVotes.where((v) => v.userId == widget.currentUser.id).firstOrNull;
    final hasVoted = myVote != null;
    final accentColor = _currentTheme.quoteAccentColor;
    final isStaff = widget.currentUser.role == 'TEACHER' || widget.currentUser.role == 'INSTITUTE_ADMIN';

    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isMe
            ? Colors.black.withValues(alpha: 0.15)
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMe
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bar_chart_rounded, color: accentColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'Proposal / Poll',
                style: TextStyle(
                  color: accentColor,
                  fontSize: _textSize - 4 < 10 ? 10 : _textSize - 4,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            msg.content ?? '',
            style: TextStyle(
              fontSize: _textSize,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 14),
          ...msg.pollOptions.map((opt) {
            final count = voteCounts[opt] ?? 0;
            final percent = totalVotes > 0 ? count / totalVotes : 0.0;
            final isMyChoice = myVote?.option == opt;

            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  children: [
                    // Base background for selected choice
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: isMyChoice
                              ? Colors.white.withValues(alpha: 0.95)
                              : Colors.transparent,
                        ),
                      ),
                    ),
                    // Progress background (Staff only)
                    if (isStaff)
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: percent,
                            child: Container(
                              decoration: BoxDecoration(
                                color: isMyChoice
                                    ? accentColor.withValues(alpha: 0.25)
                                    : Colors.white.withValues(alpha: 0.12),
                              ),
                            ),
                          ),
                        ),
                      ),
                    // Option tap area and text
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          // Allow voting/changing vote
                          _chatService.votePoll(messageId: msg.id, option: opt);
                        },
                        onLongPress: () => _showMessageOptions(msg),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isMyChoice
                                  ? accentColor
                                  : Colors.white.withValues(alpha: 0.08),
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    if (isMyChoice) ...[
                                      Icon(Icons.check_circle_rounded,
                                          color: accentColor, size: 18),
                                      const SizedBox(width: 8),
                                    ],
                                    Flexible(
                                      child: Text(
                                        opt,
                                        style: TextStyle(
                                          color: isMyChoice ? Colors.black87 : textColor,
                                          fontWeight: isMyChoice ? FontWeight.bold : FontWeight.normal,
                                          fontSize: _textSize - 1,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isStaff) ...[
                                Text(
                                  '$count (${(percent * 100).round()}%)${isMyChoice ? " • Selected" : ""}',
                                  style: TextStyle(
                                    color: isMyChoice ? Colors.black87 : textColor.withValues(alpha: 0.6),
                                    fontWeight: isMyChoice ? FontWeight.bold : FontWeight.normal,
                                    fontSize: _textSize - 3 < 10 ? 10 : _textSize - 3,
                                  ),
                                ),
                              ] else ...[
                                if (isMyChoice)
                                  Text(
                                    'Selected',
                                    style: TextStyle(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.bold,
                                      fontSize: _textSize - 3 < 10 ? 10 : _textSize - 3,
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (isStaff)
                Text(
                  '$totalVotes vote${totalVotes != 1 ? "s" : ""}',
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.5),
                    fontSize: _textSize - 5 < 9 ? 9 : _textSize - 5,
                  ),
                )
              else
                const SizedBox.shrink(),
              if (hasVoted)
                Text(
                  'Tap options to change vote',
                  style: TextStyle(
                    color: accentColor.withValues(alpha: 0.6),
                    fontSize: _textSize - 5 < 9 ? 9 : _textSize - 5,
                    fontStyle: FontStyle.italic,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showMessageOptions(ChatMessage msg) {
    final isStaff = widget.currentUser.role == 'TEACHER' || widget.currentUser.role == 'INSTITUTE_ADMIN';
    final hasContent = msg.content != null && msg.content!.isNotEmpty;

    // Check if I already reacted to this message
    String? myActiveReaction;
    final myReact = msg.reactions.where((r) => r.userId == widget.currentUser.id).firstOrNull;
    if (myReact != null) {
      myActiveReaction = myReact.emoji;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              color: _currentTheme.backgroundColor.withValues(alpha: 0.8),
              padding: const EdgeInsets.only(left: 20, right: 20, top: 24, bottom: 30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Reaction Emojis Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: ['👍', '❤️', '😂', '😮'].map((emoji) {
                      final isSelected = myActiveReaction == emoji;
                      return GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          _chatService.reactMessage(
                            messageId: msg.id,
                            emoji: isSelected ? null : emoji,
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? _currentTheme.quoteAccentColor.withValues(alpha: 0.25)
                                : Colors.white.withValues(alpha: 0.05),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? _currentTheme.quoteAccentColor : Colors.white.withValues(alpha: 0.15),
                              width: 1.5,
                            ),
                            boxShadow: [
                              if (isSelected)
                                BoxShadow(
                                  color: _currentTheme.quoteAccentColor.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                            ],
                          ),
                          child: Text(
                            emoji,
                            style: const TextStyle(fontSize: 26),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                  const SizedBox(height: 8),

                  // Actions List
                  ListTile(
                    leading: Icon(Icons.reply_rounded, color: _currentTheme.quoteAccentColor),
                    title: const Text('Reply', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() {
                        _replyingTo = msg;
                      });
                    },
                  ),
                  if (hasContent)
                    ListTile(
                      leading: Icon(Icons.copy_rounded, color: _currentTheme.quoteAccentColor),
                      title: const Text('Copy Text', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      onTap: () {
                        Navigator.pop(context);
                        Clipboard.setData(ClipboardData(text: msg.content!));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Copied to clipboard'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  if (isStaff)
                    ListTile(
                      leading: Icon(
                        msg.isCurrentlyPinned ? Icons.push_pin_outlined : Icons.push_pin,
                        color: _currentTheme.quoteAccentColor,
                      ),
                      title: Text(
                        msg.isCurrentlyPinned ? 'Unpin Message' : 'Pin Message',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                      onTap: () async {
                        Navigator.pop(context);
                        try {
                          final updated = await _chatService.togglePinMessage(_chatRoom.id, msg.id);
                          setState(() {
                            final idx = _messages.indexWhere((m) => m.id == msg.id);
                            if (idx != -1) _messages[idx] = updated;
                          });
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        }
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // \ud83c\udf19 Quiet Hours banner shown to parents when DM teacher is in quiet hours
  Widget _buildQuietHoursBanner() {
    final teacherMember = _chatRoom.members
        .where((m) => m.userId != widget.currentUser.id && m.user?.role == 'TEACHER')
        .firstOrNull;
    final teacherName = teacherMember?.user?.chatNickname ?? teacherMember?.user?.name ?? 'Teacher';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF1E1B4B).withValues(alpha: 0.85),
                  const Color(0xFF312E81).withValues(alpha: 0.75),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFF818CF8).withValues(alpha: 0.35),
                width: 1.0,
              ),
            ),
            child: Row(
              children: [
                const Text('\ud83c\udf19', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.chatQuietHoursTeacherInQh(teacherName),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppLocalizations.of(context)!.chatQuietHoursTeacherInQhDesc,
                        style: const TextStyle(color: Colors.white60, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 18),
                  onPressed: () => setState(() => _quietHoursBannerDismissed = true),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPinnedMessagesBanner() {

    final pinnedMsgs = _messages.where((m) => m.isCurrentlyPinned).toList();
    if (pinnedMsgs.isEmpty) return const SizedBox.shrink();
    
    // Check expiration (pinnedUntil)
    final activePins = pinnedMsgs.where((m) {
      if (m.pinnedUntil == null) return true;
      return m.pinnedUntil!.isAfter(DateTime.now());
    }).toList();

    if (activePins.isEmpty) return const SizedBox.shrink();

    // Show latest active pin
    final latestPin = activePins.last;
    final isStaff = widget.currentUser.role == 'TEACHER' || widget.currentUser.role == 'INSTITUTE_ADMIN';

    return GestureDetector(
      onTap: () => _scrollToAndHighlightMessage(latestPin.id),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7),
          border: const Border(bottom: BorderSide(color: Color(0xFFFDE68A))),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.push_pin, color: Color(0xFFD97706), size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pinned Message',
                    style: TextStyle(
                      color: Color(0xFFD97706),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    latestPin.messageType == 'POLL'
                        ? '📊 Poll: ${latestPin.content}'
                        : (latestPin.content ?? 'Attachment'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF92400E),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            if (isStaff)
              IconButton(
                icon: const Icon(Icons.close_rounded, color: Color(0xFFD97706), size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () async {
                  try {
                    final updated = await _chatService.togglePinMessage(_chatRoom.id, latestPin.id);
                    setState(() {
                      final idx = _messages.indexWhere((m) => m.id == latestPin.id);
                      if (idx != -1) _messages[idx] = updated;
                    });
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error unpinning: $e')),
                      );
                    }
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildReplyPreview() {
    if (_replyingTo == null) return const SizedBox.shrink();
    return Container(
      color: const Color(0xFF1E293B),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(Icons.reply_rounded, color: _currentTheme.quoteAccentColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _replyingTo!.sender?.chatNickname ?? _replyingTo!.sender?.name ?? 'Message',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _currentTheme.quoteAccentColor,
                    fontSize: 12,
                  ),
                ),
                Text(
                  _replyingTo!.messageType == 'TEXT'
                      ? (_replyingTo!.content ?? '')
                      : '[${_replyingTo!.messageType}] Attachment',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                if (_assignedAdmin != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Assigned to: ${_assignedAdmin!.name}',
                    style: const TextStyle(
                      fontStyle: FontStyle.italic,
                      color: Colors.orangeAccent,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white60, size: 18),
            onPressed: () {
              setState(() {
                _replyingTo = null;
                _assignedAdmin = null;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMentionSuggestions() {
    if (!_showMentionSuggestions || _mentionSuggestions.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      constraints: const BoxConstraints(maxHeight: 180),
      color: const Color(0xFF1E293B),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: _mentionSuggestions.length,
        itemBuilder: (context, index) {
          final admin = _mentionSuggestions[index];
          return ListTile(
            dense: true,
            leading: CircleAvatar(
              backgroundColor: Colors.orange.withValues(alpha: 0.2),
              radius: 14,
              child: Text(
                admin.name[0].toUpperCase(),
                style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(
              admin.name,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              admin.role == 'TEACHER' ? 'Teacher • ගුරුවරයා' : 'Manager • පරිපාලක',
              style: const TextStyle(color: Colors.white60, fontSize: 11),
            ),
            onTap: () => _selectMention(admin),
          );
        },
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _getDateHeaderString(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final messageDate = DateTime(date.year, date.month, date.day);

    if (messageDate == today) {
      return 'Today';
    } else if (messageDate == yesterday) {
      return 'Yesterday';
    } else {
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year;
      return '$day/$month/$year';
    }
  }

  Widget _buildDateSeparator(String text) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  bool _canParentReply() {
    if (_chatRoom.isGroup || widget.currentUser.role != 'PARENT') return true;
    if (_chatRoom.isPrivateNote) {
      return _chatRoom.requiresReply;
    }
    return true; // Direct messages
  }

  Widget _buildInputBar() {
    if (!_canParentReply()) {
      return Container(
        color: Colors.transparent,
        padding: EdgeInsets.only(
          left: 12,
          right: 12,
          bottom: MediaQuery.of(context).padding.bottom + 20,
          top: 12,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
              ),
              child: const Text(
                '🔒 You can only read Private Notes.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      );
    }

    final isStaff = widget.currentUser.role == 'TEACHER' ||
        widget.currentUser.role == 'INSTITUTE_ADMIN';

    return Container(
      color: Colors.transparent,
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
        top: 8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildAttachmentMenu(),
          if (_targetedUserIds.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _currentTheme.quoteAccentColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: _currentTheme.quoteAccentColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.lock_rounded, color: _currentTheme.quoteAccentColor, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '🔒 ${AppLocalizations.of(context)!.chatPrivateTo}${_targetedUsers.map((m) => m.user?.chatNickname ?? m.user?.name ?? m.userId).join(', ')}',
                      style: TextStyle(
                        color: _currentTheme.quoteAccentColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _targetedUserIds = [];
                        _targetedUsers = [];
                      });
                    },
                    child: const Icon(Icons.close_rounded, color: Colors.redAccent, size: 18),
                  ),
                ],
              ),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                    width: 1.0,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: _isRecording
                    ? Row(
                        children: [
                          const SizedBox(width: 8),
                          const _PulsingRedDot(),
                          const SizedBox(width: 8),
                          Text(
                            AppLocalizations.of(context)!.chatVoiceRecording,
                            style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const Spacer(),
                          Text(
                            AppLocalizations.of(context)!.chatVoiceSlideToCancel,
                            style: const TextStyle(color: Colors.white54, fontSize: 12),
                          ),
                          const SizedBox(width: 12),
                          VoiceRecorderButton(
                            theme: _currentTheme,
                            onRecordingStart: () {},
                            onRecordingCancel: () {
                              setState(() {
                                _isRecording = false;
                              });
                            },
                            onRecordingComplete: (path, duration) async {
                              setState(() {
                                _isRecording = false;
                                _uploading = true;
                              });
                              try {
                                final filename = path.split('/').last;
                                final result = await _chatService.transcribeAndUploadVoice(
                                  filepath: path,
                                  filename: filename,
                                );
                                final url = result['url'] as String;
                                final transcription = result['transcription'] as String?;
                                
                                await _sendMessage(
                                  mediaUrl: url,
                                  messageType: 'VOICE',
                                  content: transcription ?? '',
                                );
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Failed to send voice note: $e')),
                                  );
                                }
                              } finally {
                                if (mounted) {
                                  setState(() => _uploading = false);
                                }
                              }
                            },
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                            ),
                            child: IconButton(
                              icon: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                child: _showAttachmentMenu
                                    ? const Icon(Icons.close, color: Colors.redAccent, key: ValueKey('close'), size: 20)
                                    : Icon(Icons.attach_file, color: _currentTheme.quoteAccentColor, key: ValueKey('attach'), size: 20),
                              ),
                              onPressed: _uploading
                                  ? null
                                  : () {
                                      if (isStaff) {
                                        setState(() {
                                          _showAttachmentMenu = !_showAttachmentMenu;
                                        });
                                      } else {
                                        _pickAndUploadDocument();
                                      }
                                    },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _textController,
                              style: TextStyle(color: Colors.white, fontSize: _textSize),
                              decoration: InputDecoration(
                                hintText: AppLocalizations.of(context)!.chatTypeMessage,
                                hintStyle: TextStyle(color: Colors.white60, fontSize: _textSize),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                                suffixIcon: IconButton(
                                  icon: Icon(Icons.camera_alt, color: _currentTheme.quoteAccentColor, size: 22),
                                  onPressed: _uploading ? null : _pickAndUploadMedia,
                                ),
                              ),
                              textInputAction: TextInputAction.send,
                              onSubmitted: (val) {
                                if (_enterIsSend) _sendMessage(content: val);
                              },
                            ),
                          ),
                          const SizedBox(width: 4),
                          (widget.currentUser.role != 'PARENT' && _textController.text.trim().isEmpty)
                              ? VoiceRecorderButton(
                                  theme: _currentTheme,
                                  onRecordingStart: () {
                                    setState(() {
                                      _isRecording = true;
                                    });
                                  },
                                  onRecordingCancel: () {
                                    setState(() {
                                      _isRecording = false;
                                    });
                                  },
                                  onRecordingComplete: (path, duration) async {
                                    setState(() {
                                      _isRecording = false;
                                      _uploading = true;
                                    });
                                    try {
                                      final filename = path.split('/').last;
                                      final result = await _chatService.transcribeAndUploadVoice(
                                        filepath: path,
                                        filename: filename,
                                      );
                                      final url = result['url'] as String;
                                      final transcription = result['transcription'] as String?;
                                      
                                      await _sendMessage(
                                        mediaUrl: url,
                                        messageType: 'VOICE',
                                        content: transcription ?? '',
                                      );
                                    } catch (e) {
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Failed to send voice note: $e')),
                                        );
                                      }
                                    } finally {
                                      if (mounted) {
                                        setState(() => _uploading = false);
                                      }
                                    }
                                  },
                                )
                              : Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: _currentTheme.senderBubbleGradient,
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: _currentTheme.quoteAccentColor.withValues(alpha: 0.3),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: IconButton(
                                    icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                                    onPressed: () => _sendMessage(content: _textController.text),
                                  ),
                                ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMemberPickerBottomSheet() {
    String searchQuery = '';

    String noMembersFoundText(BuildContext context) {
      final lang = Localizations.localeOf(context).languageCode;
      if (lang == 'si') return 'කිසිදු සාමාජිකයෙකු හමු නොවීය';
      if (lang == 'ta') return 'உறுப்பினர்கள் யாரும் இல்லை';
      return 'No members found';
    }

    String buttonDisabledText(BuildContext context) {
      final lang = Localizations.localeOf(context).languageCode;
      if (lang == 'si') return 'ලබන්නන් තෝරන්න';
      if (lang == 'ta') return 'பெறுநர்களைத் தேர்ந்தெடுக்கவும்';
      return 'Select Recipients';
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        final eligibleMembers = _chatRoom.members
            .where((m) => m.userId != widget.currentUser.id)
            .toList();

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            final filteredMembers = eligibleMembers.where((m) {
              final displayName = m.user?.chatNickname ?? m.user?.name ?? m.userId;
              return displayName.toLowerCase().contains(searchQuery.toLowerCase());
            }).toList();

            return Container(
              decoration: BoxDecoration(
                color: _currentTheme.appBarColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 20,
                    offset: const Offset(0, -10),
                  ),
                ],
              ),
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 30,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.people_outline_rounded, color: _currentTheme.quoteAccentColor, size: 24),
                      const SizedBox(width: 10),
                      Text(
                        AppLocalizations.of(context)!.chatSelectPrivateRecipients,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)!.chatPrivateRecipientsHint,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    cursorColor: _currentTheme.quoteAccentColor,
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(context)!.chatSearchContacts,
                      hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                      prefixIcon: Icon(Icons.search_rounded, color: _currentTheme.quoteAccentColor.withValues(alpha: 0.5), size: 20),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.05),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: _currentTheme.quoteAccentColor.withValues(alpha: 0.5), width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                      ),
                    ),
                    onChanged: (value) {
                      setModalState(() {
                        searchQuery = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.4,
                    ),
                    child: filteredMembers.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 30),
                            child: Center(
                              child: Text(
                                noMembersFoundText(context),
                                style: const TextStyle(color: Colors.white38, fontSize: 14),
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: filteredMembers.length,
                            itemBuilder: (context, index) {
                              final member = filteredMembers[index];
                              final isSelected = _targetedUserIds.contains(member.userId);
                              final displayName = member.user?.chatNickname ?? member.user?.name ?? member.userId;

                              return Container(
                                margin: const EdgeInsets.symmetric(vertical: 3),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? _currentTheme.quoteAccentColor.withValues(alpha: 0.08)
                                      : Colors.white.withValues(alpha: 0.03),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? _currentTheme.quoteAccentColor.withValues(alpha: 0.2)
                                        : Colors.white.withValues(alpha: 0.05),
                                  ),
                                ),
                                child: ListTile(
                                  dense: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                                  leading: CircleAvatar(
                                    radius: 16,
                                    backgroundColor: isSelected ? _currentTheme.quoteAccentColor : Colors.white.withValues(alpha: 0.1),
                                    child: Text(
                                      displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                                      style: TextStyle(
                                        color: isSelected ? Colors.black87 : Colors.white70,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    displayName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  subtitle: Text(
                                    member.role == 'PARENT' ? 'Member' : 'Admin',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.4),
                                      fontSize: 10,
                                    ),
                                  ),
                                  trailing: Transform.scale(
                                    scale: 0.85,
                                    child: Checkbox(
                                      activeColor: _currentTheme.quoteAccentColor,
                                      checkColor: Colors.white,
                                      value: isSelected,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                      onChanged: (bool? checked) {
                                        setModalState(() {
                                          if (checked == true) {
                                            _targetedUserIds.add(member.userId);
                                            _targetedUsers.add(member);
                                          } else {
                                            _targetedUserIds.remove(member.userId);
                                            _targetedUsers.removeWhere((u) => u.userId == member.userId);
                                          }
                                        });
                                        setState(() {});
                                      },
                                    ),
                                  ),
                                  onTap: () {
                                    setModalState(() {
                                      if (isSelected) {
                                        _targetedUserIds.remove(member.userId);
                                        _targetedUsers.removeWhere((u) => u.userId == member.userId);
                                      } else {
                                        _targetedUserIds.add(member.userId);
                                        _targetedUsers.add(member);
                                      }
                                    });
                                    setState(() {});
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _currentTheme.quoteAccentColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.white.withValues(alpha: 0.12),
                      disabledForegroundColor: Colors.white.withValues(alpha: 0.35),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    onPressed: _targetedUserIds.isEmpty
                        ? null
                        : () => Navigator.pop(context),
                    child: Text(
                      _targetedUserIds.isEmpty
                          ? buttonDisabledText(context)
                          : AppLocalizations.of(context)!.chatSetPrivate(_targetedUserIds.length),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _messageSub?.cancel();
    _errorSub?.cancel();
    _messagePinSub?.cancel();
    _messageUnpinSub?.cancel();
    _roomUpdatedSub?.cancel();
    _chatService.leaveRoom(_chatRoom.id);
    _chatService.dispose();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}

class _PulsingRedDot extends StatefulWidget {
  const _PulsingRedDot();

  @override
  State<_PulsingRedDot> createState() => _PulsingRedDotState();
}

class _PulsingRedDotState extends State<_PulsingRedDot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          color: Colors.redAccent,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
