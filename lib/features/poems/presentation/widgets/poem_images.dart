import 'package:flutter/material.dart';

/// Listelerdeki küçük önizleme: ilk 3 görsel, fazlası "+N" olarak.
class PoemImagePreview extends StatelessWidget {
  const PoemImagePreview({super.key, required this.images});

  final List<String> images;

  @override
  Widget build(BuildContext context) {
    final shown = images.length > 3 ? 3 : images.length;
    final rest = images.length - shown;
    return SizedBox(
      height: shown == 1 ? 200 : 110,
      child: Row(
        children: [
          for (var i = 0; i < shown; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _NetImage(images[i], fit: BoxFit.cover),
                    if (rest > 0 && i == shown - 1)
                      ColoredBox(
                        color: Colors.black45,
                        child: Center(
                          child: Text(
                            '+$rest',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Detay sayfası: tüm görseller alt alta; dokununca tam ekran.
class PoemImageList extends StatelessWidget {
  const PoemImageList({super.key, required this.images});

  final List<String> images;

  void _open(BuildContext context, int index) {
    showDialog<void>(
      context: context,
      builder: (dialog) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: SafeArea(
          child: Stack(
            children: [
              PageView.builder(
                controller: PageController(initialPage: index),
                itemCount: images.length,
                itemBuilder: (_, i) => InteractiveViewer(
                  child: Center(child: _NetImage(images[i], fit: BoxFit.contain)),
                ),
              ),
              PositionedDirectional(
                top: 8,
                end: 8,
                child: IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () => Navigator.of(dialog).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < images.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          GestureDetector(
            onTap: () => _open(context, i),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: double.infinity,
                child: _NetImage(images[i], fit: BoxFit.fitWidth),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _NetImage extends StatelessWidget {
  const _NetImage(this.url, {required this.fit});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: fit,
      loadingBuilder: (_, child, progress) => progress == null
          ? child
          : const SizedBox(
              height: 110,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
      errorBuilder: (_, __, ___) => const SizedBox(
        height: 110,
        child: Center(child: Icon(Icons.broken_image_rounded)),
      ),
    );
  }
}
