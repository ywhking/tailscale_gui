import 'dart:ffi';
import 'dart:io';
import 'package:ffi/ffi.dart';

DynamicLibrary _openDynamicLibrary() {
  if (Platform.isAndroid) {
    return DynamicLibrary.open('libtailscale.so');
  } else if (Platform.isIOS) {
    return DynamicLibrary.process();
  } else if (Platform.isWindows) {
    return DynamicLibrary.open('tailscale.dll');
  } else if (Platform.isLinux) {
    return DynamicLibrary.open('libtailscale.so');
  } else if (Platform.isMacOS) {
    return DynamicLibrary.open('libtailscale.dylib');
  }
  throw UnsupportedError('Unsupported platform: ${Platform.operatingSystem}');
}

final DynamicLibrary _dylib = _openDynamicLibrary();

class TailscaleBindings {
  late final void Function() init = _dylib
      .lookup<NativeFunction<Void Function()>>('tailscale_init')
      .asFunction();

  late final void Function() cleanup = _dylib
      .lookup<NativeFunction<Void Function()>>('tailscale_cleanup')
      .asFunction();

  late final Pointer<Utf8> Function() connect = _dylib
      .lookup<NativeFunction<Pointer<Utf8> Function()>>('tailscale_connect')
      .asFunction();

  late final Pointer<Utf8> Function() disconnect = _dylib
      .lookup<NativeFunction<Pointer<Utf8> Function()>>('tailscale_disconnect')
      .asFunction();

  late final Pointer<Utf8> Function() getStatus = _dylib
      .lookup<NativeFunction<Pointer<Utf8> Function()>>('tailscale_get_status')
      .asFunction();

  late final Pointer<Utf8> Function(Pointer<Utf8>) setExitNode = _dylib
      .lookup<NativeFunction<Pointer<Utf8> Function(Pointer<Utf8>)>>('tailscale_set_exit_node')
      .asFunction();

  late final void Function(Pointer<Utf8>) freeString = _dylib
      .lookup<NativeFunction<Void Function(Pointer<Utf8>)>>('tailscale_free_string')
      .asFunction();
}

final bindings = TailscaleBindings();
