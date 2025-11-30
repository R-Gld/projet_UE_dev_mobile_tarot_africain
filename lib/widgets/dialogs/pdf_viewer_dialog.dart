import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

/// Dialog pour afficher un PDF en plein écran
class PdfViewerDialog extends StatelessWidget {
  final String assetPath;
  final String title;

  const PdfViewerDialog({
    super.key,
    required this.assetPath,
    this.title = 'Document PDF',
  });

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: SfPdfViewer.asset(assetPath),
      ),
    );
  }
}
