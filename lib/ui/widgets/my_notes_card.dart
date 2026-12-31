// © 2026 Affluent Labs LLC. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';

import '../../services/my_notes_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import 'app_snackbar.dart';

/// Personal notes section displayed on a recipe page, clearly separated from
/// the recipe's own author/chef notes.
///
/// Edits save directly through [MyNotesService.save], so users can jot down
/// tweaks or substitutions on any recipe (including official or shared
/// cookbook recipes) without opening the full recipe editor.
class MyNotesCard extends ConsumerStatefulWidget {
  final String recipeId;
  final String? initialNotes;
  final bool enabled;
  final VoidCallback? onSaved;

  const MyNotesCard({
    super.key,
    required this.recipeId,
    required this.initialNotes,
    this.enabled = true,
    this.onSaved,
  });

  @override
  ConsumerState<MyNotesCard> createState() => _MyNotesCardState();
}

class _MyNotesCardState extends ConsumerState<MyNotesCard> {
  late final TextEditingController _controller;
  String? _displayedNotes;
  bool _editing = false;
  bool _saving = false;

  static String? _normalize(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  void initState() {
    super.initState();
    _displayedNotes = _normalize(widget.initialNotes);
    _controller = TextEditingController(text: _displayedNotes ?? '');
  }

  @override
  void didUpdateWidget(covariant MyNotesCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = _normalize(widget.initialNotes);
    if (oldWidget.recipeId != widget.recipeId) {
      _editing = false;
      _saving = false;
      _displayedNotes = incoming;
      _controller.text = incoming ?? '';
    } else if (!_editing && _normalize(oldWidget.initialNotes) != incoming) {
      _displayedNotes = incoming;
      _controller.text = incoming ?? '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startEditing() {
    if (!widget.enabled || _saving) return;
    _controller.text = _displayedNotes ?? '';
    setState(() => _editing = true);
  }

  void _cancelEditing() {
    _controller.text = _displayedNotes ?? '';
    setState(() => _editing = false);
  }

  Future<void> _save(String? text) async {
    if (!widget.enabled || _saving) return;
    final targetRecipeId = widget.recipeId;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _saving = true);
    try {
      final saved = await ref.read(myNotesProvider).save(targetRecipeId, text);
      if (!mounted || widget.recipeId != targetRecipeId) return;
      setState(() {
        _displayedNotes = saved;
        _controller.text = saved ?? '';
        _editing = false;
        _saving = false;
      });
      widget.onSaved?.call();
      AppSnackbar.success(
        context,
        saved == null ? l10n.myNotesCleared : l10n.myNotesSaved,
      );
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        AppSnackbar.error(context, e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final theme = Theme.of(context);
    final hasNote = _displayedNotes != null;
    final canInteract = widget.enabled && !_saving;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: Radii.cardAll,
        border: Border.all(color: c.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.edit_note_rounded,
                size: 20,
                color: c.accentText,
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Text(
                  l10n.myNotesTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
              ),
              if (!_editing && hasNote)
                SelectionContainer.disabled(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 19),
                        tooltip: l10n.actionEdit,
                        visualDensity: VisualDensity.compact,
                        onPressed: canInteract ? _startEditing : null,
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, size: 19),
                        tooltip: l10n.myNotesClear,
                        visualDensity: VisualDensity.compact,
                        onPressed: canInteract ? () => _save(null) : null,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            l10n.myNotesHelper,
            style: theme.textTheme.bodySmall?.copyWith(
              color: c.textTertiary,
            ),
          ),
          const SizedBox(height: Space.sm + 4),
          if (_editing)
            SelectionContainer.disabled(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    key: const Key('my_notes_inline_field'),
                    controller: _controller,
                    enabled: canInteract,
                    minLines: 3,
                    maxLines: 8,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: l10n.myNotesHint,
                      filled: true,
                      fillColor: c.surface,
                      border: OutlineInputBorder(
                        borderRadius: Radii.mdAll,
                        borderSide: BorderSide(color: c.hairline),
                      ),
                    ),
                  ),
                  const SizedBox(height: Space.sm),
                  Wrap(
                    spacing: Space.sm,
                    runSpacing: Space.xs,
                    alignment: WrapAlignment.end,
                    children: [
                      if (hasNote)
                        TextButton(
                          onPressed: canInteract ? () => _save(null) : null,
                          child: Text(l10n.myNotesClear),
                        ),
                      TextButton(
                        onPressed: canInteract ? _cancelEditing : null,
                        child: Text(l10n.actionCancel),
                      ),
                      FilledButton(
                        key: const Key('my_notes_save_button'),
                        onPressed:
                            canInteract ? () => _save(_controller.text) : null,
                        child: Text(l10n.actionSave),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else if (hasNote)
            Text(
              _displayedNotes!,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 15,
                height: 1.5,
                color: c.textPrimary,
              ),
            )
          else
            SelectionContainer.disabled(
              child: OutlinedButton.icon(
                key: const Key('my_notes_add_button'),
                onPressed: canInteract ? _startEditing : null,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l10n.myNotesAdd),
              ),
            ),
        ],
      ),
    );
  }
}
