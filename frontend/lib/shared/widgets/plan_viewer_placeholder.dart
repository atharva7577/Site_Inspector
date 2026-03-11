import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';

class PlanViewerPlaceholder extends StatelessWidget {
  final String? imageUrl;

  const PlanViewerPlaceholder({
    super.key,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plan Viewer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location_outlined),
            onPressed: () {
              // TODO: Add pin functionality
            },
            tooltip: 'Add Pin',
          ),
        ],
      ),
      body: imageUrl != null
          ? PhotoView(
              imageProvider: NetworkImage(imageUrl!),
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 3,
              initialScale: PhotoViewComputedScale.contained,
              backgroundDecoration: const BoxDecoration(
                color: Colors.white,
              ),
              loadingBuilder: (context, event) => Center(
                child: CircularProgressIndicator(
                  value: event == null
                      ? 0
                      : event.cumulativeBytesLoaded / event.expectedTotalBytes!,
                ),
              ),
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.image_outlined,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No plan available',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ),
    );
  }
}
