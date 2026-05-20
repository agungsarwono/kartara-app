import 'package:pocketbase/pocketbase.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/chat_message_model.dart';
import '../../domain/entities/chat_message.dart';

abstract class ChatRemoteDataSource {
  Future<List<ChatMessageModel>> getChatHistory(String userId, String sessionId);
  Future<ChatMessageModel> saveMessage(String userId, String sessionId, String content, MessageRole role);
  Stream<String> streamAiResponse(List<ChatMessage> history, String userMessage, String systemPrompt);
  Future<String> fetchSystemPromptData();
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final PocketBase pb;
  late final GenerativeModel _model;

  ChatRemoteDataSourceImpl(this.pb) {
    // Note: The API key should ideally come from backend or secure environment.
    _model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: const String.fromEnvironment('GEMINI_API_KEY', defaultValue: 'AIzaSyDHZVaFK6rca7LFK3h-yEINfioG9OEQHOE'),
    );
  }

  @override
  Future<List<ChatMessageModel>> getChatHistory(String userId, String sessionId) async {
    final result = await pb.collection('chat_messages').getList(
      filter: 'user = "$userId" && session_id = "$sessionId"',
    );
    return result.items.map((e) => ChatMessageModel.fromRecord(e)).toList();
  }

  @override
  Future<ChatMessageModel> saveMessage(String userId, String sessionId, String content, MessageRole role) async {
    final record = await pb.collection('chat_messages').create(body: {
      'user': userId,
      'session_id': sessionId,
      'content': content,
      'role': role == MessageRole.user ? 'user' : 'assistant',
      'is_read': true,
    });
    return ChatMessageModel.fromRecord(record);
  }

  @override
  Stream<String> streamAiResponse(List<ChatMessage> history, String userMessage, String systemPrompt) {
    final contents = history.map((msg) {
      return Content(
        msg.role == MessageRole.user ? 'user' : 'model',
        [TextPart(msg.content)],
      );
    }).toList();

    contents.add(Content.text(userMessage));

    // For gemini, system instructions can be set differently or added as first prompt.
    // In gemini-1.5-flash we can set system_instruction on GenerativeModel.
    final modelWithSystemInstruction = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: const String.fromEnvironment('GEMINI_API_KEY', defaultValue: 'AIzaSyDHZVaFK6rca7LFK3h-yEINfioG9OEQHOE'),
      systemInstruction: Content.system(systemPrompt),
    );

    return modelWithSystemInstruction.generateContentStream(contents).map((response) {
      return response.text ?? '';
    });
  }

  @override
  Future<String> fetchSystemPromptData() async {
    // Fetch products and promos from PocketBase to build prompt
    try {
      final products = await pb.collection('products').getFullList(filter: 'is_active = true');
      final promos = await pb.collection('promos').getFullList(filter: 'is_active = true');

      String productList = products.map((p) {
        return '[${p.getStringValue('name')} | Rp ${p.getDoubleValue('price')} | Stok: ${p.getIntValue('stock')}]';
      }).join('\\n');

      String promoList = promos.map((p) {
        return '${p.getStringValue('title')}: ${p.getStringValue('description')}';
      }).join('\\n');

      return '''
## Data Produk Real-Time
$productList

## Promo Aktif
$promoList
''';
    } catch (_) {
      return '';
    }
  }
}
