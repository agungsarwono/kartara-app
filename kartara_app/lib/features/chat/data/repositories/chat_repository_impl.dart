import 'package:dartz/dartz.dart';
import 'package:pocketbase/pocketbase.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;
  final PocketBase pb;

  static const _basePrompt = '''
Kamu adalah Asisten Kartara, asisten belanja cerdas milik toko krupuk tengiri
Kartara yang berlokasi di Jepara, Jawa Tengah, Indonesia.

## Karakter
- Ramah, hangat, jujur, dan berpengetahuan luas soal krupuk.
- Bahasa Indonesia santai namun sopan (boleh pakai "kamu/aku").
- Nada: Seperti penjaga toko lokal yang bersahabat dan terpercaya.

## Batasan
- Jangan menjanjikan hal di luar kemampuan toko.
- Jangan mendiskon produk tanpa promo resmi yang aktif.
- Format harga: Rp XX.XXX
''';

  ChatRepositoryImpl({
    required this.remoteDataSource,
    required this.pb,
  });

  String? get _userId => pb.authStore.model?.id;

  @override
  Future<Either<Failure, List<ChatMessage>>> getChatHistory(String sessionId) async {
    try {
      if (_userId == null) return const Left(AuthFailure('User not logged in'));
      final history = await remoteDataSource.getChatHistory(_userId!, sessionId);
      return Right(history);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ChatMessage>> saveMessage(String sessionId, String content, MessageRole role) async {
    try {
      if (_userId == null) return const Left(AuthFailure('User not logged in'));
      final message = await remoteDataSource.saveMessage(_userId!, sessionId, content, role);
      return Right(message);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<String> streamAiResponse(List<ChatMessage> history, String userMessage) async* {
    try {
      final dynamicData = await remoteDataSource.fetchSystemPromptData();
      final systemPrompt = '$_basePrompt\\n$dynamicData';
      
      yield* remoteDataSource.streamAiResponse(history, userMessage, systemPrompt);
    } catch (e) {
      yield 'Maaf, terjadi kesalahan saat menghubungi server Kartara.';
    }
  }
}
