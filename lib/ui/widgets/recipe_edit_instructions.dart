import 'package:flutter/material.dart';
import '../../utils/native_file_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../utils/platform_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/subscription_provider.dart';
import '../../../services/feature_gate.dart';
import '../../../utils/responsive_utils.dart';
import '../../theme/app_colors.dart';
import 'recipe_image.dart';
import '../../theme/tokens.dart';
import 'app_controls.dart';

/// Step data model for editing
class EditableStep {
  String id;
  String instruction;
  String? imagePath;

  /// Section header/divider (not a real step). Its [instruction] holds the
  /// section title; saved with notes == '__header__'. Mirrors ingredient headers.
  bool isHeader;

  EditableStep({
    required this.id,
    this.instruction = '',
    this.imagePath,
    this.isHeader = false,
  });
}

/// Simplified instructions editor with:
/// - Drag handle on RIGHT side
/// - Long-press to select (multi-select support)
/// - No visible delete button
/// - Confirm dialog before deleting
class InstructionsEditor extends ConsumerStatefulWidget {
  final List<EditableStep> steps;
  final ValueChanged<List<EditableStep>> onStepsChanged;
  final bool isPremium;

  /// Off where the page has its own buttons, which call
  /// [InstructionsEditorState.addStep] and [InstructionsEditorState.addSection].
  final bool showAddButtons;

  const InstructionsEditor({
    super.key,
    this.showAddButtons = true,
    required this.steps,
    required this.onStepsChanged,
    this.isPremium = false,
  });

  @override
  ConsumerState<InstructionsEditor> createState() => InstructionsEditorState();
}

class InstructionsEditorState extends ConsumerState<InstructionsEditor> {
  late List<EditableStep> _steps;
  final _focusNodes = <String, FocusNode>{};
  final Set<String> _selectedStepIds = {};
  bool _isSelectionMode = false;

  // ── Bulk text-edit mode ───────────────────────────────────────────
  // When toggled on, the structured per-step list is replaced with a
  // single multi-line text field where steps are separated by blank
  // lines. Images are preserved by index — snapshotted at entry so
  // they survive intermediate parse results while the user is mid-edit.
  bool _bulkEditMode = false;
  TextEditingController? _bulkController;
  final FocusNode _bulkFocusNode = FocusNode();
  // Snapshot of (id, imagePath) by index, taken when entering bulk mode.
  // Used so transient parse states during typing don't churn images.
  List<({String id, String? imagePath})> _bulkEditSnapshot = const [];

  @override
  void initState() {
    super.initState();
    _steps = List.from(widget.steps);
  }

