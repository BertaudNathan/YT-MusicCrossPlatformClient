import 'dart:math';

final _random = Random.secure();

/// Identifiant aléatoire d'une modification (128 bits, hexadécimal).
String newChangeId() => [
  for (var i = 0; i < 16; i++)
    _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
].join();
