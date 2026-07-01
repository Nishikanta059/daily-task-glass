import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:local_auth/local_auth.dart';
import 'package:share_plus/share_plus.dart';
import '../models/note.dart';
import '../providers/note_provider.dart';
import '../theme/app_theme.dart';

class NoteEditScreen extends StatefulWidget {
  final Note? note;

  const NoteEditScreen({super.key, this.note});

  @override
  State<NoteEditScreen> createState() => _NoteEditScreenState();
}

class _NoteEditScreenState extends State<NoteEditScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  List<ChecklistItem> _checklist = [];
  bool _isEditing = false;
  bool _isLocked = false;
  bool _isSaving = false;
  final LocalAuthentication auth = LocalAuthentication();

  @override
  void initState() {
    super.initState();
    _isEditing = widget.note != null;
    _isLocked = widget.note?.isLocked ?? false;
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(text: widget.note?.content ?? '');
    _checklist = widget.note?.checklist != null ? List.from(widget.note!.checklist!) : [];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _toggleLock() async {
    try {
      final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await auth.isDeviceSupported();

      if (!canAuthenticate) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Biometric authentication is not available on this device')),
          );
        }
        return;
      }

      final bool didAuthenticate = await auth.authenticate(
        localizedReason: _isLocked ? 'Authenticate to unlock this note' : 'Authenticate to lock this note',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );

      if (didAuthenticate && mounted) {
        setState(() {
          _isLocked = !_isLocked;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isLocked ? 'Note locked' : 'Note unlocked'),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      debugPrint('Auth error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Authentication failed')),
        );
      }
    }
  }

  Future<void> _downloadNote() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty && content.isEmpty && _checklist.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note is empty')),
      );
      return;
    }

    String checklistText = _checklist.map((e) => '[${e.isDone ? "x" : " "}] ${e.title}').join('\n');
    String fullText = title.isNotEmpty ? '$title\n\n' : '';
    if (content.isNotEmpty) fullText += '$content\n\n';
    fullText += checklistText;
    
    String fileName = (title.isNotEmpty ? title.replaceAll(RegExp(r'[^\w\s]+'), '_') : 'note') + '.txt';

    try {
      String? outputFile = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Note to Device',
        fileName: fileName,
        bytes: Uint8List.fromList(fullText.codeUnits),
      );

      if (outputFile != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Note saved to $outputFile')),
        );
      }
    } catch (e) {
      debugPrint('Save error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save file')),
        );
      }
    }
  }

  void _shareNote() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty && content.isEmpty && _checklist.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nothing to share')),
      );
      return;
    }

    if (_isLocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unlock the note before sharing')),
      );
      return;
    }

    String checklistText = _checklist.map((e) => '[${e.isDone ? "x" : " "}] ${e.title}').join('\n');
    String fullText = title.isNotEmpty ? '$title\n\n' : '';
    if (content.isNotEmpty) fullText += '$content\n\n';
    fullText += checklistText;

    Share.share(fullText, subject: title.isNotEmpty ? title : 'Note from Daily Task Glass');
  }

  void _saveNote() {
    if (_isSaving) return;

    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    // If it's a new note and it's empty, just go back
    if (!_isEditing && content.isEmpty && title.isEmpty && _checklist.isEmpty) {
      if (mounted) Navigator.pop(context);
      return;
    }

    setState(() => _isSaving = true);
    final provider = Provider.of<NoteProvider>(context, listen: false);

    if (_isEditing) {
      provider.updateNote(widget.note!.copyWith(
        title: title,
        content: content,
        isLocked: _isLocked,
        checklist: _checklist.isEmpty ? null : _checklist,
      ));
    } else {
      provider.addNote(
        title, 
        content, 
        isLocked: _isLocked, 
        checklist: _checklist.isEmpty ? null : _checklist
      );
    }

    if (mounted) Navigator.pop(context);
  }

  void _deleteNote() {
    if (_isEditing) {
      Provider.of<NoteProvider>(context, listen: false).deleteNote(widget.note!.id);
    }
    Navigator.pop(context);
  }

  void _addChecklistItem() {
    setState(() {
      _checklist.add(ChecklistItem(title: ''));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return PopScope(
      canPop: _isSaving,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _saveNote();
      },
      child: Container(
        decoration: AppTheme.mainGradient(context),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(_isEditing ? 'Edit Note' : 'New Note'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              onPressed: _saveNote,
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_task_rounded, size: 22),
                tooltip: 'Add Checklist Item',
                onPressed: _addChecklistItem,
              ),
              IconButton(
                icon: const Icon(Icons.share_rounded, size: 22),
                tooltip: 'Share Note',
                onPressed: _shareNote,
              ),
              IconButton(
                icon: const Icon(Icons.file_download_rounded, size: 22),
                tooltip: 'Download Note',
                onPressed: _downloadNote,
              ),
              IconButton(
                icon: Icon(
                  _isLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
                  color: _isLocked ? colorScheme.primary : null,
                  size: 22,
                ),
                tooltip: _isLocked ? 'Unlock Note' : 'Lock Note',
                onPressed: _toggleLock,
              ),
              if (_isEditing)
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 22),
                  tooltip: 'Delete Note',
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: colorScheme.surface,
                        surfaceTintColor: Colors.transparent,
                        title: const Text('Delete Note'),
                        content: const Text('Are you sure you want to delete this note?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('Cancel', style: TextStyle(color: theme.textTheme.bodyMedium?.color))
                          ),
                          TextButton(onPressed: () {
                            Navigator.pop(context);
                            _deleteNote();
                          }, child: const Text('Delete', style: TextStyle(color: Colors.red))),
                        ],
                      ),
                    );
                  },
                ),
              const SizedBox(width: 8),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _titleController,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  decoration: const InputDecoration(
                    hintText: 'Title',
                    border: InputBorder.none,
                  ),
                  maxLines: 1,
                ),
                Divider(color: colorScheme.onSurface.withOpacity(0.1)),
                TextField(
                  controller: _contentController,
                  style: const TextStyle(fontSize: 16),
                  decoration: const InputDecoration(
                    hintText: 'Start writing...',
                    border: InputBorder.none,
                  ),
                  maxLines: null,
                  textAlignVertical: TextAlignVertical.top,
                ),
                if (_checklist.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Checklist', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(
                        '(Swipe left to remove)',
                        style: TextStyle(fontSize: 12, color: theme.textTheme.bodySmall?.color),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _checklist.length,
                    itemBuilder: (context, index) {
                      final item = _checklist[index];
                      return Dismissible(
                        key: Key(item.id),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (direction) async {
                          return await showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                backgroundColor: colorScheme.surface,
                                surfaceTintColor: Colors.transparent,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                title: const Text("Confirm Delete"),
                                content: const Text("Are you sure you want to delete this item?"),
                                actions: <Widget>[
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(false),
                                    child: Text("Cancel", style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(true),
                                    child: const Text("Delete", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        onDismissed: (direction) {
                          setState(() {
                            _checklist.removeAt(index);
                          });
                          HapticFeedback.lightImpact();
                        },
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20.0),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2.0),
                          child: Row(
                            children: [
                              Checkbox(
                                visualDensity: VisualDensity.compact,
                                value: item.isDone,
                                onChanged: (val) {
                                  setState(() {
                                    _checklist[index] = item.copyWith(isDone: val ?? false);
                                  });
                                },
                              ),
                              Expanded(
                                child: TextField(
                                  decoration: const InputDecoration(
                                    hintText: 'List item',
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                                  ),
                                  controller: TextEditingController(text: item.title)
                                    ..selection = TextSelection.fromPosition(TextPosition(offset: item.title.length)),
                                  onChanged: (val) {
                                    _checklist[index] = item.copyWith(title: val);
                                  },
                                  style: TextStyle(
                                    decoration: item.isDone ? TextDecoration.lineThrough : null,
                                    color: item.isDone ? theme.textTheme.bodySmall?.color : null,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: _saveNote,
            child: const Icon(Icons.check_rounded, size: 28),
          ),
        ),
      ),
    );
  }
}
