#!/usr/bin/env python3
"""Keeps the game's translations up to date.

The game's text is written in English straight in the scripts. Godot
translates it as it's shown, by looking each piece of text up in
translations/<language>.po (see scripts/lang.gd, which also fills in text
built from a pattern such as "Now %s keys a day.").

    python tools/translations.py pot         # write translations/messages.pot
    python tools/translations.py check es    # what's not in Spanish yet
    python tools/translations.py check es --missing   # ... and list it
    python tools/translations.py lint        # placeholders that don't match

`pot` collects every piece of English text in scripts/ that might be shown
(it can't tell for sure, so a few names and ids sneak in: leave those out
of a translation). Add new text to a language by copying its entry from the
.pot into the .po and filling in msgstr. `check` exits with 1 if a
translation's placeholders don't match its English (lint does the same for
every language): a %s or %d left out or added would show the wrong thing.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCRIPTS = ROOT / "scripts"
TRANSLATIONS = ROOT / "translations"

# A GDScript string literal: "..." with escapes. Triple-quoted strings in the
# scripts are PowerShell and the like, not text to show.
_STRING = re.compile(r'(?<![&^\w])"((?:[^"\\\n]|\\.)*)"')
# Two literals joined with + (on one line or across a line break).
_JOIN = re.compile(r'"[ \t]*(?:\\[ \t]*)?\n?\s*\+\s*(?:\\[ \t]*)?\n?\s*"(?=(?:[^"\\\n]|\\.)*"(?!\.))')
_ESCAPES = {"n": "\n", "t": "\t", '"': '"', "\\": "\\", "'": "'"}
# Placeholders as Godot's % formatting has them (and %1$s for a translation
# that reorders them, which lang.gd understands).
PLACEHOLDER = re.compile(r"%(?:(\d+)\$)?[-+ 0]*\d*(?:\.\d+)?([sdifxXc%])")

# Lines whose strings aren't text to show.
_NOT_TEXT = re.compile(
    r"Sfx\.play|has_method|\.call\(|connect\(|get_node|preload|load\(|"
    r"set_setting\(\"|settings\.get\(|\bid\s*=|\bprint|push_warning|push_error|printerr|"
    r"OS\.(?:execute|get_environment|create_process)|FileAccess|DirAccess|ProjectSettings|"
    r"add_theme_|get_theme_|theme_type_variation|RegEx|json|\.match\(|\.begins_with\(|\.ends_with\("
)


def _unescape(s):
    return re.sub(r"\\(.)", lambda m: _ESCAPES.get(m.group(1), m.group(0)), s)


def _looks_like_text(s):
    if not re.search(r"[A-Za-z]{2}", s):
        return False
    if re.search(r"res://|user://|https?://|\.(?:png|json|ogg|wav|gd|tscn|svg)\b", s):
        return False
    if re.fullmatch(r"[a-z0-9_:./-]+", s):  # an id, a key, a sound
        return False
    if re.fullmatch(r"[A-Z0-9_]+", s) and len(s) < 4:
        return False
    if re.fullmatch(r"(?:%[-+ 0]*\d*(?:\.\d+)?[sdif]|[\s,.:;()/+-])+", s):
        return False
    return True


def collect():
    """Every piece of text in the scripts: text -> [(file, line)]."""
    found = {}
    for path in sorted(SCRIPTS.rglob("*.gd")):
        source = path.read_text(encoding="utf-8")
        # Literals joined with + become one: that's the text that's shown.
        # Each line keeps the number it had, for the .pot.
        lines, numbers, at, number = [""], [1], 0, 1
        for m in list(_JOIN.finditer(source)) + [None]:
            before = source[at:m.start() if m else len(source)].split("\n")
            lines[-1] += before[0]
            for line in before[1:]:
                number += 1
                lines.append(line)
                numbers.append(number)
            if m:
                number += m.group(0).count("\n")
                at = m.end()
        in_triple = False
        for number, line in zip(numbers, lines):
            if line.count('"""') % 2:
                in_triple = not in_triple
                continue
            if in_triple or line.lstrip().startswith("#") or _NOT_TEXT.search(line):
                continue
            code = line.split(" #")[0] if '"' not in line.split(" #")[-1] else line
            for match in _STRING.finditer(code):
                text = _unescape(match.group(1))
                if _looks_like_text(text):
                    found.setdefault(text, []).append((path.relative_to(ROOT).as_posix(), number))
    return found


