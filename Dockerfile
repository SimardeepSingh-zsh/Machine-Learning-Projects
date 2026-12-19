# Python 3.8 and Debian buster are end of life; TensorFlow 2.4.1 (previously
# installed here) has well over a hundred published vulnerabilities.
FROM python:3.12-slim

WORKDIR /app

# Install dependencies first so code changes do not invalidate this layer
COPY ML-Cloud-Project/requirements.txt requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

# Serve the prediction API from ML-Cloud-Project. Train the model first
# (python ML-Cloud-Project/train_model.py) so model.joblib exists.
COPY ML-Cloud-Project/ /app/

RUN useradd --system --uid 10001 --no-create-home appuser
USER 10001

EXPOSE 8080
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
