import 'package:flutter/material.dart';
import '../storage/storage_bootstrap.dart';
import '../widgets/error_boundary.dart';

/// BootstrapApp provides comprehensive app initialization with:
/// - Platform-aware storage detection and fallback
/// - Error boundaries to prevent white screens
/// - Loading states with timeout handling
/// - Deterministic bootstrap that never hangs
class BootstrapApp extends StatefulWidget {

  const BootstrapApp({
    super.key,
    required this.builder,
    this.timeout,
    this.loadingWidget,
    this.errorWidget,
  });
  final Widget Function(BuildContext context) builder;
  final Duration? timeout;
  final Widget? loadingWidget;
  final Widget? errorWidget;

  @override
  State<BootstrapApp> createState() => _BootstrapAppState();
}

class _BootstrapAppState extends State<BootstrapApp> {
  late Future<void> _initializationFuture;

  @override
  void initState() {
    super.initState();
    _initializationFuture = _bootstrap();
  }

  Future<void> _bootstrap() async {
    // Initialize storage with platform detection and fallback
    await StorageBootstrap.bootstrap(
      timeout: widget.timeout ?? const Duration(seconds: 10),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppErrorBoundary(
      child: LoadingBoundary(
        initialization: _initializationFuture,
        timeout: widget.timeout ?? const Duration(seconds: 15),
        loadingWidget: widget.loadingWidget,
        timeoutWidget: widget.errorWidget,
        child: Builder(
          builder: (context) {
            // Only build the main app after successful bootstrap
            return widget.builder(context);
          },
        ),
      ),
    );
  }
}

/// Storage-ready app builder that provides access to the initialized storage
class StorageReadyBuilder extends StatelessWidget {

  const StorageReadyBuilder({
    super.key,
    required this.builder,
  });
  final Widget Function(BuildContext context) builder;

  @override
  Widget build(BuildContext context) {
    // At this point, StorageBootstrap.instance is guaranteed to be available
    return builder(context);
  }
}

/// Bootstrap configuration for customizing initialization behavior
class BootstrapConfig {

  const BootstrapConfig({
    this.storageTimeout = const Duration(seconds: 10),
    this.loadingTimeout = const Duration(seconds: 15),
    this.debugLogging = false,
    this.forceWebStorage = false,
  });
  final Duration storageTimeout;
  final Duration loadingTimeout;
  final bool debugLogging;
  final bool forceWebStorage;

  static const BootstrapConfig defaultConfig = BootstrapConfig();
  
  static const BootstrapConfig webOptimized = BootstrapConfig(
    storageTimeout: Duration(seconds: 5),
    loadingTimeout: Duration(seconds: 8),
    forceWebStorage: true,
  );
  
  static const BootstrapConfig debugConfig = BootstrapConfig(
    storageTimeout: Duration(seconds: 30),
    loadingTimeout: Duration(seconds: 45),
    debugLogging: true,
  );
}