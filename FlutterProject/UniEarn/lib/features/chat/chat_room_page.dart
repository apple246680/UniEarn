import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../data/mock/mock_users.dart';
import '../../models/message.dart';
import '../../models/task.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chats_provider.dart';
import '../../providers/tasks_provider.dart';
import '../../services/image_store.dart';
import '../../services/ue_image_picker.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/ue_top_nav.dart';

final _fourDigitRegex = RegExp(r'\d{4}');

class ChatRoomPage extends ConsumerStatefulWidget {
  final String taskId;
  const ChatRoomPage({super.key, required this.taskId});

  @override
  ConsumerState<ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends ConsumerState<ChatRoomPage> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _codeWarning = false;

  @override
  void initState() {
    super.initState();
    _input.addListener(_onInputChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(chatsProvider.notifier).markTaskRead(widget.taskId);
      _jumpToBottom();
    });
  }

  @override
  void dispose() {
    _input.removeListener(_onInputChanged);
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onInputChanged() {
    final hit = _fourDigitRegex.hasMatch(_input.text);
    if (hit != _codeWarning) {
      setState(() => _codeWarning = hit);
    }
  }

  void _jumpToBottom() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      _scroll.position.maxScrollExtent + 200,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider);
    final messages = ref.watch(messagesForTaskProvider(widget.taskId));
    final task = ref.watch(taskByIdProvider(widget.taskId));

    String otherId;
    if (task != null) {
      otherId = task.publisherId == me.id
          ? (task.hunterId ?? '')
          : task.publisherId;
    } else {
      otherId = messages
          .map((m) => m.senderId == me.id ? m.receiverId : m.senderId)
          .firstWhere((id) => id != me.id, orElse: () => '');
    }
    final other = otherId.isEmpty ? null : MockUsers.byId(otherId);
    final ended = task != null &&
        (task.status == TaskStatus.completed ||
            task.status == TaskStatus.cancelled);

    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToBottom());

    return Scaffold(
      appBar: UeTopNav(
        showLogo: false,
        showBack: true,
        title: other?.displayName ?? '聊天',
        showBell: false,
        showWallet: false,
      ),
      body: Column(
        children: [
          if (task != null)
            _TaskStrip(
              title: task.title,
              onTap: () => context.push('/tasks/${task.id}'),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(Sp.s4),
              itemCount: messages.length + (ended ? 1 : 0),
              itemBuilder: (ctx, i) {
                if (ended && i == messages.length) {
                  return const _SystemLine(text: '任務已結束');
                }
                final m = messages[i];
                final isMine = m.senderId == me.id;
                final showDate = i == 0 ||
                    !_sameDay(messages[i - 1].createdAt, m.createdAt);
                return Column(
                  crossAxisAlignment: isMine
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    if (showDate)
                      _SystemLine(
                        text: DateFormat('yyyy/MM/dd HH:mm:ss')
                            .format(m.createdAt),
                      ),
                    GestureDetector(
                      onLongPress: () => _openReportSheet(m),
                      child: _Bubble(message: m, isMine: isMine),
                    ),
                  ],
                );
              },
            ),
          ),
          if (ended)
            Container(
              padding: const EdgeInsets.all(Sp.s4),
              color: AppColors.neutral100,
              child: const Text(
                '任務已結束,無法再傳送訊息',
                textAlign: TextAlign.center,
              ),
            )
          else ...[
            if (_codeWarning) const _CodeWarningBar(),
            _Composer(
              controller: _input,
              onSendText: () {
                final text = _input.text.trim();
                if (text.isEmpty || otherId.isEmpty) return;
                ref.read(chatsProvider.notifier).sendText(
                      taskId: widget.taskId,
                      senderId: me.id,
                      receiverId: otherId,
                      text: text,
                    );
                _input.clear();
                _jumpToBottom();
              },
              onSendImage: () async {
                if (otherId.isEmpty) return;
                final bytes = await UeImagePicker.showPickerSheet(
                  context,
                  maxWidth: 1200,
                  quality: 80,
                );
                if (bytes == null || !mounted) return;
                ref.read(chatsProvider.notifier).sendImage(
                      taskId: widget.taskId,
                      senderId: me.id,
                      receiverId: otherId,
                      bytes: bytes,
                    );
                _jumpToBottom();
              },
            ),
          ],
        ],
      ),
    );
  }

  void _openReportSheet(Message m) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.flag_outlined, color: AppColors.error),
              title: const Text('檢舉訊息',
                  style: TextStyle(color: AppColors.error)),
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('已檢舉,我們將儘快處理')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_outlined),
              title: const Text('複製內容'),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _TaskStrip extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  const _TaskStrip({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(Sp.s3),
        color: AppColors.accent200,
        child: Row(
          children: [
            const Icon(Icons.assignment_outlined,
                size: 18, color: AppColors.primary700),
            const SizedBox(width: Sp.s2),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.primary900),
              ),
            ),
            const Icon(Icons.chevron_right,
                size: 18, color: AppColors.primary700),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final Message message;
  final bool isMine;
  const _Bubble({required this.message, required this.isMine});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bg = isMine ? AppColors.primary700 : AppColors.neutral100;
    final fg = isMine ? AppColors.white : AppColors.textPrimary;
    final isImage = message.type == MessageType.image;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Align(
        alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.72,
          ),
          child: Container(
            padding: isImage
                ? const EdgeInsets.all(Sp.s1)
                : const EdgeInsets.symmetric(
                    horizontal: Sp.s3,
                    vertical: Sp.s2,
                  ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: Rad.br16,
            ),
            child: isImage
                ? _ImageBubble(
                    imageUrl: message.imageUrl,
                    isMine: isMine,
                    fg: fg,
                  )
                : Text(
                    message.content,
                    style: textTheme.bodyMedium?.copyWith(color: fg),
                  ),
          ),
        ),
      ),
    );
  }
}

