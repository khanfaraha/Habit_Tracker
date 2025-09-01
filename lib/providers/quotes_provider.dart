import 'package:flutter/material.dart';
import 'dart:async';
import '../models/quote.dart';
import '../services/quotes_service.dart';
import '../services/firestore_service.dart';
import 'auth_provider.dart';

class QuotesProvider extends ChangeNotifier {
  final _service = QuotesService();
  final _fs = FirestoreService();
  List<Quote> quotes = [];
  Set<String> favorites = {};
  String? _uid;
  bool loading = false;
  StreamSubscription? _favoritesSubscription;

  String? get uid => _uid;
  FirestoreService get fs => _fs;

  void bind(AuthProvider auth) {
    final uid = auth.user?.uid;
    if (_uid == uid) return;
    
    // Cancel previous subscription
    _favoritesSubscription?.cancel();
    
    _uid = uid;
    if (uid != null && uid.isNotEmpty) {
      // Use post-frame callback to avoid setState during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          _favoritesSubscription = _fs.favoriteQuotesCol(uid).snapshots().listen((snap) {
            favorites = snap.docs.map((d) => d.id).toSet();
            notifyListeners();
          }, onError: (error) {
            debugPrint('Error listening to favorites: $error');
            favorites = {};
            notifyListeners();
          });
        } catch (e) {
          debugPrint('Error setting up favorites listener: $e');
          favorites = {};
          notifyListeners();
        }
      });
    } else {
      favorites = {};
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    loading = true; 
    notifyListeners();
    
    try {
      quotes = await _service.fetchQuotes();
      quotes.shuffle();
    } catch (e) {
      // Handle error gracefully
      debugPrint('Error fetching quotes: $e');
    } finally {
      loading = false; 
      notifyListeners();
    }
  }

  bool isFav(String id) => favorites.contains(id);

  Future<void> removeFavorite(String id) async { 
    if (_uid == null || _uid!.isEmpty) return; 
    try {
      await _fs.removeFavoriteQuote(_uid!, id);
    } catch (e) {
      debugPrint('Error removing favorite: $e');
    }
  }

  Future<void> toggleFavorite(Quote q) async {
    if (_uid == null || _uid!.isEmpty) return;
    try {
      if (isFav(q.id)) {
        await _fs.removeFavoriteQuote(_uid!, q.id);
      } else {
        await _fs.saveFavoriteQuote(_uid!, q.id, q.toMap());
      }
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
    }
  }

  @override
  void dispose() {
    _favoritesSubscription?.cancel();
    super.dispose();
  }
}
