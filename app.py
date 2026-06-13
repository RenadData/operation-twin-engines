from flask import Flask, jsonify
from flask_cors import CORS

app = Flask(__name__)
CORS(app)  # allow cross-origin requests from the frontend VM

@app.route("/")
def home():
    return jsonify({
        "status": "ok",
        "message": "Backend API is running",
        "network": "vpc-backend"
    })

@app.route("/api/data")
def data():
    return jsonify({
        "status": "success",
        "source": "backend-vm (vpc-backend | 10.0.2.x)",
        "message": "Hello from the backend! Traffic is flowing through VPC peering.",
        "items": [
            {"id": 1, "name": "Data Point A", "value": 42},
            {"id": 2, "name": "Data Point B", "value": 87},
            {"id": 3, "name": "Data Point C", "value": 15}
        ]
    })

@app.route("/api/health")
def health():
    return jsonify({"status": "healthy"})

if __name__ == "__main__":
    # Run on all interfaces so frontend VM can reach it via internal IP
    app.run(host="0.0.0.0", port=5000, debug=False)