  @override
  void didUpdateWidget(InstructionsEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.steps != oldWidget.steps) {
      _steps = List.from(widget.steps);
      // Clear selection if steps changed externally
      _selectedStepIds.clear();
      _isSelectionMode = false;
      // If we're in bulk edit, refresh the text content too
      if (_bulkEditMode && _bulkController != null) {
        _bulkController!.text = _serializeStepsToBulkText(_steps);
      }
    }
  }

  @override
  void dispose() {
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    _bulkController?.dispose();
    _bulkFocusNode.dispose();
    super.dispose();
  }

  // Convert the step list to a single editable string. Steps are
  // separated by a blank line (\n\n). Empty trailing steps are dropped.
  String _serializeStepsToBulkText(List<EditableStep> steps) {
    return steps
        .map((s) {
          final t = s.instruction.trim();
          if (t.isEmpty) return '';
          return s.isHeader ? '# $t' : t;
        })
        .where((s) => s.isNotEmpty)
        .join('\n\n');
  }

  // Parse bulk text back into steps using the snapshot of (id, image)
  // taken at entry time. Splits on blank lines. Preserves IDs and image
  // paths by index — items dropped past snapshot length get fresh IDs
  // and no image.
  List<EditableStep> _parseBulkTextFromSnapshot(String text) {
    final blocks = text
        .split(RegExp(r'\n\s*\n'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final now = DateTime.now().millisecondsSinceEpoch;
    return [
      for (var i = 0; i < blocks.length; i++)
        () {
          final raw = blocks[i];
          final isHdr = raw.startsWith('# ');
          return EditableStep(
            id: i < _bulkEditSnapshot.length
                ? _bulkEditSnapshot[i].id
                : 'step_${now}_$i',
            instruction: isHdr ? raw.substring(2).trim() : raw,
            imagePath: isHdr
                ? null
                : (i < _bulkEditSnapshot.length ? _bulkEditSnapshot[i].imagePath : null),
            isHeader: isHdr,
          );
        }(),
    ];
  }

  void _onBulkTextChanged() {
    // Re-parse and push to parent on every keystroke. This way the
    // recipe still saves correctly even if the user navigates away
    // without explicitly toggling back to list mode.
    final parsed = _parseBulkTextFromSnapshot(_bulkController?.text ?? '');
    _steps
      ..clear()
      ..addAll(parsed);
    widget.onStepsChanged(_steps);
    // Rebuild so the live step count in the header updates.
    if (mounted) setState(() {});
  }

  void _enterBulkEditMode() {
    _bulkEditSnapshot = _steps
        .map((s) => (id: s.id, imagePath: s.imagePath))
        .toList(growable: false);
    final text = _serializeStepsToBulkText(_steps);
    setState(() {
      _bulkController?.removeListener(_onBulkTextChanged);
      _bulkController?.dispose();
      _bulkController = TextEditingController(text: text)
        ..addListener(_onBulkTextChanged);
      _bulkEditMode = true;
      // Clear any active multi-select state on the list view
      _selectedStepIds.clear();
      _isSelectionMode = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bulkFocusNode.requestFocus();
    });
  }

  void _exitBulkEditMode() {
    // _steps was already kept in sync by _onBulkTextChanged. Just flip
    // the mode flag, prune stale focus nodes, and push one final
    // notification to the parent.
    setState(() {
      _bulkEditMode = false;
      _bulkController?.removeListener(_onBulkTextChanged);
      final liveIds = _steps.map((s) => s.id).toSet();
      final stale = _focusNodes.keys.where((id) => !liveIds.contains(id)).toList();
      for (final id in stale) {
        _focusNodes.remove(id)?.dispose();
      }
    });
    widget.onStepsChanged(_steps);
  }

  FocusNode _getFocusNode(String id) {
    return _focusNodes.putIfAbsent(id, () => FocusNode());
  }

  /// Back to the list, where a new step can take the cursor.
  void _showList() {
    if (_bulkEditMode) _exitBulkEditMode();
    if (_isSelectionMode) _clearSelection();
  }

  void addStep() {
    _showList();
    final newStep = EditableStep(
      id: 'step_${DateTime.now().millisecondsSinceEpoch}',
      instruction: '',
    );
    setState(() {
      _steps.add(newStep);
    });
    widget.onStepsChanged(_steps);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getFocusNode(newStep.id).requestFocus();
    });
  }

  void addSection() {
    _showList();
    final header = EditableStep(
      id: 'shdr_${DateTime.now().millisecondsSinceEpoch}',
      instruction: '',
      isHeader: true,
    );
    setState(() {
      _steps.add(header);
    });
    widget.onStepsChanged(_steps);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getFocusNode(header.id).requestFocus();
    });
  }

  void _removeSteps(List<String> stepIds) async {
    if (stepIds.isEmpty) return;

    final count = stepIds.length;
    final l10n = AppLocalizations.of(context)!;

    // Confirm dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(count == 1 ? l10n.deleteStep : l10n.deleteSteps),
        content: Text(
          count == 1
              ? l10n.stepWillBeRemoved
              : l10n.stepsWillBeRemoved(count),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _steps.removeWhere((s) => stepIds.contains(s.id));
        for (final id in stepIds) {
          _focusNodes.remove(id)?.dispose();
          _selectedStepIds.remove(id);
        }
        _isSelectionMode = _selectedStepIds.isNotEmpty;
      });
      widget.onStepsChanged(_steps);
    }
  }

  void _updateStep(int index, String text) {
    _steps[index].instruction = text;
    widget.onStepsChanged(_steps);
  }

  void _onReorder(int oldIndex, int newIndex) {
    // Can't reorder while in selection mode
    if (_isSelectionMode) return;

    setState(() {
      if (newIndex > oldIndex) newIndex--;
      // A section header carries its whole section: the header plus every step
      // beneath it up to the next header. Moving a header moves the block.
      var blockLen = 1;
      if (_steps[oldIndex].isHeader) {
        var end = oldIndex + 1;
        while (end < _steps.length && !_steps[end].isHeader) {
          end++;
        }
        blockLen = end - oldIndex;
      }
      final block = _steps.sublist(oldIndex, oldIndex + blockLen);
      _steps.removeRange(oldIndex, oldIndex + blockLen);
      // newIndex was computed for a single-item move; shift it back for any of
      // the block that sat before the drop target.
      var target = newIndex;
      if (target > oldIndex) target -= (blockLen - 1);
      target = target.clamp(0, _steps.length);
      _steps.insertAll(target, block);
    });
    widget.onStepsChanged(_steps);
    HapticFeedback.mediumImpact();
  }

  // Convert a step into a section header (or back), preserving its text. The
  // number labels recompute automatically on the next build.
  void _convertToHeader(int index) {
    setState(() {
      _steps[index].isHeader = true;
      _steps[index].imagePath = null; // headers never carry a photo
    });
    widget.onStepsChanged(_steps);
    HapticFeedback.selectionClick();
  }

  void _convertToStep(int index) {
    setState(() => _steps[index].isHeader = false);
    widget.onStepsChanged(_steps);
    HapticFeedback.selectionClick();
  }

  void _duplicateRow(int index) {
    final src = _steps[index];
    final copy = EditableStep(
      id: 'step_${DateTime.now().microsecondsSinceEpoch}',
      instruction: src.instruction,
      imagePath: src.imagePath,
      isHeader: src.isHeader,
    );
    setState(() => _steps.insert(index + 1, copy));
    widget.onStepsChanged(_steps);
  }

  void _toggleSelection(String stepId) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedStepIds.contains(stepId)) {
        _selectedStepIds.remove(stepId);
        if (_selectedStepIds.isEmpty) {
          _isSelectionMode = false;
        }
      } else {
        _selectedStepIds.add(stepId);
        _isSelectionMode = true;
      }
    });
  }

  void _onLongPress(String stepId) {
    if (!_isSelectionMode) {
      HapticFeedback.mediumImpact();
      setState(() {
        _selectedStepIds.add(stepId);
        _isSelectionMode = true;
      });
    }
  }

  void _clearSelection() {
    setState(() {
      _selectedStepIds.clear();
      _isSelectionMode = false;
    });
  }

  void _selectAll() {
    setState(() {
      _selectedStepIds.addAll(_steps.map((s) => s.id));
      _isSelectionMode = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_isSelectionMode || _bulkEditMode) ...[
          _buildHeader(theme, l10n),
          const SizedBox(height: Space.md),
        ],

        // ── Bulk text-edit mode ──────────────────────────────────
        if (_bulkEditMode)
          _BulkStepsEditor(
            controller: _bulkController!,
            focusNode: _bulkFocusNode,
            hint: l10n.stepsBulkEditHint,
          )
        // Steps list
        else if (_steps.isEmpty)
          _EmptyStepsState(onAdd: addStep)
        else
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: _steps.length,
            onReorder: _onReorder,
            proxyDecorator: (child, index, animation) {
              return AnimatedBuilder(
                animation: animation,
                builder: (context, child) => Material(
                  elevation: animation.value * 6,
                  borderRadius: BorderRadius.circular(12),
                  shadowColor: theme.colorScheme.primary.withValues(alpha: 0.3),
                  child: child,
                ),
                child: child,
              );
            },
            itemBuilder: (context, index) {
              final step = _steps[index];
              final isSelected = _selectedStepIds.contains(step.id);

              // Numbers start again under each section, as on the recipe.
              var stepNumber = 0;
              for (var k = index; k >= 0 && !_steps[k].isHeader; k--) {
                stepNumber++;
              }

              return _StepCard(
                key: ValueKey(step.id),
                index: index,
                stepNumber: stepNumber,
                step: step,
                focusNode: _getFocusNode(step.id),
                isSelected: isSelected,
                isSelectionMode: _isSelectionMode,
                onTextChanged: (text) => _updateStep(index, text),
                onImageChanged: (path) {
                  setState(() {
                    _steps[index].imagePath = path;
                  });
                  widget.onStepsChanged(_steps);
                },
                onLongPress: () => _onLongPress(step.id),
                onTap: _isSelectionMode ? () => _toggleSelection(step.id) : null,
                onConvertToSection: () => _convertToHeader(index),
                onConvertToStep: () => _convertToStep(index),
                onDuplicate: () => _duplicateRow(index),
                onDelete: () => _removeSteps([step.id]),
                onImageGateCheck: () =>
                    checkFeatureAccess(context, ref, GatedFeature.stepPhotos),
                hasStepPhotoAccess: GatedFeature.stepPhotos.isUnlockedFor(
                    ref.watch(subscriptionProvider).tier),
              );
            },
          ),

        if (!_isSelectionMode && !_bulkEditMode) ...[
          if (widget.showAddButtons)
            Padding(
              padding: const EdgeInsets.only(top: Space.lg),
              child: Row(
                spacing: Space.md - 2,
                children: [
                  Expanded(child: QuietPill(icon: Icons.add_rounded, label: l10n.addStep, onPressed: addStep)),
                  Expanded(child: QuietPill(icon: Icons.title_rounded, label: l10n.addSection, onPressed: addSection)),
                ],
              ),
            ),
          if (_steps.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: Space.md),
              child: TextButton(onPressed: _enterBulkEditMode, child: Text(l10n.editAllAsText)),
            ),
        ],

        // Selection action bar
        if (_isSelectionMode)
          _SelectionActionBar(
            selectedCount: _selectedStepIds.length,
            totalCount: _steps.length,
            onDelete: () => _removeSteps(_selectedStepIds.toList()),
            onSelectAll: _selectAll,
            onClear: _clearSelection,
          ),
      ],
    );
  }

  Widget _buildHeader(ThemeData theme, AppLocalizations l10n) {
    if (_isSelectionMode) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: AppLocalizations.of(context)!.selectionClear,
              onPressed: _clearSelection,
              visualDensity: VisualDensity.compact,
            ),
            Text(
              l10n.selectedCount(_selectedStepIds.length),
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            if (_selectedStepIds.length < _steps.length)
              TextButton(
                onPressed: _selectAll,
                child: Text(l10n.selectAll),
              ),
          ],
        ),
      );
    }

    // Counted from the text, so it follows splitting and merging.
    final blocks = (_bulkController?.text ?? '')
        .split(RegExp(r'\n\s*\n'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final sections = blocks.where((b) => b.startsWith('# ')).length;
    final steps = blocks.length - sections;

    return Row(
      children: [
        Expanded(
          child: Text(
            sections > 0 ? l10n.stepsSectionsCount(steps, sections) : l10n.stepCount(steps),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 14.5, color: context.appColors.textTertiary),
          ),
        ),
        TextButton(onPressed: _exitBulkEditMode, child: Text(l10n.editAsList)),
      ],
    );
  }
}

