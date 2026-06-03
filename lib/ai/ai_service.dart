import 'ai_request.dart';

abstract class AiService {
  Future<String> generateResponse(AiRequest request);
}
