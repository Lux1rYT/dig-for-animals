# Makes the patch chunk that turns a place's PitDressing module (v6) into the gen file's (v7.1, the mesh kit).
# World chat, 2026-12-18. Usage: py -B make_pitmesh_chunk.py <v6 file> <v7 file> <out .luau>
# The chunk edits the ModuleScript in `TARGET` (default ServerStorage.WorldGen.PitDressing) with exact-once string hunks,
# asserting the checksum before and after (k = (k*31 + byte) % 2147483647 over LF text). Pasted through execute_luau.
import difflib
import sys


def ck(b: bytes):
    k = 0
    for c in b:
        k = (k * 31 + c) % 2147483647
    return len(b), k


def longstr(s: str) -> str:
    lvl = 2
    while ("]" + "=" * lvl + "]") in s:
        lvl += 1
    eq = "=" * lvl
    return "[" + eq + "[\n" + s + "]" + eq + "]"


def main():
    old_p, new_p, out_p = sys.argv[1:4]
    old = open(old_p, "rb").read().replace(b"\r\n", b"\n").decode("utf-8")
    new = open(new_p, "rb").read().replace(b"\r\n", b"\n").decode("utf-8")
    a = old.splitlines(keepends=True)
    b = new.splitlines(keepends=True)
    sm = difflib.SequenceMatcher(a=a, b=b, autojunk=False)
    ops = [op for op in sm.get_opcodes() if op[0] != "equal"]
    # the same number of context lines round every change, grown until every hunk's old text is unique; changes whose
    # context ranges meet become one hunk (the lines between them are equal, so old and new ranges shift together)
    for c in range(1, 40):
        spans = []
        for _, i1, i2, j1, j2 in ops:
            lo, hi = max(0, i1 - c), min(len(a), i2 + c)
            jlo, jhi = j1 - (i1 - lo), j2 + (hi - i2)
            if spans and lo <= spans[-1][1]:
                spans[-1] = (spans[-1][0], hi, spans[-1][2], jhi)
            else:
                spans.append((lo, hi, jlo, jhi))
        merged = [(lo, hi, "".join(a[lo:hi]), "".join(b[jlo:jhi])) for lo, hi, jlo, jhi in spans]
        if all(old.count(o) == 1 for _, _, o, _ in merged):
            break
    else:
        raise SystemExit("no unique context found")
    # applying in order must give the new text
    s = old
    for _, _, o, n in merged:
        assert s.count(o) == 1, "a hunk's old text is not unique after earlier hunks"
        s = s.replace(o, n, 1)
    assert s == new, "the hunks do not rebuild the new file"
    ol, ok = ck(old.encode("utf-8"))
    nl, nk = ck(new.encode("utf-8"))
    lines = [
        "-- 11_pitmesh: PitDressing v6 -> v7.1 (the mesh kit), made by make_pitmesh_chunk.py. World chat, 2026-12-18.",
        "-- Edits the ModuleScript TARGET; asserts the checksums before and after. Running it again reports 'already v7.1'.",
        "local TARGET = TARGET or game:GetService(\"ServerStorage\").WorldGen.PitDressing",
        "local function ck(s) local k = 0 for i = 1, #s do k = (k * 31 + string.byte(s, i)) % 2147483647 end return #s, k end",
        "local src = (TARGET.Source :: string):gsub(\"\\r\\n\", \"\\n\")",
        "local l0, k0 = ck(src)",
        f"if l0 == {nl} and k0 == {nk} then return \"PitDressing already v7.1 ({nl}/{nk})\" end",
        f"assert(l0 == {ol} and k0 == {ok}, string.format(\"PitDressing is not the v6 this chunk expects: %d/%d\", l0, k0))",
        "local function swap(o, n)",
        "\tlocal at = string.find(src, o, 1, true)",
        "\tassert(at and not string.find(src, o, at + 1, true), \"a hunk's old text is not there exactly once\")",
        "\tsrc = string.sub(src, 1, at - 1) .. n .. string.sub(src, at + #o)",
        "end",
    ]
    for _, _, o, n in merged:
        lines.append("swap(" + longstr(o) + ", " + longstr(n) + ")")
    lines += [
        "local l1, k1 = ck(src)",
        f"assert(l1 == {nl} and k1 == {nk}, string.format(\"PitDressing after the hunks is %d/%d, want {nl}/{nk}\", l1, k1))",
        "TARGET.Source = src",
        f"return \"PitDressing v7.1 written ({nl}/{nk}) to \" .. TARGET:GetFullName()",
    ]
    out = "\n".join(lines) + "\n"
    open(out_p, "w", encoding="utf-8", newline="\n").write(out)
    cl, ckk = ck(out.encode("utf-8"))
    print(f"{len(merged)} hunks; v6 {ol}/{ok} -> v7.1 {nl}/{nk}; chunk {out_p} {cl}/{ckk}")


main()
