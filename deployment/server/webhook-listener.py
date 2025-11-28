#!/usr/bin/env python3

"""

Fichier de déploiement générer par GPT dans le cadre du déploiement sur https://tarot-africain.rgld.fr

"""


import hmac
import hashlib
import json
import subprocess
import os
from http.server import HTTPServer, BaseHTTPRequestHandler
from datetime import datetime

# Configuration
WEBHOOK_SECRET = os.environ.get('WEBHOOK_SECRET', '')
DEPLOY_SCRIPT = '/mnt/30 - Dev/20 - Projects/projet_UE_dev_mobile_tarot_africain/deployment/server/deploy.sh'
LOG_FILE = '/var/log/tarot-africain-webhook.log'
PORT = 9000

def log(message):
    """Log message to file and console"""
    timestamp = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
    log_message = f"[{timestamp}] {message}\n"
    print(log_message.strip())
    with open(LOG_FILE, 'a') as f:
        f.write(log_message)

def verify_signature(payload, signature):
    """Verify the webhook signature"""
    if not WEBHOOK_SECRET:
        log("WARNING: No webhook secret configured!")
        return True

    if not signature:
        return False

    expected_signature = 'sha256=' + hmac.new(
        WEBHOOK_SECRET.encode(),
        payload,
        hashlib.sha256
    ).hexdigest()

    return hmac.compare_digest(expected_signature, signature)

class WebhookHandler(BaseHTTPRequestHandler):
    def log_message(self, format, *args):
        """Override to use custom logging"""
        return

    def do_POST(self):
        """Handle POST requests from GitHub Actions"""
        try:
            content_length = int(self.headers.get('Content-Length', 0))
            payload = self.rfile.read(content_length)
            signature = self.headers.get('X-Hub-Signature-256', '')

            log(f"Received webhook request from {self.client_address[0]}")

            if not verify_signature(payload, signature):
                try:
                    self.send_response(401)
                    self.send_header('Content-Type', 'text/plain')
                    self.end_headers()
                    self.wfile.write(b'Invalid signature')
                    self.wfile.flush()
                except (BrokenPipeError, ConnectionResetError):
                    pass
                log("ERROR: Invalid signature!")
                return

            try:
                data = json.loads(payload.decode('utf-8'))
                log(f"Webhook data: {json.dumps(data, indent=2)}")

                log("Triggering deployment script...")
                result = subprocess.run(
                    ['/bin/bash', DEPLOY_SCRIPT],
                    capture_output=True,
                    text=True,
                    timeout=300
                )

                # Try to send response, but don't fail if connection is closed
                try:
                    if result.returncode == 0:
                        self.send_response(200)
                        self.send_header('Content-Type', 'text/plain')
                        self.end_headers()
                        self.wfile.write(b'Deployment triggered successfully')
                        self.wfile.flush()
                    else:
                        self.send_response(500)
                        self.send_header('Content-Type', 'text/plain')
                        self.end_headers()
                        self.wfile.write(b'Deployment failed')
                        self.wfile.flush()
                except (BrokenPipeError, ConnectionResetError, OSError):
                    log("Client disconnected before receiving response (this is normal)")

                # Log after attempting to send response
                if result.returncode == 0:
                    log("Deployment successful!")
                    log(f"Output: {result.stdout}")
                else:
                    log(f"Deployment failed with code {result.returncode}")
                    log(f"Error: {result.stderr}")

            except json.JSONDecodeError:
                try:
                    self.send_response(400)
                    self.send_header('Content-Type', 'text/plain')
                    self.end_headers()
                    self.wfile.write(b'Invalid JSON')
                    self.wfile.flush()
                except (BrokenPipeError, ConnectionResetError):
                    pass
                log("ERROR: Invalid JSON payload")
            except subprocess.TimeoutExpired:
                try:
                    self.send_response(500)
                    self.send_header('Content-Type', 'text/plain')
                    self.end_headers()
                    self.wfile.write(b'Deployment timeout')
                    self.wfile.flush()
                except (BrokenPipeError, ConnectionResetError):
                    pass
                log("ERROR: Deployment script timeout")
            except Exception as e:
                try:
                    self.send_response(500)
                    self.send_header('Content-Type', 'text/plain')
                    self.end_headers()
                    self.wfile.write(f'Error: {str(e)}'.encode())
                    self.wfile.flush()
                except (BrokenPipeError, ConnectionResetError):
                    pass
                log(f"ERROR: {str(e)}")
        except (BrokenPipeError, ConnectionResetError):
            log("Connection closed by client (this is normal)")

    def do_GET(self):
        """Health check endpoint"""
        self.send_response(200)
        self.send_header('Content-Type', 'text/plain')
        self.end_headers()
        self.wfile.write(b'Webhook listener is running')
        self.wfile.flush()

if __name__ == '__main__':
    if not WEBHOOK_SECRET:
        log("WARNING: WEBHOOK_SECRET environment variable not set!")

    server = HTTPServer(('localhost', PORT), WebhookHandler)
    log(f"Starting webhook listener on port {PORT}...")

    try:
        server.serve_forever()
    except KeyboardInterrupt:
        log("Shutting down webhook listener...")
        server.shutdown()
