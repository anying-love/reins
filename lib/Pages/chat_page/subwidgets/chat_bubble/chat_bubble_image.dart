import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:reins/Widgets/chat_image.dart';

class ChatBubbleImage extends StatelessWidget {
  final File imageFile;

  const ChatBubbleImage({super.key, required this.imageFile});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) {
              return _ChatBubbleImageFullScreen(imageFile: imageFile);
            },
            transitionsBuilder: (context, animation, _, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      },
      child: Hero(
        tag: imageFile.path,
        child: ChatImage(
          // Decode the thumbnail at the size it is shown at: a full resolution
          // bitmap of a large photo costs memory and raster time for pixels
          // that never reach the screen. The full screen preview still opens
          // the original file.
          image: ResizeImage(
            FileImage(imageFile),
            width: _thumbnailCacheWidth(context),
          ),
          aspectRatio: 1.5,
          width: _thumbnailWidth(context),
        ),
      ),
    );
  }

  /// The width the thumbnail is shown at.
  double _thumbnailWidth(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return max(size.width * 0.35, size.height * 0.25);
  }

  /// The width, in physical pixels, the thumbnail is decoded at.
  int _thumbnailCacheWidth(BuildContext context) {
    return (_thumbnailWidth(context) * MediaQuery.devicePixelRatioOf(context))
        .round();
  }
}

class _ChatBubbleImageFullScreen extends StatelessWidget {
  const _ChatBubbleImageFullScreen({required this.imageFile});

  final File imageFile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: PhotoView(
                imageProvider: FileImage(imageFile),
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    child: Icon(Icons.error, color: Colors.red),
                  );
                },
                backgroundDecoration: BoxDecoration(
                  color: Colors.transparent,
                ),
                heroAttributes: PhotoViewHeroAttributes(
                  tag: imageFile.path,
                ),
              ),
            ),
            Positioned(
              top: 5,
              right: 0,
              child: IconButton(
                icon: Icon(
                  Icons.close,
                  color: Colors.white,
                  shadows: [BoxShadow(blurRadius: 10)],
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
