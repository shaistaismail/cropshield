import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Add Farm screen mein use karein:
///   FarmImagePicker(onPicked: (file) => setState(() => _image = file))
class FarmImagePicker extends StatefulWidget {
  final ValueChanged<File> onPicked;
  const FarmImagePicker({super.key, required this.onPicked});

  @override
  State<FarmImagePicker> createState() => _FarmImagePickerState();
}

class _FarmImagePickerState extends State<FarmImagePicker> {
  File? _file;
  final _picker = ImagePicker();

  Future<void> _pick(ImageSource source) async {
    final x = await _picker.pickImage(
        source: source, imageQuality: 75, maxWidth: 1280);
    if (x == null) return;
    setState(() => _file = File(x.path));
    widget.onPicked(_file!);
  }

  void _sheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Wrap(children: [
          ListTile(
            leading: const Icon(Icons.photo_camera),
            title: const Text('Camera'),
            onTap: () {
              Navigator.pop(context);
              _pick(ImageSource.camera);
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Gallery'),
            onTap: () {
              Navigator.pop(context);
              _pick(ImageSource.gallery);
            },
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _sheet,
      child: Container(
        height: 190,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.green.shade200),
        ),
        clipBehavior: Clip.antiAlias,
        child: _file == null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo,
                size: 44, color: Colors.green.shade600),
            const SizedBox(height: 8),
            const Text('Farm ki photo add karein'),
          ],
        )
            : Stack(fit: StackFit.expand, children: [
          Image.file(_file!, fit: BoxFit.cover),
          const Positioned(
            right: 10,
            bottom: 10,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.edit, color: Colors.green),
            ),
          ),
        ]),
      ),
    );
  }
}