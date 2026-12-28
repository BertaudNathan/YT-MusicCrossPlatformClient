import json
import logging
import os
import time
from pathlib import Path
from typing import Any

from ytmusic_server.infrastructure.log_files import (
    LOG_RETENTION_DAYS,
    RetainedFileHandler,
    UtcFormatter,
)

DAY = 24 * 3600
LOGGING_CONFIG = Path(__file__).parents[2] / "logging.json"


def _aged_file(path: Path, age_days: float) -> Path:
    path.write_text("old record\n", encoding="utf-8")
    stamp = time.time() - age_days * DAY
    os.utime(path, (stamp, stamp))
    return path


def _logging_config() -> dict[str, Any]:
    config: dict[str, Any] = json.loads(LOGGING_CONFIG.read_text(encoding="utf-8"))
    return config


def test_should_keep_30_days_when_retention_is_default() -> None:
    assert LOG_RETENTION_DAYS == 30


def test_should_rotate_daily_in_utc_when_handler_is_created(tmp_path: Path) -> None:
    handler = RetainedFileHandler(str(tmp_path / "logs" / "access.log"))
    handler.close()

    assert handler.when == "MIDNIGHT"
    assert handler.utc is True
    assert handler.backupCount == LOG_RETENTION_DAYS - 1
    assert (tmp_path / "logs").is_dir()


def test_should_delete_expired_files_when_handler_is_created(tmp_path: Path) -> None:
    expired = _aged_file(tmp_path / "access.log.2026-10-01", age_days=31)
    recent = _aged_file(tmp_path / "access.log.2026-11-20", age_days=29)
    unrelated = _aged_file(tmp_path / "other.txt", age_days=90)

    RetainedFileHandler(str(tmp_path / "access.log")).close()

    assert not expired.exists()
    assert recent.exists()
    assert unrelated.exists()


def test_should_delete_expired_files_when_rolling_over(tmp_path: Path) -> None:
    handler = RetainedFileHandler(str(tmp_path / "access.log"))
    expired = _aged_file(tmp_path / "access.log.2026-10-01", age_days=40)

    handler.doRollover()
    handler.close()

    assert not expired.exists()


def test_should_write_utc_timestamp_when_formatting() -> None:
    formatter = UtcFormatter()
    record = logging.makeLogRecord({"msg": "203.0.113.0 GET /v1/health 200", "created": 0.0})

    assert formatter.format(record) == "1970-01-01T00:00:00Z 203.0.113.0 GET /v1/health 200"


def test_should_send_access_records_to_retained_file_when_config_is_loaded() -> None:
    config = _logging_config()

    handler = config["handlers"]["access_file"]
    assert handler["()"] == "ytmusic_server.infrastructure.log_files.RetainedFileHandler"
    assert config["loggers"]["ytmusic_server.access"]["handlers"] == ["access_file"]


def test_should_silence_uvicorn_access_log_when_config_is_loaded() -> None:
    uvicorn_access = _logging_config()["loggers"]["uvicorn.access"]

    assert uvicorn_access["handlers"] == []
    assert uvicorn_access["propagate"] is False


def test_should_silence_request_logs_of_the_http_client_when_config_is_loaded() -> None:
    # httpx2 écrit chaque URL demandée à INFO : celles des flux googlevideo (ADR 0011).
    http_client = _logging_config()["loggers"]["httpx2"]

    assert http_client["level"] == "WARNING"


def _record(message: str) -> logging.LogRecord:
    return logging.LogRecord("access", logging.INFO, __file__, 1, message, None, None)


def test_should_not_open_the_file_before_the_first_record(tmp_path: Path) -> None:
    # Avec `uvicorn --reload`, le processus de surveillance charge aussi la configuration :
    # il ne doit pas garder le fichier ouvert, sans quoi Windows en refuse la rotation.
    handler = RetainedFileHandler(str(tmp_path / "access.log"))

    assert handler.stream is None
    assert not (tmp_path / "access.log").exists()
    handler.close()


def test_should_keep_logging_when_the_rotation_fails(tmp_path: Path) -> None:
    handler = RetainedFileHandler(str(tmp_path / "access.log"))
    handler.emit(_record("before"))

    def locked(source: str, dest: str) -> None:
        raise PermissionError(source)

    handler.rotator = locked
    handler.rolloverAt = 0
    handler.emit(_record("after"))
    handler.close()

    assert (tmp_path / "access.log").read_text(encoding="utf-8").split() == ["before", "after"]
