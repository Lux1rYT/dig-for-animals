"""Writes module sources into a COPY of a saved place file (binary .rbxl), offline.

  py inject_modules.py <in.rbxl> <out.rbxl> Name=path.luau [Name=path.luau ...]

Run it with a Python that has the `zstandard` package. Blender's own has it:
"C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe".

Why: since the Studio update of 2026-12-17, execute_luau refuses requests to 127.0.0.1, so modules cannot be loaded
from a local server through it. The method is the props chat's (its test tool for Blossom Valley v2).

CAUTION: this edits the raw place file format, which Roblox does not document or support, so a Studio update can break
it. Keep a backup, use it only on the world chat's own place, let Studio save the file again afterwards, and compare the
result with the backup (done 2026-12-17: only the intended scripts and the new kit differed). Pasting the source through
execute_luau with a checksum is the safer way for a few small modules.

Each Name must be the name of exactly one ModuleScript in the place (make an empty one in Studio first for a new
module). Only the Source property of the ModuleScripts is rewritten; every other chunk is copied byte for byte. The
input is never written to. Close the place in Studio first, and check the checksums this prints after opening the copy:
k = (k * 31 + byte) % 2147483647 over the source.
"""
import struct
import sys

ZSTD = b'\x28\xb5\x2f\xfd'


def lz4(src, size):
    out, i = bytearray(), 0
    while i < len(src):
        token = src[i]
        i += 1
        n = token >> 4
        if n == 15:
            while True:
                b = src[i]
                i += 1
                n += b
                if b != 255:
                    break
        out += src[i:i + n]
        i += n
        if i >= len(src):
            break
        off = src[i] | src[i + 1] << 8
        i += 2
        n = token & 15
        if n == 15:
            while True:
                b = src[i]
                i += 1
                n += b
                if b != 255:
                    break
        n += 4
        p = len(out) - off
        if off >= n:
            out += out[p:p + n]
        else:
            for k in range(n):
                out.append(out[p + k])
    assert len(out) == size, (len(out), size)
    return bytes(out)


def unpack(chunk):
    _, packed, size, body, _ = chunk
    if packed == 0:
        return body
    if body[:4] == ZSTD:
        import zstandard
        return zstandard.ZstdDecompressor().decompress(body, max_output_size=size)
    return lz4(body, size)


def checksum(b):
    k = 0
    for c in b:
        k = (k * 31 + c) % 2147483647
    return k


def main():
    src, dst, pairs = sys.argv[1], sys.argv[2], [a.split('=', 1) for a in sys.argv[3:]]
    assert src != dst and pairs, __doc__
    raw = open(src, 'rb').read()
    assert raw[:8] == b'<roblox!', 'not a binary place file'
    pos, chunks = 32, []
    while pos < len(raw):
        packed, size = struct.unpack('<II', raw[pos + 4:pos + 12])
        n = 16 + (packed or size)
        chunks.append([raw[pos:pos + 4], packed, size, raw[pos + 16:pos + n], raw[pos:pos + n]])
        pos += n
    modules = []
    for ch in chunks:
        if ch[0] == b'INST':
            d = unpack(ch)
            tid, n = struct.unpack('<II', d[:8])
            if d[8:8 + n] == b'ModuleScript':
                modules.append(tid)
    assert len(modules) == 1, f'{len(modules)} ModuleScript classes'
    props = {}
    for ch in chunks:
        if ch[0] != b'PROP':
            continue
        d = unpack(ch)
        tid, n = struct.unpack('<II', d[:8])
        name = d[8:8 + n].decode()
        if tid == modules[0] and name in ('Name', 'Source'):
            o, values = 8 + n + 1, []
            while o < len(d):
                size, = struct.unpack('<I', d[o:o + 4])
                values.append(d[o + 4:o + 4 + size])
                o += 4 + size
            props[name] = (ch, d[:8 + n + 1], values)
    names, sources = props['Name'][2], props['Source'][2]
    assert len(names) == len(sources), (len(names), len(sources))
    print(len(names), 'module scripts')
    for name, path in pairs:
        at = [i for i, x in enumerate(names) if x.decode() == name]
        assert len(at) == 1, f'{name}: {len(at)} modules of that name'
        new = open(path, 'rb').read().replace(b'\r\n', b'\n')
        old = sources[at[0]]
        sources[at[0]] = new
        print(f'{name}: {len(old)} -> {len(new)} bytes, checksum {checksum(new)}')
    ch, head, _ = props['Source']
    d = head + b''.join(struct.pack('<I', len(v)) + v for v in sources)
    ch[4] = b'PROP' + struct.pack('<III', 0, len(d), 0) + d
    open(dst, 'wb').write(raw[:32] + b''.join(c[4] for c in chunks))
    print('written', dst)


if __name__ == '__main__':
    main()