class _ImageBubble extends StatelessWidget {
  final String? imageUrl;
  final bool isMine;
  final Color fg;
  const _ImageBubble({
    required this.imageUrl,
    required this.isMine,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    final bytes = imageUrl == null ? null : ImageStore.get(imageUrl!);
    if (bytes == null) {
      return Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: isMine ? AppColors.primary600 : AppColors.neutral300,
          borderRadius: Rad.br12,
        ),
        alignment: Alignment.center,
        child: Icon(Icons.image_outlined, color: fg, size: 40),
      );
    }
    return InkWell(
      borderRadius: Rad.br12,
      onTap: () => _showFullscreen(context, bytes),
      child: ClipRRect(
        borderRadius: Rad.br12,
        child: Image.memory(
          bytes,
          width: 200,
          height: 200,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  void _showFullscreen(BuildContext context, Uint8List bytes) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black.withValues(alpha: 0.9),
        pageBuilder: (_, _, _) => Scaffold(
          backgroundColor: Colors.transparent,
          body: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4,
                child: Image.memory(bytes, fit: BoxFit.contain),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SystemLine extends StatelessWidget {
  final String text;
  const _SystemLine({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Sp.s3),
      child: Center(
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted,
              ),
        ),
      ),
    );
  }
}

class _CodeWarningBar extends StatelessWidget {
  const _CodeWarningBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Sp.s3,
        vertical: Sp.s2,
      ),
      color: AppColors.warning.withValues(alpha: 0.18),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded,
              size: 18, color: AppColors.warning),
          const SizedBox(width: Sp.s2),
          Expanded(
            child: Text(
              '偵測到疑似暗號,請勿於聊天中傳送,請口頭告知對方',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.neutral900),
            ),
          ),
        ],
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSendText;
  final VoidCallback onSendImage;
  const _Composer({
    required this.controller,
    required this.onSendText,
    required this.onSendImage,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(Sp.s2),
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border(top: BorderSide(color: cs.outline)),
        ),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.image_outlined),
              color: AppColors.textMuted,
              onPressed: onSendImage,
            ),
            Expanded(
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSendText(),
                minLines: 1,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: '輸入訊息',
                  border: InputBorder.none,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.send, color: AppColors.primary700),
              onPressed: onSendText,
            ),
          ],
        ),
      ),
    );
  }
}
