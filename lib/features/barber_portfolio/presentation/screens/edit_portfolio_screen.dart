import 'dart:io';
import 'package:barberpro/data/models/portfolio_item_model.dart';
import 'package:barberpro/features/barber_portfolio/presentation/providers/portfolio_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditPortfolioScreen extends ConsumerWidget {
  const EditPortfolioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final portfolioAsync = ref.watch(portfolioProvider);
    final portfolioNotifier = ref.read(portfolioProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text("barberProfile_edit_portfolio".tr()),
        actions: [
          portfolioAsync.isLoading
              ? const Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 3)),
          )
              : IconButton(
            icon: const Icon(Icons.add_photo_alternate_outlined),
            tooltip: "barberSetup_addService".tr(),
            onPressed: () => portfolioNotifier.addImage(),
          ),
        ],
      ),
      body: portfolioAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return Center(child: Text("barberProfile_noPortfolio".tr()));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return _PortfolioGridItem(item: item);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text("common_error".tr())),
      ),
    );
  }
}

class _PortfolioGridItem extends ConsumerWidget {
  final PortfolioItemModel item;
  const _PortfolioGridItem({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isLocalFile = item.imageUrl.startsWith('/');

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: GridTile(
        footer: GridTileBar(
          backgroundColor: Colors.black45,
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.white),
            tooltip: "barberSetup_delete".tr(),
            onPressed: () {
              ref.read(portfolioProvider.notifier).deleteItem(item);
            },
          ),
        ),
        child: isLocalFile
            ? Image.file(
          File(item.imageUrl),
          fit: BoxFit.cover,
        )
            : CachedNetworkImage(
          imageUrl: item.imageUrl,
          fit: BoxFit.cover,
          placeholder: (context, url) =>
          const Center(child: CircularProgressIndicator()),
          errorWidget: (context, url, error) => const Icon(Icons.error),
        ),
      ),
    );
  }
}