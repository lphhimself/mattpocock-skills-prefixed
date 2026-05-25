from pathlib import Path
import re
import shutil

PREFIX = "mattpocock-"
ROOT = Path("skills")

for skill_md in ROOT.glob("*/*/SKILL.md"):
    skill_dir = skill_md.parent
    old_name = skill_dir.name

    if old_name.startswith(PREFIX):
        continue

    new_name = PREFIX + old_name
    new_dir = skill_dir.parent / new_name

    print(f"{old_name} -> {new_name}")

    text = skill_md.read_text()

    # Update metadata name:
    text = re.sub(
        r"(?m)^name:\s*(.+)$",
        f"name: {new_name}",
        text,
        count=1,
    )

    # Update slash command self references
    text = text.replace(f"/{old_name}", f"/{new_name}")

    shutil.move(str(skill_dir), str(new_dir))
    (new_dir / "SKILL.md").write_text(text)