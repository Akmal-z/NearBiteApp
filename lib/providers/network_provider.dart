import 'dart:async';
import 'package:flutter/material.dart';
import '../services/network_service.dart';

class NetworkProvider extends ChangeNotifier {
  bool _isOnline = true;

  bool get isOnline => _isOnline;

  StreamSubscription? _subscription;

  NetworkProvider() {
    _init();
  }

  void _init() async {
    _isOnline = await NetworkService.isConnected();

    notifyListeners();

    _subscription =
        NetworkService.connectionStream.listen((status) {
      _isOnline = status;

      notifyListeners();
    });
  }

  @override
 void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}