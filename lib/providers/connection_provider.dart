import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/tailscale_service.dart';

final tailscaleServiceProvider = Provider<TailscaleService>((ref) {
  return TailscaleService();
});

final connectionProvider = StreamProvider<TailscaleStatus>((ref) {
  final service = ref.watch(tailscaleServiceProvider);
  return service.statusStream;
});

final isConnectedProvider = Provider<bool>((ref) {
  final statusAsync = ref.watch(connectionProvider);
  return statusAsync.when(
    data: (status) => status.isRunning,
    loading: () => false,
    error: (_, __) => false,
  );
});
