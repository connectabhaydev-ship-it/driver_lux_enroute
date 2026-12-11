import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../design_system/tokens/app_motion.dart';
import 'pressable_container.dart';

enum ImageSourceType { asset, network, file, memory }

/// One widget for SVG and raster images from asset, network, file or memory.
/// SVG is detected from the `.svg` extension of [path].
class UniversalImage extends StatelessWidget {
  const UniversalImage({
    required this.path,
    this.sourceType = ImageSourceType.asset,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.color,
    this.borderRadius,
    this.onTap,
    this.bytes,
    this.errorWidget,
    this.semanticLabel,
    super.key,
  });

  const UniversalImage.network(
    this.path, {
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.color,
    this.borderRadius,
    this.onTap,
    this.errorWidget,
    this.semanticLabel,
    super.key,
  }) : sourceType = ImageSourceType.network,
       bytes = null;

  const UniversalImage.memory(
    Uint8List this.bytes, {
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.color,
    this.borderRadius,
    this.onTap,
    this.errorWidget,
    this.semanticLabel,
    super.key,
  }) : sourceType = ImageSourceType.memory,
       path = '';

  /// Asset path, URL or file path. Ignored for [ImageSourceType.memory].
  final String path;
  final ImageSourceType sourceType;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// Tint. Applied as `srcIn` for SVGs.
  final Color? color;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  /// Only for [ImageSourceType.memory].
  final Uint8List? bytes;

  /// Shown when loading fails. Defaults to a plain muted box.
  final Widget? errorWidget;

  /// Screen-reader label. Without one the image is decorative and hidden
  /// from screen readers.
  final String? semanticLabel;

  bool get _excludeSemantics => semanticLabel == null;

  bool get _isSvg => path.toLowerCase().split('?').first.endsWith('.svg');

  ColorFilter? get _colorFilter =>
      color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn);

  @override
  Widget build(BuildContext context) {
    Widget image = _buildImage();
    if (borderRadius != null) {
      image = ClipRRect(borderRadius: borderRadius!, child: image);
    }
    if (onTap != null) {
      image = PressableContainer(
        onTap: onTap,
        semanticLabel: semanticLabel,
        child: image,
      );
    }
    return image;
  }

  Widget _buildImage() {
    switch (sourceType) {
      case ImageSourceType.asset:
        return _isSvg
            ? SvgPicture.asset(
                path,
                width: width,
                height: height,
                fit: fit,
                colorFilter: _colorFilter,
                semanticsLabel: semanticLabel,
                excludeFromSemantics: _excludeSemantics,
                errorBuilder: _onError,
              )
            : Image.asset(
                path,
                width: width,
                height: height,
                fit: fit,
                color: color,
                semanticLabel: semanticLabel,
                excludeFromSemantics: _excludeSemantics,
                errorBuilder: _onError,
              );
      case ImageSourceType.network:
        return _isSvg
            ? SvgPicture.network(
                path,
                width: width,
                height: height,
                fit: fit,
                colorFilter: _colorFilter,
                semanticsLabel: semanticLabel,
                excludeFromSemantics: _excludeSemantics,
                placeholderBuilder: (_) => _placeholder(),
                errorBuilder: _onError,
              )
            : _cachedNetwork();
      case ImageSourceType.file:
        if (kIsWeb) return _error();
        return _isSvg
            ? SvgPicture.file(
                File(path),
                width: width,
                height: height,
                fit: fit,
                colorFilter: _colorFilter,
                semanticsLabel: semanticLabel,
                excludeFromSemantics: _excludeSemantics,
                errorBuilder: _onError,
              )
            : Image.file(
                File(path),
                width: width,
                height: height,
                fit: fit,
                color: color,
                semanticLabel: semanticLabel,
                excludeFromSemantics: _excludeSemantics,
                errorBuilder: _onError,
              );
      case ImageSourceType.memory:
        final data = bytes;
        if (data == null) return _error();
        return Image.memory(
          data,
          width: width,
          height: height,
          fit: fit,
          color: color,
          semanticLabel: semanticLabel,
          excludeFromSemantics: _excludeSemantics,
          errorBuilder: _onError,
        );
    }
  }

  /// Raster URL cached on disk (`cached_network_image`), so it shows on the
  /// next launch and offline without downloading again.
  Widget _cachedNetwork() => Builder(
    builder: (context) {
      final fade = MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.fast;
      final image = CachedNetworkImage(
        imageUrl: path,
        width: width,
        height: height,
        fit: fit,
        color: color,
        // The photo is opaque at once, the placeholder fades out on top:
        // fading both lets the background flash through.
        fadeInDuration: Duration.zero,
        fadeOutDuration: fade,
        placeholder: (_, _) => _placeholder(),
        errorWidget: (_, _, _) => _error(),
      );
      final label = semanticLabel;
      return label == null
          ? ExcludeSemantics(child: image)
          : Semantics(label: label, image: true, child: image);
    },
  );

  Widget _placeholder() => Skeletonizer.zone(
    child: Bone(width: width, height: height, borderRadius: borderRadius),
  );

  Widget _onError(BuildContext _, Object _, StackTrace? _) => _error();

  /// Plain muted box: no built-in icon (icons come from the design assets).
  /// Pass [errorWidget] to show a provided icon instead.
  Widget _error() =>
      errorWidget ??
      Builder(
        builder: (context) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: borderRadius,
          ),
        ),
      );
}
