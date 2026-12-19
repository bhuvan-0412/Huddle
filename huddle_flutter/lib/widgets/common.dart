import 'dart:async';

import '../core/format.dart';
import '../core/material.dart';
import '../core/theme.dart';

void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

/// A button that shows progress while its action runs and reports failures.
class ActionButton extends StatefulWidget {
  const ActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.outlined = false,
    this.style,
  });

  final String label;
  final Future<void> Function()? onPressed;
  final IconData? icon;
  final bool outlined;
  final ButtonStyle? style;

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.onPressed!();
    } catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(messageOf(error))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onPressed = widget.onPressed == null || _busy ? null : _run;
    final label = Text(widget.label, textAlign: TextAlign.center);
    final icon = _busy
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          )
        : widget.icon == null
        ? null
        : Icon(widget.icon, size: 20);
    return widget.outlined
        ? OutlinedButton.icon(
            onPressed: onPressed,
            style: widget.style,
            icon: icon,
            label: label,
          )
        : FilledButton.icon(
            onPressed: onPressed,
            style: widget.style,
            icon: icon,
            label: label,
          );
  }
}

/// A full-area problem or empty state, with a way forward.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.title,
    this.body,
    this.action,
    this.onAction,
  });

  factory StateMessage.error(Object error, VoidCallback retry) => StateMessage(
    title: messageOf(error),
    action: 'Try again',
    onAction: retry,
  );

  final String title;
  final String? body;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleMedium),
          if (body != null) ...[
            const SizedBox(height: 6),
            Text(body!, style: text.bodyMedium),
          ],
          if (action != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onAction, child: Text(action!)),
          ],
        ],
      ),
    );
  }
}

/// Grey bars where rows will appear.
class LoadingRows extends StatelessWidget {
  const LoadingRows({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading',
    child: Column(
      children: [
        for (var i = 0; i < count; i++)
          Container(
            height: 64,
            margin: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            decoration: BoxDecoration(
              color: HuddleColors.panel,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
      ],
    ),
  );
}

/// Rebuilds every few seconds, for "in 4 min" texts.
class Ticking extends StatefulWidget {
  const Ticking({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  State<Ticking> createState() => _TickingState();
}

class _TickingState extends State<Ticking> {
  late final Timer _timer = Timer.periodic(
    const Duration(seconds: 5),
    (_) => setState(() {}),
  );

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}

/// Minutes from now, as one-tap choices.
class MinutesPicker extends StatelessWidget {
  const MinutesPicker({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.exact = false,
  });

  final List<int> options;
  final int? value;
  final ValueChanged<int> onChanged;

  /// Whether the number is a promise rather than someone's estimate.
  final bool exact;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final m in options)
        ChoiceChip(
          label: Text(m == 0 ? "I'm here" : '${exact ? '' : '~'}$m min'),
          selected: m == value,
          onSelected: (_) => onChanged(m),
        ),
    ],
  );
}

/// A form question and its control.
class Field extends StatelessWidget {
  const Field({super.key, required this.label, this.hint, required this.child});

  final String label;
  final String? hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.titleMedium),
          if (hint != null) Text(hint!, style: text.bodySmall),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: child),
        ],
      ),
    );
  }
}

/// Keeps phone layouts readable on a laptop.
class PhoneWidth extends StatelessWidget {
  const PhoneWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

void push(BuildContext context, Widget screen) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => screen));

/// Equal-width buttons at the bottom, no wider than the content above them.
class BottomActions extends StatelessWidget {
  const BottomActions({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    minimum: const EdgeInsets.fromLTRB(20, 10, 20, 16),
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Row(
          spacing: 12,
          children: [for (final c in children) Expanded(child: c)],
        ),
      ),
    ),
  );
}
