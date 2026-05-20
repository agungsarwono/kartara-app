import 'package:pocketbase/pocketbase.dart';
import '../../domain/entities/chat_message.dart';

class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.id,
    required super.content,
    required super.role,
    required super.createdAt,
  });

  factory ChatMessageModel.fromRecord(RecordModel record) {
    return ChatMessageModel(
      id: record.id,
      content: record.getStringValue('content'),
      role: record.getStringValue('role') == 'user' ? MessageRole.user : MessageRole.assistant,
      createdAt: DateTime.parse(record.created),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'role': role == MessageRole.user ? 'user' : 'assistant',
    };
  }
}
