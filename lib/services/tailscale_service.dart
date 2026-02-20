import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';

import 'ffi_service.dart';

class TailscaleStatus {
  final bool isRunning;
  final String? backendState;
  final String? tailnetName;
  final String? selfIP;

  TailscaleStatus({
    required this.isRunning,
    this.backendState,
    this.tailnetName,
    this.selfIP,
  });

  factory TailscaleStatus.fromJson(Map<String, dynamic> json) {
    return TailscaleStatus(
      isRunning: json['BackendState'] == 'Running',
      backendState: json['BackendState'],
      tailnetName: json['CurrentTailnet']?['Name'],
      selfIP: json['Self']?['TailscaleIPs']?.isNotEmpty == true
          ? json['Self']['TailscaleIPs'][0]
          : null,
    );
  }
}

class TailscaleService {
  static final TailscaleService _instance = TailscaleService._internal();
  factory TailscaleService() => _instance;
  TailscaleService._internal();

  final _statusController = StreamController<TailscaleStatus>.broadcast();
  Stream<TailscaleStatus> get statusStream => _statusController.stream;

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;
    bindings.init();
    _isInitialized = true;
    await refreshStatus();
  }

  void dispose() {
    bindings.cleanup();
    _statusController.close();
  }

  Future<void> connect() async {
    final error = bindings.connect();
    if (error != nullptr) {
      final message = error.toDartString();
      bindings.freeString(error);
      throw Exception(message);
    }
  }

  Future<void> disconnect() async {
    final error = bindings.disconnect();
    if (error != nullptr) {
      final message = error.toDartString();
      bindings.freeString(error);
      throw Exception(message);
    }
  }

  Future<TailscaleStatus> getStatus() async {
    final ptr = bindings.getStatus();
    final json = ptr.toDartString();
    bindings.freeString(ptr);
    
    final data = jsonDecode(json);
    return TailscaleStatus.fromJson(data);
  }

  Future<void> refreshStatus() async {
    try {
      final status = await getStatus();
      _statusController.add(status);
    } catch (e) {
      debugPrint('Failed to refresh status: $e');
    }
  }
}
