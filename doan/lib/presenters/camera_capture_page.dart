import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import '../models/photo_location.dart';

class CameraCapturePage extends StatefulWidget {
  const CameraCapturePage({super.key});

  @override
  State<CameraCapturePage> createState() => _CameraCapturePageState();
}

class _CameraCapturePageState extends State<CameraCapturePage> {
  @override
  void initState() {
    super.initState();
    _capturePhotoAndLocation();
  }

  Future<void> _capturePhotoAndLocation() async {
    try {
      final position = await _getCurrentLocation();

      if (position == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không lấy được vị trí GPS.')),
        );
        Navigator.pop(context);
        return;
      }

      final picker = ImagePicker();
      final photo = await picker.pickImage(source: ImageSource.camera);

      if (photo == null || !await File(photo.path).exists()) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chụp ảnh thất bại hoặc tệp không tồn tại.')),
        );
        Navigator.pop(context);
        return;
      }

      final photoLocation = PhotoLocation(
        image: File(photo.path),
        latitude: position.latitude,
        longitude: position.longitude,
        timestamp: DateTime.now(),
      );

      print('PhotoLocation returned: ${photoLocation.latitude}, ${photoLocation.longitude} - File exists: true');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chụp ảnh và lấy tọa độ thành công!')),
      );

      // Trả về dữ liệu PhotoLocation cho trang gọi
      Navigator.pop(context, photoLocation);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi chụp ảnh hoặc lấy vị trí: $e')),
      );
      Navigator.pop(context);
    }
  }

  Future<Position?> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return null;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return null;
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chụp ảnh và lấy tọa độ'),
      ),
      body: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
