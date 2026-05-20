import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/chat_message.dart';

abstract class ChatRepository {
  Future<Either<Failure, List<ChatMessage>>> getChatHistory(String sessionId);
  Future<Either<Failure, ChatMessage>> saveMessage(String sessionId, String content, MessageRole role);
  Stream<String> streamAiResponse(List<ChatMessage> history, String userMessage);
}
