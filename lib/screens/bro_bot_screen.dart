import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../services/bro_bot.dart';
import '../state/app_state.dart';
import '../widgets/bro_bot_mark.dart';
import 'whatsapp_hub_screen.dart';

class BroBotScreen extends StatefulWidget {
  const BroBotScreen({super.key});

  @override
  State<BroBotScreen> createState() => _BroBotScreenState();
}

class _BroBotScreenState extends State<BroBotScreen> {
  final input = TextEditingController();
  final scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = context.read<AppState>();
      if (app.chat.isEmpty) {
        app.addBotMessage(BroBot.greeting(app.profile, app.trips));
      }
    });
  }

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? input.text).trim();
    if (text.isEmpty) return;
    final app = context.read<AppState>();
    input.clear();
    await app.addUserMessage(text);
    final reply = BroBot.reply(userText: text, profile: app.profile, trips: app.trips);
    await app.addChatMessage(reply);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (scroll.hasClients) {
      scroll.animateTo(scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final suggestions = app.chat.isEmpty
        ? const ['Budget tip', 'Open trips', 'Share on WhatsApp', 'Safety tips']
        : app.chat.last.fromBot
            ? app.chat.last.suggestions
            : const <String>[];

    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [
          BroBotMark(size: 28),
          SizedBox(width: 10),
          Text('BroBot AI'),
        ]),
        actions: [
          IconButton(
            tooltip: 'WhatsApp Sync',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WhatsAppHubScreen())),
            icon: const Icon(Icons.chat_outlined),
          ),
        ],
      ),
      body: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          color: Brand.ink,
          child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            BroBotMark(size: 36),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Synced to your trips, wishlist & open seats. Offline AI now — live LLM + WhatsApp Business when the API connects.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.35),
              ),
            ),
          ]),
        ),
        Expanded(
          child: ListView.builder(
            controller: scroll,
            padding: const EdgeInsets.all(16),
            itemCount: app.chat.length,
            itemBuilder: (_, i) {
              final m = app.chat[i];
              return Align(
                alignment: m.fromBot ? Alignment.centerLeft : Alignment.centerRight,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.82),
                  decoration: BoxDecoration(
                    color: m.fromBot ? Colors.white : Brand.coral,
                    borderRadius: BorderRadius.circular(18),
                    border: m.fromBot ? Border.all(color: Brand.border) : null,
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    if (m.fromBot) ...[
                      const BroBotMark(size: 22),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        m.text,
                        style: TextStyle(color: m.fromBot ? Brand.ink : Colors.white, height: 1.35),
                      ),
                    ),
                  ]),
                ),
              );
            },
          ),
        ),
        if (suggestions.isNotEmpty)
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final s in suggestions)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(label: Text(s), onPressed: () => _send(s)),
                  ),
              ],
            ),
          ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: input,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  decoration: const InputDecoration(hintText: 'Ask BroBot…'),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _send,
                style: FilledButton.styleFrom(minimumSize: const Size(52, 52), padding: EdgeInsets.zero),
                child: const Icon(Icons.send_rounded),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
