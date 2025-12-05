import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
// Removemos o import do phosphor para evitar conflito de versão
// import 'package:phosphor_flutter/phosphor_flutter.dart'; 
import '../services/groq_service.dart';
import '../utils/audio_manager.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _textController = TextEditingController();
  final GroqService _groqService = GroqService();
  final AudioManager _audioManager = AudioManager();
  
  String _aiResponse = "";
  bool _isLoading = false;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _initAudio();
  }

  void _initAudio() async {
    // Chamando o método init que agora existe no audio_manager.dart
    await _audioManager.init();
  }

  void _submitProblem() async {
    if (_textController.text.trim().isEmpty) return;
    
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _aiResponse = ""; 
    });

    String result = await _groqService.getDiagnostic(_textController.text);

    setState(() {
      _isLoading = false;
      _aiResponse = result;
    });
  }

  void _toggleMic() {
    if (_isListening) {
      // Chamando stop() corretamente
      _audioManager.stop();
      setState(() => _isListening = false);
    } else {
      setState(() {
        _isListening = true;
        _textController.clear();
      });
      
      // Chamando listen() corretamente
      _audioManager.listen((text) {
        setState(() {
          _textController.text = text;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Row(
          children: [
            // Usando ícone nativo do Flutter (sem erros)
            Icon(Icons.handyman_rounded, color: Colors.blueAccent), 
            SizedBox(width: 10),
            Text(
              "TECNIMIND PRO",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline), // Ícone nativo
            onPressed: () {
              setState(() {
                _textController.clear();
                _aiResponse = "";
              });
            },
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.blueAccent))
                : _aiResponse.isEmpty
                    ? _buildEmptyState()
                    : _buildResponseArea(),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Ícone nativo
          Icon(Icons.smart_toy_outlined, size: 80, color: Colors.grey[800]), 
          const SizedBox(height: 20),
          Text(
            "Pronto para o diagnóstico.",
            style: TextStyle(color: Colors.grey[600], fontSize: 18),
          ),
          Text(
            "Descreva o defeito ou use o microfone.",
            style: TextStyle(color: Colors.grey[700], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildResponseArea() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
      ),
      child: Markdown(
        data: _aiResponse,
        selectable: true,
        styleSheet: MarkdownStyleSheet(
          p: const TextStyle(color: Colors.white, fontSize: 16),
          h1: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold),
          h2: const TextStyle(color: Colors.lightBlueAccent, fontWeight: FontWeight.bold),
          h3: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
          strong: const TextStyle(color: Colors.yellowAccent),
          listBullet: const TextStyle(color: Colors.blueAccent),
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _textController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Ex: Ar condicionado erro E4...",
                    hintStyle: TextStyle(color: Colors.grey[600]),
                    filled: true,
                    fillColor: const Color(0xFF2C2C2C),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _toggleMic,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _isListening ? Colors.red : Colors.blueGrey[800],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    // Lógica nativa simples
                    _isListening ? Icons.mic_off : Icons.mic,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submitProblem,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text(
                "ANALISAR DEFEITO",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}