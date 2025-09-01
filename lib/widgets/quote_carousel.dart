import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../providers/quotes_provider.dart';
import '../models/quote.dart';

class QuoteCarousel extends StatefulWidget {
  final QuotesProvider quotes;
  const QuoteCarousel({super.key, required this.quotes});

  @override
  State<QuoteCarousel> createState() => _QuoteCarouselState();
}

class _QuoteCarouselState extends State<QuoteCarousel> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.9);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.quotes.loading) {
      return Container(
        height: 200,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
              ),
              SizedBox(height: 16),
              Text(
                'Loading inspiration...',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    if (widget.quotes.quotes.isEmpty) {
      return Container(
        height: 200,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lightbulb_outline,
                size: 48,
                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.3),
              ),
              SizedBox(height: 16),
              Text(
                'No quotes available',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ClipRect(
      child: Container(
        width: double.infinity,
        child: Column(
          children: [
            SizedBox(
              height: 200,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return ClipRect(
                    child: Container(
                      width: constraints.maxWidth,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: widget.quotes.quotes.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentPage = index;
                          });
                        },
                        itemBuilder: (_, i) {
                          final q = widget.quotes.quotes[i];
                          return _QuoteCard(
                            q: q,
                            isActive: i == _currentPage,
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 16),
            // Page indicator dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.quotes.quotes.length,
                (index) => AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  margin: EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _currentPage == index ? 24 : 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index 
                      ? Theme.of(context).primaryColor 
                      : Theme.of(context).primaryColor.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  final Quote q;
  final bool isActive;
  
  const _QuoteCard({
    required this.q,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final qp = context.watch<QuotesProvider>();
    final fav = qp.isFav(q.id);
    
    return LayoutBuilder(
      builder: (context, constraints) {
        return AnimatedContainer(
          duration: Duration(milliseconds: 300),
          transform: isActive ? Matrix4.identity() : Matrix4.identity()..scale(0.95),
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            elevation: isActive ? 8 : 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              width: constraints.maxWidth - 16, // Ensure card fits within available width
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Theme.of(context).cardColor,
                    Theme.of(context).primaryColor.withOpacity(0.05),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Quote icon
                    Row(
                      children: [
                        Icon(
                          Icons.format_quote,
                          color: Theme.of(context).primaryColor.withOpacity(0.6),
                          size: 24,
                        ),
                        Spacer(),
                        if (fav)
                          Icon(
                            Icons.favorite,
                            color: Colors.red,
                            size: 20,
                          ),
                      ],
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Quote content
                    Expanded(
                      child: ClipRect(
                        child: Container(
                          width: double.infinity,
                          child: Text(
                            '"${q.content}"',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Author
                    ClipRect(
                      child: Container(
                        width: double.infinity,
                        child: Text(
                          '- ${q.author}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).primaryColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Action buttons
                    Container(
                      width: double.infinity,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Flexible(
                            child: _ActionButton(
                              icon: Icons.copy,
                              label: 'Copy',
                              onPressed: () async {
                                await Clipboard.setData(ClipboardData(text: '"${q.content}" - ${q.author}'));
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Row(
                                        children: [
                                          Icon(Icons.check_circle, color: Colors.white, size: 20),
                                          SizedBox(width: 8),
                                          Text('Quote copied to clipboard'),
                                        ],
                                      ),
                                      backgroundColor: Colors.green,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                          
                          SizedBox(width: 2),
                          
                          Flexible(
                            child: _ActionButton(
                              icon: fav ? Icons.favorite : Icons.favorite_border,
                              label: fav ? 'Liked' : 'Like',
                              onPressed: () => qp.toggleFavorite(q),
                              color: fav ? Colors.red : null,
                            ),
                          ),
                          
                          SizedBox(width: 2),
                          
                          Flexible(
                            child: _ActionButton(
                              icon: Icons.refresh,
                              label: 'Refresh',
                              onPressed: () => qp.refresh(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color? color;
  
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        constraints: BoxConstraints(
          minHeight: 36,
          maxHeight: 36,
        ),
        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: color ?? Theme.of(context).primaryColor,
            ),
            SizedBox(width: 3),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color ?? Theme.of(context).primaryColor,
                  fontWeight: FontWeight.w500,
                  fontSize: 11,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
