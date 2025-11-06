import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;

class InternetCheckScreen extends StatefulWidget {
  final Widget child;

  const InternetCheckScreen({super.key, required this.child});

  @override
  _InternetCheckScreenState createState() => _InternetCheckScreenState();
}

class _InternetCheckScreenState extends State<InternetCheckScreen> {
  late StreamSubscription<List<ConnectivityResult>> _subscription;
  bool _isConnected = true;

  @override
  void initState() {
    super.initState();
    _checkInternet(); // Initial check
    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      _updateConnectionStatus(results);
    });
  }

  Future<void> _updateConnectionStatus(List<ConnectivityResult> results) async {
    bool hasConnection = results.any((result) => result != ConnectivityResult.none);
    if (hasConnection) {
      hasConnection = await _hasInternetAccess(); // Check actual internet access
    }
    setState(() {
      _isConnected = hasConnection;
    });
  }

  Future<void> _checkInternet() async {
    final connectivityResults = await Connectivity().checkConnectivity();
    await _updateConnectionStatus(connectivityResults);
  }

  Future<bool> _hasInternetAccess() async {
    try {
      final response = await http.get(Uri.parse('https://www.google.com')).timeout(Duration(seconds: 5));
      return response.statusCode == 200;
    } on SocketException catch (_) {
      return false;
    } on TimeoutException catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isConnected) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.wifi_off, size: 80, color: Colors.red),
              SizedBox(height: 20),
              Text("No Internet Connection", style: TextStyle(fontSize: 18)),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: _checkInternet,
                child: Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }
    return widget.child;
  }
}
