import 'package:firebase_auth/firebase_auth.dart';
import 'package:fooddeliveryapp/core/services/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:fooddeliveryapp/features/auth/data/services/auth.dart';
import 'package:fooddeliveryapp/features/navigation/screens/bottomnav.dart';
import 'package:fooddeliveryapp/features/auth/screens/onboarding.dart';

class Authwrapper extends StatelessWidget {
  const Authwrapper({super.key, this.sessionReady = false});
  final bool sessionReady;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final user = snapshot.data;
        if (user == null || (!sessionReady && AuthMethod.interactiveAuth)) return const Onboarding();
        return _SessionGate(key: ValueKey(user.uid), user: user, sessionReady: sessionReady);
      },
    );
  }
}

class _SessionGate extends StatefulWidget {
  const _SessionGate({super.key, required this.user, required this.sessionReady});
  final User user;
  final bool sessionReady;

  @override
  State<_SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<_SessionGate> {
  late Future<void> _session;

  @override
  void initState() {
    super.initState();
    _session = widget.sessionReady ? _loadReadySession() : AuthMethod().syncSession(widget.user);
  }

  Future<void> _loadReadySession() async {
    if (await SharedpreferenceHelper.getUserId() == null) {
      await AuthMethod().syncSession(widget.user);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _session,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError) {
          return Scaffold(body: Center(child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Unable to load account: ${snapshot.error}', textAlign: TextAlign.center),
              TextButton(onPressed: () => setState(() { _session = AuthMethod().syncSession(widget.user); }), child: const Text('Retry')),
              TextButton(onPressed: () async { await AuthMethod().SignOut(); }, child: const Text('Sign Out')),
            ]),
          )));
        }
        return const BottomNav();
      },
    );
  }
}
