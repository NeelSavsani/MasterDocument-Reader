import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import 'theme/app_colors.dart';

class PdfViewerScreen extends StatefulWidget {
  const PdfViewerScreen({
    super.key,
    required this.filePath,
    required this.fileName,
  });

  final String filePath;
  final String fileName;

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  final PdfViewerController _controller = PdfViewerController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 2, 4, 0),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                      color: Colors.white,
                    ),
                    Expanded(
                      child: Text(
                        widget.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      tooltip: 'Search in PDF',
                      icon: const Icon(Icons.search, color: Colors.white),
                    ),
                    IconButton(
                      onPressed: () {},
                      tooltip: 'More options',
                      icon: const Icon(Icons.more_vert, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: PdfViewer.file(
                widget.filePath,
                controller: _controller,
                params: PdfViewerParams(
                  backgroundColor: AppColors.mainBackground,
                  scrollPhysics: const BouncingScrollPhysics(),
                  viewerOverlayBuilder: (context, size, handleLinkTap) => [
                    PdfViewerScrollThumb(
                      controller: _controller,
                      orientation: ScrollbarOrientation.right,
                      thumbSize: const Size(18, 30),
                      thumbBuilder:
                          (context, thumbSize, pageNumber, controller) {
                            return Container(
                              width: thumbSize.width,
                              height: thumbSize.height,
                              decoration: BoxDecoration(
                                color: const Color(0xFF10141B),
                                borderRadius: BorderRadius.circular(3),
                                border: Border.all(
                                  color: Colors.black,
                                  width: 1,
                                ),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _ScrollThumbLine(),
                                  SizedBox(height: 2),
                                  _ScrollThumbLine(),
                                  SizedBox(height: 2),
                                  _ScrollThumbLine(),
                                ],
                              ),
                            );
                          },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 60,
          color: AppColors.cardBackground,
          child: const Row(
            children: [
              Expanded(
                child: _PdfActionButton(
                  icon: Icons.grid_view_rounded,
                  label: 'View Options',
                ),
              ),
              Expanded(
                child: _PdfActionButton(
                  icon: Icons.crop_rotate,
                  label: 'Rotate',
                ),
              ),
              Expanded(
                child: _PdfActionButton(icon: Icons.share, label: 'Share'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PdfActionButton extends StatelessWidget {
  const _PdfActionButton({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: Colors.white, size: 22),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.05,
          ),
        ),
      ],
    );
  }
}

class _ScrollThumbLine extends StatelessWidget {
  const _ScrollThumbLine();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 2,
      decoration: BoxDecoration(
        color: AppColors.selectedBlue,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
