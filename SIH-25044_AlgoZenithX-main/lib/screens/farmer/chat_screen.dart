import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  final List<Map<String, dynamic>> _messages = [
    {"isUser": false, "text": "Hello! I am your Agri-Assistant. 🤖 Ask me about pest control, weather, or crop prices!"}
  ];

  bool _isTyping = false;

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;

    final userText = _controller.text;
    setState(() {
      _messages.add({"isUser": true, "text": userText});
      _isTyping = true;
    });
    _controller.clear();
    _scrollToBottom();

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _isTyping = false;
        _messages.add({"isUser": false, "text": _getMockAIResponse(userText)});
      });
      _scrollToBottom();
    });
  }

  String _getMockAIResponse(String input) {
    final lowerInput = input.toLowerCase();
    
    // Weather queries
    if (lowerInput.contains("weather") || lowerInput.contains("rain") || lowerInput.contains("monsoon") || lowerInput.contains("temperature")) {
      if (lowerInput.contains("when") || lowerInput.contains("time")) {
        return "Monsoon typically arrives in Odisha by mid-June. Check the Weather Map tool for detailed forecasts! 🌧️";
      }
      return "Forecast shows heavy rain in Khordha district tomorrow. 🌧️ Ensure proper drainage and avoid waterlogging!";
    }
    
    // Pest and disease queries
    if (lowerInput.contains("pest") || lowerInput.contains("bug") || lowerInput.contains("insect") || lowerInput.contains("disease")) {
      if (lowerInput.contains("stem borer") || lowerInput.contains("stem")) {
        return "For Stem Borers in rice: Apply Chlorantraniliprole 0.4% GR @ 8-10 kg/ha or use Neem Oil for organic control. Remove affected plants. 🐛";
      } else if (lowerInput.contains("aphid") || lowerInput.contains("sucking")) {
        return "For Aphids: Spray Imidacloprid 17.8 SL @ 150-200 ml/ha. Use neem-based products for organic farming. 🐜";
      } else if (lowerInput.contains("blight") || lowerInput.contains("fungal")) {
        return "For Late Blight in potato: Apply Mancozeb @ 2g/L as preventive spray. Ensure good drainage and avoid overhead irrigation. 🍄";
      }
      return "For pest control: Apply Neem Oil immediately for organic farming. For chemical control, consult the 'Quick Tools' section. Always follow label instructions! 🐛";
    }
    
    // Price and market queries
    if (lowerInput.contains("price") || lowerInput.contains("rate") || lowerInput.contains("mandi") || lowerInput.contains("market")) {
      if (lowerInput.contains("rice") || lowerInput.contains("paddy")) {
        return "Current Paddy rates: ₹2,100-2,150/Qt. Trend is stable. Check local mandi for exact prices. 💰";
      } else if (lowerInput.contains("wheat")) {
        return "Wheat rates: ₹2,200-2,250/Qt. Prices are stable. 💰";
      } else if (lowerInput.contains("potato")) {
        return "Potato rates: ₹1,200-1,500/Qt depending on quality. Check local markets. 💰";
      }
      return "Current Mandi rates vary by crop. Use the 'Mandi Prices' section in Quick Tools for detailed information. 💰";
    }
    
    // Fertilizer and NPK queries
    if (lowerInput.contains("fertilizer") || lowerInput.contains("npk") || lowerInput.contains("urea") || lowerInput.contains("dap") || lowerInput.contains("manure")) {
      if (lowerInput.contains("rice") || lowerInput.contains("paddy")) {
        return "For Rice: Apply 80:40:40 kg N:P:K per ha for HYV. Split N in 3-4 doses. Use DAP for P and MOP for K. 🌾";
      } else if (lowerInput.contains("wheat")) {
        return "For Wheat: Apply 100:50:50 kg N:P:K per ha. Half N at sowing, rest at CRI stage (21 days). 🌾";
      } else if (lowerInput.contains("potato")) {
        return "For Potato: Apply 120:60:100 kg N:P:K per ha. Half N at planting, rest at earthing up. 🥔";
      }
      return "NPK requirements vary by crop. Use the Yield Prediction tool to get crop-specific recommendations based on your soil! 🌱";
    }
    
    // Irrigation queries
    if (lowerInput.contains("water") || lowerInput.contains("irrigation") || lowerInput.contains("drought")) {
      return "Irrigation needs depend on crop stage and soil type. Rice needs 2-5 cm standing water during critical stages. Other crops need irrigation at flowering and grain filling. 💧";
    }
    
    // Sowing and planting queries
    if (lowerInput.contains("sow") || lowerInput.contains("plant") || lowerInput.contains("planting") || lowerInput.contains("when to")) {
      if (lowerInput.contains("rice") || lowerInput.contains("paddy")) {
        return "Rice (Kharif): Sow in June-July with onset of monsoon. Use certified HYV seeds like Swarna, Lalat, or Konark. 🌾";
      } else if (lowerInput.contains("wheat")) {
        return "Wheat: Sow in November (15-30 Nov) for best yield. Late sowing reduces yield significantly. 🌾";
      } else if (lowerInput.contains("potato")) {
        return "Potato: Plant in late October to November. Use certified seeds (15-20 q/ha). 🥔";
      }
      return "Sowing time varies by crop and season. Check the Yield Prediction tool for crop-specific recommendations! 🌱";
    }
    
    // General help
    if (lowerInput.contains("help") || lowerInput.contains("what can") || lowerInput.contains("how")) {
      return "I can help with:\n• Weather forecasts 🌧️\n• Pest and disease control 🐛\n• Crop prices 💰\n• Fertilizer recommendations 🌱\n• Sowing times 📅\n• Irrigation advice 💧\n\nAsk me anything about farming!";
    }
    
    // Greetings
    if (lowerInput.contains("hello") || lowerInput.contains("hi") || lowerInput.contains("namaste")) {
      return "Hello! I'm your Agri-Assistant. 🤖 I can help with weather, pests, prices, fertilizers, and more. What would you like to know?";
    }
    
    // Default response
    return "I understand you're asking about: ${input.substring(0, input.length > 50 ? 50 : input.length)}...\n\nI can help with:\n• Weather & rainfall 🌧️\n• Pest & disease control 🐛\n• Crop prices & markets 💰\n• Fertilizer & NPK 🌱\n• Sowing times 📅\n\nTry asking: 'What fertilizer for rice?' or 'When to sow wheat?'";
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Color(0xFFE8F5E9),
              child: Icon(FontAwesomeIcons.robot, color: Colors.green, size: 18),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Agri-Bot", style: GoogleFonts.poppins(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                const Text("Online", style: TextStyle(color: Colors.green, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return Align(
                  alignment: msg['isUser'] ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    decoration: BoxDecoration(
                      color: msg['isUser'] ? const Color(0xFF2E7D32) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [if (!msg['isUser']) const BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2))]
                    ),
                    child: Text(msg['text'], style: GoogleFonts.openSans(color: msg['isUser'] ? Colors.white : Colors.black87, fontSize: 15)),
                  ),
                );
              },
            ),
          ),
          if (_isTyping) const Padding(padding: EdgeInsets.all(20), child: Text("Agri-Bot is typing...", style: TextStyle(color: Colors.grey))),
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "Ask about your crop...",
                      filled: true,
                      fillColor: const Color(0xFFF4F7FE),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _sendMessage,
                  child: const CircleAvatar(radius: 24, backgroundColor: Color(0xFF2E7D32), child: Icon(Icons.send, color: Colors.white, size: 20)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}