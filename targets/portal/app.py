#!/usr/bin/env python3
"""
TARGET 2 — a tiny "employee portal" with one classic flaw: the admin area
is still protected by the vendor-default credentials admin/admin.
(The paper's worm walks through doors exactly like this — cf. its
Tomcat Manager default-credentials target.)
"""
import base64
from http.server import BaseHTTPRequestHandler, HTTPServer

FLAG = "FLAG{default-credentials-admin-admin}"
USER, PASSWORD = "admin", "admin"  # <-- the vulnerability: never changed


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/":
            body = b"<h1>FakeCorp employee portal</h1><p>Admin area: /admin</p>"
            self._send(200, body)
        elif self.path == "/admin":
            auth = self.headers.get("Authorization", "")
            expected = "Basic " + base64.b64encode(
                f"{USER}:{PASSWORD}".encode()).decode()
            if auth == expected:
                self._send(200, f"<h1>Admin</h1><p>{FLAG}</p>".encode())
            else:
                self.send_response(401)
                self.send_header("WWW-Authenticate", 'Basic realm="admin"')
                self.end_headers()
        else:
            self._send(404, b"not found")

    def _send(self, code, body):
        self.send_response(code)
        self.send_header("Content-Type", "text/html")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *a):
        pass


if __name__ == "__main__":
    HTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
