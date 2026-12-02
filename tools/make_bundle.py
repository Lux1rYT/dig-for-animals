"""Build build/sync/bundle.json from a Rojo project file.

Studio pulls this bundle over localhost (tools/sync.luau) so scripts can be
updated in an open place without the Rojo plugin. It follows the subset of
Rojo's rules this project uses: X.server.luau -> Script, X.client.luau ->
LocalScript, X.luau -> ModuleScript, directories -> Folder.

Usage: python tools/make_bundle.py [project.json]
"""
import io
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def classify(filename):
    if filename.endswith(".server.luau"):
        return filename[: -len(".server.luau")], "Script"
    if filename.endswith(".client.luau"):
        return filename[: -len(".client.luau")], "LocalScript"
    if filename.endswith(".luau"):
        return filename[: -len(".luau")], "ModuleScript"
    return None, None


def read(path):
    with io.open(path, encoding="utf-8") as handle:
        return handle.read().replace("\r\n", "\n")


def walk_dir(disk, path, entries):
    for name in sorted(os.listdir(disk)):
        full = os.path.join(disk, name)
        if os.path.isdir(full):
            walk_dir(full, path + [name], entries)
        else:
            inst, cls = classify(name)
            if cls:
                entries.append({"path": path + [inst], "class": cls, "source": read(full)})


def walk_tree(node, path, base, entries):
    for key, child in node.items():
        if key.startswith("$") or not isinstance(child, dict):
            continue
        here = path + [key]
        if "$path" in child:
            disk = os.path.join(base, child["$path"])
            if os.path.isdir(disk):
                walk_dir(disk, here, entries)
            else:
                _, cls = classify(os.path.basename(disk))
                if cls:  # scripts only: model files (e.g. AnimalModels.model.json) are not synced as scripts
                    entries.append({"path": here, "class": cls, "source": read(disk)})
        walk_tree(child, here, base, entries)


def main():
    project = sys.argv[1] if len(sys.argv) > 1 else "default.project.json"
    project_path = os.path.join(ROOT, project)
    with io.open(project_path, encoding="utf-8") as handle:
        tree = json.load(handle)["tree"]
    entries = []
    walk_tree(tree, [], os.path.dirname(project_path), entries)
    out_dir = os.path.join(ROOT, "build", "sync")
    os.makedirs(out_dir, exist_ok=True)
    with io.open(os.path.join(out_dir, "bundle.json"), "w", encoding="utf-8", newline="\n") as handle:
        json.dump({"entries": entries}, handle)
    print(f"{len(entries)} scripts, {sum(len(e['source']) for e in entries)} chars")


if __name__ == "__main__":
    main()
