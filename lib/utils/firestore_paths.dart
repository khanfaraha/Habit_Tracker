class FirestorePaths {
  static String userDoc(String uid) => 'users/$uid';
  static String habitsCol(String uid) => 'users/$uid/habits';
  static String habitDoc(String uid, String habitId) => 'users/$uid/habits/$habitId';
  static String favoritesQuotesCol(String uid) => 'users/$uid/favorites/quotes';
  static String favoriteQuoteDoc(String uid, String quoteId) => 'users/$uid/favorites/quotes/$quoteId';
}
