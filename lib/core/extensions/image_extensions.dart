import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../design/app_colors.dart';

export 'package:cached_network_image/cached_network_image.dart'
    show
        DownloadProgress,
        ImageWidgetBuilder,
        LoadingErrorWidgetBuilder,
        PlaceholderWidgetBuilder,
        ProgressIndicatorBuilder;

/// Cached network image helper extension on [String] URLs.
extension ImageExt on String {
  /// Builds a styled [CachedNetworkImage] widget for this network URL.
  ///
  /// Supports sizing, fitting, framing ([borderRadius], [border], [boxShadow],
  /// [backgroundColor], [padding]), caching options, and custom placeholder /
  /// progress / error builders.
  Widget image({
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Alignment alignment = Alignment.center,
    BorderRadius? borderRadius,
    BoxBorder? border,
    Color? backgroundColor,
    List<BoxShadow>? boxShadow,
    EdgeInsetsGeometry? padding,
    Color? color,
    BlendMode? colorBlendMode,
    FilterQuality filterQuality = FilterQuality.low,
    Duration fadeInDuration = const Duration(milliseconds: 220),
    Duration fadeOutDuration = const Duration(milliseconds: 160),
    Map<String, String>? httpHeaders,
    String? cacheKey,
    int? memCacheWidth,
    int? memCacheHeight,
    int? maxWidthDiskCache,
    int? maxHeightDiskCache,
    Widget? placeholder,
    PlaceholderWidgetBuilder? placeholderBuilder,
    ProgressIndicatorBuilder? progressIndicatorBuilder,
    Widget? errorWidget,
    LoadingErrorWidgetBuilder? errorBuilder,
    ImageWidgetBuilder? imageBuilder,
  }) {
    return _ComicCachedNetworkImage(
      key: key,
      imageUrl: this,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      borderRadius: borderRadius,
      border: border,
      backgroundColor: backgroundColor,
      boxShadow: boxShadow,
      padding: padding,
      color: color,
      colorBlendMode: colorBlendMode,
      filterQuality: filterQuality,
      fadeInDuration: fadeInDuration,
      fadeOutDuration: fadeOutDuration,
      httpHeaders: httpHeaders,
      cacheKey: cacheKey,
      memCacheWidth: memCacheWidth,
      memCacheHeight: memCacheHeight,
      maxWidthDiskCache: maxWidthDiskCache,
      maxHeightDiskCache: maxHeightDiskCache,
      placeholder: placeholder,
      placeholderBuilder: placeholderBuilder,
      progressIndicatorBuilder: progressIndicatorBuilder,
      errorWidget: errorWidget,
      errorBuilder: errorBuilder,
      imageBuilder: imageBuilder,
    );
  }
}

/// Cached network image helper extension on [Uri].
extension UriImageExt on Uri {
  /// Builds a styled [CachedNetworkImage] widget for this network [Uri].
  Widget image({
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Alignment alignment = Alignment.center,
    BorderRadius? borderRadius,
    BoxBorder? border,
    Color? backgroundColor,
    List<BoxShadow>? boxShadow,
    EdgeInsetsGeometry? padding,
    Color? color,
    BlendMode? colorBlendMode,
    FilterQuality filterQuality = FilterQuality.low,
    Duration fadeInDuration = const Duration(milliseconds: 220),
    Duration fadeOutDuration = const Duration(milliseconds: 160),
    Map<String, String>? httpHeaders,
    String? cacheKey,
    int? memCacheWidth,
    int? memCacheHeight,
    int? maxWidthDiskCache,
    int? maxHeightDiskCache,
    Widget? placeholder,
    PlaceholderWidgetBuilder? placeholderBuilder,
    ProgressIndicatorBuilder? progressIndicatorBuilder,
    Widget? errorWidget,
    LoadingErrorWidgetBuilder? errorBuilder,
    ImageWidgetBuilder? imageBuilder,
  }) {
    return toString().image(
      key: key,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      borderRadius: borderRadius,
      border: border,
      backgroundColor: backgroundColor,
      boxShadow: boxShadow,
      padding: padding,
      color: color,
      colorBlendMode: colorBlendMode,
      filterQuality: filterQuality,
      fadeInDuration: fadeInDuration,
      fadeOutDuration: fadeOutDuration,
      httpHeaders: httpHeaders,
      cacheKey: cacheKey,
      memCacheWidth: memCacheWidth,
      memCacheHeight: memCacheHeight,
      maxWidthDiskCache: maxWidthDiskCache,
      maxHeightDiskCache: maxHeightDiskCache,
      placeholder: placeholder,
      placeholderBuilder: placeholderBuilder,
      progressIndicatorBuilder: progressIndicatorBuilder,
      errorWidget: errorWidget,
      errorBuilder: errorBuilder,
      imageBuilder: imageBuilder,
    );
  }
}

