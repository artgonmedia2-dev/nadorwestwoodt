import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:nador_mobile/domain/entities/cart_item_entity.dart';

class AiQuoteService {
  final Dio _dio;
  
  // Provide the key via --dart-define=GEMINI_API_KEY=your_key
  static const String _geminiApiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
  static const String _geminiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent';

  AiQuoteService(this._dio);

  /// Generates a professional quote request message.
  /// Uses Gemini AI if an API key is provided, otherwise falls back to a premium local template.
  Future<String> generateProfessionalQuote(List<CartItemEntity> items, Map<String, Map<String, String?>> configs, {String? userName}) async {
    if (items.isEmpty) return '';

    if (_geminiApiKey.isNotEmpty) {
      try {
        return await _generateWithGemini(items, configs, userName);
      } catch (e) {
        if (kDebugMode) debugPrint('⚠️ AI Generation failed, falling back to local template: $e');
        return _generateLocalTemplate(items, configs, userName);
      }
    } else {
      return _generateLocalTemplate(items, configs, userName);
    }
  }

  Future<String> _generateWithGemini(List<CartItemEntity> items, Map<String, Map<String, String?>> configs, String? userName) async {
    final prompt = _buildPrompt(items, configs, userName);
    
    final response = await _dio.post(
      '$_geminiUrl?key=$_geminiApiKey',
      data: {
        'contents': [
          {
            'parts': [{'text': prompt}]
          }
        ],
        'generationConfig': {
          'temperature': 0.4,
          'maxOutputTokens': 250,
        }
      },
      options: Options(headers: {'Content-Type': 'application/json'}),
    );

    if (response.statusCode == 200 && response.data != null) {
      final Map<String, dynamic> data = Map<String, dynamic>.from(response.data as Map);
      final candidates = data['candidates'] as List?;
      if (candidates != null && candidates.isNotEmpty) {
        final firstCandidate = candidates[0] as Map<String, dynamic>?;
        final content = firstCandidate?['content'] as Map<String, dynamic>?;
        final parts = content?['parts'] as List?;
        if (parts != null && parts.isNotEmpty) {
          final firstPart = parts[0] as Map<String, dynamic>?;
          final text = firstPart?['text'] as String?;
          if (text != null && text.isNotEmpty) {
            return text.trim();
          }
        }
      }
    }
    throw Exception('Invalid response from Gemini');
  }

  String _buildPrompt(List<CartItemEntity> items, Map<String, Map<String, String?>> configs, String? userName) {
    final buffer = StringBuffer();
    buffer.writeln('Tu es un assistant virtuel pour \'Nador Westwood\', une entreprise spécialisée dans les portes et panneaux en bois haut de gamme (Quiet Luxury).');
    buffer.writeln('Rédige un message très courtois, professionnel et concis (maximum 4 phrases) de la part du client adressé à l\'équipe commerciale pour demander un devis.');
    if (userName != null && userName.isNotEmpty) {
      buffer.writeln('Le nom du client est : $userName.');
    }
    buffer.writeln('\nVoici les articles dans le panier du client :');
    for (var item in items) {
      final cfg = configs[item.id] ?? {};
      buffer.write('- ${item.quantity}x ${item.product.name}');
      final details = cfg.entries.where((e) => e.value != null).map((e) => '${e.key}: ${e.value}').join(', ');
      if (details.isNotEmpty) {
        buffer.write(' ($details)');
      }
      buffer.writeln();
    }
    buffer.writeln('\nLe message ne doit pas contenir de salutations variables génériques comme [Votre nom]. Il doit être prêt à être envoyé directement.');
    return buffer.toString();
  }

  String _generateLocalTemplate(List<CartItemEntity> items, Map<String, Map<String, String?>> configs, String? userName) {
    final buffer = StringBuffer();
    buffer.write('Bonjour l\'équipe Nador Westwood,\n\n');
    buffer.write('Je souhaiterais obtenir un devis personnalisé pour les articles suivants :\n\n');
    
    for (var item in items) {
      final cfg = configs[item.id] ?? {};
      buffer.write('• ${item.quantity}x ${item.product.name}');
      final details = cfg.entries.where((e) => e.value != null).map((e) => e.value).join(' - ');
      if (details.isNotEmpty) {
        buffer.write(' ($details)');
      }
      buffer.writeln();
    }
    
    buffer.write('\nMerci de me faire un retour concernant la disponibilité et la tarification.\n');
    buffer.write('Cordialement,');
    if (userName != null && userName.isNotEmpty) {
      buffer.write('\n$userName');
    }
    
    return buffer.toString();
  }
}
