// lib/services/san_pham_service.dart
import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../Models/sanpham_model.dart';

class SanPhamService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // final FirebaseStorage _storage = FirebaseStorage.instance;
  final String _collection = 'sanpham';

  // CẤU HÌNH CLOUDINARY
  // Vào https://cloudinary.com > Dashboard
  // Thay 3 giá trị dưới đây:
  // ==========================================
  static const String _cloudName = 'dvhldfsqa';       // vd: dxyz1234
  static const String _uploadPreset = 'mid_exam'; // Unsigned preset
  // Upload Preset: Settings > Upload > Add upload preset > Unsigned

  // Lấy danh sách sản phẩm realtime
  Stream<List<SanPham>> getSanPhamStream() {
    return _firestore
        .collection(_collection)
        .orderBy('tensp')
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => SanPham.fromMap(doc.data(), doc.id))
        .toList());
  }

  // // Upload hình ảnh lên Firebase Storage
  // Future<String> uploadHinhAnh(File imageFile, String fileName) async {
  //   try {
  //     final ref = _storage.ref().child('sanpham/$fileName');
  //     final uploadTask = await ref.putFile(imageFile);
  //     final downloadUrl = await uploadTask.ref.getDownloadURL();
  //     return downloadUrl;
  //   } catch (e) {
  //     throw Exception('Lỗi upload hình ảnh: $e');
  //   }
  // }

  // Upload hình ảnh lên Cloudinary, trả về URL
  Future<String> uploadHinhAnh(XFile xFile) async {
    try {
      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/dvhldfsqa/image/upload',
      );

      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = _uploadPreset
        ..fields['folder'] = 'sanpham';
        // ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

      if (kIsWeb) {
        // GIẢI PHÁP CHO WEB: Đọc file thành Bytes
        final bytes = await xFile.readAsBytes();
        request.files.add(http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: xFile.name,
        ));
      } else {
        // GIẢI PHÁP CHO ANDROID: Dùng đường dẫn file
        request.files.add(await http.MultipartFile.fromPath('file', xFile.path));
      }

      final response = await request.send();
      final body = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final json = jsonDecode(body);
        return json['secure_url'] as String; // URL https cố định
      } else {
        throw Exception('Cloudinary lỗi ${response.statusCode}: $body');
      }
    } catch (e) {
      throw Exception('Lỗi upload hình ảnh: $e');
    }
  }

  // Thêm sản phẩm mới
  Future<void> themSanPham(SanPham sanPham) async {
    try {
      await _firestore.collection(_collection).add(sanPham.toMap());
    } catch (e) {
      throw Exception('Lỗi thêm sản phẩm: $e');
    }
  }

  // Cập nhật sản phẩm
  Future<void> suaSanPham(SanPham sanPham) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(sanPham.idsanpham)
          .update(sanPham.toMap());
    } catch (e) {
      throw Exception('Lỗi sửa sản phẩm: $e');
    }
  }

  // Xóa sản phẩm
  Future<void> xoaSanPham(String idsanpham) async {
    try {
      await _firestore.collection(_collection).doc(idsanpham).delete();
    } catch (e) {
      throw Exception('Lỗi xóa sản phẩm: $e');
    }
  }
  // Future<void> xoaSanPham(String idsanpham, String hinhanh) async {
  //   try {
  //     // Xóa hình ảnh trên Storage nếu có
  //     if (hinhanh.isNotEmpty && hinhanh.startsWith('https://')) {
  //       try {
  //         final ref = _storage.refFromURL(hinhanh);
  //         await ref.delete();
  //       } catch (_) {}
  //     }
  //     await _firestore.collection(_collection).doc(idsanpham).delete();
  //   } catch (e) {
  //     throw Exception('Lỗi xóa sản phẩm: $e');
  //   }
  // }

  // Tìm kiếm sản phẩm
  Future<List<SanPham>> timKiemSanPham(String tukhoa) async {
    final snapshot = await _firestore
        .collection(_collection)
        .orderBy('tensp')
        .startAt([tukhoa])
        .endAt(['$tukhoa\uf8ff'])
        .get();
    return snapshot.docs
        .map((doc) => SanPham.fromMap(doc.data(), doc.id))
        .toList();
  }
}
