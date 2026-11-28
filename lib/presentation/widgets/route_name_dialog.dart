import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Asks for a route's name. Returns null on cancel; an empty name becomes
/// "My route".
Future<String?> askRouteName(BuildContext context, {String? initial}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _RouteNameDialog(initial: initial),
    );

class _RouteNameDialog extends StatefulWidget {
  const _RouteNameDialog({this.initial});

  final String? initial;

  @override
  State<_RouteNameDialog> createState() => _RouteNameDialogState();
}

class _RouteNameDialogState extends State<_RouteNameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final name = _name.text.trim();
    Navigator.of(context).pop(name.isEmpty ? 'My route' : name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surfaceRaised,
      title: Text(widget.initial == null ? 'Name this route' : 'Rename route'),
      content: TextField(
        key: const Key('route-name'),
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'e.g. Lake loop'),
        onSubmitted: (_) => _done(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          key: const Key('route-name-save'),
          onPressed: _done,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
