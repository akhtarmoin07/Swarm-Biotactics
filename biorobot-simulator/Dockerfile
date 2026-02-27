# Use a lightweight Python image
FROM python:3.9-slim

# Set the working directory inside the container
WORKDIR /app

# Copy the dependencies file and install
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the Python script and the certs folder into the container
COPY biorobot.py .
COPY certs/ ./certs/

# Run the simulator
CMD ["python", "biorobot.py"]