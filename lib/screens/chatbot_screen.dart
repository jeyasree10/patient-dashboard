// lib/screens/chatbot_screen.dart
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/theme.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _isTyping = false;

  final List<ChatMessage> _messages = [
    ChatMessage(
      text: 'Hello! 👋 I\'m MedBot, your emergency medical assistant.\n\nI can help you with:\n• Hospital resource availability\n• Admission questions\n• General emergency doubts\n\nHow can I assist you today?',
      isUser: false,
      timestamp: DateTime.now(),
    ),
  ];

  final Map<String, String> _responses = {
    'icu': 'ICU beds are available at several nearby hospitals. Kokilaben Hospital has 12 ICU beds, Lilavati has 5, and Holy Spirit has 3 available right now. Would you like directions to any of these?',
    'oxygen': 'Oxygen is available at Kokilaben, Lilavati, Hinduja, Nanavati, and Holy Spirit hospitals. All nearest hospitals are fully stocked.',
    'bed': 'Current bed availability:\n• Kokilaben: 12 beds\n• Nanavati: 20 beds\n• Hinduja: 8 beds\n• Holy Spirit: 3 beds\n• Lilavati: 5 beds',
    'admission': 'To check your admission status, please go to the "Status" tab in the bottom navigation. You\'ll see all your submitted reports and their current status.',
    'emergency': 'For a life-threatening emergency, please call 112 immediately! For non-critical emergencies, use the Emergency Report Form in the app.',
    'appointment': 'To book an appointment, go to the Hospitals tab, select a hospital, and tap "Appointment". Your request goes to the admin for approval.',
    'discharge': 'Discharge is handled by hospital admin. Once discharged, a report will be generated and visible in your Profile section.',
    'report': 'Your medical reports are stored in your Profile section. After each hospital visit/discharge, a detailed report is generated.',
    'blood': 'Blood availability varies by hospital. I recommend calling the hospital directly or checking with their blood bank. Shall I give you the hospital numbers?',
    'fever': 'For high fever (above 103°F/39.4°C), please seek immediate medical attention. Submit an emergency report and visit a nearby hospital. Stay hydrated.',
    'chest pain': 'Chest pain can be serious! This could indicate a heart problem. Call 112 immediately or submit an emergency report. Do not ignore chest pain.',
    'breathing': 'Breathing difficulty is a medical emergency! Call 112 now. Sit upright, loosen tight clothing, and try to stay calm while help arrives.',
  };

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true, timestamp: DateTime.now()));
      _isTyping = true;
      _ctrl.clear();
    });
    _scroll();

    await Future.delayed(const Duration(milliseconds: 1200));
    final response = _getResponse(text.toLowerCase());

    if (mounted) {
      setState(() {
        _isTyping = false;
        _messages.add(ChatMessage(text: response, isUser: false, timestamp: DateTime.now()));
      });
      _scroll();
    }
  }

  String _getResponse(String input) {
    for (final key in _responses.keys) {
      if (input.contains(key)) return _responses[key]!;
    }
    return 'I understand you\'re asking about "$input". For specific medical advice, please consult a doctor. I can help with:\n• Hospital availability\n• Admission process\n• Emergency procedures\n\nType any of these topics to know more!';
  }

  void _scroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Topic chips
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                const Text('Quick:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(width: 8),
                for (final topic in ['ICU availability', 'Oxygen', 'Admission status', 'Nearest hospital', 'Emergency'])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(
                      label: Text(topic, style: const TextStyle(fontSize: 11)),
                      onPressed: () => _sendMessage(topic),
                      backgroundColor: Colors.red.shade50,
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Messages
        Expanded(
          child: ListView.builder(
            controller: _scrollCtrl,
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length + (_isTyping ? 1 : 0),
            itemBuilder: (ctx, i) {
              if (i == _messages.length) return _TypingIndicator();
              final msg = _messages[i];
              return _MessageBubble(message: msg);
            },
          ),
        ),

        // Input
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, -2))],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  decoration: InputDecoration(
                    hintText: 'Ask about hospitals, admission...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  onSubmitted: _sendMessage,
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: AppTheme.primaryRed,
                child: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white, size: 20),
                  onPressed: () => _sendMessage(_ctrl.text),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Row(
        mainAxisAlignment: message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!message.isUser)
            CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.primaryRed,
              child: const Text('🤖', style: TextStyle(fontSize: 14)),
            ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: message.isUser ? AppTheme.primaryRed : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(message.isUser ? 16 : 0),
                  bottomRight: Radius.circular(message.isUser ? 0 : 16),
                ),
                boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.15), blurRadius: 4)],
              ),
              child: Text(
                message.text,
                style: TextStyle(color: message.isUser ? Colors.white : Colors.black87, fontSize: 14),
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (message.isUser)
            const CircleAvatar(radius: 16, backgroundColor: Colors.grey, child: Icon(Icons.person, size: 18, color: Colors.white)),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16), bottomRight: Radius.circular(16)),
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.15), blurRadius: 4)],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.grey, shape: BoxShape.circle)),
          )),
        ),
      ),
    );
  }
}
