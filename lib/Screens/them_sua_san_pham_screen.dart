// lib/screens/them_sua_san_pham_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../Models/sanpham_model.dart';
import '../Services/san_pham_service.dart';
import 'package:flutter/foundation.dart'; // thêm dòng này


class ThemSuaSanPhamScreen extends StatefulWidget {
  final SanPham? sanPham;
  const ThemSuaSanPhamScreen({super.key, this.sanPham});

  @override
  State<ThemSuaSanPhamScreen> createState() => _ThemSuaSanPhamScreenState();
}

class _ThemSuaSanPhamScreenState extends State<ThemSuaSanPhamScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tenCtrl = TextEditingController();
  final _giaCtrl = TextEditingController();
  final _sanPhamService = SanPhamService();
  final _imagePicker = ImagePicker();

  String _loaiSP = 'Điện tử';
  // File? _selectedImage;
  XFile? _selectedImage;
  String _existingImageUrl = '';
  bool _loading = false;

  final List<String> _loaiOptions = [
    'Điện tử', 'Thời trang', 'Thực phẩm', 'Đồ gia dụng', 'Khác'
  ];

  bool get _isEdit => widget.sanPham != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final sp = widget.sanPham!;
      _tenCtrl.text = sp.tensp;
      _giaCtrl.text = sp.gia.toStringAsFixed(0);
      _loaiSP = sp.loaisp;
      _existingImageUrl = sp.hinhanh;
    }
  }

  @override
  void dispose() {
    _tenCtrl.dispose();
    _giaCtrl.dispose();
    super.dispose();
  }

  Future<void> _chonHinhAnh(ImageSource source) async {
    final picked = await _imagePicker.pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 80,
    );
    if (picked != null) {
      // setState(() => _selectedImage = File(picked.path));
      setState(() => _selectedImage = picked);
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Chụp ảnh'),
              onTap: () {
                Navigator.pop(ctx);
                _chonHinhAnh(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Chọn từ thư viện'),
              onTap: () {
                Navigator.pop(ctx);
                _chonHinhAnh(ImageSource.gallery);
              },
            ),
            if (_selectedImage != null || _existingImageUrl.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Xóa ảnh', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() {
                    _selectedImage = null;
                    _existingImageUrl = '';
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _luu() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      String imageUrl = _existingImageUrl;

      // Upload ảnh mới lên Cloudinary nếu có
      if (_selectedImage != null) {
        // imageUrl = await _sanPhamService.uploadHinhAnh(_selectedImage!);
        imageUrl = await _sanPhamService.uploadHinhAnh(_selectedImage!!);
      }

      final gia = double.tryParse(_giaCtrl.text.replaceAll(',', '')) ?? 0;

      if (_isEdit) {
        final updated = widget.sanPham!.copyWith(
          tensp: _tenCtrl.text.trim(),
          loaisp: _loaiSP,
          gia: gia,
          hinhanh: imageUrl,
        );
        await _sanPhamService.suaSanPham(updated);
      } else {
        final sp = SanPham(
          // idsanpham: '',
          idsanpham: DateTime.now().millisecondsSinceEpoch.toString(), // Tạo ID tạm
          tensp: _tenCtrl.text.trim(),
          loaisp: _loaiSP,
          gia: gia,
          hinhanh: imageUrl,
        );
        await _sanPhamService.themSanPham(sp);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                _isEdit ? 'Cập nhật thành công!' : 'Thêm sản phẩm thành công!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        title: Text(
          _isEdit ? 'Sửa Sản Phẩm' : 'Thêm Sản Phẩm',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Hình ảnh
              GestureDetector(
                onTap: _showImageSourceDialog,
                child: Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.grey[300]!,
                      width: 1.5,
                    ),
                  ),
                    child: _selectedImage != null
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      // SỬA ĐOẠN HIỂN THỊ ẢNH Ở ĐÂY
                      child: kIsWeb
                          ? Image.network(_selectedImage!.path, fit: BoxFit.cover)
                          : Image.file(File(_selectedImage!.path), fit: BoxFit.cover),

                    ////
                  )
                      : _existingImageUrl.isNotEmpty
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      _existingImageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildAddImagePlaceholder(),
                    ),
                  )
                      : _buildAddImagePlaceholder(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Nhấn để chọn hình ảnh',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              const SizedBox(height: 20),

              // Tên sản phẩm
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Thông tin sản phẩm',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _tenCtrl,
                        decoration: InputDecoration(
                          labelText: 'Tên sản phẩm *',
                          prefixIcon: const Icon(Icons.inventory_2_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Vui lòng nhập tên sản phẩm';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Loại sản phẩm
                      DropdownButtonFormField<String>(
                        value: _loaiSP,
                        decoration: InputDecoration(
                          labelText: 'Loại sản phẩm *',
                          prefixIcon: const Icon(Icons.category_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        items: _loaiOptions
                            .map((l) =>
                            DropdownMenuItem(value: l, child: Text(l)))
                            .toList(),
                        onChanged: (v) => setState(() => _loaiSP = v!),
                      ),
                      const SizedBox(height: 16),

                      // Giá
                      TextFormField(
                        controller: _giaCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Giá (VNĐ) *',
                          prefixIcon: const Icon(Icons.attach_money),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          suffixText: 'VNĐ',
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Vui lòng nhập giá';
                          }
                          final gia = double.tryParse(
                              v.replaceAll(',', ''));
                          if (gia == null || gia < 0) {
                            return 'Giá không hợp lệ';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Nút Lưu
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : _luu,
                  icon: _loading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                      : Icon(_isEdit ? Icons.save : Icons.add),
                  label: Text(
                    _isEdit ? 'CẬP NHẬT' : 'THÊM SẢN PHẨM',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1565C0),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddImagePlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate_outlined,
            size: 48, color: Colors.grey[400]),
        const SizedBox(height: 8),
        Text('Thêm hình ảnh', style: TextStyle(color: Colors.grey[500])),
      ],
    );
  }
}