FROM python:3.13-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir fastapi "uvicorn[standard]"
COPY hooshyar_backend.py hooshyar-prototype.html ./
ENV HOOSHYAR_DB=/data/hooshyar.db
VOLUME /data
EXPOSE 8000
CMD ["uvicorn", "hooshyar_backend:app", "--host", "0.0.0.0", "--port", "8000"]
