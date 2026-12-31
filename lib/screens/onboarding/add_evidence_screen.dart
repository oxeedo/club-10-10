import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../theme/app_theme.dart';
import 'evidence_preview_screen.dart';

class AddEvidenceScreen extends StatefulWidget {
  const AddEvidenceScreen({super.key});

  @override
  State<AddEvidenceScreen> createState() => _AddEvidenceScreenState();
}

class _AddEvidenceScreenState extends State<AddEvidenceScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  Uint8List? _selectedFileBytes;
  String? _selectedFileName;
  bool _isPickingFile = false;

  Future<void> _takePhoto() async {
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.camera);
      if (image == null) return;

      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _selectedFileBytes = bytes;
        _selectedFileName = image.name;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      _showPickerError(error);
    } on StateError catch (error) {
      if (!mounted) return;
      _showPickerError(error);
    }
  }

  Future<void> _chooseFile() async {
    setState(() => _isPickingFile = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'jpg',
          'jpeg',
          'png',
          'webp',
          'gif',
          'bmp',
          'heic',
          'heif',
          'pdf',
        ],
        allowMultiple: false,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final file = result.files.single;
      final bytes = file.bytes;
      if (bytes == null) {
        throw StateError('The selected image could not be read.');
      }

      if (!mounted) return;
      setState(() {
        _selectedFileBytes = bytes;
        _selectedFileName = file.name;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      _showPickerError(error);
    } on StateError catch (error) {
      if (!mounted) return;
      _showPickerError(error);
    } finally {
      if (mounted) setState(() => _isPickingFile = false);
    }
  }

  void _showPickerError(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not select the image: $error')),
    );
  }

  Future<void> _previewSelectedFile() async {
    final bytes = _selectedFileBytes;
    final name = _selectedFileName;
    if (bytes == null || name == null) return;

    final evidenceId = await Navigator.push<Object?>(
      context,
      MaterialPageRoute(
        builder: (_) => EvidencePreviewScreen(fileName: name, fileBytes: bytes),
      ),
    );
    if (!mounted || evidenceId is! String) return;
    Navigator.pop(context, evidenceId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/img/logo-icon.png',
                      width: 30,
                      height: 30,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Club 10:10',
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Add evidence',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Only add evidence you’re authorized to share.',
                style: TextStyle(color: _muted, fontSize: 12),
              ),
              const SizedBox(height: 16),
              _CaptureOption(
                title: 'Take a photo',
                subtitle: 'Open camera',
                onTap: _takePhoto,
              ),
              const SizedBox(height: 8),
              _CaptureOption(
                title: 'Choose a file',
                subtitle: _isPickingFile
                    ? 'Opening file picker...'
                    : _selectedFileName ?? 'Use the system file picker',
                onTap: _isPickingFile ? null : _chooseFile,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4E4D3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Before attaching',
                      style: TextStyle(
                        color: _wine,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Avoid unrelated faces, IDs and personal information.',
                      style: TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                    backgroundColor: _wine,
                    foregroundColor: Colors.white,
                    alignment: Alignment.centerLeft,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: _selectedFileBytes == null
                      ? null
                      : _previewSelectedFile,
                  child: const Text('Preview selected file'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                    foregroundColor: _wine,
                    alignment: Alignment.centerLeft,
                    side: const BorderSide(color: _border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel to parent'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CaptureOption extends StatelessWidget {
  const _CaptureOption({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE7CDB8)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _CaptureOption._muted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _muted = Color(0xFF76594D);
}
