import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/localization_service.dart';
import '../services/profile_photo_service.dart';

class ProfilePhotoAvatar extends StatefulWidget {
  const ProfilePhotoAvatar({super.key});
  @override
  State<ProfilePhotoAvatar> createState() => _ProfilePhotoAvatarState();
}

class _ProfilePhotoAvatarState extends State<ProfilePhotoAvatar> {
  final _service = ProfilePhotoService.instance;
  File? _photo;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final photo = await _service.load();
      if (mounted) setState(() => _photo = photo);
      final recovered = await _service.recover();
      if (recovered != null) {
        final saved = await _service.save(recovered);
        if (mounted) setState(() => _photo = saved);
      }
    } catch (_) {
      _message(false);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(bool success, {bool removed = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (removed
                    ? context.tr('Photo removed', 'Gambar dipadam')
                    : context.tr(
                        'Profile photo updated',
                        'Gambar profil dikemas kini',
                      ))
              : context.tr(
                  'Unable to access or save photo. Please try again.',
                  'Gagal mengakses atau menyimpan gambar. Sila cuba lagi.',
                ),
        ),
      ),
    );
  }

  Future<void> _choose() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final action = await showModalBottomSheet<String>(
        context: context,
        builder: (ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  ctx.tr('Change Profile Picture', 'Tukar Gambar Profil'),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: Text(ctx.tr('Take Photo', 'Ambil Gambar')),
                onTap: () => Navigator.pop(ctx, 'camera'),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(
                  ctx.tr('Choose from Gallery', 'Pilih daripada Galeri'),
                ),
                onTap: () => Navigator.pop(ctx, 'gallery'),
              ),
              if (_photo != null)
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: Text(ctx.tr('Remove Photo', 'Padam Gambar')),
                  onTap: () => Navigator.pop(ctx, 'remove'),
                ),
              ListTile(
                title: Text(ctx.tr('Cancel', 'Batal')),
                onTap: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      );
      if (!mounted || action == null) return;
      if (action == 'remove') {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(
              ctx.tr('Remove Profile Picture?', 'Padam Gambar Profil?'),
            ),
            content: Text(
              ctx.tr(
                'Return to the default avatar?',
                'Kembali kepada ikon asal?',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(ctx.tr('Cancel', 'Batal')),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(ctx.tr('Remove', 'Padam')),
              ),
            ],
          ),
        );
        if (confirmed != true || !mounted) return;
        await _service.remove();
        if (mounted) setState(() => _photo = null);
        _message(true, removed: true);
      } else {
        final picked = await _service.pick(
          action == 'camera' ? ImageSource.camera : ImageSource.gallery,
        );
        if (picked == null) return;
        final saved = await _service.save(picked);
        if (mounted) setState(() => _photo = saved);
        _message(true);
      }
    } catch (_) {
      _message(false);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 104,
      height: 104,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipOval(
            child: SizedBox(
              width: 88,
              height: 88,
              child: ColoredBox(
                color: Colors.white,
                child: _photo == null
                    ? _placeholder()
                    : Image.file(
                        _photo!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, error, stack) => _placeholder(),
                      ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Material(
              color: const Color(0xFF2A8C82),
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: context.tr(
                  'Change Profile Picture',
                  'Tukar Gambar Profil',
                ),
                onPressed: _busy ? null : _choose,
                icon: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 21,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() =>
      const Icon(Icons.person_rounded, size: 45, color: Color(0xFF214C63));
}
