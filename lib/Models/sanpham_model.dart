// class SanPham {
//   String idsanpham;
//   String tensp;
//   String loaisp;
//   double gia;
//   String hinhanh;
//
//   SanPham({
//     required this.idsanpham,
//     required this.tensp,
//     required this.loaisp,
//     required this.gia,
//     required this.hinhanh,
//   });
//
//   Map<String, dynamic> toMap() {
//     return {
//       'idsanpham': idsanpham,
//       'tensp': tensp,
//       'loaisp': loaisp,
//       'gia': gia,
//       'hinhanh': hinhanh,
//     };
//   }
// }


// lib/models/san_pham.dart
class SanPham {
  final String idsanpham;
  final String tensp;
  final String loaisp;
  final double gia;
  final String hinhanh;

  SanPham({
    required this.idsanpham,
    required this.tensp,
    required this.loaisp,
    required this.gia,
    required this.hinhanh,
  });

  factory SanPham.fromMap(Map<String, dynamic> map, String id) {
    return SanPham(
      idsanpham: id,
      tensp: map['tensp'] ?? '',
      loaisp: map['loaisp'] ?? '',
      gia: (map['gia'] ?? 0).toDouble(),
      hinhanh: map['hinhanh'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tensp': tensp,
      'loaisp': loaisp,
      'gia': gia,
      'hinhanh': hinhanh,
    };
  }

  SanPham copyWith({
    String? idsanpham,
    String? tensp,
    String? loaisp,
    double? gia,
    String? hinhanh,
  }) {
    return SanPham(
      idsanpham: idsanpham ?? this.idsanpham,
      tensp: tensp ?? this.tensp,
      loaisp: loaisp ?? this.loaisp,
      gia: gia ?? this.gia,
      hinhanh: hinhanh ?? this.hinhanh,
    );
  }
}
