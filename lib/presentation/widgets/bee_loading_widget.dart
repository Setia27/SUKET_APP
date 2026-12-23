import 'package:flutter/material.dart';

class BeeLoadingWidget extends StatelessWidget {
  final String? message;
  final double size;

  const BeeLoadingWidget({
    super.key,
    this.message,
    this.size = 96,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/logo_lebah.gif',
              width: size,
              height: size,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => SizedBox(
                width: size * 0.45,
                height: size * 0.45,
                child: const CircularProgressIndicator(),
              ),
            ),
            if (message != null && message!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Overlay loading layar penuh untuk proses kirim data / upload PDF
class BeeLoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final String message;
  final Widget child;

  const BeeLoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message = 'Sedang memproses...',
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: ColoredBox(
              color: Colors.black.withValues(alpha: 0.35),
              child: Center(
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: BeeLoadingWidget(
                    size: 90,
                    message: message,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
