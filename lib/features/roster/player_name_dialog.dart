/// Asks for a player name and pops with it once it is valid.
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
  });

  final String title;
  final String initialName;
  final String? Function(String name) validate;

  @override
  State<PlayerNameDialog> createState() => _PlayerNameDialogState();
}

class _PlayerNameDialogState extends State<PlayerNameDialog> {
  late final _name = TextEditingController(text: widget.initialName);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final error = widget.validate(_name.text);
    if (error == null) {
      Navigator.pop(context, _name.text);
    } else {
      setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _name,
        autofocus: true,
        maxLength: maxPlayerNameLength,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(labelText: 'Name', errorText: _error),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        // Overrides the default, which would close the keyboard on an error.
        onEditingComplete: _submit,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
