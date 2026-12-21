import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

/// Ekrandaki bir [RepaintBoundary]'yi görsel veya PDF olarak paylaşır.
///
/// PDF, metni değil görseli sayfaya gömer; böylece Arapça, Tayca, Çince, Korece
/// vb. yazılar için ayrı font paketlemeye gerek kalmaz ve görünüm birebir aynıdır.
class ShareService {
  Future<Uint8List> _capture(GlobalKey boundaryKey) async {
    final boundary =
        boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }

  Future<File> _write(String name, List<int> bytes) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$name');
    return file.writeAsBytes(bytes, flush: true);
  }

  Future<void> shareImage(GlobalKey boundaryKey, {required String fileName}) async {
    final png = await _capture(boundaryKey);
    final file = await _write('$fileName.png', png);
    await Share.shareXFiles([XFile(file.path, mimeType: 'image/png')]);
  }

  Future<void> sharePdf(GlobalKey boundaryKey, {required String fileName}) async {
    final png = await _capture(boundaryKey);
    final doc = pw.Document();
    final image = pw.MemoryImage(png);
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (_) => pw.Center(child: pw.Image(image, fit: pw.BoxFit.contain)),
      ),
    );
    final file = await _write('$fileName.pdf', await doc.save());
    await Share.shareXFiles([XFile(file.path, mimeType: 'application/pdf')]);
  }
}
