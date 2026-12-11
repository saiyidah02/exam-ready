import 'dart:io';
import 'dart:ui' show instantiateImageCodec;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePhotoService {
  static final instance = ProfilePhotoService._();
  ProfilePhotoService._();
  final _picker = ImagePicker();
  static const _key = 'student_profile_photo';

  Future<File?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_key);
    if (name == null) return null;
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$name');
    return await file.exists() ? file : null;
  }

  Future<XFile?> pick(ImageSource source) => _picker.pickImage(
    source: source,
    maxWidth: 1024,
    maxHeight: 1024,
    imageQuality: 85,
  );

  Future<XFile?> recover() async {
    final result = await _picker.retrieveLostData();
    if (result.exception != null) throw result.exception!;
    final files = result.files;
    return files == null || files.isEmpty ? null : files.first;
  }

  Future<File> save(XFile image) async {
    final old = await load();
    final dir = await getApplicationDocumentsDirectory();
    final name = 'profile_${DateTime.now().microsecondsSinceEpoch}.img';
    final file = File('${dir.path}/$name');
    try {
      await image.saveTo(file.path);
      // Reject unreadable images before replacing the current photo.
      final codec = await instantiateImageCodec(await file.readAsBytes());
      codec.dispose();
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setString(_key, name)) {
        throw StateError('Unable to save photo preference');
      }
    } catch (_) {
      await _cleanup(file);
      rethrow;
    }
    if (old != null) await _cleanup(old);
    return file;
  }

  Future<void> remove() async {
    final old = await load();
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.remove(_key)) throw StateError('Unable to remove photo');
    if (old != null) await _cleanup(old);
  }

  Future<void> _cleanup(File file) async {
    try {
      await FileImage(file).evict();
      if (await file.exists()) await file.delete();
    } catch (error) {
      debugPrint('Photo cleanup failed: $error');
    }
  }
}
