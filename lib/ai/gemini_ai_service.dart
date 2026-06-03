import 'package:google_generative_ai/google_generative_ai.dart';
import 'ai_request.dart';
import 'ai_service.dart';
import 'prompt_builder.dart';

class GeminiAiService implements AiService {
  GeminiAiService({
    required this.apiKey,
    this.modelName = 'gemini-3-flash-preview',
    PromptBuilder? promptBuilder,
  }) : _promptBuilder = promptBuilder ?? PromptBuilder();

  final String apiKey;
  final String modelName;
  final PromptBuilder _promptBuilder;

  @override
  Future<String> generateResponse(AiRequest request) async {
    if (apiKey.isEmpty) {
      throw StateError('Missing GEMINI_API_KEY');
    }

    final model = GenerativeModel(
      model: modelName,
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        temperature: 0.4,
      ),
    );

    final prompt = _promptBuilder.build(request);
    final response = await model.generateContent([
      Content.text(prompt),
    ]);

    final text = response.text;
    if (text == null || text.isEmpty) {
      throw StateError('Empty response from Gemini');
    }
    return text;
  }
}
