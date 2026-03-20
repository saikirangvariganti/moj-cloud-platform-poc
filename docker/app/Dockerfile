# Minimal-OS, non-root Docker image for Justice Redact service
# Multi-stage build for security hardening

# ── Build stage ───────────────────────────────────────────────
FROM python:3.11-slim AS builder

WORKDIR /build

COPY requirements.txt .
RUN pip install --no-cache-dir --user -r requirements.txt

COPY app/ .

# ── Runtime stage — minimal distroless-style ──────────────────
FROM python:3.11-slim AS runtime

# Install only runtime dependencies, no build tools
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean

# Create non-root user
RUN groupadd --gid 10001 appgroup \
    && useradd --uid 10001 --gid 10001 --no-create-home --shell /usr/sbin/nologin appuser

WORKDIR /app

# Copy only the installed packages and application
COPY --from=builder /root/.local /home/appuser/.local
COPY --from=builder /build /app

# Own the app directory by the non-root user
RUN chown -R appuser:appgroup /app

# Drop privileges
USER 10001:10001

ENV PATH="/home/appuser/.local/bin:${PATH}"
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8080/health')"

CMD ["python", "-m", "uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8080", "--workers", "2"]
