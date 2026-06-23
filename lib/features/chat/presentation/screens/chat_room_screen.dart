import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

import '../../../../core/config/api_config.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../data/services/chat_service.dart';
import '../../models/chat_message.dart';
import '../../models/chat_room.dart';
import '../widgets/chat_themes.dart';
import '../widgets/broadcast_message_sheet.dart';
import 'chat_settings_screen.dart';
import 'group_info_screen.dart';
import 'browse_themes_screen.dart';
import 'package:early_learning_flutter_app/l10n/app_localizations.dart';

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
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  List<ChatMessage> _messages = [];
  bool _loading = true;
  bool _uploading = false;
  ChatTheme _currentTheme = ChatThemes.availableThemes.first;
  bool _enterIsSend = false;
  double _textSize = 16.0;

  StreamSubscription? _messageSub;
  StreamSubscription? _errorSub;
  StreamSubscription? _messagePinSub;
  StreamSubscription? _messageUnpinSub;

  // New reply & assignment fields
  ChatMessage? _replyingTo;
  AuthUser? _assignedAdmin;
  bool _showMentionSuggestions = false;
  List<AuthUser> _mentionSuggestions = [];
  String? _highlightedMessageId;
  final Map<String, GlobalKey> _bubbleKeys = {};
  String? _userChatNickname;

  @override
  void initState() {
    super.initState();
    _userChatNickname = widget.currentUser.chatNickname;
    _loadSettings();
    _initChat();
    _textController.addListener(_onTextChanged);
    _checkAndPromptNickname();
  }

  void _onTextChanged() {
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
        final admins = widget.chatRoom.members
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
    final theme = await ChatThemes.getThemeForRoom(widget.chatRoom.id);
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _currentTheme = theme;
        _enterIsSend = prefs.getBool('chat_enter_is_send') ?? false;
        _textSize = prefs.getDouble('chat_text_size') ?? 16.0;
      });
    }
  }

  void _checkAndPromptNickname() {
    if (widget.currentUser.role == 'PARENT' && widget.chatRoom.isGroup) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final currentNickname = _userChatNickname ?? widget.currentUser.chatNickname;
        if (currentNickname == null || currentNickname.trim().isEmpty) {
          _showNicknamePromptDialog();
        }
      });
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
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Nickname set to "$formattedNickname" successfully.'),
                              backgroundColor: const Color(0xFF0D8B6F),
                            ),
                          );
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

      // 1. Fetch historical messages
      final messages = await _chatService.getGroupMessages(widget.chatRoom.id);
      
      if (mounted) {
        setState(() {
          _messages = messages;
          _loading = false;
        });

        if (messages.isNotEmpty) {
          final firstMessage = messages.first;
          if (widget.chatRoom.isPrivateNote && firstMessage.senderId != widget.currentUser.id) {
            _markPrivateNoteAsRead(firstMessage.id);
            if (widget.chatRoom.seenAt == null) {
              _chatService.markRoomAsSeen(widget.chatRoom.id);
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
      _chatService.joinRoom(widget.chatRoom.id);

      // 4. Listen for new messages
      _messageSub = _chatService.onMessageReceived.listen((message) {
        if (message.chatRoomId == widget.chatRoom.id) {
          if (mounted) {
            setState(() {
              _messages.add(message);
            });
            _scrollToBottom();
            
            // Mark room read immediately since user is inside the chat
            _markRoomAsReadTimestamp();

            if (widget.chatRoom.isPrivateNote && message.senderId != widget.currentUser.id) {
              _markPrivateNoteAsRead(message.id);
              if (widget.chatRoom.seenAt == null) {
                _chatService.markRoomAsSeen(widget.chatRoom.id);
              }
            }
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
        if (pinnedMsg.chatRoomId == widget.chatRoom.id && mounted) {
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
    await prefs.setInt('room_last_read_${widget.chatRoom.id}', DateTime.now().millisecondsSinceEpoch);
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

  Future<void> _sendMessage({String? content, String? mediaUrl, String messageType = 'TEXT'}) async {
    if ((content == null || content.trim().isEmpty) && mediaUrl == null) return;

    _chatService.sendMessage(
      roomId: widget.chatRoom.id,
      content: content?.trim(),
      messageType: messageType,
      mediaUrl: mediaUrl,
      parentMessageId: _replyingTo?.id,
      assignedUserId: _assignedAdmin?.id,
    );

    _textController.clear();
    setState(() {
      _replyingTo = null;
      _assignedAdmin = null;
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

  void _showThemePicker() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BrowseThemesScreen(
          roomId: widget.chatRoom.id,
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
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Message text size',
                    style: TextStyle(
                      color: Color(0xFF38BDF8),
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
                            activeTrackColor: const Color(0xFF38BDF8),
                            inactiveTrackColor: Colors.grey.shade700,
                            thumbColor: const Color(0xFF38BDF8),
                            overlayColor: const Color(0xFF38BDF8).withValues(alpha: 0.2),
                            valueIndicatorColor: const Color(0xFF1E293B),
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
                        style: const TextStyle(
                          color: Color(0xFF38BDF8),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _getRoomDisplayName() {
    if (widget.chatRoom.isGroup) return widget.chatRoom.name;
    final otherMembers = widget.chatRoom.members.where((m) => m.userId != widget.currentUser.id).toList();
    if (otherMembers.isEmpty) return 'Me (Saved Messages)';
    if (widget.chatRoom.members.any((m) => m.userId == widget.currentUser.id)) {
      final otherUser = otherMembers.first.user;
      return otherUser?.chatNickname ?? otherUser?.name ?? 'Unknown User';
    }
    return widget.chatRoom.name;
  }

  Widget _getRoomAvatar() {
    if (widget.chatRoom.isGroup) {
      return CircleAvatar(
        backgroundColor: Colors.white24,
        radius: 18,
        backgroundImage: widget.chatRoom.profileImageUrl != null
            ? NetworkImage('${ApiConfig.baseUrl.replaceAll('/api', '')}${widget.chatRoom.profileImageUrl}')
            : null,
        child: widget.chatRoom.profileImageUrl == null
            ? const Icon(Icons.group, color: Colors.white, size: 20)
            : null,
      );
    }
    final otherMembers = widget.chatRoom.members.where((m) => m.userId != widget.currentUser.id).toList();
    final otherUser = otherMembers.isEmpty ? null : otherMembers.first.user;
    final displayName = otherUser?.chatNickname ?? otherUser?.name ?? 'Me';
    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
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
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context, _userChatNickname != widget.currentUser.chatNickname);
          },
        ),
        title: GestureDetector(
          onTap: widget.chatRoom.isGroup ? () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GroupInfoScreen(
                  chatRoomId: widget.chatRoom.id,
                  currentUser: widget.currentUser,
                ),
              ),
            );
          } : null,
          child: Row(
            children: [
              _getRoomAvatar(),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _getRoomDisplayName(),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        backgroundColor: _currentTheme.appBarColor,
        foregroundColor: Colors.white,
        actions: [
          if (widget.chatRoom.isGroup && (widget.currentUser.role == 'TEACHER' || widget.currentUser.role == 'INSTITUTE_ADMIN'))
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
              child: SizedBox(
                width: 40,
                height: 40,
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
                          chatRoom: widget.chatRoom,
                          currentUser: widget.currentUser,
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
                            size: 26,
                          ),
                          Positioned(
                            top: 4,
                            child: Icon(
                              Icons.lock_rounded,
                              color: _currentTheme.appBarColor,
                              size: 13,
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
            onSelected: (value) async {
              if (value == 'info') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GroupInfoScreen(
                      chatRoomId: widget.chatRoom.id,
                      currentUser: widget.currentUser,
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
                  MaterialPageRoute(builder: (_) => const ChatSettingsScreen()),
                );
                _loadSettings();
              }
            },
            itemBuilder: (context) => [
              if (widget.chatRoom.isGroup)
                PopupMenuItem(value: 'info', child: Text(AppLocalizations.of(context)!.chatGroupInfo)),
              const PopupMenuItem(value: 'themes', child: Text('Themes')),
              const PopupMenuItem(value: 'text_size', child: Text('Text Size')),
              const PopupMenuItem(value: 'settings', child: Text('Settings')),
            ],
          ),
        ],
      ),
      body: Container(
        color: _currentTheme.backgroundColor,
        child: DoodleBackground(
          themeId: _currentTheme.id,
          child: Column(
            children: [
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8)))
                    : Column(
                        children: [
                          _buildPinnedMessagesBanner(),
                          Expanded(
                            child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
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
                  ],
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
        : const Color(0xFF38BDF8); // Premium light blue

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () {
          final isStaff = widget.currentUser.role == 'TEACHER' || widget.currentUser.role == 'INSTITUTE_ADMIN';
          if (isStaff && widget.chatRoom.isGroup) {
            _showPinOptions(msg);
          }
        },
        child: Container(
          key: bubbleKey,
          margin: const EdgeInsets.symmetric(vertical: 4),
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
          border: isHighlighted ? Border.all(color: Colors.amber, width: 2) : Border.all(color: Colors.white.withValues(alpha: 0.1), width: 0.5),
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
            if (msg.messageType == 'IMAGE' && msg.mediaUrl != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    'http://10.0.2.2:3000${msg.mediaUrl}', // Adjust base URL for emulator
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
                  ),
                ),
              ),
            if (msg.messageType == 'VIDEO' && msg.mediaUrl != null)
              Container(
                height: 150,
                width: double.infinity,
                color: Colors.black12,
                child: const Center(
                  child: Icon(Icons.play_circle_fill, size: 48, color: Colors.white),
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
            if (msg.messageType == 'TEXT' && msg.content != null && msg.content!.isNotEmpty)
              Text(
                msg.content!.replaceAll('[RR] ', '').replaceAll('[RO] ', ''),
                style: TextStyle(fontSize: _textSize, color: textColor),
              ),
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
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.bottomRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isMe && !widget.chatRoom.requiresReply && widget.chatRoom.seenAt != null) ...[
                    const Icon(Icons.done_all, size: 14, color: Colors.greenAccent),
                    const SizedBox(width: 4),
                    Text(
                      '${AppLocalizations.of(context)!.chatSeen} ${_formatTime(widget.chatRoom.seenAt!)}',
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
      ),
      ),
    );
  }

  void _showPinOptions(ChatMessage msg) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  msg.isPinned ? Icons.push_pin_outlined : Icons.push_pin,
                  color: const Color(0xFF0D8B6F),
                ),
                title: Text(msg.isPinned ? 'Unpin Message' : 'Pin Message'),
                onTap: () async {
                  Navigator.pop(context);
                  try {
                    final updated = await _chatService.togglePinMessage(widget.chatRoom.id, msg.id);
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
        );
      },
    );
  }

  Widget _buildPinnedMessagesBanner() {
    final pinnedMsgs = _messages.where((m) => m.isPinned).toList();
    if (pinnedMsgs.isEmpty) return const SizedBox.shrink();
    
    // Check expiration (pinnedUntil)
    final activePins = pinnedMsgs.where((m) {
      if (m.pinnedUntil == null) return true;
      return m.pinnedUntil!.isAfter(DateTime.now());
    }).toList();

    if (activePins.isEmpty) return const SizedBox.shrink();

    // Show latest active pin
    final latestPin = activePins.last;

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
                    latestPin.content ?? 'Attachment',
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
    if (widget.chatRoom.isGroup || widget.currentUser.role != 'PARENT') return true;
    if (widget.chatRoom.isPrivateNote) {
      return widget.chatRoom.requiresReply;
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
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: _currentTheme.appBarColor.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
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
      );
    }

    return Container(
      color: Colors.transparent,
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
        top: 8,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: _currentTheme.appBarColor,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.1),
              blurRadius: 2,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.attach_file, color: Color(0xFF38BDF8)),
                onPressed: _uploading ? null : _pickAndUploadDocument,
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
                    icon: const Icon(Icons.camera_alt, color: Color(0xFF38BDF8)),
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
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF38BDF8), Color(0xFF0284C7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF38BDF8).withValues(alpha: 0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white),
                onPressed: () => _sendMessage(content: _textController.text),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _messageSub?.cancel();
    _errorSub?.cancel();
    _messagePinSub?.cancel();
    _messageUnpinSub?.cancel();
    _chatService.leaveRoom(widget.chatRoom.id);
    _chatService.dispose();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