// ============ BULK STEPS EDITOR ============

/// Single multi-line text field for editing all steps at once.
/// Steps are separated by blank lines.
class _BulkStepsEditor extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;

  const _BulkStepsEditor({
    required this.controller,
    required this.focusNode,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: context.appColors.card,
        borderRadius: Radii.cardAll,
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        maxLines: null,
        minLines: 8,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: hint,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
          hintStyle: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.outline.withValues(alpha: 0.5),
          ),
        ),
        style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
      ),
    );
  }
}

// ============ STEP CARD ============

class _StepCard extends StatefulWidget {
  final int index;

  /// Number within the step's own section (mirrors the view screen), read-only.
  final int stepNumber;
  final EditableStep step;
  final FocusNode focusNode;
  final bool isSelected;
  final bool isSelectionMode;

  final ValueChanged<String> onTextChanged;
  final ValueChanged<String?> onImageChanged;
  final VoidCallback onLongPress;
  final VoidCallback? onTap;
  final VoidCallback onConvertToSection;
  final VoidCallback onConvertToStep;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;
  final bool Function() onImageGateCheck;
  final bool hasStepPhotoAccess;

  const _StepCard({
    super.key,
    required this.index,
    required this.stepNumber,
    required this.step,
    required this.focusNode,
    required this.isSelected,
    required this.isSelectionMode,
    required this.onTextChanged,
    required this.onImageChanged,
    required this.onLongPress,
    required this.onConvertToSection,
    required this.onConvertToStep,
    required this.onDuplicate,
    required this.onDelete,
    required this.onImageGateCheck,
    required this.hasStepPhotoAccess,
    this.onTap,
  });

