class Endpoints {
  static const String baseUrl = "https://proof.ovh.net";

  /// IMPORTANT: URL comes from path, NOT hardcoded
  static String buildDownloadUrl(String fileName) {
    return "$baseUrl/$fileName"; // external public URLs passed dynamically
  }
}