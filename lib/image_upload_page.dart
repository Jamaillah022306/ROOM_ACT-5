import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'app_colors.dart';

class ImageUploadPage extends StatefulWidget {
  const ImageUploadPage({super.key});

  @override
  State<ImageUploadPage> createState() => _ImageUploadPageState();
}

class _ImageUploadPageState extends State<ImageUploadPage> {
  // Replace these values with your Cloudinary details.
  static const cloudName = 'santijammy';
  static const uploadPreset = 'student_image_upload';

  final ImagePicker picker = ImagePicker();

  Uint8List? selectedBytes;
  String? selectedName;
  String? uploadedUrl;

  bool selecting = false;
  bool uploading = false;

  bool get busy => selecting || uploading;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> selectImage() async {
    if (busy) return;

    setState(() {
      selecting = true;
    });

    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
      );

      if (image == null) return;

      final extension = image.name.split('.').last.toLowerCase();

      if (!['jpg', 'jpeg', 'png'].contains(extension)) {
        if (!mounted) return;

        showMessage('Select a JPG, JPEG, or PNG image.');
        return;
      }

      const maxBytes = 5 * 1024 * 1024;

      if (await image.length() > maxBytes) {
        if (!mounted) return;

        showMessage('Select an image smaller than 5 MB.');
        return;
      }

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        selectedBytes = bytes;
        selectedName = image.name;
        uploadedUrl = null;
      });
    } catch (_) {
      if (!mounted) return;

      showMessage('Unable to select the image.');
    } finally {
      if (mounted) {
        setState(() {
          selecting = false;
        });
      }
    }
  }

  Future<void> uploadImage() async {
    if (busy) return;

    final bytes = selectedBytes;
    final filename = selectedName;

    if (bytes == null || filename == null) {
      showMessage('Select an image first.');
      return;
    }

    if (cloudName == 'YOUR_CLOUD_NAME') {
      showMessage('Enter your Cloudinary Cloud Name first.');
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null || user.isAnonymous) {
      showMessage('Please log in before uploading.');
      return;
    }

    setState(() {
      uploading = true;
    });

    final client = http.Client();

    try {
      final url = Uri.https(
        'api.cloudinary.com',
        '/v1_1/$cloudName/image/upload',
      );

      final request = http.MultipartRequest('POST', url);

      request.fields['upload_preset'] = uploadPreset;

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: filename,
        ),
      );

      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 60));

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(
          'Upload rejected (${response.statusCode}). '
          'Check your Cloud Name, preset, and file restrictions.',
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      final secureUrl = data['secure_url'];

      if (secureUrl is! String || secureUrl.isEmpty) {
        throw Exception('No image URL was returned.');
      }

      if (FirebaseAuth.instance.currentUser?.uid != user.uid) {
        throw Exception('The account changed during upload.');
      }

      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('uploads')
            .add({
          'imageUrl': secureUrl,
          'publicId': data['public_id'] as String,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (_) {
        throw Exception(
          'The image reached Cloudinary, but its record '
          'could not be saved in Firestore. '
          'Check the database before uploading again.',
        );
      }

      if (!mounted) return;

      setState(() {
        uploadedUrl = secureUrl;
      });

      showMessage('Image uploaded and linked to your account!');
    } catch (error) {
      if (!mounted) return;

      showMessage('Upload did not complete: $error');
    } finally {
      client.close();

      if (mounted) {
        setState(() {
          uploading = false;
        });
      }
    }
  }

  // ---------- UI HELPERS ----------

  Widget buildHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.maroon.withValues(alpha: 0.10),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.cloud_upload_rounded,
            size: 56,
            color: AppColors.maroon,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Upload Your Image',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: AppColors.maroon,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Select a JPG or PNG image smaller than 5 MB.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
        ),
      ],
    );
  }

  Widget buildPreviewBox() {
    final bytes = selectedBytes;

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 180),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.maroon.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.maroon.withValues(alpha: 0.25),
        ),
      ),
      child: bytes != null
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  selectedName ?? '',
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    bytes,
                    height: 220,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox(
                        height: 120,
                        child: Center(
                          child: Text('Unable to preview this image.'),
                        ),
                      );
                    },
                  ),
                ),
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_outlined,
                  size: 48,
                  color: AppColors.maroon.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 8),
                Text(
                  'No image selected',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),
    );
  }

  Widget buildUploadedResult() {
    return Card(
      elevation: 0,
      color: AppColors.maroon.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.check_circle, color: AppColors.maroon),
                SizedBox(width: 8),
                Text(
                  'Uploaded Image',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.maroon,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  uploadedUrl!,
                  height: 220,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Text(
                      'Image uploaded, but the preview '
                      'could not be loaded.',
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Cloudinary Image URL',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            SelectableText(uploadedUrl!),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    const buttonPadding = EdgeInsets.symmetric(vertical: 14);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cloudinary Image Upload'),
        backgroundColor: AppColors.maroon,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                buildHeader(),
                const SizedBox(height: 24),

                OutlinedButton.icon(
                  onPressed: busy ? null : selectImage,
                  icon: const Icon(Icons.photo_library),
                  label: Text(
                    selecting ? 'Selecting...' : 'Select Image',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.maroon,
                    side: const BorderSide(color: AppColors.maroon),
                    padding: buttonPadding,
                    shape: buttonShape,
                  ),
                ),
                const SizedBox(height: 16),

                buildPreviewBox(),
                const SizedBox(height: 20),

                ElevatedButton.icon(
                  onPressed:
                      busy || selectedBytes == null ? null : uploadImage,
                  icon: const Icon(Icons.cloud_upload),
                  label: Text(
                    uploading ? 'Uploading...' : 'Upload Image',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.maroon,
                    foregroundColor: Colors.white,
                    padding: buttonPadding,
                    shape: buttonShape,
                  ),
                ),

                if (uploading) ...[
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: const LinearProgressIndicator(
                      color: AppColors.maroon,
                      minHeight: 6,
                    ),
                  ),
                ],

                if (uploadedUrl != null) ...[
                  const SizedBox(height: 24),
                  buildUploadedResult(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}