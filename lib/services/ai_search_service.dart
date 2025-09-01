import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AISearchService {
  static const String _openaiBaseUrl = 'https://openrouter.ai/api/v1/chat/completions';
  
  String get _apiKey => dotenv.env['OPENAI_API_KEY'] ?? '';

  Future<Map<String, dynamic>> processNaturalLanguageQuery(String query) async {
    print('🔍 AI Search Debug:');
    print('   Query: $query');
    print('   API Key loaded: ${_apiKey.isNotEmpty}');
    print('   API Key starts with: ${_apiKey.isNotEmpty ? _apiKey.substring(0, 10) : 'EMPTY'}...');
    
    if (_apiKey.isEmpty || _apiKey == 'your_openai_api_key_here') {
      print('   ❌ Using local fallback (no valid API key)');
      return _extractKeywordsLocally(query);
    }

    print('   ✅ Using OpenRouter API');
    try {
      final response = await http.post(
        Uri.parse(_openaiBaseUrl),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://movie-recommendations-app.com',
          'X-Title': 'Movie Recommendations App',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content': '''Eres un asistente especializado en búsqueda de películas y series. 
              Analiza la consulta del usuario y extrae información relevante para buscar en una base de datos de películas.
              Responde SOLO en formato JSON con esta estructura:
              {
                "keywords": ["palabra1", "palabra2"],
                "genre": "género si se menciona",
                "year_range": {"start": año_inicio, "end": año_fin},
                "type": "movie" o "tv" o "both",
                "description": "descripción procesada para búsqueda"
              }'''
            },
            {
              'role': 'user',
              'content': query
            }
          ],
          'max_tokens': 200,
          'temperature': 0.3,
        }),
      );

      if (response.statusCode == 200) {
        print('   ✅ OpenRouter API Success');
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        final result = jsonDecode(content);
        print('   📝 AI Result: $result');
        return result;
      } else {
        print('   ❌ OpenRouter API Error: ${response.statusCode}');
        print('   Response: ${response.body}');
        return _extractKeywordsLocally(query);
      }
    } catch (e) {
      print('   ❌ OpenRouter API Exception: $e');
      return _extractKeywordsLocally(query);
    }
  }

  Map<String, dynamic> _extractKeywordsLocally(String query) {
    print('   🔄 Using local keyword extraction');
    final lowercaseQuery = query.toLowerCase();
    
    // Detectar géneros
    final genreMap = {
      'acción': 'action',
      'aventura': 'adventure', 
      'comedia': 'comedy',
      'drama': 'drama',
      'terror': 'horror',
      'suspenso': 'thriller',
      'romance': 'romance',
      'ciencia ficción': 'science fiction',
      'fantasía': 'fantasy',
      'crimen': 'crime',
      'detective': 'crime',
      'misterio': 'mystery',
      'animación': 'animation',
      'documental': 'documentary',
    };

    String? detectedGenre;
    for (final entry in genreMap.entries) {
      if (lowercaseQuery.contains(entry.key)) {
        detectedGenre = entry.value;
        break;
      }
    }

    // Detectar períodos de tiempo
    Map<String, int>? yearRange;
    if (lowercaseQuery.contains('siglo xix') || lowercaseQuery.contains('siglo 19')) {
      yearRange = {'start': 1800, 'end': 1899};
    } else if (lowercaseQuery.contains('siglo xx') || lowercaseQuery.contains('siglo 20')) {
      yearRange = {'start': 1900, 'end': 1999};
    } else if (lowercaseQuery.contains('años 80')) {
      yearRange = {'start': 1980, 'end': 1989};
    } else if (lowercaseQuery.contains('años 90')) {
      yearRange = {'start': 1990, 'end': 1999};
    }

    // Detectar tipo de contenido
    String contentType = 'both';
    if (lowercaseQuery.contains('película') || lowercaseQuery.contains('film')) {
      contentType = 'movie';
    } else if (lowercaseQuery.contains('serie') || lowercaseQuery.contains('show')) {
      contentType = 'tv';
    }

    // Extraer palabras clave
    final stopWords = {'de', 'la', 'el', 'en', 'un', 'una', 'que', 'con', 'por', 'para', 'y', 'o'};
    final words = lowercaseQuery.split(' ')
        .where((word) => word.length > 2 && !stopWords.contains(word))
        .toList();

    final result = {
      'keywords': words,
      'genre': detectedGenre,
      'year_range': yearRange,
      'type': contentType,
      'description': query,
    };
    
    print('   📝 Local Result: $result');
    return result;
  }

  List<String> generateSearchTerms(Map<String, dynamic> processedQuery) {
    final terms = <String>[];
    
    // Agregar palabras clave principales
    if (processedQuery['keywords'] != null) {
      terms.addAll(List<String>.from(processedQuery['keywords']));
    }

    // Agregar género si existe
    if (processedQuery['genre'] != null) {
      terms.add(processedQuery['genre']);
    }

    // Generar términos relacionados basados en el contexto
    final description = processedQuery['description']?.toLowerCase() ?? '';
    
    if (description.contains('detective') || description.contains('crimen')) {
      terms.addAll(['detective', 'crime', 'mystery', 'investigation']);
    }
    
    if (description.contains('amor') || description.contains('romántica')) {
      terms.addAll(['romance', 'love', 'romantic']);
    }
    
    if (description.contains('guerra') || description.contains('batalla')) {
      terms.addAll(['war', 'battle', 'military']);
    }

    if (description.contains('espacio') || description.contains('futuro')) {
      terms.addAll(['space', 'future', 'sci-fi']);
    }

    return terms.toSet().toList(); // Eliminar duplicados
  }
}
