import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Render an independent first frame before initializing native services.
/// The real app (and any Firebase-dependent providers) mounts only on success.
class StartupGate extends StatefulWidget {
  const StartupGate({
    super.key,
    required this.initialize,
    required this.child,
    this.onError,
  });

  final Future<void> Function() initialize;
  final Widget child;
  final void Function(Object error, StackTrace stack)? onError;

  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  bool _starting = false;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_start());
    });
  }

  Future<void> _start() async {
    if (_starting || _ready || !mounted) return;
    setState(() {
      _starting = true;
      _failed = false;
    });
    try {
      await widget.initialize();
      if (!mounted) return;
      setState(() => _ready = true);
    } catch (error, stack) {
      // Diagnostics are best-effort; even a broken error reporter must
      // not prevent the actionable recovery screen from appearing.
      try {
        widget.onError?.call(error, stack);
      } catch (_) {}
      if (!mounted) return;
      setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) return widget.child;

    // Only built-in widgets and fonts: no Firebase, remote assets, or providers.
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: Scaffold(
        backgroundColor: const Color(0xFF050608),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Text('BOYCE ARMORY',
                      style: TextStyle(
                          color: Color(0xFFD4AF37),
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2)),
                  const SizedBox(height: 24),
                  if (_failed) ...<Widget>[
                    const Text(
                      'Unable to initialize the app. Check your connection '
                      'and try again.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _starting ? null : () => unawaited(_start()),
                      child: const Text('Retry'),
                    ),
                  ] else ...<Widget>[
                    const CircularProgressIndicator(color: Color(0xFFD4AF37)),
                    const SizedBox(height: 16),
                    const Text('Starting Boyce Armory…'),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
