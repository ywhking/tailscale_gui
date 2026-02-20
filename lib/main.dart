import 'package:flutter/material.dart';
import 'dart:ffi';
import 'package:ffi/ffi.dart';
import 'ffi_service.dart';
import 'logger.dart';

void main() {
  Logger.info('🚀 Starting Tailscale GUI...');
  
  WidgetsFlutterBinding.ensureInitialized();
  Logger.info('Flutter binding initialized');
  
  try {
    bindings.init;
    Logger.info('✅ Initialization complete');
  } catch (e, stackTrace) {
    Logger.error('❌ Failed during initialization', error: e, stackTrace: stackTrace);
    rethrow;
  }
  
  runApp(const TailscaleApp());
}

class TailscaleApp extends StatelessWidget {
  const TailscaleApp({super.key});

  @override
  Widget build(BuildContext context) {
    Logger.info('Building TailscaleApp...');
    return MaterialApp(
      title: 'Tailscale GUI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isConnected = false;
  String _status = 'Unknown';
  String? _tailnetName;
  String? _selfIP;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    Logger.info('HomeScreen initState');
    _refreshStatus();
  }

  void _refreshStatus() {
    Logger.info('Refreshing status...');
    try {
      final ptr = bindings.getStatus();
      final json = ptr.toDartString();
      Logger.debug('Status JSON received (length: ${json.length})');
      
      bindings.freeString(ptr);
      Logger.debug('Status JSON freed');
      
      setState(() {
        _isConnected = json.contains('"BackendState":"Running"');
        _status = _isConnected ? 'Connected' : 'Disconnected';
        
        final tailnetMatch = RegExp(r'"Name":"([^"]+)"').firstMatch(json);
        _tailnetName = tailnetMatch?.group(1);
        
        final ipMatch = RegExp(r'"TailscaleIPs":\["([^"]+)"').firstMatch(json);
        _selfIP = ipMatch?.group(1);
        
        Logger.info('Status updated: $_status, Tailnet: $_tailnetName, IP: $_selfIP');
      });
    } catch (e, stackTrace) {
      Logger.error('❌ Failed to refresh status', error: e, stackTrace: stackTrace);
    }
  }

  Future<void> _toggleConnection() async {
    Logger.info('Toggle connection button pressed. Current state: $_isConnected');
    setState(() => _isLoading = true);
    
    try {
      if (_isConnected) {
        Logger.info('Disconnecting...');
        final error = bindings.disconnect();
        if (error != nullptr) {
          final msg = error.toDartString();
          bindings.freeString(error);
          throw Exception(msg);
        }
      } else {
        Logger.info('Connecting...');
        final error = bindings.connect();
        if (error != nullptr) {
          final msg = error.toDartString();
          bindings.freeString(error);
          throw Exception(msg);
        }
      }
      
      Logger.info('Waiting for status update...');
      await Future.delayed(const Duration(seconds: 1));
      _refreshStatus();
    } catch (e, stackTrace) {
      Logger.error('❌ Toggle connection failed', error: e, stackTrace: stackTrace);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
      Logger.info('Toggle connection operation completed');
    }
  }

  @override
  Widget build(BuildContext context) {
    Logger.debug('Building HomeScreen UI...');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tailscale'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _isConnected ? Colors.green : Colors.red,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _status,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    if (_tailnetName != null) ...[
                      const SizedBox(height: 8),
                      Text(_tailnetName!),
                    ],
                    if (_selfIP != null) ...[
                      const SizedBox(height: 16),
                      const Divider(),
                      Text('Your IP: $_selfIP'),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isLoading ? null : _toggleConnection,
                icon: _isLoading 
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(_isConnected ? Icons.power_off : Icons.power),
                label: Text(_isLoading 
                  ? 'Processing...' 
                  : (_isConnected ? 'Disconnect' : 'Connect')),
                style: FilledButton.styleFrom(
                  backgroundColor: _isConnected ? Colors.red : null,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  @override
  void dispose() {
    Logger.info('HomeScreen disposing...');
    super.dispose();
  }
}
