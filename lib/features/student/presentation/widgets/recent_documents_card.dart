import 'package:flutter/material.dart';

class RecentDocumentsCard extends StatelessWidget {
  const RecentDocumentsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.folder_outlined,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Recent Documents',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '3 New',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildDocumentItem(
              context,
              'Mathematics_Chapter_5.pdf',
              'Shared 2 hours ago',
              Icons.picture_as_pdf,
              Colors.red,
              true,
            ),
            const Divider(),
            _buildDocumentItem(
              context,
              'Physics_Lab_Manual.pdf',
              'Shared yesterday',
              Icons.picture_as_pdf,
              Colors.red,
              true,
            ),
            const Divider(),
            _buildDocumentItem(
              context,
              'Chemistry_Notes.docx',
              'Shared 3 days ago',
              Icons.description,
              Colors.blue,
              false,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  // Navigate to documents screen
                },
                child: const Text('View All Documents'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentItem(
    BuildContext context,
    String fileName,
    String timeAgo,
    IconData icon,
    Color iconColor,
    bool isNew,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        fileName,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                    if (isNew)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  timeAgo,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              // Download document
            },
            icon: const Icon(Icons.download_outlined),
            iconSize: 20,
          ),
        ],
      ),
    );
  }
}
