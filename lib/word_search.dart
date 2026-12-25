/// The words of a search, in lower case; none for an empty one.
List<String> searchWords(String query) => query
    .toLowerCase()
    .split(RegExp(r'\s+'))
    .where((String word) => word.isNotEmpty)
    .toList();

/// Whether every word of [query] appears somewhere in [text], case ignored; an empty search matches everything.
bool matchesWords(String query, String text) =>
    searchWords(query).every(text.toLowerCase().contains);
