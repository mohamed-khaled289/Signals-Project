// import 'package:flutter/material.dart';

// import '../core/core.dart';
// import 'success_badge.dart';

// /// سطر النجاح اللي بيظهر تحت الزر بعد فك التشفير.
// class DecryptSuccessStrip extends StatelessWidget {
//   const DecryptSuccessStrip({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.only(top: AppSpacing.successStripTop),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           // SuccessBadge(size: AppSpacing.successStripIconSize),
//           SizedBox(width: AppSpacing.successStripGap),
//           Flexible(
//             child: Text(
//               'Image Decrypted Successfully!',
//               style: AppTextStyles.successStrip,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
