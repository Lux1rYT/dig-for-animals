"""Writes one chunk that patches several ServerStorage.WorldGen modules from their old texts to the new ones, as
exact-once hunks with each module's length/checksum asserted before and after. Every module is patched in memory and
checked first; only when all of them check out are the Sources written, so a mismatch changes nothing.
A module already at its new text is left alone (the chunk can run twice).
A module with no file in <old dir> is new: the chunk adds it whole (or leaves it if it is already at the new text).
(handover/hub_stands, 2026-12-19: a copy of handover/tower/make_module_patches.py plus new modules.)
Use: python -I make_module_patches.py <old dir> <new dir> <out.luau> <Module> [<Module> ...]"""
import difflib
import os
import sys


def ck(b: bytes):
    k = 0
    for x in b:
        k = (k * 31 + x) % 2147483647
    return len(b), k


def read(path):
    return open(path, "rb").read().replace(b"\r\n", b"\n").decode("utf-8")


old_dir, new_dir, out_path, names = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
out = ["-- Module patches, made by handover/tower/make_module_patches.py: " + ", ".join(names) + ".",
       "local gen = game:GetService(\"ServerStorage\").WorldGen",
       "local function ck(s) local k = 0 for i = 1, #s do k = (k * 31 + string.byte(s, i)) % 2147483647 end return #s, k end",
       "local plan = {}",
       "local report = {}"]
for name in names:
    if not os.path.exists(os.path.join(old_dir, name + ".luau")):
        new = read(os.path.join(new_dir, name + ".luau"))
        assert "]==]" not in new
        l1, k1 = ck(new.encode())
        out += ["do",
                f"\tlocal m = gen:FindFirstChild(\"{name}\")",
                "\tlocal src = [==[\n" + new + "]==]",
                "\tlocal l, k = ck(src)",
                f"\tassert(l == {l1} and k == {k1}, \"{name}: the text in this chunk is damaged\")",
                "\tif m then",
                "\t\tassert(m:IsA(\"ModuleScript\"))",
                "\t\tlocal l0, k0 = ck((m.Source :: string):gsub(\"\\r\\n\", \"\\n\"))",
                f"\t\tassert(l0 == {l1} and k0 == {k1}, string.format(\"{name} is already here with another text: %d/%d\", l0, k0))",
                f"\t\ttable.insert(report, \"{name} already {l1}/{k1}\")",
                "\telse",
                "\t\tlocal fresh = Instance.new(\"ModuleScript\")",
                f"\t\tfresh.Name = \"{name}\"",
                "\t\tfresh.Source = src",
                "\t\ttable.insert(plan, { new = fresh })",
                f"\t\ttable.insert(report, \"{name} new {l1}/{k1}\")",
                "\tend",
                "end"]
        print(name, "new", l1, k1)
        continue
    old = read(os.path.join(old_dir, name + ".luau"))
    new = read(os.path.join(new_dir, name + ".luau"))
    ol, nl = old.splitlines(keepends=True), new.splitlines(keepends=True)
    hunks = []
    for group in difflib.SequenceMatcher(None, ol, nl, autojunk=False).get_grouped_opcodes(2):
        a, b = group[0][1], group[-1][2]
        c, d = group[0][3], group[-1][4]
        hunks.append(("".join(ol[a:b]), "".join(nl[c:d])))
    # dry run here, exactly as the Luau below does it
    src = old
    for n, (o, w) in enumerate(hunks):
        assert old.count(o) == 1 and src.count(o) == 1, f"{name} hunk {n} not unique; widen the context"
        assert "]==]" not in o and "]==]" not in w
        at = src.find(o)
        src = src[:at] + w + src[at + len(o):]
    assert src == new, name
    l0, k0 = ck(old.encode())
    l1, k1 = ck(new.encode())
    out += ["do",
            f"\tlocal m = gen:FindFirstChild(\"{name}\")",
            f"\tassert(m and m:IsA(\"ModuleScript\"), \"no WorldGen.{name}\")",
            "\tlocal src = (m.Source :: string):gsub(\"\\r\\n\", \"\\n\")",
            "\tlocal l0, k0 = ck(src)",
            f"\tif l0 == {l1} and k0 == {k1} then",
            f"\t\ttable.insert(report, \"{name} already {l1}/{k1}\")",
            "\telse",
            f"\t\tassert(l0 == {l0} and k0 == {k0}, string.format(\"{name} is not the text this patch expects: %d/%d (want {l0}/{k0})\", l0, k0))"]
    for o, w in hunks:
        out += ["\t\tdo",
                "\t\t\tlocal o, n = [==[\n" + o + "]==], [==[\n" + w + "]==]",
                "\t\t\tlocal at = string.find(src, o, 1, true)",
                f"\t\t\tassert(at and not string.find(src, o, at + 1, true), \"{name}: a hunk's old text is not there exactly once\")",
                "\t\t\tsrc = string.sub(src, 1, at - 1) .. n .. string.sub(src, at + #o)",
                "\t\tend"]
    out += ["\t\tlocal l1, k1 = ck(src)",
            f"\t\tassert(l1 == {l1} and k1 == {k1}, string.format(\"{name} after the hunks is %d/%d, want {l1}/{k1}\", l1, k1))",
            "\t\ttable.insert(plan, { m = m, src = src })",
            f"\t\ttable.insert(report, \"{name} {l0}/{k0} -> {l1}/{k1} ({len(hunks)} hunks)\")",
            "\tend",
            "end"]
    print(name, len(hunks), "hunks", l0, k0, "->", l1, k1)
out += ["-- every module checked: write them all, each as a fresh ModuleScript in the old one's place (require() caches a",
        "-- module per instance, so a new Source in the old instance would not run in this Studio session)",
        "for _, p in plan do",
        "\tif p.new then",
        "\t\tp.new.Parent = gen",
        "\t\tcontinue",
        "\tend",
        "\tlocal parent = p.m.Parent",
        "\tlocal fresh = p.m:Clone()",
        "\tfresh.Source = p.src",
        "\tp.m:Destroy()",
        "\tfresh.Parent = parent",
        "end",
        "return \"MODULE PATCHES OK: \" .. table.concat(report, \"; \")"]
open(out_path, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
