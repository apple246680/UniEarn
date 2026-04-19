import 'dart:typed_data';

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
import '../../widgets/step_indicator.dart';
import '../../widgets/ue_text_field.dart';

class RegisterStep4ProfilePage extends ConsumerStatefulWidget {
  const RegisterStep4ProfilePage({super.key});

  @override
  ConsumerState<RegisterStep4ProfilePage> createState() =>
      _RegisterStep4ProfilePageState();
}

class _RegisterStep4ProfilePageState
    extends ConsumerState<RegisterStep4ProfilePage> {
  static const List<String> _universities = [
    '國立臺灣大學',
    '國立政治大學',
    '國立清華大學',
    '國立交通大學',
    '國立成功大學',
    '國立師範大學',
    '國立中山大學',
    '國立中央大學',
    '國立中興大學',
    '臺北科技大學',
    '逢甲大學',
    '輔仁大學',
    '淡江大學',
    '東吳大學',
  ];

  String? _university;
  Grade? _grade;
  Uint8List? _studentIdBytes;
  final _department = TextEditingController();
  final _realName = TextEditingController();

  @override
  void dispose() {
    _department.dispose();
    _realName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('註冊'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Sp.s4),
          children: [
            const StepIndicator(currentStep: 4, totalSteps: 4),
            const SizedBox(height: Sp.s6),
            Text('告訴我們你是誰', style: textTheme.headlineMedium),
            const SizedBox(height: Sp.s2),
            Text('完成後將獲得 50 UC 體驗金', style: textTheme.bodySmall),
            const SizedBox(height: Sp.s6),
            Text('學校 (必填)', style: textTheme.labelLarge),
            const SizedBox(height: Sp.s2),
            DropdownButtonFormField<String>(
              initialValue: _university,
              hint: const Text('請選擇學校'),
              items: [
                for (final u in _universities)
                  DropdownMenuItem(value: u, child: Text(u)),
              ],
              onChanged: (v) => setState(() => _university = v),
            ),
            const SizedBox(height: Sp.s4),
            UeTextField(label: '系所 (選填)', controller: _department),
            const SizedBox(height: Sp.s4),
            Text('年級 (選填)', style: textTheme.labelLarge),
            const SizedBox(height: Sp.s2),
            DropdownButtonFormField<Grade>(
              initialValue: _grade,
              hint: const Text('請選擇年級'),
              items: [
                for (final g in Grade.values)
                  DropdownMenuItem(value: g, child: Text(g.label)),
              ],
              onChanged: (v) => setState(() => _grade = v),
            ),
            const SizedBox(height: Sp.s4),
            UeTextField(label: '真實姓名 (選填)', controller: _realName),
            const SizedBox(height: Sp.s6),
            Text('學生證 (必填)',
                style: textTheme.labelLarge),
            const SizedBox(height: Sp.s1),
            Text(
              '為保障社群安全,請上傳有效期內的學生證正面照',
              style: textTheme.bodySmall
                  ?.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: Sp.s2),
            _StudentIdPicker(
              bytes: _studentIdBytes,
              onPick: _pickStudentId,
              onClear: () => setState(() => _studentIdBytes = null),
            ),
            const SizedBox(height: Sp.s8),
            PrimaryButton(
              label: '送出審核',
              icon: Icons.send,
              onPressed: (_university != null && _studentIdBytes != null)
                  ? () => _finish(context)
                  : null,
            ),
            const SizedBox(height: Sp.s6),
            Center(
              child: Text(
                'Step 4 / 4',
                style: textTheme.labelSmall
                    ?.copyWith(color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickStudentId() async {
    final bytes = await UeImagePicker.showPickerSheet(
      context,
      maxWidth: 1600,
      quality: 80,
    );
    if (bytes == null || !mounted) return;
    setState(() => _studentIdBytes = bytes);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('學生證已選取 (${bytes.lengthInBytes ~/ 1024} KB)')),
    );
  }

  Future<void> _finish(BuildContext context) async {
    final bytes = _studentIdBytes;
    if (bytes == null) return;
    ref.read(authProvider.notifier).login();
    final me = ref.read(currentUserProvider);
    final key = 'studentId_${me.id}';
    ImageStore.put(key, bytes);
    ref
        .read(authProvider.notifier)
        .submitStudentId(url: ImageStore.urlFor(key));
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: Rad.br16),
        title: const Text('註冊送審'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.highlight,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.neutral900, width: 2),
              ),
              alignment: Alignment.center,
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('+50',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.neutral900,
                      )),
                  Text('UC',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.neutral900,
                      )),
                ],
              ),
            ),
            const SizedBox(height: Sp.s3),
            const Text('學生證已送出審核',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                )),
            const SizedBox(height: Sp.s2),
            const Text('通過後可開始使用,並自動入帳 50 UC 體驗金',
                textAlign: TextAlign.center),
          ],
        ),
        actions: [
          PrimaryButton(
            label: '我知道了',
            expanded: false,
            onPressed: () {
              Navigator.of(ctx).pop();
              context.go('/pending-review');
            },
          ),
        ],
      ),
    );
  }
}

class _StudentIdPicker extends StatelessWidget {
  final Uint8List? bytes;
  final VoidCallback onPick;
  final VoidCallback onClear;
  const _StudentIdPicker({
    required this.bytes,
    required this.onPick,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    if (bytes == null) {
      return InkWell(
        borderRadius: Rad.br16,
        onTap: onPick,
        child: Container(
          height: 160,
          decoration: BoxDecoration(
            color: AppColors.neutral100,
            borderRadius: Rad.br16,
            border: Border.all(
              color: AppColors.border,
              width: 1.5,
            ),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_a_photo_outlined,
                  size: 36, color: AppColors.primary700),
              const SizedBox(height: Sp.s2),
              Text('點擊上傳學生證正面照',
                  style:
                      textTheme.bodyMedium?.copyWith(color: AppColors.primary700)),
              Text('支援 jpg / png',
                  style: textTheme.bodySmall
                      ?.copyWith(color: AppColors.textMuted)),
            ],
          ),
        ),
      );
    }
    return Stack(
      children: [
        ClipRRect(
          borderRadius: Rad.br16,
          child: Image.memory(
            bytes!,
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: 6,
          right: 6,
          child: Material(
            color: AppColors.neutral900.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: onClear,
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(Icons.close, color: AppColors.white, size: 18),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Sp.s3,
              vertical: Sp.s2,
            ),
            decoration: BoxDecoration(
              color: AppColors.neutral900.withValues(alpha: 0.6),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle,
                    size: 16, color: AppColors.success),
                const SizedBox(width: 4),
                Text(
                  '已選取 · ${bytes!.lengthInBytes ~/ 1024} KB',
                  style: textTheme.bodySmall
                      ?.copyWith(color: AppColors.white),
                ),
                const Spacer(),
                InkWell(
                  onTap: onPick,
                  child: Text(
                    '更換',
                    style: textTheme.bodySmall
                        ?.copyWith(color: AppColors.accent300),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
