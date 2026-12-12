import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

import '../../app/theme.dart';
import '../../core/storage.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import 'case_record.dart';
import 'cases_repository.dart';
import 'media_rules.dart';

/// US-05: optional photos and short videos, with preview and remove before submitting.
class MediaAttachmentsField extends StatelessWidget {
  const MediaAttachmentsField({super.key, required this.items, required this.onChanged});

  final List<MediaItem> items;
  final ValueChanged<List<MediaItem>> onChanged;

  Future<void> _add(BuildContext context, {required bool video}) async {
    final picker = ImagePicker();
    final file = video
        ? await picker.pickVideo(source: ImageSource.gallery, maxDuration: const Duration(minutes: 3))
        : await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    // The name, not the path: in a browser the path is a blob: URL with no extension.
    final ext = extensionOf(file.name);
    final size = await file.length();
    int? seconds;
    if (videoExtensions.contains(ext)) {
      final controller = _localVideo(file.path);
      try {
        await controller.initialize();
        seconds = controller.value.duration.inSeconds;
      } finally {
        await controller.dispose();
      }
    }
    final reason = mediaRejection(extension: ext, sizeBytes: size, durationSeconds: seconds);
    if (!context.mounted) return;
    if (reason != null) {
      showSnack(context, reason, error: true);
      return;
    }
    onChanged([
      ...items,
      MediaItem(kind: mediaKind(ext), sizeBytes: size, localPath: file.path, localName: file.name, durationSeconds: seconds),
    ]);
  }

  void _preview(BuildContext context, MediaItem m) => showDialog<void>(
        context: context,
        builder: (_) => Dialog(child: _Preview(item: m)),
      );

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (items.isNotEmpty) ...[
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final m in items)
              InputChip(
                avatar: Icon(m.isVideo ? Icons.movie_outlined : Icons.image_outlined),
                label: Text(l10n.cases.mediaChip(
                  m.isVideo ? l10n.cases.video : l10n.cases.photo,
                  (m.sizeBytes / 1048576).toStringAsFixed(1),
                )),
                onPressed: () => _preview(context, m),
                onDeleted: () => onChanged([...items]..remove(m)),
                deleteButtonTooltipMessage: l10n.cases.remove,
              ),
          ]),
          const SizedBox(height: 12),
        ],
        Row(children: [
          Expanded(
            child: _AddTile(
              icon: Icons.add_photo_alternate_outlined,
              label: l10n.cases.photo,
              onTap: () => _add(context, video: false),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _AddTile(icon: Icons.video_call_outlined, label: l10n.cases.video, onTap: () => _add(context, video: true)),
          ),
        ]),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            l10n.cases.mediaRules,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ]);
}

/// Large soft tile for adding a photo or a video.
class _AddTile extends StatelessWidget {
  const _AddTile({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Palette.canvas,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.tile),
          side: const BorderSide(color: Palette.lineStrong),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Radii.tile),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(children: [
              IconTile(icon, size: 40),
              const SizedBox(height: 6),
              Text(label, style: Theme.of(context).textTheme.labelLarge),
            ]),
          ),
        ),
      );
}

class _Preview extends StatefulWidget {
  const _Preview({required this.item});

  final MediaItem item;

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  VideoPlayerController? _video;
  String? _url;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final m = widget.item;
    if (m.remotePath != null) _url = await signedUrl(mediaBucket, m.remotePath!);
    if (m.isVideo) {
      _video = m.localPath != null ? _localVideo(m.localPath!) : VideoPlayerController.networkUrl(Uri.parse(_url!));
      await _video!.initialize();
      await _video!.play();
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.item;
    if (m.isVideo) {
      final v = _video;
      if (v == null || !v.value.isInitialized) return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
      return AspectRatio(aspectRatio: v.value.aspectRatio, child: VideoPlayer(v));
    }
    if (m.localPath != null) return Image(image: pickedImage(m.localPath!));
    if (_url == null) return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
    return Image.network(_url!);
  }
}

/// A video the user just picked: its blob: URL in a browser, the file on a phone.
VideoPlayerController _localVideo(String localPath) =>
    kIsWeb ? VideoPlayerController.networkUrl(Uri.parse(localPath)) : VideoPlayerController.file(File(localPath));
