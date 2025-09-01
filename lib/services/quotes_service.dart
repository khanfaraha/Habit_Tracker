import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/quote.dart';

class QuotesService {
  static const Duration _timeout = Duration(seconds: 10);
  
  // Fallback quotes when APIs fail
  static const List<Map<String, dynamic>> _fallbackQuotes = [
    {
      'id': 'fallback1',
      'content': 'The only way to do great work is to love what you do.',
      'author': 'Steve Jobs',
      'tags': ['motivation', 'work']
    },
    {
      'id': 'fallback2',
      'content': 'Success is not final, failure is not fatal: it is the courage to continue that counts.',
      'author': 'Winston Churchill',
      'tags': ['success', 'courage']
    },
    {
      'id': 'fallback3',
      'content': 'The future depends on what you do today.',
      'author': 'Mahatma Gandhi',
      'tags': ['future', 'action']
    },
    {
      'id': 'fallback4',
      'content': 'Small progress is still progress.',
      'author': 'Anonymous',
      'tags': ['progress', 'motivation']
    },
    {
      'id': 'fallback5',
      'content': 'Every day is a new beginning.',
      'author': 'Anonymous',
      'tags': ['new', 'beginning']
    }
  ];

  Future<List<Quote>> fetchQuotes() async {
    try {
      // Try Quotable API first
      final response = await http.get(
        Uri.parse('https://api.quotable.io/quotes?limit=20'),
      ).timeout(_timeout);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List list = data['results'] ?? [];
        if (list.isNotEmpty) {
          return list.map((e) => Quote.fromJson(e)).toList();
        }
      }
    } catch (e) {
      print('Quotable API failed: $e');
    }

    try {
      // Try ZenQuotes API as fallback
      final response = await http.get(
        Uri.parse('https://zenquotes.io/api/quotes'),
      ).timeout(_timeout);
      
      if (response.statusCode == 200) {
        final List list = jsonDecode(response.body);
        if (list.isNotEmpty) {
          return list.map((e) => Quote.fromJson(e)).toList();
        }
      }
    } catch (e) {
      print('ZenQuotes API failed: $e');
    }

    // Return fallback quotes if all APIs fail
    return _fallbackQuotes.map((e) => Quote.fromJson(e)).toList();
  }
}
