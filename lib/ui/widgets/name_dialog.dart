import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Asks for the name something is saved under. Null when it was cancelled.
Future<String?> showNameDialog(BuildContext context, {required String title, required String label}) =>
    showDialog<String>(context: context, builder: (_) => _NameDialog(title: title, label: label));

class _NameDialog extends StatefulWidget {
  final String title;
  final String label;
  const _NameDialog({required this.title, required this.label});

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final name = _controller.text.trim();
    if (name.isNotEmpty) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 60,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: widget.label, counterText: ''),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.actionCancel)),
        ValueListenableBuilder(
          valueListenable: _controller,
          builder: (_, value, _) => FilledButton(
            onPressed: value.text.trim().isEmpty ? null : _save,
            child: Text(l10n.actionSave),
          ),
        ),
      ],
    );
  }
}
