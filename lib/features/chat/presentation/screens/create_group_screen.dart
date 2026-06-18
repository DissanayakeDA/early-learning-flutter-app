import 'package:flutter/material.dart';

import '../../../auth/data/models/auth_models.dart';
import '../../data/services/chat_service.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key, required this.currentUser});

  final AuthUser currentUser;

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _chatService = ChatService();

  List<AuthUser> _members = [];
  final Set<String> _selectedMemberIds = {};
  bool _loading = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _fetchPotentialMembers();
  }

  Future<void> _fetchPotentialMembers() async {
    try {
      final List<AuthUser> members;
      if (widget.currentUser.role == 'INSTITUTE_ADMIN') {
        members = await _chatService.getPotentialTeachers();
      } else {
        members = await _chatService.getPotentialParents();
      }
      if (mounted) {
        setState(() {
          _members = members;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load potential members: $e')),
        );
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMemberIds.isEmpty) {
      final label = widget.currentUser.role == 'INSTITUTE_ADMIN' ? 'teacher' : 'parent';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select at least one $label')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await _chatService.createGroup(
        name: _nameController.text,
        description: _descController.text,
        memberUserIds: _selectedMemberIds.toList(),
      );
      if (mounted) {
        Navigator.pop(context, true); // true indicates success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create group: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.currentUser.role == 'INSTITUTE_ADMIN';
    final selectionLabel = isAdmin ? 'Select Teachers' : 'Select Parents';
    final emptyLabel = isAdmin ? 'No teachers found.' : 'No parents found.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Chat Group'),
        backgroundColor: const Color(0xFF0D8B6F),
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Group Name',
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) => val == null || val.trim().isEmpty
                              ? 'Required'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _descController,
                          decoration: const InputDecoration(
                            labelText: 'Description (Optional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 8.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '$selectionLabel (${_selectedMemberIds.length} selected)',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _members.isEmpty
                        ? Center(child: Text(emptyLabel))
                        : ListView.builder(
                            itemCount: _members.length,
                            itemBuilder: (context, index) {
                              final member = _members[index];
                              final isSelected =
                                  _selectedMemberIds.contains(member.id);
                              final displayName = member.chatNickname ?? member.name;
                              return CheckboxListTile(
                                value: isSelected,
                                title: Text(displayName),
                                subtitle: Text(member.email),
                                onChanged: (val) {
                                  setState(() {
                                    if (val == true) {
                                      _selectedMemberIds.add(member.id);
                                    } else {
                                      _selectedMemberIds.remove(member.id);
                                    }
                                  });
                                },
                              );
                            },
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0D8B6F),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _submitting ? null : _submit,
                        child: _submitting
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'Create Group',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }
}
