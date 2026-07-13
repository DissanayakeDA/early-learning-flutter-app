import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/assets/app_assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';

// class AssetGalleryScreen extends StatelessWidget {
//   const AssetGalleryScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return GradientScaffold(
//       appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: Text(L.pick('Image Asset Gallery', 'பட வளங்கள்'), style: const TextStyle(fontWeight: FontWeight.w900))),
//       child: GridView.builder(
//         padding: const EdgeInsets.all(14),
//         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: MediaQuery.sizeOf(context).width > 800 ? 5 : 3, crossAxisSpacing: 10, mainAxisSpacing: 10),
//         itemCount: ImgAssets.all.length,
//         itemBuilder: (context, index) {
//           final asset = ImgAssets.all[index];
//           return Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(color: Colors.white.withOpacity(.92), borderRadius: BorderRadius.circular(22)),
//             child: Column(children: [Expanded(child: Image(image: AppAssets.image(asset), fit: BoxFit.contain)), Text('${index + 1}', style: const TextStyle(fontWeight: FontWeight.w900))]),
//           );
//         },
//       ),
//     );
//   }
// }










class AssetGalleryScreen extends StatelessWidget {
  const AssetGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: Text(L.pick('Image Asset Gallery', 'பட வளங்கள்'), style: const TextStyle(fontWeight: FontWeight.w900))),
      child: GridView.builder(
        padding: const EdgeInsets.all(14),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: MediaQuery.sizeOf(context).width > 800 ? 5 : 3, crossAxisSpacing: 10, mainAxisSpacing: 10),
        itemCount: ImgAssets.all.length,
        itemBuilder: (context, index) {
          final asset = ImgAssets.all[index];
          return Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white.withOpacity(.92), borderRadius: BorderRadius.circular(22)),
            child: Column(children: [Expanded(child: Image(image: AppAssets.image(asset), fit: BoxFit.contain)), Text('${index + 1}', style: const TextStyle(fontWeight: FontWeight.w900))]),
          );
        },
      ),
    );
  }
}

