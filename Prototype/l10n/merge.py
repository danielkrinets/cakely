#!/usr/bin/env python3
"""Merge l10n/<lang>.json translation files into Sources/Localizable.xcstrings.

Each <lang>.json maps catalog key -> value:
  "text"                                    plain string
  {"one": "...", "other": "..."}            plural variations
  {"format": "...", "<sub>": {cat: "..."}}  substitutions (argNum/formatSpecifier taken from "en")
Usage: python3 l10n/merge.py   (run from Prototype/)
"""
import json, pathlib, sys

root = pathlib.Path(__file__).resolve().parent.parent
catalog_path = root / "Sources" / "Localizable.xcstrings"
cat = json.loads(catalog_path.read_text())
strings = cat["strings"]

def unit(v):
    return {"stringUnit": {"state": "translated", "value": v}}

def build(key, value):
    if isinstance(value, str):
        return unit(value)
    if "format" in value:
        en = strings[key]["localizations"]["en"]["substitutions"]
        subs = {}
        for name, forms in value.items():
            if name == "format":
                continue
            subs[name] = {
                "argNum": en[name]["argNum"],
                "formatSpecifier": en[name]["formatSpecifier"],
                "variations": {"plural": {c: unit(s) for c, s in forms.items()}},
            }
        return {"stringUnit": {"state": "translated", "value": value["format"]}, "substitutions": subs}
    return {"variations": {"plural": {c: unit(s) for c, s in value.items()}}}

problems = 0
for f in sorted((root / "l10n").glob("*.json")):
    lang = f.stem
    data = json.loads(f.read_text())
    missing = [k for k in strings if k not in data and strings[k].get("shouldTranslate", True)]
    if missing:
        problems += len(missing)
        print(f"{lang}: {len(missing)} missing, e.g. {missing[:3]}", file=sys.stderr)
    for k, v in data.items():
        if k not in strings:
            print(f"{lang}: unknown key {k!r}", file=sys.stderr)
            continue
        strings[k].setdefault("localizations", {})[lang] = build(k, v)
    print(f"{lang}: {len(data)} strings")

catalog_path.write_text(json.dumps(cat, ensure_ascii=False, indent=2) + "\n")
sys.exit(1 if problems else 0)
