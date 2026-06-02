// lib/features/barber_portfolio/presentation/widgets/portfolio_grid.dart

import 'package:barberpro/core/services/firestore_service.dart';
import 'package:barberpro/data/models/portfolio_item_model.dart';
import 'package:barberpro/features/barber_portfolio/presentation/widgets/portfolio_viewer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';

final portfolioItemsProvider = StreamProvider.family.autoDispose<List<PortfolioItemModel>, String>((ref, barberId) {
  // Firestore'dagi o'zgarishlarni real vaqtda tinglash uchun Stream'ga o'tamiz
  return ref.read(firestoreServiceProvider).getPortfolioItemsStream(barberId);
});

class PortfolioGrid extends ConsumerWidget {
  final String barberId;
  const PortfolioGrid({super.key, required this.barberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final portfolioAsync = ref.watch(portfolioItemsProvider(barberId));

    return portfolioAsync.when(
      data: (items) {
        if (items.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.photo_library_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text("Portfolio hali yuklanmagan"),
              ],
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(2),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => PortfolioViewerScreen(
                    items: items,
                    initialIndex: index,
                  ),
                ));
              },
              child: Hero(
                tag: item.imageUrl,
                child: CachedNetworkImage(
                  imageUrl: item.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Shimmer.fromColors(
                    baseColor: Colors.grey[800]!,
                    highlightColor: Colors.grey[600]!,
                    child: Container(color: Colors.grey[800]),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[900],
                    child: const Icon(Icons.broken_image_rounded, color: Colors.white30),
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text("Xatolik: $e")),
    );
  }
}