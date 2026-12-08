#!/usr/bin/env python3
"""Manage on-demand skill packs in ~/.agents/skill-packs/."""

import argparse
import os
import sys


def resolve_dirs(home_dir: str) -> tuple[str, str]:
    base = os.path.abspath(os.path.expanduser(home_dir))
    return (
        os.path.join(base, ".agents", "skills"),
        os.path.join(base, ".agents", "skill-packs"),
    )


def get_packs(packs_dir: str) -> dict[str, list[str]]:
    if not os.path.isdir(packs_dir):
        return {}
    packs: dict[str, list[str]] = {}
    for entry in sorted(os.listdir(packs_dir)):
        if entry.startswith("."):
            continue
        full = os.path.join(packs_dir, entry)
        if os.path.isdir(full):
            packs[entry] = [s for s in sorted(os.listdir(full)) if not s.startswith(".")]
    return packs


def cmd_list(args: argparse.Namespace) -> int:
    skills_dir, packs_dir = resolve_dirs(args.home)
    packs = get_packs(packs_dir)
    core_count = (
        len([s for s in os.listdir(skills_dir) if not s.startswith(".")])
        if os.path.isdir(skills_dir)
        else 0
    )
    print(f"Core skills (~/.agents/skills/): {core_count}")
    if not packs:
        print("No skill packs found.")
        return 0
    print("Available packs (~/.agents/skill-packs/):")
    total_packed = 0
    for name, skills in packs.items():
        print(f"  {name}: {len(skills)}")
        total_packed += len(skills)
    print(f"Total packed: {total_packed} (overall: {core_count + total_packed})")
    return 0


def cmd_link(args: argparse.Namespace) -> int:
    _, packs_dir = resolve_dirs(args.home)
    pack_dir = os.path.join(packs_dir, args.pack)
    if not os.path.isdir(pack_dir):
        print(f"Error: pack '{args.pack}' not found in {packs_dir}", file=sys.stderr)
        return 1

    target_repo = os.path.abspath(args.target_repo_dir)
    target_skills_dir = os.path.join(target_repo, ".agents", "skills")
    os.makedirs(target_skills_dir, exist_ok=True)

    linked = 0
    skipped = 0
    for skill in sorted(os.listdir(pack_dir)):
        if skill.startswith("."):
            continue
        src = os.path.join(pack_dir, skill)
        dst = os.path.join(target_skills_dir, skill)
        if os.path.lexists(dst):
            if os.path.islink(dst) and os.readlink(dst) == src:
                skipped += 1
            else:
                kind = "symlink" if os.path.islink(dst) else "existing repo-local skill"
                print(f"Skipping '{skill}' ({kind} already exists at {dst})")
                skipped += 1
            continue
        os.symlink(src, dst)
        linked += 1

    print(f"Linked pack '{args.pack}' into {target_skills_dir}: {linked} linked, {skipped} skipped.")
    return 0


def cmd_unlink(args: argparse.Namespace) -> int:
    _, packs_dir = resolve_dirs(args.home)
    pack_dir = os.path.abspath(os.path.join(packs_dir, args.pack))
    pack_prefix = pack_dir + os.sep

    target_repo = os.path.abspath(args.target_repo_dir)
    target_skills_dir = os.path.join(target_repo, ".agents", "skills")
    if not os.path.isdir(target_skills_dir):
        print(f"Nothing to unlink: {target_skills_dir} does not exist.")
        return 0

    removed = 0
    for entry in sorted(os.listdir(target_skills_dir)):
        full = os.path.join(target_skills_dir, entry)
        if not os.path.islink(full):
            continue
        link_target = os.readlink(full)
        if not os.path.isabs(link_target):
            link_target = os.path.abspath(os.path.join(target_skills_dir, link_target))
        else:
            link_target = os.path.abspath(link_target)
        if link_target.startswith(pack_prefix):
            os.unlink(full)
            removed += 1

    print(f"Unlinked pack '{args.pack}' from {target_skills_dir}: {removed} symlinks removed.")
    return 0


def cmd_restore_all(args: argparse.Namespace) -> int:
    skills_dir, packs_dir = resolve_dirs(args.home)
    if not os.path.isdir(packs_dir):
        print("Nothing to restore: ~/.agents/skill-packs/ does not exist.")
        return 0

    os.makedirs(skills_dir, exist_ok=True)
    packs = get_packs(packs_dir)
    restored = 0
    skipped = 0
    for pack_name, skills in packs.items():
        pack_dir = os.path.join(packs_dir, pack_name)
        for skill in skills:
            src = os.path.join(pack_dir, skill)
            dst = os.path.join(skills_dir, skill)
            if os.path.lexists(dst):
                print(
                    f"Skipping '{skill}' from pack '{pack_name}': already exists in {skills_dir}",
                    file=sys.stderr,
                )
                skipped += 1
                continue
            os.rename(src, dst)
            restored += 1
        if not os.listdir(pack_dir):
            os.rmdir(pack_dir)

    print(f"Restored {restored} skills to {skills_dir} ({skipped} skipped).")
    return 0 if skipped == 0 else 1


def main() -> int:
    parser = argparse.ArgumentParser(
        prog="agent-skill-pack",
        description="Manage on-demand skill packs in ~/.agents/skill-packs/",
    )
    parser.add_argument(
        "--home",
        default="~",
        help="Override home directory containing .agents/ (default: ~)",
    )
    sub = parser.add_subparsers(dest="command", required=True)

    p_list = sub.add_parser("list", help="List available skill packs and counts")
    p_list.set_defaults(func=cmd_list)

    p_link = sub.add_parser("link", help="Symlink a pack into a target repo's .agents/skills/")
    p_link.add_argument("pack", help="Pack name")
    p_link.add_argument("target_repo_dir", nargs="?", default=".", help="Target repository directory (default: .)")
    p_link.set_defaults(func=cmd_link)

    p_unlink = sub.add_parser("unlink", help="Remove pack symlinks from a target repo's .agents/skills/")
    p_unlink.add_argument("pack", help="Pack name")
    p_unlink.add_argument("target_repo_dir", nargs="?", default=".", help="Target repository directory (default: .)")
    p_unlink.set_defaults(func=cmd_unlink)

    p_restore = sub.add_parser("restore-all", help="Move all packed skills back into ~/.agents/skills/")
    p_restore.set_defaults(func=cmd_restore_all)

    args = parser.parse_args()
    return args.func(args)


if __name__ == "__main__":
    sys.exit(main())
