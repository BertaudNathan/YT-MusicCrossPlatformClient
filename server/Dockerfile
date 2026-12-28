# syntax=docker/dockerfile:1
# Image du serveur (ADR 0008). Construire depuis server/ : docker build -t ytmusic-server .
# Images de base épinglées par digest (A08) ; Dependabot les met à jour.

FROM ghcr.io/astral-sh/uv:0.13.13@sha256:b22461f453ec935bce4a4c3f81f6a0b108868936a28d19ba268187a561bb27af AS uv

# --- Étape 1 : environnement virtuel figé par uv.lock, sans outils de dev ---
FROM python:3.15-slim-trixie@sha256:0f67aa500f18586fe4e9bb124c4431661e28e5254fddab76027fc8b8fc751b8a AS build
COPY --from=uv /uv /usr/local/bin/uv
ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=never \
    UV_PROJECT_ENVIRONMENT=/opt/venv
WORKDIR /src
# Dépendances d'abord : cette couche reste en cache tant que uv.lock ne change pas.
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev --no-install-project
COPY README.md ./
COPY src ./src
# Paquet installé (non éditable) : la version servie vient de ses métadonnées.
RUN uv sync --locked --no-dev --no-editable

# --- Étape 2 : exécution, sans uv, sans sources, en utilisateur non privilégié ---
FROM python:3.15-slim-trixie@sha256:0f67aa500f18586fe4e9bb124c4431661e28e5254fddab76027fc8b8fc751b8a
ENV PATH=/opt/venv/bin:$PATH \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1
# pip (et le setuptools qu'il embarque) ne sert pas à l'exécution : moins de surface d'attaque.
RUN rm -rf /usr/local/lib/python3.14/site-packages/pip* /usr/local/bin/pip* \
    && groupadd --system --gid 10001 app \
    && useradd --system --uid 10001 --gid app --no-create-home --shell /usr/sbin/nologin app
WORKDIR /app
COPY --from=build /opt/venv /opt/venv
COPY logging.json ./
# Dossiers écrits : le journal d'accès, conservé 30 jours (ADR 0005), et le cache audio s'il est
# activé (ADR 0033). Monter un volume pour chacun.
RUN mkdir logs audio-cache && chown app:app logs audio-cache && chmod 700 audio-cache
VOLUME ["/app/logs"]
USER app:app
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD ["python", "-c", "import urllib.request as u; u.urlopen('http://127.0.0.1:8000/v1/health', timeout=2)"]
# Secrets (YTM_OAUTH_CLIENT_ID, YTM_OAUTH_CLIENT_SECRET) passés à l'exécution, jamais dans l'image.
# FORWARDED_ALLOW_IPS : adresse du proxy TLS, pour journaliser l'IP réelle du client.
CMD ["uvicorn", "ytmusic_server.api.main:app", "--host", "0.0.0.0", "--port", "8000", \
     "--no-server-header", "--no-access-log", "--log-config", "logging.json"]