def _po_quote(s):
    s = s.replace("\\", "\\\\").replace('"', '\\"').replace("\t", "\\t")
    if "\n" not in s:
        return '"%s"' % s
    parts = s.split("\n")
    lines = ['""'] + ['"%s\\n"' % p for p in parts[:-1]] + (['"%s"' % parts[-1]] if parts[-1] else [])
    return "\n".join(lines)


def read_po(path):
    """msgid -> msgstr ("" if not translated yet)."""
    entries, msgid, parts, field = {}, "", [], None
    for raw in path.read_text(encoding="utf-8").split("\n") + [""]:
        line = raw.strip()
        if line.startswith('"') and field:
            parts.append(_po_unquote(line))
            continue
        if field == "msgstr":
            entries[msgid] = "".join(parts)
        field = None
        if line.startswith("msgid "):
            field, parts = "msgid", [_po_unquote(line[6:])]
        elif line.startswith("msgstr "):
            msgid = "".join(parts)
            field, parts = "msgstr", [_po_unquote(line[7:])]
    entries.pop("", None)  # the header
    return entries


def _po_unquote(s):
    return _unescape(s.strip()[1:-1])


def placeholders(s):
    """The values a text fills in, in the order they're filled in."""
    found = [(m.group(1), m.group(2)) for m in PLACEHOLDER.finditer(s) if m.group(2) != "%"]
    if any(index for index, _ in found):
        return sorted(((int(index or 0), kind) for index, kind in found))
    return [(i + 1, "d" if kind in "di" else kind) for i, (_, kind) in enumerate(found)]


def _kinds(s):
    return sorted("d" if k in "di" else k for _, k in placeholders(s))


def lint(language):
    bad = []
    for msgid, msgstr in read_po(TRANSLATIONS / f"{language}.po").items():
        if msgstr and _kinds(msgid) != _kinds(msgstr):
            bad.append((msgid, msgstr))
    return bad


def write_pot():
    found = collect()
    out = ['msgid ""', 'msgstr ""', '"Content-Type: text/plain; charset=UTF-8\\n"', ""]
    for text, places in sorted(found.items(), key=lambda item: item[1][0]):
        out.append("#: " + " ".join("%s:%d" % place for place in places[:4]))
        if placeholders(text):
            out.append("#, c-format")
        out.append("msgid " + _po_quote(text))
        out.append('msgstr ""')
        out.append("")
    (TRANSLATIONS / "messages.pot").write_text("\n".join(out), encoding="utf-8")
    print("%d pieces of text in translations/messages.pot" % len(found))


def check(language, show_missing):
    found = collect()
    done = {k for k, v in read_po(TRANSLATIONS / f"{language}.po").items() if v}
    by_file = {}
    for text, places in found.items():
        tally = by_file.setdefault(places[0][0], [0, 0, []])
        tally[1] += 1
        if text in done:
            tally[0] += 1
        else:
            tally[2].append(text)
    total = sum(t[1] for t in by_file.values())
    have = sum(t[0] for t in by_file.values())
    for name, (n, of, missing) in sorted(by_file.items(), key=lambda item: item[1][0] / item[1][1]):
        print("%4d of %4d  %s" % (n, of, name))
        if show_missing:
            for text in missing:
                print("      " + repr(text))
    print("%d of %d pieces of text in %s (%d%%)" % (have, total, language, 100 * have // max(total, 1)))
    bad = lint(language)
    for msgid, msgstr in bad:
        print("PLACEHOLDERS DON'T MATCH: %r -> %r" % (msgid, msgstr))
    return 1 if bad else 0


def main(argv):
    if len(argv) >= 1 and argv[0] == "pot":
        write_pot()
        return 0
    if len(argv) >= 2 and argv[0] == "check":
        return check(argv[1], "--missing" in argv)
    if len(argv) >= 1 and argv[0] == "lint":
        status = 0
        for po in sorted(TRANSLATIONS.glob("*.po")):
            for msgid, msgstr in lint(po.stem):
                print("%s: placeholders don't match: %r -> %r" % (po.name, msgid, msgstr))
                status = 1
        return status
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
