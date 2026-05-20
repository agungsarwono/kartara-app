import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'chat_event.dart';
import 'chat_state.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/entities/chat_message.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository repository;
  String _sessionId = '';
  List<ChatMessage> _messages = [];

  ChatBloc(this.repository) : super(ChatInitial()) {
    on<InitSession>((event, emit) async {
      _sessionId = const Uuid().v4();
      _messages = [];
      // Send greeting message
      _messages.add(
        ChatMessage(
          id: const Uuid().v4(),
          content: 'Halo! Saya Asisten Kartara. Ada yang bisa dibantu hari ini?',
          role: MessageRole.assistant,
          createdAt: DateTime.now(),
        ),
      );
      emit(ChatReady(List.from(_messages)));
    });

    on<SendMessage>((event, emit) async {
      final userMessage = ChatMessage(
        id: const Uuid().v4(),
        content: event.content,
        role: MessageRole.user,
        createdAt: DateTime.now(),
      );

      _messages.add(userMessage);
      // Save to db silently
      repository.saveMessage(_sessionId, event.content, MessageRole.user);

      // Create a temporary assistant message for streaming
      final assistantMsgId = const Uuid().v4();
      var assistantMessage = ChatMessage(
        id: assistantMsgId,
        content: '',
        role: MessageRole.assistant,
        createdAt: DateTime.now(),
      );
      
      _messages.add(assistantMessage);
      emit(ChatReady(List.from(_messages), isStreaming: true));

      try {
        final stream = repository.streamAiResponse(
          // Pass history excluding the last temporary assistant message
          _messages.take(_messages.length - 1).toList(), 
          event.content,
        );

        String fullContent = '';
        await for (final chunk in stream) {
          fullContent += chunk;
          
          // Update the last message
          _messages.last = ChatMessage(
            id: assistantMsgId,
            content: fullContent,
            role: MessageRole.assistant,
            createdAt: DateTime.now(),
          );
          
          emit(ChatReady(List.from(_messages), isStreaming: true));
        }

        // Streaming finished, save to DB
        repository.saveMessage(_sessionId, fullContent, MessageRole.assistant);
        emit(ChatReady(List.from(_messages), isStreaming: false));

      } catch (e) {
        // Handle error
        _messages.last = ChatMessage(
          id: assistantMsgId,
          content: 'Maaf, sistem asisten sedang sibuk. Silakan coba lagi nanti.',
          role: MessageRole.assistant,
          createdAt: DateTime.now(),
        );
        emit(ChatReady(List.from(_messages), isStreaming: false));
      }
    });
  }
}
