import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/config/api_config.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../data/services/chat_service.dart';
import '../../models/chat_room.dart';
import 'package:early_learning_flutter_app/l10n/app_localizations.dart';
import 'dart:ui';
import '../widgets/chat_themes.dart';
class GroupInfoScreen extends StatefulWidget {
  const GroupInfoScreen({
    super.key,
    required this.chatRoomId,
    required this.currentUser,
    required this.chatTheme,
  });

  final String chatRoomId;
  final AuthUser currentUser;
  final ChatTheme chatTheme;

  @override
  State<GroupInfoScreen> createState() => _GroupInfoScreenState();
}

class _GroupInfoScreenState extends State<GroupInfoScreen> {
  final _chatService = ChatService();
  ChatRoom? _chatRoom;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchInfo();
  }

  Future<void> _fetchInfo() async {
    try {
      final room = await _chatService.getGroupInfo(widget.chatRoomId);
      if (mounted) {
        setState(() {
          _chatRoom = room;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load group info: $e')),
        );
      }
    }
  }

  Future<void> _leaveGroup() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Group'),
        content: const Text('Are you sure you want to leave this group?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Leave', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _chatService.leaveGroup(widget.chatRoomId);
      if (mounted) {
        // Pop info screen
        Navigator.pop(context);
        // Pop chat room screen to go back to list
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to leave group: $e')),
        );
      }
    }
  }

  Future<void> _showAddMembersSheet({required bool addingTeachers}) async {
    setState(() => _loading = true);
    List<AuthUser> potentialList = [];
    try {
      if (addingTeachers) {
        potentialList = await _chatService.getPotentialTeachers();
      } else {
        potentialList = await _chatService.getPotentialParents();
      }
      
      // Filter out users who are already in the group
      final currentMemberIds = _chatRoom?.members.map((m) => m.userId).toSet() ?? {};
      potentialList = potentialList.where((u) => !currentMemberIds.contains(u.id)).toList();

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load contacts: $e')),
        );
      }
      setState(() => _loading = false);
      return;
    }

    setState(() => _loading = false);

    if (potentialList.isEmpty) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Add Members'),
            content: Text(addingTeachers
                ? 'No new teachers available to add.'
                : 'No new parents available to add.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
      return;
    }

    final selectedIds = <String>{};
    if (mounted) {
      final label = addingTeachers ? 'Teachers' : 'Parents';
      await showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (sheetContext) {
          return StatefulBuilder(
            builder: (context, setSheetState) {
              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Add $label to Group',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.builder(
                          itemCount: potentialList.length,
                          itemBuilder: (context, index) {
                            final user = potentialList[index];
                            final isSelected = selectedIds.contains(user.id);
                            final displayName = user.chatNickname ?? user.name;
                            return CheckboxListTile(
                              value: isSelected,
                              title: Text(displayName),
                              subtitle: Text(user.email),
                              onChanged: (val) {
                                setSheetState(() {
                                  if (val == true) {
                                    selectedIds.add(user.id);
                                  } else {
                                    selectedIds.remove(user.id);
                                  }
                                });
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0D8B6F),
                            foregroundColor: Colors.white,
                          ),
                           onPressed: selectedIds.isEmpty
                              ? null
                              : () async {
                                  final messenger = ScaffoldMessenger.of(context);
                                  Navigator.pop(sheetContext); // Close sheet
                                  setState(() => _loading = true);
                                  try {
                                    await _chatService.addGroupMembers(
                                      widget.chatRoomId,
                                      selectedIds.toList(),
                                    );
                                    await _fetchInfo();
                                    if (mounted) {
                                      messenger.showSnackBar(
                                        const SnackBar(
                                          content: Text('Members added successfully.'),
                                          backgroundColor: Color(0xFF0D8B6F),
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      messenger.showSnackBar(
                                        SnackBar(content: Text('Failed to add members: $e')),
                                      );
                                    }
                                    setState(() => _loading = false);
                                  }
                                },
                          child: const Text(
                            'Add Selected',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    }
  }

  Future<void> _editGroupDetails() async {
    final nameController = TextEditingController(text: _chatRoom?.name);
    final descController = TextEditingController(text: _chatRoom?.description);
    bool saving = false;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E293B),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text(
                'Edit Group Details',
                style: TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Group Name',
                      labelStyle: TextStyle(color: Color(0xFF38BDF8)),
                      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF38BDF8))),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: descController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Description (Optional)',
                      labelStyle: TextStyle(color: Color(0xFF38BDF8)),
                      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF38BDF8))),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                if (saving)
                  const CircularProgressIndicator(color: Color(0xFF38BDF8))
                else
                  TextButton(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final navigator = Navigator.of(dialogContext);
                      final name = nameController.text.trim();
                      if (name.isEmpty) {
                        messenger.showSnackBar(
                          const SnackBar(content: Text('Group name is required.')),
                        );
                        return;
                      }

                      setModalState(() {
                        saving = true;
                      });

                      try {
                        await _chatService.updateGroupInfo(
                          widget.chatRoomId,
                          name,
                          descController.text.trim(),
                        );
                        await _fetchInfo();
                        if (mounted) {
                          navigator.pop();
                        }
                      } catch (e) {
                        setModalState(() {
                          saving = false;
                        });
                        if (mounted) {
                          messenger.showSnackBar(
                            SnackBar(content: Text('Failed to update group: $e')),
                          );
                        }
                      }
                    },
                    child: const Text('Save', style: TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.bold)),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _deleteGroup() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Group'),
        content: const Text('Are you sure you want to permanently delete this group chat? This will remove all messages and members.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _loading = true);
    try {
      await _chatService.deleteGroup(widget.chatRoomId);
      if (mounted) {
        Navigator.pop(context);
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete group: $e')),
        );
      }
    }
  }

  Future<void> _pickAndUploadProfileImage() async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: ImageSource.gallery);

    if (file == null) return;

    setState(() => _loading = true);
    try {
      final url = await _chatService.uploadMedia(
        filepath: file.path,
        filename: file.name,
      );
      
      await _chatService.updateGroupProfileImage(widget.chatRoomId, url);
      await _fetchInfo();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update image: $e')),
        );
      }
      setState(() => _loading = false);
    }
  }

  Future<void> _removeMember(AuthUser user) async {
    final displayName = user.chatNickname ?? user.name;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Member'),
        content: Text('Are you sure you want to remove $displayName from this group?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _loading = true);
    try {
      await _chatService.removeGroupMember(widget.chatRoomId, user.id);
      await _fetchInfo();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Successfully removed $displayName')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to remove member: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPlainWhite = widget.chatTheme.id == 'plain_white';
    final textColor = isPlainWhite ? Colors.black87 : Colors.white;
    final subtextColor = isPlainWhite ? Colors.black54 : Colors.white70;
    final dividerColor = isPlainWhite ? Colors.black.withValues(alpha: 0.08) : Colors.white24;
    final iconColor = isPlainWhite ? Colors.black87 : Colors.white;
    final subIconColor = isPlainWhite ? Colors.black54 : Colors.white70;
    final outlineBtnColor = isPlainWhite ? Colors.black87 : Colors.white;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.chatGroupInfo, style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        iconTheme: IconThemeData(color: iconColor),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              color: widget.chatTheme.appBarColor.withValues(alpha: 0.85),
            ),
          ),
        ),
      ),
      body: DoodleBackground(
        themeId: widget.chatTheme.id,
        child: SafeArea(
          child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _chatRoom == null
              ? const Center(child: Text('Group not found'))
              : (() {
                  return Column(
                    children: [
                      const SizedBox(height: 24),
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: const Color(0xFF0D8B6F),
                            backgroundImage: _chatRoom!.profileImageUrl != null
                                ? NetworkImage('${ApiConfig.baseUrl.replaceAll('/api', '')}${_chatRoom!.profileImageUrl}')
                                : null,
                            child: _chatRoom!.profileImageUrl == null
                                ? Icon(Icons.group, size: 40, color: isPlainWhite ? Colors.white70 : Colors.white)
                                : null,
                          ),
                          if (widget.currentUser.role == 'INSTITUTE_ADMIN' || widget.currentUser.role == 'TEACHER')
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: _pickAndUploadProfileImage,
                                child: const CircleAvatar(
                                  radius: 14,
                                  backgroundColor: Color(0xFFFF8F00),
                                  child: Icon(Icons.camera_alt, size: 16, color: Colors.white),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _chatRoom!.name,
                          style: TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold, color: textColor),
                        ),
                        if (widget.currentUser.role == 'INSTITUTE_ADMIN' || widget.currentUser.role == 'TEACHER')
                          IconButton(
                            icon: Icon(Icons.edit, size: 18, color: subIconColor),
                            onPressed: _editGroupDetails,
                          ),
                      ],
                    ),
                    if (_chatRoom!.description != null)
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          _chatRoom!.description!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: subtextColor),
                        ),
                      ),
                    const SizedBox(height: 24),
                    Divider(color: dividerColor),
                    if (widget.currentUser.role == 'INSTITUTE_ADMIN' || widget.currentUser.role == 'TEACHER')
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            if (widget.currentUser.role == 'INSTITUTE_ADMIN')
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: OutlinedButton.icon(
                                    icon: const Icon(Icons.add, size: 16),
                                    label: const Text('Add Teacher', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: outlineBtnColor,
                                      side: BorderSide(color: outlineBtnColor),
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                    ),
                                    onPressed: () => _showAddMembersSheet(addingTeachers: true),
                                  ),
                                ),
                              ),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(left: widget.currentUser.role == 'INSTITUTE_ADMIN' ? 8.0 : 0.0),
                                child: OutlinedButton.icon(
                                  icon: const Icon(Icons.add, size: 16),
                                  label: const Text('Add Member', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: outlineBtnColor,
                                    side: BorderSide(color: outlineBtnColor),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                  ),
                                  onPressed: () => _showAddMembersSheet(addingTeachers: false),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${_chatRoom!.members.length} Members',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _chatRoom!.members.length,
                        itemBuilder: (context, index) {
                          final member = _chatRoom!.members[index];
                          final user = member.user;
                          if (user == null) return const SizedBox.shrink();

                          final isMe = user.id == widget.currentUser.id;
                          final displayName = user.chatNickname ?? user.name;
                          final canRemove = !isMe && (
                            (widget.currentUser.role == 'INSTITUTE_ADMIN' &&
                                (user.role == 'TEACHER' || user.role == 'PARENT')) ||
                            (widget.currentUser.role == 'TEACHER' &&
                                user.role == 'PARENT')
                          );
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: widget.chatTheme.quoteAccentColor.withValues(alpha: 0.5),
                              backgroundImage: user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty
                                  ? NetworkImage(user.profileImageUrl!)
                                  : null,
                              child: user.profileImageUrl == null || user.profileImageUrl!.isEmpty
                                  ? Text(displayName.isEmpty ? '?' : displayName[0].toUpperCase(), style: TextStyle(color: isPlainWhite ? Colors.black87 : Colors.white))
                                  : null,
                            ),
                            title: Text(isMe ? 'You' : displayName, style: TextStyle(color: textColor)),
                            subtitle: Text(user.role, style: TextStyle(color: subtextColor)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Chip(
                                  label: Text(
                                    user.role == 'PARENT' ? 'Member' : 'Admin',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: user.role == 'PARENT' ? Colors.blue : Colors.orange,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  backgroundColor: user.role == 'PARENT' ? Colors.blue.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                                  side: BorderSide.none,
                                  padding: EdgeInsets.zero,
                                ),
                                if (canRemove)
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                    onPressed: () => _removeMember(user),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.currentUser.role == 'INSTITUTE_ADMIN') ...[
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red[900],
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Icon(Icons.delete_forever),
                                label: const Text(
                                  'Delete Group',
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                onPressed: _deleteGroup,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red[50],
                                foregroundColor: Colors.red,
                              ),
                              icon: const Icon(Icons.exit_to_app),
                              label: const Text(
                                'Leave Group',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              onPressed: _leaveGroup,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              })(),
        ),
      ),
    );
  }
}
