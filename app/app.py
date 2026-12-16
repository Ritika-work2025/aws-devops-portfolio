"""Small Flask app used to show a full DevOps pipeline on AWS."""
import os
import socket
from datetime import datetime, timezone

from flask import Flask, jsonify

app = Flask(__name__)

APP_VERSION = os.getenv("APP_VERSION", "dev")
START_TIME = datetime.now(timezone.utc)

PAGE = """<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>DevOps Portfolio App</title>
  <style>
    body {{ font-family: system-ui, sans-serif; max-width: 640px; margin: 60px auto; padding: 0 20px; color: #1f2937; }}
    h1 {{ margin-bottom: 4px; }}
    .tag {{ display: inline-block; background: #e5f3ff; color: #0b5cad; padding: 2px 10px; border-radius: 12px; margin: 2px; font-size: 14px; }}
    table {{ margin-top: 20px; border-collapse: collapse; }}
    td {{ padding: 6px 16px 6px 0; }}
    td:first-child {{ color: #6b7280; }}
  </style>
</head>
<body>
  <h1>DevOps Portfolio App</h1>
  <p>Deployed automatically to AWS with every push to GitHub.</p>
  <div>
    <span class="tag">AWS EC2</span><span class="tag">Terraform</span>
    <span class="tag">Docker</span><span class="tag">GitHub Actions</span>
    <span class="tag">Nginx</span><span class="tag">HTTPS</span>
  </div>
  <table>
    <tr><td>Version</td><td>{version}</td></tr>
    <tr><td>Server</td><td>{host}</td></tr>
    <tr><td>Running since</td><td>{since}</td></tr>
  </table>
</body>
</html>"""


@app.get("/")
def index():
    return PAGE.format(
        version=APP_VERSION,
        host=socket.gethostname(),
        since=START_TIME.strftime("%Y-%m-%d %H:%M UTC"),
    )


@app.get("/health")
def health():
    """Used by Docker, the deploy pipeline and monitoring to check the app is up."""
    return jsonify(status="ok", version=APP_VERSION)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.getenv("PORT", "8000")))
