import 'dart:ffi';
import 'dart:io';
import 'package:ffi/ffi.dart';
import 'logger.dart';

DynamicLibrary _openDynamicLibrary() {
  Logger.info('Opening dynamic library for platform: ${Platform.operatingSystem}');
  
  if (Platform.isAndroid) {
    Logger.debug('Loading Android library: libtailscale.so');
    return DynamicLibrary.open('libtailscale.so');
  } else if (Platform.isIOS) {
    Logger.debug('Loading iOS library: process()');
    return DynamicLibrary.process();
  } else if (Platform.isWindows) {
    Logger.debug('Loading Windows library: tailscale.dll');
    return DynamicLibrary.open('tailscale.dll');
  } else if (Platform.isLinux) {
    Logger.info('Searching for Linux library...');
    
    final List<String> possiblePaths = [
      './libtailscale.so',
      '${File(Platform.resolvedExecutable).parent.path}/libtailscale.so',
      '/usr/local/lib/libtailscale.so',
      '/usr/lib/libtailscale.so',
      '/home/ywhking/code/tailscale_gui/linux/libtailscale.so',
    ];
    
    Logger.debug('Searching in paths: ${possiblePaths.join(", ")}');
    
    for (final path in possiblePaths) {
      Logger.debug('Checking path: $path');
      if (File(path).existsSync()) {
        Logger.info('✅ Library found at: $path');
        return DynamicLibrary.open(path);
      }
    }
    
    Logger.error('❌ Library not found in any search path');
    throw Exception(
      'Could not find libtailscale.so. Searched in:\n' +
      possiblePaths.map((p) => '  - $p').join('\n') +
      '\n\nSolutions:\n' +
      '1. Set LD_LIBRARY_PATH: export LD_LIBRARY_PATH=/path/to/lib:\$LD_LIBRARY_PATH\n' +
      '2. Copy to system: sudo cp libtailscale.so /usr/local/lib/ && sudo ldconfig\n' +
      '3. Use absolute path in code'
    );
  } else if (Platform.isMacOS) {
    Logger.debug('Loading macOS library: libtailscale.dylib');
    return DynamicLibrary.open('libtailscale.dylib');
  }
  
  Logger.error('❌ Unsupported platform: ${Platform.operatingSystem}');
  throw UnsupportedError('Unsupported platform: ${Platform.operatingSystem}');
}

final DynamicLibrary _dylib = _openDynamicLibrary();

class TailscaleBindings {
  late final void Function() init = _createInit();
  late final void Function() cleanup = _createCleanup();
  late final Pointer<Utf8> Function() connect = _createConnect();
  late final Pointer<Utf8> Function() disconnect = _createDisconnect();
  late final Pointer<Utf8> Function() getStatus = _createGetStatus();
  late final void Function(Pointer<Utf8>) freeString = _createFreeString();
  
  void Function() _createInit() {
    return () {
      Logger.info('Initializing Tailscale FFI...');
      try {
        final func = _dylib.lookup<NativeFunction<Void Function()>>('tailscale_init');
        Logger.debug('tailscale_init function found');
        func.asFunction<void Function()>()();
        Logger.info('✅ Tailscale FFI initialized successfully');
      } catch (e, stackTrace) {
        Logger.error('❌ Failed to initialize Tailscale FFI', error: e, stackTrace: stackTrace);
        rethrow;
      }
    };
  }

  void Function() _createCleanup() {
    return () {
      Logger.info('Cleaning up Tailscale FFI...');
      try {
        final func = _dylib.lookup<NativeFunction<Void Function()>>('tailscale_cleanup');
        func.asFunction<void Function()>()();
        Logger.info('✅ Tailscale FFI cleaned up');
      } catch (e, stackTrace) {
        Logger.error('❌ Failed to cleanup Tailscale FFI', error: e, stackTrace: stackTrace);
        rethrow;
      }
    };
  }

  Pointer<Utf8> Function() _createConnect() {
    return () {
      Logger.info('Calling tailscale_connect...');
      try {
        final func = _dylib.lookup<NativeFunction<Pointer<Utf8> Function()>>('tailscale_connect');
        final result = func.asFunction<Pointer<Utf8> Function()>()();
        if (result == nullptr) {
          Logger.info('✅ tailscale_connect succeeded');
        } else {
          final error = result.toDartString();
          Logger.error('❌ tailscale_connect failed: $error');
        }
        return result;
      } catch (e, stackTrace) {
        Logger.error('❌ Exception in tailscale_connect', error: e, stackTrace: stackTrace);
        rethrow;
      }
    };
  }

  Pointer<Utf8> Function() _createDisconnect() {
    return () {
      Logger.info('Calling tailscale_disconnect...');
      try {
        final func = _dylib.lookup<NativeFunction<Pointer<Utf8> Function()>>('tailscale_disconnect');
        final result = func.asFunction<Pointer<Utf8> Function()>()();
        if (result == nullptr) {
          Logger.info('✅ tailscale_disconnect succeeded');
        } else {
          final error = result.toDartString();
          Logger.error('❌ tailscale_disconnect failed: $error');
        }
        return result;
      } catch (e, stackTrace) {
        Logger.error('❌ Exception in tailscale_disconnect', error: e, stackTrace: stackTrace);
        rethrow;
      }
    };
  }

  Pointer<Utf8> Function() _createGetStatus() {
    return () {
      Logger.debug('Calling tailscale_getStatus...');
      try {
        final func = _dylib.lookup<NativeFunction<Pointer<Utf8> Function()>>('tailscale_get_status');
        final result = func.asFunction<Pointer<Utf8> Function()>()();
        Logger.debug('tailscale_getStatus returned');
        return result;
      } catch (e, stackTrace) {
        Logger.error('❌ Exception in tailscale_getStatus', error: e, stackTrace: stackTrace);
        rethrow;
      }
    };
  }

  void Function(Pointer<Utf8>) _createFreeString() {
    return (Pointer<Utf8> ptr) {
      Logger.debug('Freeing string at address: ${ptr.address}');
      try {
        final func = _dylib.lookup<NativeFunction<Void Function(Pointer<Utf8>)>>('tailscale_free_string');
        func.asFunction<void Function(Pointer<Utf8>)>()(ptr);
        Logger.debug('String freed successfully');
      } catch (e, stackTrace) {
        Logger.error('❌ Exception in tailscale_freeString', error: e, stackTrace: stackTrace);
        rethrow;
      }
    };
  }
}

final bindings = TailscaleBindings();
