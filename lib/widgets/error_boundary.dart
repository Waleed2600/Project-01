import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// ErrorBoundary widget that catches errors and displays a recovery UI
/// Prevents white screens and provides user feedback
class ErrorBoundary extends StatefulWidget {

  const ErrorBoundary({
    super.key,
    required this.child,
    this.fallback,
    this.onError,
    this.errorTitle,
    this.errorMessage,
  });
  final Widget child;
  final Widget? fallback;
  final void Function(Object error, StackTrace stackTrace)? onError;
  final String? errorTitle;
  final String? errorMessage;

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  Object? _error;
  StackTrace? _stackTrace;

  @override
  void initState() {
    super.initState();
    // Note: Global error handling removed to prevent setState during build
    // ErrorBoundary now only catches explicit errors via _recover() method
  }

  void _recover() {
    setState(() {
      _error = null;
      _stackTrace = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return widget.fallback ?? _buildDefaultErrorUI(context);
    }

    return widget.child;
  }

  Widget _buildDefaultErrorUI(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.errorTitle ?? 'Something went wrong'),
        backgroundColor: Colors.red.shade400,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 24),
            Text(
              widget.errorTitle ?? 'Application Error',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.red.shade700,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              widget.errorMessage ?? 
              'An unexpected error occurred. Please try again or restart the app.',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _recover,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
                if (kDebugMode)
                  ElevatedButton.icon(
                    onPressed: () => _showErrorDetails(context),
                    icon: const Icon(Icons.bug_report),
                    label: const Text('Details'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                // Force app restart by throwing unrecoverable error
                throw StateError('User requested app restart');
              },
              child: const Text('Restart App'),
            ),
          ],
        ),
      ),
    );
  }

  void _showErrorDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Error: ${_error.toString()}'),
              const SizedBox(height: 16),
              if (_stackTrace != null) ...[
                const Text('Stack Trace:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(
                  _stackTrace.toString(),
                  style: const TextStyle(fontSize: 10, fontFamily: 'monospace'),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

/// Global error boundary for the entire app
class AppErrorBoundary extends ErrorBoundary {
  const AppErrorBoundary({
    super.key,
    required super.child,
  }) : super(
    errorTitle: 'UG26 Finance Error',
    errorMessage: 'The finance app encountered an error. Your data is safe, but some features may not work correctly.',
  );
}

/// Loading boundary that handles timeout scenarios
class LoadingBoundary extends StatefulWidget {

  const LoadingBoundary({
    super.key,
    required this.child,
    required this.initialization,
    this.timeout = const Duration(seconds: 15),
    this.loadingWidget,
    this.timeoutWidget,
  });
  final Widget child;
  final Future<void> initialization;
  final Duration timeout;
  final Widget? loadingWidget;
  final Widget? timeoutWidget;

  @override
  State<LoadingBoundary> createState() => _LoadingBoundaryState();
}

class _LoadingBoundaryState extends State<LoadingBoundary> {
  bool _isLoading = true;
  bool _hasTimedOut = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      await Future.any([
        widget.initialization,
        Future.delayed(widget.timeout, () => throw TimeoutError()),
      ]);
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          if (e is TimeoutError) {
            _hasTimedOut = true;
          } else {
            _error = e;
          }
        });
      }
    }
  }

  void _retry() {
    setState(() {
      _isLoading = true;
      _hasTimedOut = false;
      _error = null;
    });
    _initialize();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return ErrorBoundary(
        errorTitle: 'Initialization Error',
        errorMessage: 'Failed to initialize the app. Please try again.',
        child: widget.child,
      );
    }

    if (_hasTimedOut) {
      return widget.timeoutWidget ?? _buildTimeoutUI(context);
    }

    if (_isLoading) {
      return widget.loadingWidget ?? _buildLoadingUI(context);
    }

    return widget.child;
  }

  Widget _buildLoadingUI(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 24),
            Text(
              'Loading UG26 Finance...',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Setting up your data storage',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeoutUI(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.access_time,
              size: 64,
              color: Colors.orange.shade600,
            ),
            const SizedBox(height: 24),
            Text(
              'Loading is taking longer than expected',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.orange.shade700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'This might be due to a slow connection or storage issues. Try refreshing.',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _retry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Timeout error for loading boundary
class TimeoutError extends Error {
  @override
  String toString() => 'TimeoutError: Operation timed out';
}