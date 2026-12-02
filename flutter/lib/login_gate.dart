import 'dart:io';
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'common.dart';
import 'auth_service.dart';

class LoginGate extends StatefulWidget {
  final Widget child; // the normal RustDesk home page
  const LoginGate({super.key, required this.child});
  @override
  State<LoginGate> createState() => _LoginGateState();
}

class _LoginGateState extends State<LoginGate> {
  bool? _ok;
  final _u = TextEditingController();
  final _p = TextEditingController();
  String _err = '';

  // Quick Support build = executable name contains "quicksupport"
  bool get _isQuickSupport =>
      Platform.resolvedExecutable.toLowerCase().contains('qs');

  @override
  void initState() {
    super.initState();
    if (_isQuickSupport) {
      _ok = true; // no login for Quick Support
      return;
    }
    AuthService.isLoggedIn().then((v) {
      if (mounted) setState(() => _ok = v);
    });
  }

  Future<void> _submit() async {
    final ok = await AuthService.login(_u.text.trim(), _p.text);
    if (!mounted) return;
    setState(() {
      _ok = ok;
      _err = ok ? '' : 'Wrong username or password';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_ok == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_ok == true) return widget.child;
    return Scaffold(
      body: Stack(
        children: [
          if (isDesktop)
            const Positioned(
              top: 0,
              left: 0,
              right: 48,
              height: 32,
              child: DragToMoveArea(child: SizedBox.expand()),
            ),
          if (isDesktop)
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                tooltip: 'Close',
                icon: const Icon(Icons.close),
                onPressed: () => windowManager.destroy(),
              ),
            ),
          Center(
            child: SizedBox(
              width: 320,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(Platform.resolvedExecutable, style: const TextStyle(fontSize: 11)),
                TextField(
                    controller: _u,
                    decoration: const InputDecoration(labelText: 'Username')),
                TextField(
                    controller: _p,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                    onSubmitted: (_) => _submit()),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                        onPressed: _submit, child: const Text('Log in')),
                    if (isDesktop) ...[
                      const SizedBox(width: 12),
                      OutlinedButton(
                          onPressed: () => windowManager.destroy(),
                          child: const Text('Cancel')),
                    ],
                  ],
                ),
                if (_err.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(_err,
                        style: const TextStyle(color: Colors.red)),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}