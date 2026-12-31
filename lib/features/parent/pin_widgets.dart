import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:learning_core/learning_core.dart';

import '../../app/app_scope.dart';
import '../../ui/strings.dart';

/// Asks for the parent PIN. Wrong tries are counted and locked by [ParentPinService].
class PinGate extends StatefulWidget {
  const PinGate({super.key, required this.onPassed});

  final VoidCallback onPassed;

  @override
  State<PinGate> createState() => _PinGateState();
}

class _PinGateState extends State<PinGate> {
  final _field = TextEditingController();
  String? _message;
  bool _busy = false;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final services = context.services;
    setState(() => _busy = true);
    final result = await services.parentPin.verify(_field.text);
    if (!mounted) return;
    _field.clear();
    switch (result) {
      case PinAccepted():
        widget.onPassed();
      case PinRejected(:final attemptsBeforeLock):
        setState(() {
          _busy = false;
          _message = S.pinWrong(attemptsBeforeLock);
        });
      case PinLocked(:final until):
        final secs = until.difference(services.clock()).inSeconds + 1;
        setState(() {
          _busy = false;
          _message = S.pinLocked(secs < 1 ? 1 : secs);
        });
    }
  }

  Future<void> _forgot() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text(S.pinForgot),
        content: const Text(S.pinForgotWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text(S.cancel),
          ),
          FilledButton(
            key: const ValueKey('confirm-forgot-pin'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text(S.deleteAll),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final nav = Navigator.of(context);
    final state = context.appState;
    // Erase first, then drop the PIN: the protection is never bypassed silently.
    await state.deleteCurrentLearnerData();
    await state.services.parentPin.clear();
    nav.popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline_rounded, size: 56),
            const SizedBox(height: 12),
            Text(S.pinTitle, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            SizedBox(
              width: 220,
              child: TextField(
                key: const ValueKey('pin-field'),
                controller: _field,
                autofocus: true,
                obscureText: true,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(ParentPinService.maxLength),
                ],
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 32, letterSpacing: 8),
                onSubmitted: (_) => _submit(),
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
            ),
            if (_message != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_message!, key: const ValueKey('pin-message')),
              ),
            const SizedBox(height: 16),
            FilledButton(
              key: const ValueKey('pin-enter'),
              onPressed: _busy ? null : _submit,
              child: const Text(S.enter),
            ),
            TextButton(
              key: const ValueKey('pin-forgot'),
              onPressed: _forgot,
              child: const Text(S.pinForgot),
            ),
          ],
        ),
      ),
    );
  }
}

/// PIN management inside the parent area (the parent already passed the gate).
class PinSettingsSection extends StatefulWidget {
  const PinSettingsSection({super.key});

  @override
  State<PinSettingsSection> createState() => _PinSettingsSectionState();
}

class _PinSettingsSectionState extends State<PinSettingsSection> {
  late Future<bool> _isSet;
  bool _initialised = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialised) {
      _initialised = true;
      _isSet = context.services.parentPin.isSet();
    }
  }

  void _refresh() {
    final next = context.services.parentPin.isSet();
    setState(() {
      _isSet = next;
    });
  }

  Future<void> _setPin() async {
    final services = context.services;
    final pin = await showDialog<String>(
      context: context,
      builder: (_) => const _NewPinDialog(),
    );
    if (pin == null) return;
    await services.parentPin.setPin(pin);
    if (mounted) _refresh();
  }

  Future<void> _remove() async {
    await context.services.parentPin.clear();
    if (mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder<bool>(
      future: _isSet,
      builder: (context, snap) {
        final isSet = snap.data ?? false;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.pinSection, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              isSet ? S.pinIsSet : S.pinNone,
              key: const ValueKey('pin-status'),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  key: const ValueKey('pin-set'),
                  onPressed: _setPin,
                  child: Text(isSet ? S.pinChange : S.pinSetAction),
                ),
                if (isSet)
                  OutlinedButton(
                    key: const ValueKey('pin-remove'),
                    onPressed: _remove,
                    child: const Text(S.pinRemove),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(S.pinNote, style: theme.textTheme.bodySmall),
          ],
        );
      },
    );
  }
}

class _NewPinDialog extends StatefulWidget {
  const _NewPinDialog();

  @override
  State<_NewPinDialog> createState() => _NewPinDialogState();
}

class _NewPinDialogState extends State<_NewPinDialog> {
  final _a = TextEditingController();
  final _b = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  void _save() {
    if (!ParentPinService.isValidFormat(_a.text)) {
      setState(() => _error = S.pinInvalid);
    } else if (_a.text != _b.text) {
      setState(() => _error = S.pinMismatch);
    } else {
      Navigator.pop(context, _a.text);
    }
  }

  Widget _field(String key, TextEditingController c, String label) => TextField(
    key: ValueKey(key),
    controller: c,
    obscureText: true,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(ParentPinService.maxLength),
    ],
    decoration: InputDecoration(labelText: label),
  );

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(S.pinSection),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _field('pin-new', _a, S.pinNew),
          _field('pin-repeat', _b, S.pinRepeat),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_error!, key: const ValueKey('pin-dialog-error')),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(S.cancel),
        ),
        FilledButton(
          key: const ValueKey('pin-save'),
          onPressed: _save,
          child: const Text(S.pinSave),
        ),
      ],
    );
  }
}
