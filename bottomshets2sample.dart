// import 'package:flutter/material.dart';

// void main() {
//   runApp(const MaterialApp(
//     home: AllBottomSheetsDemo(),
//     debugShowCheckedModeBanner: false,
//   ));
// }

// class AllBottomSheetsDemo extends StatelessWidget {
//   const AllBottomSheetsDemo({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('نمونه ۲ - با تعداد فیلد مختلف'),
//         backgroundColor: Colors.blue.shade700,
//         foregroundColor: Colors.white,
//         centerTitle: true,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             _buildButton(
//               context,
//               '📱 ۱ فیلد',
//               Colors.blue,
//                   () => _showBottomSheet2(context, 1),
//             ),
//             const SizedBox(height: 12),
//             _buildButton(
//               context,
//               '📱 ۲ فیلد',
//               Colors.green,
//                   () => _showBottomSheet2(context, 2),
//             ),
//             const SizedBox(height: 12),
//             _buildButton(
//               context,
//               '📱 ۳ فیلد',
//               Colors.orange,
//                   () => _showBottomSheet2(context, 3),
//             ),
//             const SizedBox(height: 12),
//             _buildButton(
//               context,
//               '📱 ۸ فیلد',
//               Colors.purple,
//                   () => _showBottomSheet2(context, 8),
//             ),
//             const SizedBox(height: 12),
//             _buildButton(
//               context,
//               '📱 ۱۰ فیلد',
//               Colors.red,
//                   () => _showBottomSheet2(context, 10),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildButton(
//       BuildContext context,
//       String label,
//       Color color,
//       VoidCallback onPressed,
//       ) {
//     return SizedBox(
//       width: double.infinity,
//       height: 56,
//       child: ElevatedButton(
//         onPressed: onPressed,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: color,
//           foregroundColor: Colors.white,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//         ),
//         child: Text(
//           label,
//           style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//         ),
//       ),
//     );
//   }

//   // ============================================================
//   // نمونه ۲: Simple با تعداد فیلد دلخواه
//   // ============================================================
//   void _showBottomSheet2(BuildContext context, int fieldCount) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (_) {
//         return _BottomSheetContent2(fieldCount: fieldCount);
//       },
//     );
//   }
// }

// // ============================================================
// // نمونه ۲: Simple (با تعداد فیلد دلخواه)
// // ============================================================
// class _BottomSheetContent2 extends StatelessWidget {
//   final int fieldCount;

//   const _BottomSheetContent2({required this.fieldCount});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.only(
//         bottom: MediaQuery.of(context).viewInsets.bottom,
//       ),
//       child: Container(
//         padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
//         decoration: const BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.vertical(
//             top: Radius.circular(24),
//           ),
//         ),
//         child: SafeArea(
//           top: false,
//           child: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 ..._getFields(fieldCount),
//                 const SizedBox(height: 24),
//                 SizedBox(
//                   width: double.infinity,
//                   height: 52,
//                   child: ElevatedButton(
//                     onPressed: () {},
//                     child: const Text("ثبت"),
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   List<Widget> _getFields(int count) {
//     final allFields = [
//       _buildTextField('نام کامل', Icons.person),
//       const SizedBox(height: 12),
//       _buildTextField('نام برند', Icons.business),
//       const SizedBox(height: 12),
//       _buildTextField('شماره تماس', Icons.phone, TextInputType.phone),
//       const SizedBox(height: 12),
//       _buildTextField('ایمیل', Icons.email, TextInputType.emailAddress),
//       const SizedBox(height: 12),
//       _buildTextField('آدرس', Icons.location_on),
//       const SizedBox(height: 12),
//       _buildTextField('بیوگرافی', Icons.description ),
//       const SizedBox(height: 12),
//       _buildTextField('وب‌سایت', Icons.language, TextInputType.url),
//       const SizedBox(height: 12),
//       _buildTextField('اینستاگرام', Icons.camera_alt),
//       const SizedBox(height: 12),
//       _buildTextField('تلگرام', Icons.send),
//       const SizedBox(height: 12),
//       _buildTextField('واتساپ', Icons.chat, TextInputType.phone),
//       const SizedBox(height: 12),
//     ];

//     // برگرداندن تعداد مورد نظر
//     return allFields.take(count * 2 - 1).toList();
//   }
// }

// // ============================================================
// // 🧩 ویجت کمکی TextField
// // ============================================================
// Widget _buildTextField(
//     String label,
//     IconData icon, [
//       TextInputType? keyboardType,
//       int maxLines = 1,
//     ]) {
//   return TextField(
//     keyboardType: keyboardType,
//     maxLines: maxLines,
//     decoration: InputDecoration(
//       hintText: label,
//       prefixIcon: Icon(icon, color: Colors.grey.shade600),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: BorderSide(color: Colors.grey.shade300),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(color: Colors.blue, width: 2),
//       ),
//       filled: true,
//       fillColor: Colors.grey.shade50,
//     ),
//   );
// }
