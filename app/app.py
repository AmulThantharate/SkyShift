from flask import Flask, jsonify
import os

app = Flask(__name__)
VERSION = os.getenv("APP_VERSION", "1.0.0")

@app.route("/")
def hello():
    return f"Hello from SkyShift Version {VERSION} (Zero-Downtime Platform)"

@app.route("/health")
def health():
    return jsonify({"status": "healthy", "project": "SkyShift"}), 200

# --- UNCOMMENT BELOW TO TEST AUTOMATIC ROLLBACK ---
# @app.route("/crash")
# def crash():
#     raise Exception("SkyShift Fail-Safe Test: Simulating 500 Error")

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=80)