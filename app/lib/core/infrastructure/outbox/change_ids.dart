import 'dart:math';

final _random = Random.secure();

/// Identifiant aléatoire d'une modification (128 bits, hexadécimal).
String newChangeId() => [
  for (var i = 0; i < 16; i++)
    _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
].join();

/// Clé d'une création (UUID version 4, RFC 9562), que le serveur retient
/// pour qu'un rejeu ne crée pas deux fois la même chose.
String newCreationKey() {
  final bytes = [for (var i = 0; i < 16; i++) _random.nextInt(256)];
  bytes[6] = bytes[6] & 0x0F | 0x40;
  bytes[8] = bytes[8] & 0x3F | 0x80;
  final hex = [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')];
  return [
    hex.sublist(0, 4).join(),
    hex.sublist(4, 6).join(),
    hex.sublist(6, 8).join(),
    hex.sublist(8, 10).join(),
    hex.sublist(10).join(),
  ].join('-');
}
