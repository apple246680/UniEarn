import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/ue_text_field.dart';
import '../../widgets/ue_top_nav.dart';

const _faqs = <_Faq>[
  _Faq(
    question: '如何發布任務?',
    answer:
        '點首頁右下角的 + 浮動按鈕,填寫任務標題、分類、地點、懸賞金 (最低 10 UC) 後送出;系統會自動從你的 UC 餘額扣款至託管帳戶。',
  ),
  _Faq(
    question: '暗號驗證失敗怎麼辦?',
    answer:
        '暗號每天僅能嘗試 5 次,達到上限後會鎖定。請先確認發單者有親口告知你最新 4 碼,若仍無法解鎖,可透過本頁下方表單聯絡客服協助。',
  ),
  _Faq(
    question: '款項為什麼沒收到?',
    answer:
        '接單任務款項會在獵人輸入正確暗號後立即撥款到錢包。若系統顯示已撥款但餘額未更新,請重開 App,或透過本頁聯絡客服 並附上任務 ID。',
  ),
  _Faq(
    question: '任務取消規則?',
    answer:
        '無人接單時可隨時取消,UC 全額退回。已有人接單時需雙方同意,發單者的信用分可能受影響。獵人接單後無故棄單,也會扣信用分。',
  ),
];

const _subjects = <String>[
  '任務問題',
  '帳款問題',
  '帳號問題',
  '其他',
];

class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final _description = TextEditingController();
  String? _subject;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      _subject != null && _description.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: const UeTopNav(
        showLogo: false,
        showBack: true,
        title: '聯絡客服',
        showBell: false,
        showWallet: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(Sp.s4),
        children: [
          Text('常見問題', style: textTheme.titleMedium),
          const SizedBox(height: Sp.s3),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: Rad.br12,
              border: Border.all(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            child: Column(
              children: [
                for (int i = 0; i < _faqs.length; i++) ...[
                  _FaqTile(faq: _faqs[i]),
                  if (i < _faqs.length - 1)
                    Divider(
                      height: 1,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: Sp.s6),
          Text('聯絡客服', style: textTheme.titleMedium),
          const SizedBox(height: Sp.s1),
          Text(
            '送出後將於 24 小時內回覆至你的學校信箱',
            style:
                textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: Sp.s3),
          Text('主題', style: textTheme.labelLarge),
          const SizedBox(height: Sp.s2),
          DropdownButtonFormField<String>(
            initialValue: _subject,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.label_outline, size: 20),
              hintText: '選擇主題',
            ),
            items: [
              for (final s in _subjects)
                DropdownMenuItem(value: s, child: Text(s)),
            ],
            onChanged: (v) => setState(() => _subject = v),
          ),
          const SizedBox(height: Sp.s4),
          UeTextField(
            label: '描述',
            hint: '請詳述你遇到的問題,附上任務 ID 或時間有助處理',
            controller: _description,
            minLines: 4,
            maxLines: 8,
            maxLength: 300,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: Sp.s6),
          PrimaryButton(
            label: '送出客服請求',
            icon: Icons.send,
            onPressed: _canSubmit ? _submit : null,
          ),
          const SizedBox(height: Sp.s8),
        ],
      ),
    );
  }

  void _submit() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已送出客服請求,將於 24 小時內回覆')),
    );
    context.pop();
  }
}

class _Faq {
  final String question;
  final String answer;
  const _Faq({required this.question, required this.answer});
}

class _FaqTile extends StatelessWidget {
  final _Faq faq;
  const _FaqTile({required this.faq});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        title: Text(faq.question),
        iconColor: AppColors.primary700,
        collapsedIconColor: AppColors.textMuted,
        tilePadding: const EdgeInsets.symmetric(horizontal: Sp.s3),
        childrenPadding: const EdgeInsets.fromLTRB(
          Sp.s3,
          0,
          Sp.s3,
          Sp.s3,
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            faq.answer,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
