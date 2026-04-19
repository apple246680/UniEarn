import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../services/image_store.dart';
import '../../services/ue_image_picker.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/ue_avatar.dart';
import '../../widgets/ue_text_field.dart';
import '../../widgets/ue_top_nav.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  late final TextEditingController _displayName;
  late final TextEditingController _realName;
  late final TextEditingController _department;
  late final TextEditingController _bio;
  Grade? _grade;
  Gender? _gender;

  @override
  void initState() {
    super.initState();
    final me = ref.read(currentUserProvider);
    _displayName = TextEditingController(text: me.displayName);
    _realName = TextEditingController(text: me.realName ?? '');
    _department = TextEditingController(text: me.department ?? '');
    _bio = TextEditingController(text: me.bio ?? '');
    _grade = me.grade;
    _gender = me.gender;
  }

  @override
  void dispose() {
    _displayName.dispose();
    _realName.dispose();
    _department.dispose();
    _bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: const UeTopNav(
        showLogo: false,
        showBack: true,
        title: '編輯個人資訊',
        showBell: false,
        showWallet: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(Sp.s4),
        children: [
          Center(
            child: InkWell(
              borderRadius: BorderRadius.circular(40),
              onTap: () => _openAvatarSheet(context),
              child: Stack(
                children: [
                  UeAvatar(
                    url: me.avatarUrl,
                    fallbackText: me.displayName,
                    radius: 40,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.primary700,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt_outlined,
                        color: AppColors.white,
                        size: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Sp.s6),
          UeTextField(label: '暱稱', controller: _displayName, maxLength: 12),
          const SizedBox(height: Sp.s4),
          UeTextField(label: '真實姓名 (選填)', controller: _realName),
          const SizedBox(height: Sp.s4),
          _ReadOnlyRow(label: '用戶名', value: '@${me.username}', locked: true),
          const SizedBox(height: Sp.s4),
          _ReadOnlyRow(label: '手機號碼', value: _mask(me.phone), locked: true),
          const SizedBox(height: Sp.s4),
          _ReadOnlyRow(label: '學校信箱', value: _mask(me.email), locked: true),
          const SizedBox(height: Sp.s4),
          _ReadOnlyRow(label: '學校', value: me.university),
          const SizedBox(height: Sp.s4),
          UeTextField(label: '系所 (選填)', controller: _department),
          const SizedBox(height: Sp.s4),
          _DropdownRow<Grade>(
            label: '年級 (選填)',
            value: _grade,
            items: Grade.values,
            display: (g) => g.label,
            onChanged: (g) => setState(() => _grade = g),
          ),
          const SizedBox(height: Sp.s4),
          _DropdownRow<Gender>(
            label: '性別 (選填)',
            value: _gender,
            items: Gender.values,
            display: (g) => g.label,
            onChanged: (g) => setState(() => _gender = g),
          ),
          const SizedBox(height: Sp.s4),
          UeTextField(
            label: '自我介紹 (選填)',
            controller: _bio,
            maxLines: 3,
            maxLength: 100,
          ),
          const SizedBox(height: Sp.s8),
          PrimaryButton(
            label: '儲存變更',
            icon: Icons.save_outlined,
            onPressed: _save,
          ),
        ],
      ),
    );
  }

  void _save() {
    final me = ref.read(currentUserProvider);
    final updated = me.copyWith(
      displayName: _displayName.text.trim(),
      realName: _realName.text.trim().isEmpty ? null : _realName.text.trim(),
      department:
          _department.text.trim().isEmpty ? null : _department.text.trim(),
      grade: _grade,
      gender: _gender,
      bio: _bio.text.trim().isEmpty ? null : _bio.text.trim(),
    );
    ref.read(authProvider.notifier).updateProfile(updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已儲存')),
    );
    context.pop();
  }

  String _mask(String s) {
    if (s.length <= 4) return s;
    return '${s.substring(0, 3)}***${s.substring(s.length - 3)}';
  }

  Future<void> _openAvatarSheet(BuildContext context) async {
    final me = ref.read(currentUserProvider);
    final bytes = await UeImagePicker.showPickerSheet(
      context,
      maxWidth: 512,
      quality: 85,
      allowRemove: me.avatarUrl != null,
      onRemove: () {
        ref
            .read(authProvider.notifier)
            .updateProfile(me.copyWith(clearAvatarUrl: true));
      },
    );
    if (bytes == null || !mounted) return;
    final key = 'avatar_${me.id}';
    ImageStore.put(key, bytes);
    ref.read(authProvider.notifier).updateProfile(
          me.copyWith(avatarUrl: ImageStore.urlFor(key)),
        );
    setState(() {});
  }
}

class _ReadOnlyRow extends StatelessWidget {
  final String label;
  final String value;
  final bool locked;
  const _ReadOnlyRow({
    required this.label,
    required this.value,
    this.locked = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.labelLarge),
        const SizedBox(height: Sp.s2),
        Container(
          padding: const EdgeInsets.all(Sp.s3),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: Rad.br12,
            border: Border.all(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(value,
                    style: textTheme.bodyMedium
                        ?.copyWith(color: AppColors.textMuted)),
              ),
              if (locked)
                const Icon(Icons.lock_outline,
                    size: 16, color: AppColors.textMuted),
            ],
          ),
        ),
      ],
    );
  }
}

class _DropdownRow<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<T> items;
  final String Function(T) display;
  final ValueChanged<T?> onChanged;
  const _DropdownRow({
    required this.label,
    required this.value,
    required this.items,
    required this.display,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: Sp.s2),
        DropdownButtonFormField<T>(
          initialValue: value,
          items: [
            for (final it in items)
              DropdownMenuItem<T>(value: it, child: Text(display(it))),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
}