  @override
  State<_StepCard> createState() => _StepCardState();
}

class _StepCardState extends State<_StepCard> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.step.instruction);
  }

  @override
  void didUpdateWidget(_StepCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only update the controller text if the step identity changed (e.g. reorder)
    if (oldWidget.step.instruction != widget.step.instruction &&
        _controller.text != widget.step.instruction) {
      _controller.text = widget.step.instruction;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Forward getters for cleaner access
  int get index => widget.index;
  EditableStep get step => widget.step;
  FocusNode get focusNode => widget.focusNode;
  bool get isSelected => widget.isSelected;
  bool get isSelectionMode => widget.isSelectionMode;
  ValueChanged<String> get onTextChanged => widget.onTextChanged;
  ValueChanged<String?> get onImageChanged => widget.onImageChanged;
  VoidCallback get onLongPress => widget.onLongPress;
  VoidCallback? get onTap => widget.onTap;
  bool Function() get onImageGateCheck => widget.onImageGateCheck;
  bool get hasStepPhotoAccess => widget.hasStepPhotoAccess;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;

    if (isSelectionMode) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _selectionRow(context, theme, c),
      );
    }

    return step.isHeader ? _headerContent(context, theme, c) : _stepContent(context, c);
  }

  InputDecoration _bare(String hint, TextStyle style, AppColors c, double vertical) => InputDecoration(
        hintText: hint,
        hintStyle: style.copyWith(color: c.textTertiary, fontWeight: FontWeight.w400),
        filled: false,
        isDense: true,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: EdgeInsets.symmetric(vertical: vertical),
      );

  // ── Section: a heading, edited where it stands ──
  Widget _headerContent(BuildContext context, ThemeData theme, AppColors c) {
    final l10n = AppLocalizations.of(context)!;
    final style = theme.textTheme.titleMedium!.copyWith(
      fontSize: 19,
      fontWeight: FontWeight.w600,
      color: c.textPrimary,
    );
    return Padding(
      padding: EdgeInsets.only(top: index == 0 ? 0 : Space.lg),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              focusNode: focusNode,
              controller: _controller,
              maxLines: null,
              minLines: 1,
              textCapitalization: TextCapitalization.words,
              decoration: _bare(l10n.ingredientHeader, style, c, 12),
              style: style,
              onChanged: onTextChanged,
            ),
          ),
          _overflowMenu(context, c),
          _dragHandle(c),
        ],
      ),
    );
  }

  // ── Step: its number and text at full width. The one being edited is a
  // card with what can be done to it underneath. ──
  Widget _stepContent(BuildContext context, AppColors c) {
    final l10n = AppLocalizations.of(context)!;
    final style = TextStyle(fontSize: 16, height: 1.45, color: c.textPrimary);
    final hasImage = step.imagePath != null &&
        step.imagePath!.isNotEmpty &&
        FileExistsCache.exists(step.imagePath!);
    // A tap on the actions belongs to the field, so it keeps the cursor and
    // they do not vanish from under the pointer.
    return TextFieldTapRegion(
      child: ListenableBuilder(
        listenable: focusNode,
        builder: (context, field) {
          final active = focusNode.hasFocus;
          return Container(
            margin: const EdgeInsets.only(bottom: Space.sm),
            padding: const EdgeInsetsDirectional.only(start: Space.md),
            decoration: BoxDecoration(
              color: active ? c.card : c.card.withValues(alpha: 0),
              borderRadius: Radii.cardAll,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                field!,
                if (active)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _StepAction(
                          icon: Icons.add_a_photo_outlined,
                          label: l10n.stepPhoto,
                          onTap: () => _showImagePicker(context),
                        ),
                        _StepAction(
                          icon: Icons.content_copy_rounded,
                          label: l10n.duplicate,
                          onTap: widget.onDuplicate,
                        ),
                        _StepAction(
                          icon: Icons.delete_outline_rounded,
                          label: l10n.delete,
                          color: c.destructive,
                          onTap: widget.onDelete,
                        ),
                        _overflowMenu(context, c),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 28,
              child: Padding(
                padding: const EdgeInsets.only(top: 11),
                child: Text(
                  '${widget.stepNumber}',
                  style: TextStyle(fontSize: 17, height: 1.3, fontWeight: FontWeight.w700, color: c.accentText),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    focusNode: focusNode,
                    controller: _controller,
                    maxLines: null,
                    minLines: 1,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: _bare(l10n.enterInstruction, style, c, 11),
                    style: style,
                    onChanged: onTextChanged,
                  ),
                  if (hasImage)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Space.md),
                      child: Clickable(
                        onTap: () => _showImagePicker(context),
                        tooltip: AppLocalizations.of(context)!.editChangePhoto,
                        focusRadius: Radii.lgAll,
                        builder: (context, _) => ClipRRect(
                          borderRadius: Radii.lgAll,
                          child: SizedBox(
                            height: 120,
                            width: 180,
                            child: buildFileImage(step.imagePath!, fit: BoxFit.cover, cacheHeight: 360),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            _dragHandle(c),
          ],
        ),
      ),
    );
  }

  Widget _dragHandle(AppColors c) {
    return ReorderableDragStartListener(
      index: index,
      child: SizedBox(
        width: 36,
        height: 46,
        child: Icon(Icons.drag_handle_rounded, color: c.textTertiary),
      ),
    );
  }

  Widget _overflowMenu(BuildContext context, AppColors c) {
    final l10n = AppLocalizations.of(context)!;
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, size: 20, color: c.textTertiary),
      padding: EdgeInsets.zero,
      tooltip: '',
      onSelected: (v) {
        switch (v) {
          case 'toSection':
            widget.onConvertToSection();
            break;
          case 'toStep':
            widget.onConvertToStep();
            break;
          case 'duplicate':
            widget.onDuplicate();
            break;
          case 'delete':
            widget.onDelete();
            break;
        }
      },
      itemBuilder: (context) {
        if (step.isHeader) {
          return [
            PopupMenuItem<String>(
                value: 'toStep',
                child: _menuRow(c, Icons.list_alt_outlined, l10n.convertToStep)),
            PopupMenuItem<String>(
                value: 'duplicate', child: _menuRow(c, Icons.copy_outlined, l10n.duplicate)),
            const PopupMenuDivider(),
            PopupMenuItem<String>(
                value: 'delete',
                child: _menuRow(c, Icons.delete_outline, l10n.delete, destructive: true)),
          ];
        }
        return [
          PopupMenuItem<String>(
              value: 'toSection', child: _menuRow(c, Icons.segment, l10n.convertToSection)),
        ];
      },
    );
  }

  Widget _menuRow(AppColors c, IconData icon, String label, {bool destructive = false}) {
    final color = destructive ? c.destructive : c.textPrimary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: color)),
      ],
    );
  }

  // Compact checkbox + text row, used only while multi-selecting.
  Widget _selectionRow(BuildContext context, ThemeData theme, AppColors c) {
    final l10n = AppLocalizations.of(context)!;
    return Clickable(
      onTap: onTap,
      onLongPress: onLongPress,
      selected: isSelected,
      focusRadius: BorderRadius.circular(12),
      builder: (context, _) => Container(
        decoration: BoxDecoration(
          color: isSelected ? c.accent.withValues(alpha: 0.12) : c.surfaceRaised,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? c.accent : c.outline.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: isSelected ? c.accent : Colors.transparent,
                border: Border.all(color: isSelected ? c.accent : c.outline, width: 2),
                shape: BoxShape.circle,
              ),
              child: isSelected ? Icon(Icons.check, size: 16, color: c.onAccent) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                step.instruction.trim().isEmpty
                    ? (step.isHeader ? l10n.ingredientHeader : l10n.enterInstruction)
                    : step.instruction,
                style: step.isHeader
                    ? theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700, color: c.accentText)
                    : theme.textTheme.bodyMedium?.copyWith(color: c.textPrimary),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showImagePicker(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasExistingImage = step.imagePath != null && step.imagePath!.isNotEmpty;

    // Gate: adding NEW step photos requires Premium or higher.
    // Users can still remove existing photos (from imports/transfers).
    if (!hasExistingImage && !onImageGateCheck()) return;

    final picker = ImagePicker();

    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            if (step.imagePath != null && step.imagePath!.isNotEmpty)
              ListTile(
                leading: Icon(Icons.delete_outline, color: ctx.appColors.destructive),
                title: Text(l10n.removeImage),
                onTap: () {
                  Navigator.pop(ctx);
                  onImageChanged(null);
                },
              ),
            if (supportsCamera)
              ListTile(
                leading: Icon(
                  Icons.camera_alt,
                  color: hasStepPhotoAccess ? null : Theme.of(context).disabledColor,
                ),
                title: Text(l10n.takePhoto),
                subtitle: hasStepPhotoAccess
                    ? null
                    : Text(l10n.requiresPremium,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.outline,
                    )),
                onTap: hasStepPhotoAccess
                    ? () async {
                  Navigator.pop(ctx);
                  final image = await picker.pickImage(source: ImageSource.camera);
                  if (image != null && context.mounted) {
                    onImageChanged(image.path);
                  }
                }
                    : () {
                  Navigator.pop(ctx);
                  onImageGateCheck(); // Shows upgrade sheet
                },
              ),
            ListTile(
              leading: Icon(
                Icons.photo_library,
                color: hasStepPhotoAccess ? null : Theme.of(context).disabledColor,
              ),
              title: Text(l10n.chooseFromGallery),
              subtitle: hasStepPhotoAccess
                  ? null
                  : Text(l10n.requiresPremium,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.outline,
                  )),
              onTap: hasStepPhotoAccess
                  ? () async {
                Navigator.pop(ctx);
                final image = await picker.pickImage(source: ImageSource.gallery);
                if (image != null && context.mounted) {
                  onImageChanged(image.path);
                }
              }
                  : () {
                Navigator.pop(ctx);
                onImageGateCheck(); // Shows upgrade sheet
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Something to do with the step being edited, in words.
class _StepAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;
  const _StepAction({required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: color ?? context.appColors.textPrimary,
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: Space.sm),
        textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ============ SELECTION ACTION BAR ============

class _SelectionActionBar extends StatelessWidget {
  final int selectedCount;
  final int totalCount;
  final VoidCallback onDelete;
  final VoidCallback onSelectAll;
  final VoidCallback onClear;

  const _SelectionActionBar({
    required this.selectedCount,
    required this.totalCount,
    required this.onDelete,
    required this.onSelectAll,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FilledButton.tonalIcon(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
            label: Text(l10n.deleteCount(selectedCount)),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
          ),
        ],
      ),
    );
  }
}

// ============ EMPTY STATE ============

class _EmptyStepsState extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyStepsState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(Icons.format_list_numbered, size: 48, color: theme.colorScheme.outline.withValues(alpha: 0.5)),
          const SizedBox(height: 12),
          Text(
            l10n.instructionsNoSteps,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.instructionsAddStepsGuide,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: Text(l10n.addFirstStep),
          ),
        ],
      ),
    );
  }
}

