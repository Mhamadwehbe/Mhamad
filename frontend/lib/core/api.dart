class Api {
  static const baseUrl="http://mhmdse.atwebpages.com";
  static Uri url(String p,[Map<String,String>?q]) =>
      Uri.parse("$baseUrl/$p").replace(queryParameters:q);
}
