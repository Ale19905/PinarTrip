class LocalBackend {
  LocalBackend(String url, this.key)
    : endpoint = Uri.parse(url).resolve('/rest/v1/') {
    if (endpoint.scheme != 'http' ||
        !const {'127.0.0.1', '10.0.2.2', 'localhost'}.contains(endpoint.host) ||
        !key.startsWith('sb_publishable_')) {
      throw const FormatException('Revisa la configuración local');
    }
  }
  final Uri endpoint;
  final String key;
}
