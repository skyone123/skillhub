FROM python:3.11-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code (exclude unnecessary files)
COPY *.py ./
COPY api/ ./api/
COPY apps/ ./apps/
COPY core/ ./core/
COPY db/ ./db/
COPY services/ ./services/
COPY utils/ ./utils/
COPY templates/ ./templates/
COPY static/ ./static/
COPY scripts/ ./scripts/

# Copy documentation if exists
COPY skills.md ./
COPY AGENTS.md ./
COPY CLAUDE.md ./

# Create necessary directories
RUN mkdir -p /app/plugins /app/data/pending /app/logs

# Expose port
EXPOSE 8000

# Run server
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
