// ============================================================
// HƯỚNG DẪN CẤU HÌNH CLOUDINARY
// File: lib/services/san_pham_service.dart
// ============================================================
//
// BƯỚC 1: Đăng ký tài khoản Cloudinary (MIỄN PHÍ)
//   → https://cloudinary.com/users/register/free
//   → Gói Free: 25GB lưu trữ + 25GB băng thông/tháng
//
// BƯỚC 2: Lấy Cloud Name
//   → Đăng nhập > Dashboard
//   → Xem "Cloud Name" (vd: dxyz1234abc)
//
// BƯỚC 3: Tạo Upload Preset (Unsigned)
//   → Settings (⚙️) > Upload > Scroll xuống "Upload presets"
//   → Nhấn "Add upload preset"
//   → Signing Mode: chọn "Unsigned"  ← QUAN TRỌNG
//   → Preset name: đặt tên vd "sanpham_preset"
//   → Folder: sanpham  (tùy chọn)
//   → Nhấn Save
//
// BƯỚC 4: Điền vào code
//   Mở: lib/services/san_pham_service.dart
//   Thay:
//     static const String _cloudName = 'YOUR_CLOUD_NAME';
//     static const String _uploadPreset = 'YOUR_UPLOAD_PRESET';
//   Bằng:
//     static const String _cloudName = 'dxyz1234abc';      // Cloud Name của bạn
//     static const String _uploadPreset = 'sanpham_preset'; // Preset vừa tạo
//
// ============================================================
// LUỒNG HOẠT ĐỘNG:
//
//   [Chọn ảnh từ điện thoại]
//       ↓
//   [Upload lên Cloudinary API]
//       ↓
//   [Nhận về URL: https://res.cloudinary.com/dxyz.../image/upload/...]
//       ↓
//   [Lưu URL vào Firestore — trường "hinhanh"]
//       ↓
//   [App hiển thị ảnh từ URL Cloudinary]
//
// ============================================================
// SO SÁNH CHI PHÍ:
//
//   Firebase Storage:  $0.026/GB/tháng → Bị tính phí ngay
//   Cloudinary Free:   25GB FREE/tháng → Không mất đồng nào
//
// ============================================================