import 'dart:async';

import 'package:flutter/foundation.dart';

/// Notifies the router each time the auth stream emits.
class AuthStateListenable extends ChangeNotifier {
  AuthStateListenable(Stream<Object?> authStates) {
    _subscription = authStates.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
