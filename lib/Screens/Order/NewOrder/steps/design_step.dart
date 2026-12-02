import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:tailorproo/Core/Theme/AppFonts.dart';

import '../../../../AppColors.dart';
import '../../../../Core/Theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../new_order_draft.dart';

/// Step 4 (optional): a photo of the design the customer wants, and notes
/// that can be spoken instead of typed.
class DesignStep extends StatefulWidget {
  const DesignStep({super.key, required this.draft});

  final NewOrderDraft draft;

  @override
  State<DesignStep> createState() => _DesignStepState();
}

class _DesignStepState extends State<DesignStep> {
  late final _notes = TextEditingController(text: widget.draft.notes);
  final _speech = stt.SpeechToText();
  bool _speechReady = false;
  bool _listening = false;
  String _before = '';

  @override
  void dispose() {
    _speech.stop();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 80);
    if (picked != null) widget.draft.setPhoto(picked.path);
  }

  Future<void> _toggleMic() async {
    final l10n = AppLocalizations.of(context)!;
    // Started on the first tap only: starting it binds Android's speech
    // service and asks for the mic, which shouldn't happen on opening.
    if (!_speechReady) {
      _speechReady = await _speech.initialize(
        onStatus: (status) {
          if ((status == 'done' || status == 'notListening') && mounted) {
            setState(() => _listening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _listening = false);
        },
      );
    }
    if (!mounted) return;
    if (!_speechReady) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.speechNotAvailable)));
      return;
    }
    if (_listening) {
      await _speech.stop();
      setState(() => _listening = false);
      return;
    }
    _before = _notes.text;
    setState(() => _listening = true);
    await _speech.listen(
      listenOptions: stt.SpeechListenOptions(
        localeId: Localizations.localeOf(context).languageCode == 'hi' ? 'hi_IN' : 'en_IN',
      ),
      onResult: (result) {
        final words = result.recognizedWords;
        _notes.text = _before.isEmpty ? words : '$_before $words';
        _notes.selection = TextSelection.collapsed(offset: _notes.text.length);
        widget.draft.setNotes(_notes.text);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: widget.draft,
      builder: (context, _) {
        final photo = widget.draft.photoPath;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            if (photo == null)
              Row(
                children: [
                  Expanded(
                    child: _BigChoice(
                      icon: Icons.photo_camera_rounded,
                      label: l10n.wizCamera,
                      onTap: () => _pickPhoto(ImageSource.camera),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BigChoice(
                      icon: Icons.photo_library_rounded,
                      label: l10n.wizGallery,
                      onTap: () => _pickPhoto(ImageSource.gallery),
                    ),
                  ),
                ],
              )
            else
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: photo.startsWith('http') ? Image.network(photo, height: 260, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, _, _) => Container(height: 120, color: TpColors.sunk, child: const Icon(Icons.broken_image_outlined, color: TpColors.inkFaint))) : Image.file(File(photo), height: 260, width: double.infinity, fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton.filled(
                      onPressed: () => widget.draft.setPhoto(null),
                      style: IconButton.styleFrom(backgroundColor: AppColors.black.withValues(alpha: 0.6)),
                      icon: const Icon(Icons.close_rounded, color: AppColors.white),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: FilledButton.icon(
                      onPressed: () => _pickPhoto(ImageSource.camera),
                      style: FilledButton.styleFrom(backgroundColor: AppColors.black.withValues(alpha: 0.6)),
                      icon: const Icon(Icons.photo_camera_rounded),
                      label: Text(l10n.wizChangePhoto, style: AppFonts.style(fontSize: 16, color: AppColors.white)),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 20),
            Text(l10n.sectionNotes, style: AppFonts.style(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _notes,
                    onChanged: widget.draft.setNotes,
                    minLines: 4,
                    maxLines: 8,
                    style: AppFonts.style(fontSize: 18),
                    decoration: InputDecoration(
                      hintText: l10n.wizNotesHint,
                      hintStyle: AppFonts.style(fontSize: 17, color: AppColors.black.withValues(alpha: 0.5)),
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 64,
                  height: 64,
                  child: IconButton.filled(
                    onPressed: _toggleMic,
                    style: IconButton.styleFrom(
                      backgroundColor: _listening ? Colors.red.shade600 : AppColors.primary,
                    ),
                    icon: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded, size: 32, color: AppColors.white),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _BigChoice extends StatelessWidget {
  const _BigChoice({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.4), width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: SizedBox(
          height: 140,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: AppColors.primary),
              const SizedBox(height: 8),
              Text(label, style: AppFonts.style(fontSize: 18, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
