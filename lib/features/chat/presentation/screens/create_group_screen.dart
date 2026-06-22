import 'package:flutter/material.dart';

import '../../../auth/data/models/auth_models.dart';
import '../../data/services/chat_service.dart';
import 'package:early_learning_flutter_app/l10n/app_localizations.dart';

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
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF8FAFC),
        foregroundColor: const Color(0xFF0F172A),
        title: Text(AppLocalizations.of(context)!.chatCreateGroup, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 24, letterSpacing: -0.5)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF0D8B6F)))
          : Form(
              key: _formKey,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _nameController,
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)!.chatGroupName,
                              labelStyle: const TextStyle(color: Color(0xFF64748B)),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey.shade300),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey.shade300),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFF0D8B6F), width: 2),
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                            ),
                            validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _descController,
                            decoration: InputDecoration(
                              labelText: 'Description (Optional)',
                              labelStyle: const TextStyle(color: Color(0xFF64748B)),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey.shade300),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey.shade300),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFF0D8B6F), width: 2),
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '$selectionLabel (${_selectedMemberIds.length} selected)',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _members.isEmpty
                        ? Center(child: Text(emptyLabel, style: const TextStyle(color: Colors.grey)))
                        : ListView.builder(
                            itemCount: _members.length,
                            itemBuilder: (context, index) {
                              final member = _members[index];
                              final isSelected = _selectedMemberIds.contains(member.id);
                              final displayName = member.chatNickname ?? member.name;
                              return Container(
                                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.02),
                                      blurRadius: 5,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                  border: Border.all(
                                    color: isSelected ? const Color(0xFF0D8B6F).withValues(alpha: 0.5) : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                                child: CheckboxListTile(
                                  value: isSelected,
                                  activeColor: const Color(0xFF0D8B6F),
                                  title: Text(displayName, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                                  subtitle: Text(member.email, style: const TextStyle(color: Color(0xFF64748B))),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  onChanged: (val) {
                                    setState(() {
                                      if (val == true) {
                                        _selectedMemberIds.add(member.id);
                                      } else {
                                        _selectedMemberIds.remove(member.id);
                                      }
                                    });
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      child: Container(
                        width: double.infinity,
                        height: 54,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(27),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0D8B6F).withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0D8B6F),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(27),
                            ),
                          ),
                          onPressed: _submitting ? null : _submit,
                          child: _submitting
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : Text(
                                  AppLocalizations.of(context)!.chatCreateGroup,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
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
