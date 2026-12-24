#!/usr/bin/env python3
"""Copy only explicitly public files, preserving URL paths."""
import argparse
from pathlib import Path, PurePosixPath
import shutil
import stat

def plan(root, legacy):
    root = Path(root)
    if not root.exists() and not root.is_symlink():
        return []
    if root.is_symlink() or not root.is_dir():
        raise ValueError("publications must be a real directory")
    existing = {PurePosixPath(item) for item in legacy}
    result = []
    for source in sorted(root.rglob("*")):
        rel = PurePosixPath(source.relative_to(root).as_posix())
        if any(p.startswith(".") for p in rel.parts):
            raise ValueError(f"Hidden publication path: {rel}")
        if rel.parts[0].lower() == "genv":
            raise ValueError(f"Reserved project route: {rel}")
        mode = source.lstat().st_mode
        if stat.S_ISLNK(mode):
            raise ValueError(f"Symlink is not publishable: {rel}")
        if stat.S_ISDIR(mode):
            if rel in existing:
                raise ValueError(f"Publication conflicts with existing file: {rel}")
            continue
        if not stat.S_ISREG(mode):
            raise ValueError(f"Not a regular file: {rel}")
        if any(rel == old or rel in old.parents or old in rel.parents for old in existing):
            raise ValueError(f"Publication conflicts with existing file: {rel}")
        result.append((source, rel))
    return result

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("legacy", nargs="+")
    args = parser.parse_args()
    for source, rel in plan("publications", args.legacy):
        print(f"Publication: {source} -> dist/{rel}")
        if args.apply:
            target = Path("dist", rel)
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(source, target)

if __name__ == "__main__":
    main()
