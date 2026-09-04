import 'package:flutter/material.dart';
import '../models/quote.dart';
import '../theme/quote_category_theme.dart';
import 'auto_fit_quote_card.dart';

/// Example showcase widget demonstrating dynamic resolving of categories
/// and auto-fitting text scaling.
class QuoteCardExampleShowcase extends StatelessWidget {
  const QuoteCardExampleShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Quote> sampleQuotes = <Quote>[
      Quote(
        id: 1,
        text: 'Disiplin, hedefler ile başarı arasındaki sarsılmaz köprüdür.',
        author: 'Jim Rohn',
        category: 'discipline',
      ),
      Quote(
        id: 2,
        text: 'Gelecek, bugün ne yaptığına bağlıdır. Sigarasız her saniye zaferdir.',
        author: 'Mahatma Gandhi',
        category: 'motivation',
      ),
      Quote(
        id: 3,
        text: 'İrade gücü, zihnin beden üzerindeki mutlak hakimiyetidir.',
        author: 'Marcus Aurelius',
        category: 'victory',
      ),
      Quote(
        id: 4,
        text: 'Akciğerlerin temiz havanın tazeliğiyle dolarken her nefeste yeniden doğuyorsun.',
        author: 'ZeroSmoke',
        category: 'health',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quote Category Engine Demo'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: sampleQuotes.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (BuildContext context, int index) {
          final Quote quote = sampleQuotes[index];

          // Dynamic category resolution example using QuoteCategory.fromString
          final QuoteCategory resolvedCategory = QuoteCategory.fromString(quote.category);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                key: ValueKey<int>(quote.id),
                child: Text(
                  'Resolved Enum: ${resolvedCategory.name}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ),
              AutoFitQuoteCard.fromQuote(
                quote: quote,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${quote.author} sözü tıklandı (${resolvedCategory.name})'),
                    ),
                  );
                },
                onShareTap: () {
                  // Share action trigger
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
