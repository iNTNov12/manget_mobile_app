import 'dart:core';

class HtmlUtils {
  static String removeHtmlTags(String htmlText) {
    if (htmlText.isEmpty) return htmlText;
    
    // Remove HTML tags
    String text = htmlText;
    
    // Remove common HTML entities
    text = text.replaceAll('&lt;', '<');
    text = text.replaceAll('&gt;', '>');
    text = text.replaceAll('&amp;', '&');
    text = text.replaceAll('&quot;', '"');
    text = text.replaceAll('&#39;', "'");
    text = text.replaceAll('&nbsp;', ' ');
    
    // Remove HTML tags using regex
    final RegExp exp = RegExp(r'<[^>]*>', multiLine: true, caseSensitive: false);
    text = text.replaceAll(exp, '');
    
    // Clean up extra whitespace
    text = text.replaceAll(RegExp(r'\s+'), ' ');
    text = text.trim();
    
    return text;
  }
  
  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength).trim()}...';
  }
}
