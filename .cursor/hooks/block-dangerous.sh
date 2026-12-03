#!/bin/bash
exec python3 -c "$(cat <<'PY'
import json, re, sys

raw = sys.stdin.read()
try:
    data = json.loads(raw) if raw.strip() else {}
except json.JSONDecodeError:
    data = {}

command = str(data.get("command") or "")

def flags(segment):
    found = set()
    for token in segment.split():
        if token.startswith("--"):
            found.add(token)
        elif token.startswith("-") and not token.startswith("--"):
            found.update(token[1:])
    return found

def deny(reason):
    print(json.dumps({
        "permission": "deny",
        "user_message": reason,
        "agent_message": reason,
    }))
    raise SystemExit(0)

def argv(text):
    words = text.split()
    while words and words[0] in {"sudo", "command"}:
        words = words[1:]
    return words

segments = re.split(r"(?:&&|\|\||;|\n)", command)
for segment in segments:
    words = argv(segment.strip())
    if not words:
        continue
    head, rest = words[0], words[1:]
    if head == "rm":
        found = flags(" ".join(words))
        if ("r" in found or "--recursive" in found) and ("f" in found or "--force" in found):
            deny("Blocked rm -rf. The SDLC hook refuses recursive forced deletes.")
    if head == "git" and rest and rest[0] == "push":
        found = flags(" ".join(words))
        if "--force" in found or "--force-with-lease" in found or "f" in found:
            deny("Blocked git push --force. The SDLC hook refuses force pushes.")
    if head == "git" and rest and rest[0] == "reset" and "--hard" in rest:
        deny("Blocked git reset --hard. The SDLC hook refuses hard resets.")
    if head == "git" and rest and rest[0] == "clean":
        found = flags(" ".join(words))
        if "f" in found and "d" in found:
            deny("Blocked git clean -fd. The SDLC hook refuses forced cleans.")

print(json.dumps({"permission": "allow"}))
PY
)"
