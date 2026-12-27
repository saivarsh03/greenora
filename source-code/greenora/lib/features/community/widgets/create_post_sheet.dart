import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/services/image_picker_service.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/eco_feedback.dart';
import '../../../core/widgets/eco_image.dart';
import '../../../core/widgets/eco_state_views.dart';
import '../../../data/models/community_post.dart';
import '../providers/community_providers.dart';

/// Modal sheet for creating a new Greenora community post with validated
/// title & description, device image picking (gallery/camera), bundled garden
/// photo shortcuts, live image preview, Cancel, and Publish actions.
class CreatePostSheet extends ConsumerStatefulWidget {
  const CreatePostSheet({super.key});

  @override
  ConsumerState<CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends ConsumerState<CreatePostSheet> {
  static const int _maxTitleLength = 80;
  static const int _maxDescriptionLength = 400;

  static const List<({String label, String asset})> _samplePhotos = [
    (label: 'Harvest', asset: AppAssets.gardenVegetables),
    (label: 'Flowers', asset: AppAssets.gardenFlowers),
    (label: 'Planting', asset: AppAssets.gardenPlanting),
    (label: 'Compost', asset: AppAssets.gardenComposting),
    (label: 'Watering', asset: AppAssets.gardenWatering),
    (label: 'Community', asset: AppAssets.communityActivity),
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  CommunityPostType _type = CommunityPostType.post;
  PickedImageData? _pickedDeviceImage;
  String? _selectedSampleAsset;
  bool _isPickingImage = false;
  String? _imageError;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  bool get _hasAnyImage =>
      _pickedDeviceImage != null || _selectedSampleAsset != null;

  bool get _hasUnsavedChanges =>
      _titleController.text.trim().isNotEmpty ||
      _descriptionController.text.trim().isNotEmpty ||
      _hasAnyImage;

  Future<void> _pickImage({required bool fromCamera}) async {
    if (_isPickingImage) return;
    setState(() {
      _isPickingImage = true;
      _imageError = null;
    });

    try {
      final picker = ref.read(imagePickerServiceProvider);
      final result = fromCamera
          ? await picker.pickFromCamera()
          : await picker.pickFromGallery();

      if (!mounted) return;
      if (result != null) {
        setState(() {
          _pickedDeviceImage = result;
          _selectedSampleAsset = null;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _imageError =
            'Could not access your ${fromCamera ? 'camera' : 'photo library'}. Please check permissions or choose a sample garden photo.';
      });
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  void _removeImage() {
    setState(() {
      _pickedDeviceImage = null;
      _selectedSampleAsset = null;
      _imageError = null;
    });
  }

  Future<void> _handleCancel() async {
    if (!_hasUnsavedChanges) {
      Navigator.of(context).pop(false);
      return;
    }

    final shouldDiscard = await EcoFeedback.confirm(
      context,
      title: 'Discard draft?',
      message: 'Your title, description, and selected photo will be cleared.',
      confirmLabel: 'Discard',
      cancelLabel: 'Keep editing',
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (shouldDiscard && mounted) {
      Navigator.of(context).pop(false);
    }
  }

  void _publish() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    ref.read(communityFeedProvider.notifier).createPost(
          type: _type,
          title: _titleController.text.trim(),
          body: _descriptionController.text.trim(),
          imageBytes: _pickedDeviceImage?.bytes,
          imageName: _pickedDeviceImage?.name,
          imageAsset: _selectedSampleAsset,
        );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg + bottomInset,
        ),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Create Post', style: textTheme.headlineSmall),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: _handleCancel,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Text(
                'Share a gardening update, announcement, or growing experience.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),

              // Post type selector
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

              // Validated Title field
              TextFormField(
                controller: _titleController,
                maxLength: _maxTitleLength,
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    Validators.minLength(value, 4, label: 'Title'),
                decoration: const InputDecoration(
                  labelText: 'Title *',
                  hintText: 'e.g. First harvest from my balcony beds',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),

              // Validated Description field
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                minLines: 3,
                maxLength: _maxDescriptionLength,
                validator: (value) =>
                    Validators.minLength(value, 12, label: 'Description'),
                decoration: const InputDecoration(
                  labelText: 'Description *',
                  hintText: 'Tell neighbors what you planted, learned, or harvested...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Device image picker section
              Text('Gardening Photograph', style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isPickingImage
                          ? null
                          : () => _pickImage(fromCamera: false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const Text('From Gallery'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isPickingImage
                          ? null
                          : () => _pickImage(fromCamera: true),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                      icon: const Icon(Icons.camera_alt_outlined, size: 18),
                      label: const Text('Camera'),
                    ),
                  ),
                ],
              ),
              if (_isPickingImage) ...[
                const SizedBox(height: AppSpacing.xs),
                const EcoLoadingView(
                  label: 'Loading selected photo...',
                  compact: true,
                ),
              ],
              if (_imageError != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _imageError!,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ],

              // Image Preview Card
              if (_hasAnyImage) ...[
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _pickedDeviceImage != null
                                ? Image.memory(
                                    _pickedDeviceImage!.bytes,
                                    fit: BoxFit.cover,
                                    semanticLabel: 'Selected post photo preview',
                                  )
                                : EcoImage(
                                    source: _selectedSampleAsset!,
                                    semanticLabel: 'Selected sample photo preview',
                                  ),
                            Positioned(
                              top: AppSpacing.xs,
                              right: AppSpacing.xs,
                              child: Material(
                                color: AppColors.primaryDark.withValues(
                                  alpha: 0.78,
                                ),
                                shape: const CircleBorder(),
                                clipBehavior: Clip.antiAlias,
                                child: IconButton(
                                  tooltip: 'Remove photo',
                                  constraints: const BoxConstraints(
                                    minWidth: 36,
                                    minHeight: 36,
                                  ),
                                  padding: EdgeInsets.zero,
                                  onPressed: _removeImage,
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: AppSpacing.xs,
                              bottom: AppSpacing.xs,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xs + 2,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryDark.withValues(
                                    alpha: 0.78,
                                  ),
                                  borderRadius: AppSpacing.borderRadiusPill,
                                ),
                                child: Text(
                                  _pickedDeviceImage != null
                                      ? _pickedDeviceImage!.name
                                      : 'Sample garden photo',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                const SizedBox(height: AppSpacing.xs),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: eco.creamSurface,
                    borderRadius: AppSpacing.borderRadiusMd,
                    border: Border.all(color: eco.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.image_outlined,
                        size: 20,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          'No photo selected yet — choose one from your device or pick a sample below.',
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.sm),
              Text('Or pick a sample garden photo', style: textTheme.bodySmall),
              const SizedBox(height: AppSpacing.xs),
              SizedBox(
                height: 68,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _samplePhotos.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.xs),
                  itemBuilder: (context, index) {
                    final photo = _samplePhotos[index];
                    final selected =
                        _pickedDeviceImage == null &&
                        _selectedSampleAsset == photo.asset;
                    return GestureDetector(
                      onTap: () => setState(() {
                        _pickedDeviceImage = null;
                        _selectedSampleAsset = photo.asset;
                        _imageError = null;
                      }),
                      child: Container(
                        width: 88,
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
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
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

              // Cancel & Publish action row
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _handleCancel,
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _publish,
                      icon: const Icon(Icons.publish_rounded),
                      label: const Text('Publish Post'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
