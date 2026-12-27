import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/services/image_picker_service.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/eco_state_views.dart';
import '../../../data/models/user_profile.dart';
import '../providers/profile_providers.dart';
import 'profile_avatar.dart';

/// Modal bottom sheet allowing users to edit personal details and pick,
/// replace, or remove their profile photograph from gallery or camera.
class EditProfileSheet extends ConsumerStatefulWidget {
  const EditProfileSheet({
    required this.profile,
    super.key,
  });

  final UserProfile profile;

  @override
  ConsumerState<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<EditProfileSheet> {
  static const List<String> _focusOptions = [
    'Organic Gardening',
    'Beginner Gardening',
    'Composting',
    'Indoor Plants',
    'Water Saving',
    'Community Events',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController = TextEditingController(
    text: widget.profile.name,
  );
  late final TextEditingController _bioController = TextEditingController(
    text: widget.profile.bio,
  );
  late final TextEditingController _locationController = TextEditingController(
    text: widget.profile.location,
  );
  late final TextEditingController _emailController = TextEditingController(
    text: widget.profile.email,
  );
  late final TextEditingController _phoneController = TextEditingController(
    text: widget.profile.phone,
  );

  late String _selectedFocus = _focusOptions.contains(widget.profile.favoriteFocus)
      ? widget.profile.favoriteFocus
      : _focusOptions.first;
  late Uint8List? _avatarBytes = widget.profile.avatarBytes;
  late String? _avatarName = widget.profile.avatarName;
  bool _isPicking = false;
  String? _photoError;

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto({required bool fromCamera}) async {
    if (_isPicking) return;
    setState(() {
      _isPicking = true;
      _photoError = null;
    });

    try {
      final picker = ref.read(imagePickerServiceProvider);
      final result = fromCamera
          ? await picker.pickFromCamera()
          : await picker.pickFromGallery();

      if (!mounted) return;
      if (result != null) {
        setState(() {
          _avatarBytes = result.bytes;
          _avatarName = result.name;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _photoError =
            'Could not access your ${fromCamera ? 'camera' : 'photo library'}. Please check permissions.';
      });
    } finally {
      if (mounted) {
        setState(() => _isPicking = false);
      }
    }
  }

  void _removePhoto() {
    setState(() {
      _avatarBytes = null;
      _avatarName = null;
      _photoError = null;
    });
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    ref.read(userProfileProvider.notifier).updateDetails(
          name: _nameController.text,
          bio: _bioController.text,
          location: _locationController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          favoriteFocus: _selectedFocus,
          avatarBytes: _avatarBytes,
          avatarName: _avatarName,
          clearAvatar: _avatarBytes == null,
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
                    child: Text('Edit Profile', style: textTheme.headlineSmall),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Avatar preview + Gallery / Camera / Remove controls
              Center(
                child: Column(
                  children: [
                    ProfileAvatar(
                      initials: widget.profile.initials,
                      imageBytes: _avatarBytes,
                      radius: 44,
                    ),
                    if (_avatarName != null) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        _avatarName!,
                        style: textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _isPicking
                              ? null
                              : () => _pickPhoto(fromCamera: false),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 40),
                          ),
                          icon: const Icon(
                            Icons.photo_library_outlined,
                            size: 18,
                          ),
                          label: const Text('Gallery'),
                        ),
                        OutlinedButton.icon(
                          onPressed: _isPicking
                              ? null
                              : () => _pickPhoto(fromCamera: true),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 40),
                          ),
                          icon: const Icon(Icons.camera_alt_outlined, size: 18),
                          label: const Text('Camera'),
                        ),
                        if (_avatarBytes != null)
                          TextButton.icon(
                            onPressed: _removePhoto,
                            style: TextButton.styleFrom(
                              foregroundColor: colorScheme.error,
                            ),
                            icon: const Icon(Icons.delete_outline, size: 18),
                            label: const Text('Remove'),
                          ),
                      ],
                    ),
                    if (_isPicking) ...[
                      const SizedBox(height: AppSpacing.xs),
                      const EcoLoadingView(
                        label: 'Loading profile photo...',
                        compact: true,
                      ),
                    ],
                    if (_photoError != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        _photoError!,
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    Validators.minLength(value, 2, label: 'Name'),
                decoration: const InputDecoration(
                  labelText: 'Full Name *',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              TextFormField(
                controller: _bioController,
                maxLines: 2,
                maxLength: 140,
                decoration: const InputDecoration(
                  labelText: 'Bio',
                  hintText: 'Tell neighbors what you love to grow...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),

              TextFormField(
                controller: _locationController,
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    Validators.requiredField(value, label: 'Neighborhood'),
                decoration: const InputDecoration(
                  labelText: 'Neighborhood / Location *',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: Validators.email,
                decoration: const InputDecoration(
                  labelText: 'Email *',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              Text('Growing Focus', style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final focus in _focusOptions)
                    ChoiceChip(
                      label: Text(focus),
                      selected: _selectedFocus == focus,
                      onSelected: (_) => setState(() => _selectedFocus = focus),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save_rounded),
                      label: const Text('Save Profile'),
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
