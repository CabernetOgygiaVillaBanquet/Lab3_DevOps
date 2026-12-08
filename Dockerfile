FROM python:3.13-slim

WORKDIR /app

# Install Flask dependencies (copied first so this layer is cached)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the application code into the container
COPY . .

# Port the Flask app listens on
EXPOSE 5000

# Run the Flask application
CMD ["python", "app.py"]
