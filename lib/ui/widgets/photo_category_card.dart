import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'status_badge.dart';

class PhotoItemDisplay {
  final String id;
  final String filePath;
  final String fileName;
  final String caption;
  final String timestamp;

  const PhotoItemDisplay({
    required this.id,
    required this.filePath,
    required this.fileName,
    required this.caption,
    required this.timestamp,
  });
}

class PhotoCategoryCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String status; // Complete, Missing, Needs Review
  final List<PhotoItemDisplay> photos;
  final Future<void> Function(String sourcePath, String caption) onAddPhoto;
  final Future<void> Function(String photoId) onDeletePhoto;

  const PhotoCategoryCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.photos,
    required this.onAddPhoto,
    required this.onDeletePhoto,
  });

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 100);
    if (picked == null) return;
    if (!context.mounted) return;
    final caption = await _askCaption(context);
    await onAddPhoto(picked.path, caption ?? '');
  }

  Future<void> _pickFile(BuildContext context) async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (res == null || res.files.single.path == null) return;
    if (!context.mounted) return;
    final caption = await _askCaption(context);
    await onAddPhoto(res.files.single.path!, caption ?? '');
  }

  Future<String?> _askCaption(BuildContext context) async {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Photo Caption / Remarks'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'e.g., Heat No. marking visible on pipe body',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, ''),
              child: const Text('Skip')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: const Text('Save')),
        ],
      ),
    );
  }

  void _openFullscreen(BuildContext context, PhotoItemDisplay photo) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(photo.caption.isEmpty ? photo.fileName : photo.caption),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: File(photo.filePath).existsSync()
                    ? InteractiveViewer(
                        child: Image.file(File(photo.filePath),
                            fit: BoxFit.contain),
                      )
                    : Text('File not found: ${photo.filePath}'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('Timestamp: ${photo.timestamp}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(subtitle,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                StatusBadge(status: status),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _pickImage(context, ImageSource.camera),
                  icon: const Icon(Icons.camera_alt, size: 18),
                  label: const Text('Camera'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _pickImage(context, ImageSource.gallery),
                  icon: const Icon(Icons.photo_library, size: 18),
                  label: const Text('Gallery'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _pickFile(context),
                  icon: const Icon(Icons.attach_file, size: 18),
                  label: const Text('File'),
                ),
              ],
            ),
            if (photos.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: photos.map((ph) {
                  final exists = File(ph.filePath).existsSync();
                  final isPdf = ph.filePath.toLowerCase().endsWith('.pdf');
                  return Container(
                    width: 130,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: () => _openFullscreen(context, ph),
                          child: Container(
                            height: 90,
                            width: double.infinity,
                            color: Colors.grey.shade100,
                            child: isPdf
                                ? const Icon(Icons.picture_as_pdf,
                                    size: 40, color: Colors.red)
                                : exists
                                    ? Image.file(File(ph.filePath),
                                        fit: BoxFit.cover)
                                    : const Icon(Icons.broken_image),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ph.caption.isEmpty ? ph.fileName : ph.caption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        size: 16, color: Colors.red),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () => onDeletePhoto(ph.id),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
