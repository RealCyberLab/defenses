#!/usr/bin/env python3
# Real Cyber Lab - harmless door check (CVE-2026-143466)
# Uses one normal local connection. No attack code, no root needed.
import socket, sys

IPV6_ADDRFORM = 1  # the old kernel option the official fix removes

try:
    server = socket.create_server(("127.0.0.1", 0))
    client = socket.socket(socket.AF_INET6, socket.SOCK_STREAM)
except OSError as e:
    print(f"DOOR: CLOSED  (IPv6 sockets not available: {e.strerror})")
    sys.exit(0)

client.setsockopt(socket.IPPROTO_IPV6, socket.IPV6_V6ONLY, 0)
client.connect(("::ffff:127.0.0.1", server.getsockname()[1]))
try:
    client.setsockopt(socket.IPPROTO_IPV6, IPV6_ADDRFORM, socket.AF_INET)
    print("DOOR: OPEN    (the kernel still accepts the old option)")
except OSError as e:
    print(f"DOOR: CLOSED  (the kernel refuses the old option: {e.strerror})")
client.close(); server.close()
