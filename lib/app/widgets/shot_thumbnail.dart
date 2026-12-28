import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/document/domain/shot_document.dart';
import '../providers.dart';

/// Miniatura de um documento. Mostra a versão anterior até a nova ficar pronta.
class ShotThumbnail extends ConsumerStatefulWidget {
  const ShotThumbnail(this.document, {this.width = 360, super.key});
  final ShotDocument document;
  final int width;

  @override
  ConsumerState<ShotThumbnail> createState() => _ShotThumbnailState();
}

class _ShotThumbnailState extends ConsumerState<ShotThumbnail> {
  ui.Image? _image;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(ShotThumbnail old) {
    super.didUpdateWidget(old);
    if (old.document != widget.document || old.width != widget.width) _load();
  }

  void _load() {
    final request = ++_request;
    final previews = ref.read(previewImagesProvider);
    final hit = previews.cachedThumbnail(widget.document, widget.width);
    if (hit != null) {
      _image?.dispose();
      _image = hit;
      return;
    }
    unawaited(
      previews.thumbnail(widget.document, widget.width).then((image) {
        if (image == null) return;
        if (!mounted || request != _request) {
          image.dispose();
          return;
        }
        setState(() {
          _image?.dispose();
          _image = image;
        });
      }, onError: (Object _) {}),
    );
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: widget.document.format.aspect,
    child: _image == null
        ? ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
          )
        : RawImage(
            image: _image,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
          ),
  );
}

/// Miniatura do print original.
class SourceThumbnail extends ConsumerStatefulWidget {
  const SourceThumbnail(this.assetId, {super.key});
  final String assetId;

  @override
  ConsumerState<SourceThumbnail> createState() => _SourceThumbnailState();
}

class _SourceThumbnailState extends ConsumerState<SourceThumbnail> {
  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final assets = await ref.read(previewImagesProvider).acquire({
      widget.assetId,
    });
    final image = assets.image(widget.assetId);
    if (!mounted) {
      image?.dispose();
    } else if (image != null) {
      setState(() => _image = image);
    }
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: _image == null
        ? null
        : RawImage(image: _image, filterQuality: FilterQuality.medium),
  );
}