// ============ SIMPLE INGREDIENTS EDITOR ============

/// Simplified ingredients editor - each ingredient on its own line
/// Type an ingredient, press Enter, move to next line
class IngredientsEditor extends StatefulWidget {
  final List<String> ingredients;
  final ValueChanged<List<String>> onIngredientsChanged;

  const IngredientsEditor({
    super.key,
    required this.ingredients,
    required this.onIngredientsChanged,
  });

  @override
  State<IngredientsEditor> createState() => _IngredientsEditorState();
}

class _IngredientsEditorState extends State<IngredientsEditor> {
  late TextEditingController _controller;
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.ingredients.join('\n'));
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final lines = _controller.text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    widget.onIngredientsChanged(lines);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;

    final count = _controller.text
        .split('\n')
        .where((s) => s.trim().isNotEmpty)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              l10n.ingredientsTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            Text(
              l10n.ingredientCount(count),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: isDark ? theme.colorScheme.surfaceContainerHigh : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.2)),
          ),
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            maxLines: null,
            minLines: 5,
            decoration: InputDecoration(
              hintText: l10n.ingredientPerLineHint,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
              hintStyle: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.outline.withValues(alpha: 0.5),
              ),
            ),
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.8),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.ingredientTip,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
        ),
      ],
    );
  }
}