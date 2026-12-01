import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  final messages = <(bool, String)>[
    (false, 'Hey! What would your ideal flat feel like?'),
    (true, 'Calm, respectful, and low on surprise dishes 😄'),
    (false, 'Sounds good. Are you cool with friends visiting sometimes?'),
  ];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: const BoxDecoration(
            color: AppColors.white,
            border: Border(
              bottom: BorderSide(color: AppColors.black, width: 3),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.orange,
                  border: Border.all(color: AppColors.black, width: 3),
                ),
                child: const Text(
                  'A',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ARJUN',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                    Text('Active recently', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _showMeetup(context),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.black,
                  backgroundColor: AppColors.yellow,
                  shape: const RoundedRectangleBorder(
                    side: BorderSide(color: AppColors.black, width: 3),
                    borderRadius: BorderRadius.zero,
                  ),
                ),
                child: const Text('MEET'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            reverse: true,
            padding: const EdgeInsets.all(14),
            children: [
              for (final message in messages.reversed)
                Align(
                  alignment: message.$1
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 280),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: message.$1 ? AppColors.green : AppColors.white,
                      border: Border.all(color: AppColors.black, width: 3),
                    ),
                    child: Text(message.$2),
                  ),
                ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
          decoration: const BoxDecoration(
            color: AppColors.paper,
            border: Border(top: BorderSide(color: AppColors.black, width: 3)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    hintText: 'Say something...',
                    filled: true,
                    fillColor: AppColors.white,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.zero,
                      borderSide: BorderSide(color: AppColors.black, width: 3),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.zero,
                      borderSide: BorderSide(color: AppColors.black, width: 3),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.yellow,
                  border: Border.all(color: AppColors.black, width: 3),
                ),
                child: IconButton(
                  tooltip: 'Send',
                  onPressed: _send,
                  icon: const Icon(Icons.send),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _send() {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      messages.add((true, text));
      controller.clear();
    });
  }

  void _showMeetup(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: AppColors.black, width: 4),
        borderRadius: BorderRadius.zero,
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'PLAN A MEETUP',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            const Text('Pick a public place for your first conversation.'),
            const SizedBox(height: 14),
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _MeetupChip('COFFEE'),
                _MeetupChip('LUNCH'),
                _MeetupChip('PUBLIC WALK'),
                _MeetupChip('VIEW A FLAT'),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: AppColors.black,
                  minimumSize: const Size.fromHeight(48),
                  shape: const RoundedRectangleBorder(
                    side: BorderSide(color: AppColors.black, width: 3),
                    borderRadius: BorderRadius.zero,
                  ),
                ),
                child: const Text(
                  'PROPOSE MEETUP',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MeetupChip extends StatelessWidget {
  const _MeetupChip(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.black, width: 2),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
    );
  }
}
