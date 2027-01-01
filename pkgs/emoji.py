import json
import re
import sys
import xml.etree.ElementTree as ET

words = {}
for entry in ET.parse(sys.argv[2]).iter("annotation"):
    if entry.get("type") != "tts":
        words[entry.get("cp")] = entry.text.replace(" | ", " ").lower()

emoji = []
for line in open(sys.argv[1], encoding="utf-8"):
    match = re.match(r"[0-9A-F ]+; fully-qualified +# (\S+) E[\d.]+ (.+)", line)
    if match and "skin tone" not in match[2]:
        symbol = match[1]
        emoji.append([symbol, match[2].lower(), words.get(symbol) or words.get(symbol.replace("\ufe0f", ""), "")])
json.dump(emoji, sys.stdout, ensure_ascii=False, separators=(",", ":"))
