/// Returns the address if [value] is an HTTPS URL with a public host name,
/// otherwise null.
///
/// IP addresses are refused altogether, which covers loopback and private
/// ranges in every notation. Names are not resolved through DNS.
Uri? parsePlaceServiceUrl(Object? value) {
  if (value is! String) return null;

  final uri = Uri.tryParse(value.trim());
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment) {
    return null;
  }

  return _isPublicHostName(uri.host) ? uri : null;
}

const _localSuffixes = [
  '.localhost',
  '.local',
  '.internal',
  '.lan',
  '.home.arpa',
];

bool _isPublicHostName(String host) {
  final name = host.toLowerCase().replaceFirst(RegExp(r'\.$'), '');

  // Letters, digits and hyphens in at least two labels. This excludes IPv6
  // literals, encoded characters, "localhost" and single-label LAN names.
  if (!RegExp(r'^([a-z0-9-]+\.)+[a-z0-9-]+$').hasMatch(name)) return false;

  // A numeric or hexadecimal last label means an IPv4 address.
  if (RegExp(r'^(\d+|0x[0-9a-f]*)$').hasMatch(name.split('.').last)) {
    return false;
  }

  return !_localSuffixes.any(name.endsWith);
}
