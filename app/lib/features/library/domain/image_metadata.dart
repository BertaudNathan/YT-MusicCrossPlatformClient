import 'dart:typed_data';

/// Segments JPEG gardés : JFIF (APP0), profil de couleurs (APP2) et Adobe
/// (APP14), qui décident des couleurs. Les autres APPn (EXIF et XMP en
/// APP1, IPTC en APP13…) et les commentaires peuvent dire où, quand et par
/// qui la photo a été prise.
const _keptApplicationSegments = {0xE0, 0xE2, 0xEE};
const _comment = 0xFE;
const _startOfScan = 0xDA;

/// Blocs PNG retirés : EXIF, textes (auteur, XMP…) et date de modification.
const _droppedChunks = {'eXIf', 'tEXt', 'zTXt', 'iTXt', 'tIME'};

/// [image] sans ses métadonnées (rgpd.md : minimisation) : l'image de la
/// playlist ne dit pas où la photo a été prise. Ce qui ne se lit pas comme
/// un JPEG ou un PNG est rendu tel quel ; il sera refusé plus loin.
Uint8List withoutMetadata(Uint8List image) {
  final clean = _isPng(image) ? _pngWithout(image) : _jpegWithout(image);
  return clean ?? image;
}

int _uint16(Uint8List bytes, int at) => bytes[at] << 8 | bytes[at + 1];

int _uint32(Uint8List bytes, int at) =>
    _uint16(bytes, at) << 16 | _uint16(bytes, at + 2);

bool _isPng(Uint8List bytes) =>
    bytes.length > 8 && bytes[0] == 0x89 && bytes[1] == 0x50;

// Jusqu'au début des données de l'image (SOS), segment par segment ; la
// suite est recopiée telle quelle.
Uint8List? _jpegWithout(Uint8List bytes) {
  if (bytes.length < 4 || bytes[0] != 0xFF || bytes[1] != 0xD8) return null;
  final kept = BytesBuilder(copy: false)..add(bytes.sublist(0, 2));
  var at = 2;
  while (at + 4 <= bytes.length && bytes[at] == 0xFF) {
    final marker = bytes[at + 1];
    if (marker == _startOfScan) {
      kept.add(bytes.sublist(at));
      return kept.takeBytes();
    }
    final end = at + 2 + _uint16(bytes, at + 2);
    if (end > bytes.length) return null;
    if (!_isMetadata(marker)) kept.add(bytes.sublist(at, end));
    at = end;
  }
  return null;
}

bool _isMetadata(int marker) =>
    marker == _comment ||
    (marker >= 0xE0 &&
        marker <= 0xEF &&
        !_keptApplicationSegments.contains(marker));

// Bloc par bloc : longueur (4 octets), type (4), données, CRC (4).
Uint8List? _pngWithout(Uint8List bytes) {
  final kept = BytesBuilder(copy: false)..add(bytes.sublist(0, 8));
  var at = 8;
  while (at + 12 <= bytes.length) {
    final end = at + 12 + _uint32(bytes, at);
    if (end > bytes.length) return null;
    final type = String.fromCharCodes(bytes.sublist(at + 4, at + 8));
    if (!_droppedChunks.contains(type)) kept.add(bytes.sublist(at, end));
    at = end;
  }
  return at == bytes.length ? kept.takeBytes() : null;
}
