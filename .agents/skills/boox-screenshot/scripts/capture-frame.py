import argparse
import time
import urllib.parse
import urllib.request
from pathlib import Path


def capture_frame(url):
    opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))
    deadline = time.monotonic() + 10
    frame = bytearray()

    with opener.open(url, timeout=5) as stream:
        while time.monotonic() < deadline and len(frame) < 16 * 1024 * 1024:
            chunk = stream.read1(65536)
            if not chunk:
                break

            frame.extend(chunk)
            start = frame.find(b"\xff\xd8")
            end = frame.find(b"\xff\xd9", start + 2) if start >= 0 else -1
            if end >= 0:
                return frame[start : end + 2]

    raise ValueError("No complete JPEG frame received from BooxDrop.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Capture one BooxDrop screen frame.")
    parser.add_argument("address", help="BooxDrop screen-sharing page address")
    parser.add_argument("output", type=Path, help="Where to save the JPEG")
    arguments = parser.parse_args()
    stream_url = urllib.parse.urljoin(arguments.address, "/mjpeg")

    try:
        arguments.output.write_bytes(capture_frame(stream_url))
    except (OSError, ValueError) as error:
        parser.exit(1, f"Could not capture {stream_url}: {error}\n")
