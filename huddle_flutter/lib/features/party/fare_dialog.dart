import 'package:flutter/services.dart';

import '../../core/format.dart';
import '../../core/material.dart';

/// Asks the leader for a fare in whole rupees, showing the equal share live.
Future<int?> askFare(
  BuildContext context, {
  required String title,
  required String hint,
  required String action,
  required int people,
  int? initial,
}) => showDialog<int>(
  context: context,
  builder: (_) => _FareDialog(
    title: title,
    hint: hint,
    action: action,
    people: people,
    initial: initial,
  ),
);

class _FareDialog extends StatefulWidget {
  const _FareDialog({
    required this.title,
    required this.hint,
    required this.action,
    required this.people,
    this.initial,
  });

  final String title;
  final String hint;
  final String action;
  final int people;
  final int? initial;

  @override
  State<_FareDialog> createState() => _FareDialogState();
}

class _FareDialogState extends State<_FareDialog> {
  late final _fare = TextEditingController(text: widget.initial?.toString());

  @override
  void dispose() {
    _fare.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fare = int.tryParse(_fare.text);
    final valid = fare != null && fare >= 1 && fare <= 20000;
    void submit() {
      if (valid) Navigator.of(context).pop(fare);
    }

    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.hint),
            const SizedBox(height: 12),
            TextField(
              controller: _fare,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => submit(),
              decoration: InputDecoration(
                labelText: 'Fare',
                prefixText: '₹ ',
                errorText: fare != null && !valid
                    ? 'Enter between ₹1 and ₹20,000.'
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              valid
                  ? '${rupees((fare * 100 / widget.people).ceil() / 100)} each '
                        'for ${widget.people} people'
                  : 'Split equally between ${widget.people} people',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: valid ? submit : null,
          child: Text(widget.action),
        ),
      ],
    );
  }
}
