"""Writes a chunk that patches ServerStorage.WorldGen.<Module> from one text to another, as exact-once hunks with the
length/checksum asserted before and after (the pit dressing chunks' form).
Use: python -I make_patch_chunk.py <old.luau> <new.luau> <out.luau> <Module>"""
import difflib
import sys


def ck(b: bytes):
    k = 0
    for x in b:
        k = (k * 31 + x) % 2147483647
    return len(b), k


NAME = sys.argv[4]
old = open(sys.argv[1], "rb").read().replace(b"\r\n", b"\n").decode("utf-8")
new = open(sys.argv[2], "rb").read().replace(b"\r\n", b"\n").decode("utf-8")
ol, nl = old.splitlines(keepends=True), new.splitlines(keepends=True)
hunks = []
# changes closer than 4 lines share one hunk (two lines of context each side), so hunks never overlap
for group in difflib.SequenceMatcher(None, ol, nl, autojunk=False).get_grouped_opcodes(2):
    a, b = group[0][1], group[-1][2]
    c, d = group[0][3], group[-1][4]
    hunks.append(("".join(ol[a:b]), "".join(nl[c:d])))
# make each old text unique by widening its context
for n, (o, w) in enumerate(hunks):
    assert old.count(o) == 1, f"hunk {n} not unique; widen the context"
l0, k0 = ck(old.encode())
l1, k1 = ck(new.encode())
out = [f"-- {NAME} patch {l0}/{k0} -> {l1}/{k1} ({len(hunks)} hunks), made by make_patch_chunk.py.",
       f"local TARGET = game:GetService(\"ServerStorage\").WorldGen.{NAME}",
       "local function ck(s) local k = 0 for i = 1, #s do k = (k * 31 + string.byte(s, i)) % 2147483647 end return #s, k end",
       "local src = (TARGET.Source :: string):gsub(\"\\r\\n\", \"\\n\")",
       "local l0, k0 = ck(src)",
       f"if l0 == {l1} and k0 == {k1} then return \"{NAME} already {l1}/{k1}\" end",
       f"assert(l0 == {l0} and k0 == {k0}, string.format(\"{NAME} is not the text this patch expects: %d/%d\", l0, k0))",
       "local function swap(o, n)",
       "\tlocal at = string.find(src, o, 1, true)",
       "\tassert(at and not string.find(src, o, at + 1, true), \"a hunk's old text is not there exactly once\")",
       "\tsrc = string.sub(src, 1, at - 1) .. n .. string.sub(src, at + #o)",
       "end"]
for o, w in hunks:
    assert "]==]" not in o and "]==]" not in w
    out.append("swap([==[\n" + o + "]==], [==[\n" + w + "]==])")
out += ["local l1, k1 = ck(src)",
        f"assert(l1 == {l1} and k1 == {k1}, string.format(\"{NAME} after the hunks is %d/%d, want {l1}/{k1}\", l1, k1))",
        "TARGET.Source = src",
        f"return \"{NAME} written ({l1}/{k1})\""]
open(sys.argv[3], "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
print(len(hunks), "hunks", l0, k0, "->", l1, k1)