class _ComicCachedNetworkImage extends StatelessWidget {
  const _ComicCachedNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.borderRadius,
    this.border,
    this.backgroundColor,
    this.boxShadow,
    this.padding,
    this.color,
    this.colorBlendMode,
    this.filterQuality = FilterQuality.low,
    this.fadeInDuration = const Duration(milliseconds: 220),
    this.fadeOutDuration = const Duration(milliseconds: 160),
    this.httpHeaders,
    this.cacheKey,
    this.memCacheWidth,
    this.memCacheHeight,
    this.maxWidthDiskCache,
    this.maxHeightDiskCache,
    this.placeholder,
    this.placeholderBuilder,
    this.progressIndicatorBuilder,
    this.errorWidget,
    this.errorBuilder,
    this.imageBuilder,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;
  final BorderRadius? borderRadius;
  final BoxBorder? border;
  final Color? backgroundColor;
  final List<BoxShadow>? boxShadow;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final BlendMode? colorBlendMode;
  final FilterQuality filterQuality;
  final Duration fadeInDuration;
  final Duration fadeOutDuration;
  final Map<String, String>? httpHeaders;
  final String? cacheKey;
  final int? memCacheWidth;
  final int? memCacheHeight;
  final int? maxWidthDiskCache;
  final int? maxHeightDiskCache;
  final Widget? placeholder;
  final PlaceholderWidgetBuilder? placeholderBuilder;
  final ProgressIndicatorBuilder? progressIndicatorBuilder;
  final Widget? errorWidget;
  final LoadingErrorWidgetBuilder? errorBuilder;
  final ImageWidgetBuilder? imageBuilder;

  bool get _hasValidNetworkUrl {
    final String trimmed = imageUrl.trim();
    if (trimmed.isEmpty) return false;
    final Uri? parsed = Uri.tryParse(trimmed);
    return parsed != null &&
        parsed.hasScheme &&
        (parsed.scheme == 'http' || parsed.scheme == 'https') &&
        parsed.host.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final String trimmedUrl = imageUrl.trim();

    Widget content;
    if (!_hasValidNetworkUrl) {
      content = SizedBox(
        width: width,
        height: height,
        child: errorBuilder?.call(
              context,
              trimmedUrl,
              ArgumentError.value(trimmedUrl, 'imageUrl', 'Invalid network URL'),
            ) ??
            errorWidget ??
            const _DefaultComicImageError(),
      );
    } else {
      final bool usePlaceholderBuilder =
          progressIndicatorBuilder == null &&
          (placeholderBuilder != null || placeholder != null);

      content = CachedNetworkImage(
        imageUrl: trimmedUrl,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        color: color,
        colorBlendMode: colorBlendMode,
        filterQuality: filterQuality,
        fadeInDuration: fadeInDuration,
        fadeOutDuration: fadeOutDuration,
        httpHeaders: httpHeaders,
        cacheKey: cacheKey,
        memCacheWidth: memCacheWidth,
        memCacheHeight: memCacheHeight,
        maxWidthDiskCache: maxWidthDiskCache,
        maxHeightDiskCache: maxHeightDiskCache,
        imageBuilder: imageBuilder,
        placeholder: usePlaceholderBuilder
            ? (BuildContext ctx, String url) =>
                placeholderBuilder?.call(ctx, url) ?? placeholder!
            : null,
        progressIndicatorBuilder: usePlaceholderBuilder
            ? null
            : (progressIndicatorBuilder ??
                (BuildContext ctx, String url, DownloadProgress progress) =>
                    _DefaultComicImagePlaceholder(progress: progress.progress)),
        errorWidget: (BuildContext ctx, String url, Object error) =>
            errorBuilder?.call(ctx, url, error) ??
            errorWidget ??
            const _DefaultComicImageError(),
      );
    }

    if (borderRadius != null) {
      content = ClipRRect(
        borderRadius: borderRadius!,
        child: content,
      );
    }

    final bool needsContainer = border != null ||
        backgroundColor != null ||
        boxShadow != null ||
        padding != null;
    if (needsContainer) {
      content = Container(
        width: width,
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          color: backgroundColor,
          border: border,
          borderRadius: borderRadius,
          boxShadow: boxShadow,
        ),
        child: content,
      );
    }

    return content;
  }
}

class _DefaultComicImagePlaceholder extends StatelessWidget {
  const _DefaultComicImagePlaceholder({this.progress});

  final double? progress;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color surface =
        isDark ? AppColors.noirSurfaceAlt : AppColors.panelSurfaceAlt;

    return Container(
      color: surface,
      alignment: Alignment.center,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double minSide = constraints.biggest.shortestSide;
          final bool isCompact = minSide.isFinite && minSide < 72;
          final double indicatorSize = isCompact ? 16 : 26;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: indicatorSize,
                height: indicatorSize,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: isCompact ? 2 : 2.5,
                  color: AppColors.comicTeal,
                  backgroundColor: AppColors.comicTeal.withValues(alpha: 0.18),
                ),
              ),
              if (!isCompact &&
                  (!constraints.hasBoundedHeight ||
                      constraints.maxHeight >= 110)) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  'Loading art...',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isDark
                            ? AppColors.chalkMuted
                            : AppColors.inkMuted,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _DefaultComicImageError extends StatelessWidget {
  const _DefaultComicImageError();

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color surface =
        isDark ? AppColors.noirSurfaceAlt : AppColors.panelSurfaceAlt;

    return Container(
      color: surface,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(8),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double minSide = constraints.biggest.shortestSide;
          final bool isCompact = minSide.isFinite && minSide < 72;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.broken_image_rounded,
                size: isCompact ? 18 : 28,
                color: AppColors.comicRed,
              ),
              if (!isCompact &&
                  (!constraints.hasBoundedHeight ||
                      constraints.maxHeight >= 110)) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  'Could not load image',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isDark
                            ? AppColors.chalkMuted
                            : AppColors.inkMuted,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
