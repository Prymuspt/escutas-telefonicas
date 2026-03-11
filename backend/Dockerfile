FROM python:3.10-slim-bullseye

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg \
    libsndfile1 \
    git \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean

WORKDIR /app
RUN mkdir -p /app/uploads /app/outputs /app/models

COPY requirements.txt .

RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Pre-baixar modelo base do Whisper
RUN python3 -c "import whisper; whisper.load_model('base')" || true

COPY . .

ENV HF_TOKEN=""
ENV DATABASE_URL="postgresql://user:password@db:5432/escutas_db"
ENV SECRET_KEY="change-me-in-production"
ENV WHISPER_MODEL="base"
ENV BATCH_SIZE="8"
ENV DEVICE="cpu"
ENV COMPUTE_TYPE="int8"

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD python3 -c "import requests; requests.get('http://localhost:8000/health')" || exit 1

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--workers", "1", "--timeout-keep-alive", "120"]
