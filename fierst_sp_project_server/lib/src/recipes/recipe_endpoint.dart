import 'package:dartantic_ai/dartantic_ai.dart';
import 'package:fierst_sp_project_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

class RecipeEndpoint extends Endpoint {
  Future<Recipe> generateRecipe (Session session, String ingredients ,{String language = 'russian'} ) async {

    final geminiApiKey = session.passwords['geminiApiKey'];

    if (geminiApiKey == null){
      throw Exception('Gemini API key not found in passwords.yaml');
    }


    final agent = Agent.forProvider(GoogleProvider(apiKey: geminiApiKey), chatModelName: 'gemini-2.5-flash-lite');

    final prompt =
        'Generate a recipe using the following ingredients: $ingredients. '
        'Always put the title of the recipe in the first line, followed by the '
        'instructions. The recipe should be easy to follow and include all '
        'necessary steps. Answer in $language';

    try {
      final res = await agent.send(prompt);
      final textOutput = res.output;

      if (textOutput == null) {
        throw Exception('No output from Gemini API');
      }
      return Recipe(
        author: 'Gemini AI',
        text: textOutput,
        date: DateTime.now(),
        ingredients: ingredients,
      );
    } catch (e) {
      session.log('Error calling Gemini API: $e');
      throw Exception('Failed to generate recipe: $e');
    }
  }
} 