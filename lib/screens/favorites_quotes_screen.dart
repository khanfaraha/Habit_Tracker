import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quotes_provider.dart';

class FavoritesQuotesScreen extends StatelessWidget {
  const FavoritesQuotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final qp = context.watch<QuotesProvider>();
    
    // Check if user is authenticated
    if (qp.uid == null || qp.uid!.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Favorite Quotes')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'Please sign in to view your favorite quotes',
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    
    return Scaffold(
      appBar: AppBar(title: const Text('Favorite Quotes')),
      body: StreamBuilder(
        stream: qp.fs.favoriteQuotesCol(qp.uid!).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    'Error loading favorites: ${snapshot.error}',
                    style: TextStyle(fontSize: 16, color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }
          
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final docs = (snapshot.data as dynamic).docs as List;
          if (docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No favorites yet.',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Like quotes to see them here',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            );
          }
          
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemBuilder: (_, i) {
              final d = docs[i].data();
              return ListTile(
                title: Text(d['content'] ?? ''),
                subtitle: Text(d['author'] ?? 'Unknown'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => qp.removeFavorite(d['id'] ?? docs[i].id),
                ),
              );
            },
            separatorBuilder: (_, __) => const Divider(),
            itemCount: docs.length,
          );
        },
      ),
    );
  }
}
