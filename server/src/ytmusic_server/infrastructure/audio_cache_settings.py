"""Réglages du cache audio, lus dans l'environnement (US-PLAYER-11, ADR 0033)."""

import logging
from collections.abc import Mapping
from pathlib import Path
from typing import Final

from ytmusic_server.infrastructure.file_audio_cache import FileAudioCache

_FOLDER: Final = "YTM_AUDIO_CACHE_DIR"
_MAXIMUM: Final = "YTM_AUDIO_CACHE_MAX_GB"
_GIGABYTE: Final = 1_000_000_000

logger = logging.getLogger(__name__)


def audio_cache_from(env: Mapping[str, str]) -> FileAudioCache | None:
    """Cache réglé dans [env], ou None : désactivé par défaut. Un mauvais réglage est signalé
    et laisse le serveur démarrer sans cache."""
    maximum = env.get(_MAXIMUM, "").strip() or "0"
    if not (maximum.isascii() and maximum.isdecimal()):
        logger.warning("Audio cache disabled: %s must be a whole number", _MAXIMUM)
        return None
    if int(maximum) == 0:
        return None
    folder = env.get(_FOLDER, "").strip()
    if not folder:
        logger.warning("Audio cache disabled: %s is missing", _FOLDER)
        return None
    try:
        return FileAudioCache(Path(folder), int(maximum) * _GIGABYTE)
    except OSError as error:
        logger.warning("Audio cache disabled: %s unusable (%s)", _FOLDER, type(error).__name__)
        return None
