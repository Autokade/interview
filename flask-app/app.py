import os
from flask import Flask, jsonify

app = Flask(__name__)


@app.route("/")
def home():
    return """
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Flask DevOps App</title>
        <style>
            body { font-family: system-ui, sans-serif; margin: 3rem auto; max-width: 600px; text-align: center; }
            .card { padding: 2rem; border: 1px solid #ddd; border-radius: 8px; }
        </style>
    </head>
    <body>
        <div class="card">
            <h1>Hello from Flask!</h1>
            <p>Containerized, deployed on Kubernetes, and automated with Jenkins.</p>
        </div>
    </body>
    </html>
    """


@app.route("/health")
def health():
    return jsonify({"status": "ok"}), 200


@app.route("/status")
def status():
    storage_account = os.environ.get("AZURE_STORAGE_ACCOUNT")
    return jsonify({
        "mode": "azure" if storage_account else "local",
        "azure_storage_account": storage_account,
        "azure_container": os.environ.get("AZURE_CONTAINER_NAME") if storage_account else None,
    }), 200


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
