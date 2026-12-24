import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/widgets/eco_image.dart';
import '../../../data/models/community_post.dart';
import '../providers/community_providers.dart';

/// Modal sheet letting users share a local gardening post, announcement, or
/// experience with an optional bundled garden photo.
class CreatePostSheet extends ConsumerStatefulWidget {
  const CreatePostSheet({super.key});

  @override
  ConsumerState<CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends ConsumerState<CreatePostSheet> {
  static const List<({String label, String asset})> _photoOptions = [
    (label: 'Harvest', asset: AppAssets.gardenVegetables),
    (label: 'Flowers', asset: AppAssets.gardenFlowers),
    (label: 'Planting', asset: AppAssets.gardenPlanting),
    (label: 'Compost', asset: AppAssets.gardenComposting),
    (label: 'Watering', asset: AppAssets.gardenWatering),
    (label: 'Community', asset: AppAssets.communityActivity),
  ];

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  CommunityPostType _type = CommunityPostType.experience;
  String? _selectedAsset = AppAssets.gardenVegetables;
  String? _errorText;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _publish() {
    final body = _bodyController.text.trim();
    if (body.isEmpty) {
      setState(() => _errorText = 'Please share a quick note or story first.');
      return;
    }

    ref.read(communityFeedProvider.notifier).createPost(
      type: _type,
      title: _titleController.text,
      body: body,
      imageAsset: _selectedAsset,
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg + bottomInset,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Share with Community', style: textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Post a gardening update, announcement, or growing experience.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final option in CommunityPostType.values)
                  ChoiceChip(
                    avatar: Icon(option.icon, size: 16),
                    label: Text(option.label),
                    selected: _type == option,
                    onSelected: (_) => setState(() => _type = option),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Headline (optional)',
                hintText: 'e.g. First harvest from my balcony beds',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _bodyController,
              maxLines: 3,
              onChanged: (_) {
                if (_errorText != null) setState(() => _errorText = null);
              },
              decoration: InputDecoration(
                labelText: 'What’s growing?',
                hintText: 'Share a tip, update, or question with neighbors...',
                errorText: _errorText,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Add a garden photo', style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _photoOptions.length + 1,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.xs),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    final selected = _selectedAsset == null;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedAsset = null),
                      child: Container(
                        width: 72,
                        decoration: BoxDecoration(
                          borderRadius: AppSpacing.borderRadiusMd,
                          border: Border.all(
                            color: selected
                                ? colorScheme.primary
                                : context.ecoColors.cardBorder,
                            width: selected ? 2 : 1,
                          ),
                          color: context.ecoColors.creamSurface,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.hide_image_outlined,
                              size: 20,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            Text('None', style: textTheme.labelSmall),
                          ],
                        ),
                      ),
                    );
                  }

                  final photo = _photoOptions[index - 1];
                  final selected = _selectedAsset == photo.asset;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedAsset = photo.asset),
                    child: Container(
                      width: 92,
                      decoration: BoxDecoration(
                        borderRadius: AppSpacing.borderRadiusMd,
                        border: Border.all(
                          color: selected
                              ? colorScheme.primary
                              : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          EcoImage(
                            source: photo.asset,
                            semanticLabel: photo.label,
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              color: const Color(0x990D1F15),
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text(
                                photo.label,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _publish,
                icon: const Icon(Icons.publish_rounded),
                label: const Text('Publish Post'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
