"""Fichiers de journaux conservés 30 jours au plus (ADR 0005)."""

import logging
import time
from logging.handlers import TimedRotatingFileHandler
from pathlib import Path
from typing import Final

LOG_RETENTION_DAYS: Final = 30
_DAY_SECONDS: Final = 24 * 3600


class RetainedFileHandler(TimedRotatingFileHandler):
    """Fichier tourné chaque jour à minuit UTC ; rien ne reste au-delà de `retention_days`.

    Le fichier courant plus `retention_days - 1` sauvegardes couvrent `retention_days` jours.
    La rotation ne se déclenche qu'à l'écriture : les fichiers périmés sont donc aussi
    supprimés à l'ouverture, d'après leur date de modification.

    Le fichier n'est ouvert qu'au premier message : sous `uvicorn --reload`, le processus de
    surveillance, qui ne journalise rien, ne le bloque pas. Si Windows refuse quand même de
    le renommer, les messages continuent dans le fichier courant et la rotation est retentée
    le lendemain.
    """

    def __init__(self, filename: str, retention_days: int = LOG_RETENTION_DAYS) -> None:
        Path(filename).parent.mkdir(parents=True, exist_ok=True)
        super().__init__(
            filename,
            when="midnight",
            backupCount=retention_days - 1,
            encoding="utf-8",
            delay=True,
            utc=True,
        )
        self._retention_seconds = retention_days * _DAY_SECONDS
        self._purge_expired()

    def doRollover(self) -> None:  # noqa: N802 — nom imposé par logging
        try:
            super().doRollover()
        except OSError:
            # Fichier ouvert ailleurs (Windows) : aucun message perdu, nouvel essai demain.
            self.rolloverAt = self.computeRollover(int(time.time()))
            return
        self._purge_expired()

    def _purge_expired(self) -> None:
        current = Path(self.baseFilename)
        oldest_allowed = time.time() - self._retention_seconds
        for backup in current.parent.glob(f"{current.name}.*"):
            if backup.stat().st_mtime < oldest_allowed:
                backup.unlink(missing_ok=True)


class UtcFormatter(logging.Formatter):
    """Horodatage ISO 8601 en UTC devant le message, sans autre champ."""

    def __init__(self) -> None:
        super().__init__(fmt="%(asctime)s %(message)s")

    def formatTime(self, record: logging.LogRecord, datefmt: str | None = None) -> str:  # noqa: N802 — nom imposé par logging
        return time.strftime(datefmt or "%Y-%m-%dT%H:%M:%SZ", time.gmtime(record.created))
