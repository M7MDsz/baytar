import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

/// A photo or video at full size in a dialog, named for screen readers, with a labelled close button. Tapping outside
/// still closes it too.
Future<void> showMediaDialog(BuildContext context, {required bool isVideo, required Widget child}) => showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        clipBehavior: Clip.antiAlias,
        // Passthrough keeps the dialog's minimum width for the picture, so a small photo still fills the dialog.
        child: Stack(fit: StackFit.passthrough, children: [
          Semantics(
            label: isVideo ? l10n.cases.video : l10n.cases.photo,
            image: !isVideo,
            child: child,
          ),
          PositionedDirectional(
            top: 8,
            end: 8,
            child: IconButton.filled(
              tooltip: l10n.common.close,
              style: IconButton.styleFrom(backgroundColor: Colors.black54),
              icon: const Icon(Icons.close_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ]),
      ),
    );
