/// Asks for a player name and pops with it once it is valid. Can stay open to
/// take several names in a row.
/// Does not own the rules; the caller passes [validate].
library;

import 'package:material_ui/material_ui.dart';

import '../../app/constants.dart';

class PlayerNameDialog extends StatefulWidget {
  const PlayerNameDialog({
    super.key,
    required this.title,
    required this.validate,
    this.initialName = '',
    this.onAddAnother,
  });

  final String title;
  final String initialName;
  final String? Function(String name) validate;

  /// Saves a name without closing. Null hides that button.
  final ValueChanged<String>? onAddAnother;

  @override
  State<PlayerNameDialog> createState() => _PlayerNameDialogState();
}

class _PlayerNameDialogState extends State<PlayerNameDialog> {
  late final _name = TextEditingController(text: widget.initialName);
  final _focus = FocusNode();
  String? _error;
  String? _added;

  @override
  void dispose() {
    _focus.dispose();
    _name.dispose();
    super.dispose();
  }

  bool _isValid() {
    final error = widget.validate(_name.text);
    setState(() => _error = error);
    return error == null;
  }

  void _submit() {
    if (_isValid()) Navigator.pop(context, _name.text);
  }

  void _addAnother() {
    if (!_isValid()) return;
    widget.onAddAnother!(_name.text);
    setState(() => _added = _name.text.trim());
    _name.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _name,
        focusNode: _focus,
        autofocus: true,
        maxLength: maxPlayerNameLength,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: 'Name',
          errorText: _error,
          helperText: _added == null ? null : 'Added $_added',
        ),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        // Overrides the default, which would close the keyboard on an error.
        onEditingComplete: widget.onAddAnother == null ? _submit : _addAnother,
      ),
      actionsOverflowButtonSpacing: 14,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(_added == null ? 'Cancel' : 'Done'),
        ),
        if (widget.onAddAnother != null)
          OutlinedButton(
            onPressed: _addAnother,
            child: const Text('Add another'),
          ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
