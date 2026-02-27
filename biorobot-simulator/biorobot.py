import time
import json
import random
import ssl
import paho.mqtt.client as mqtt

# Your Terraform Output Endpoint
AWS_IOT_ENDPOINT = "a1d9ivu92n5uoz-ats.iot.us-east-1.amazonaws.com"
PORT = 8883
CLIENT_ID = "biorobot_alpha_unit"
TOPIC = "swarm/telemetry/alpha"

# Path to the certificates (we will place these inside the Docker container)
CA_PATH = "./certs/AmazonRootCA1.pem"
CERT_PATH = "./certs/device-certificate.pem.crt"
KEY_PATH = "./certs/private.pem.key"

def on_connect(client, userdata, flags, rc):
    if rc == 0:
        print("🟢 Connected to SWARM AWS IoT Core successfully!")
    else:
        print(f"🔴 Connection failed with code {rc}")

# Setup MQTT Client
client = mqtt.Client(CLIENT_ID)
client.on_connect = on_connect

# Configure TLS/SSL Security
client.tls_set(ca_certs=CA_PATH, certfile=CERT_PATH, keyfile=KEY_PATH, cert_reqs=ssl.CERT_REQUIRED, tls_version=ssl.PROTOCOL_TLSv1_2, ciphers=None)

print(f"Connecting to {AWS_IOT_ENDPOINT}...")
client.connect(AWS_IOT_ENDPOINT, PORT, keepalive=60)
client.loop_start()

# Simulate the Biorobot Telemetry
battery = 100.0
try:
    while True:
        payload = {
            "device_id": CLIENT_ID,
            "battery_level": round(battery, 2),
            "gas_sensor_ppm": random.randint(200, 800),
            "coordinates": {"lat": 51.3127, "lon": 9.4797} # Coordinates near Kassel, Germany!
        }
        
        print(f"📡 Publishing telemetry: {payload}")
        client.publish(TOPIC, json.dumps(payload), qos=1)
        
        # Drain battery slightly
        battery -= random.uniform(0.1, 0.5)
        time.sleep(5)

except KeyboardInterrupt:
    print("Stopping Biorobot Alpha...")
    client.loop_stop()
    client.disconnect()