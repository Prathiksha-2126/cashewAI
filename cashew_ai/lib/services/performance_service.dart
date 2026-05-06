import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/error_handler.dart';

class PerformanceService {
  static void optimizeApp() {
    // Set preferred orientations
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Set UI overlay style for better performance
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    // Enable edge-to-edge display
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );
  }

  static Widget buildOptimizedScrollView({
    required Widget child,
    ScrollPhysics? physics,
    EdgeInsetsGeometry? padding,
  }) {
    return SingleChildScrollView(
      physics: physics ?? const BouncingScrollPhysics(),
      padding: padding,
      child: child,
    );
  }

  static Widget buildOptimizedListView({
    required IndexedWidgetBuilder itemBuilder,
    required int itemCount,
    ScrollPhysics? physics,
    EdgeInsetsGeometry? padding,
    bool shrinkWrap = false,
  }) {
    return ListView.builder(
      physics: physics ?? const BouncingScrollPhysics(),
      padding: padding,
      shrinkWrap: shrinkWrap,
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      cacheExtent: 250.0, // Optimize caching
    );
  }

  static Widget buildOptimizedGridView({
    required SliverChildDelegate delegate,
    required SliverGridDelegate gridDelegate,
    ScrollPhysics? physics,
    EdgeInsetsGeometry? padding,
  }) {
    return GridView.custom(
      physics: physics ?? const BouncingScrollPhysics(),
      padding: padding,
      gridDelegate: gridDelegate,
      childrenDelegate: delegate,
      cacheExtent: 250.0,
    );
  }

  static void preloadImages(BuildContext context, List<String> imagePaths) {
    for (final path in imagePaths) {
      try {
        precacheImage(AssetImage(path), context);
      } catch (e) {
        ErrorHandler.handleError('Failed to preload image: $path');
      }
    }
  }

  static Widget buildCachedImage({
    required String imagePath,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? errorWidget,
  }) {
    return Image.asset(
      imagePath,
      width: width,
      height: height,
      fit: fit,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) {
          return child;
        }
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          child: child,
        );
      },
      errorBuilder: (context, error, stackTrace) {
        ErrorHandler.handleError('Image load error: $imagePath');
        return errorWidget ?? Container(
          color: Colors.grey[300],
          child: Icon(
            Icons.broken_image,
            color: Colors.grey[600],
            size: 48,
          ),
        );
      },
    );
  }

  static void disposeResources() {
    // Clean up any resources when needed
    try {
      // Force garbage collection if needed
      // Note: This should be used sparingly
    } catch (e) {
      ErrorHandler.handleError('Error disposing resources: $e');
    }
  }

  static Future<void> warmupApp() async {
    try {
      // Preload critical resources
      // This can be expanded based on app needs
      await Future.delayed(const Duration(milliseconds: 100));
    } catch (e) {
      ErrorHandler.handleError('App warmup failed: $e');
    }
  }
}
