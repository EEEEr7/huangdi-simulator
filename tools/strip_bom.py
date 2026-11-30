import io
import sys

paths = sys.argv[1:]
for p in paths:
    raw = io.open(p, "rb").read()
    if raw.startswith(b"\xef\xbb\xbf"):
        io.open(p, "wb").write(raw[3:])
        print("bom removed", p)
    else:
        print("clean", p)
