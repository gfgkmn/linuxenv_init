#!/usr/bin/env python
"""Convert the small Markdown man drafts in docs/man/*.1.md to roff (man(7)).

Handles only what the drafts use: '# name(1)', '## section', fenced code,
'- ' bullets, `code`, **bold**, '---'. Usage: md2man.py IN.md OUT.1
"""
import re, sys, datetime

def esc(s):
    s = s.replace("\\", "\\e").replace("-", "\\-")
    return s

def inline(s):
    s = esc(s)
    s = re.sub(r"`([^`]+)`", r"\\fB\1\\fR", s)
    s = re.sub(r"\*\*([^*]+)\*\*", r"\\fB\1\\fR", s)
    return ("\\&" + s) if s[:1] in ".'" else s

def convert(md):
    out, in_code = [], False
    for line in md.splitlines():
        if line.startswith("```"):
            out.append(".EE" if in_code else ".EX")
            in_code = not in_code
            continue
        if in_code:
            out.append(("\\&" if line[:1] in ".'" else "") + esc(line))
            continue
        m = re.match(r"# (\S+)\((\d)\)", line)
        if m:
            out.append(f'.TH "{m[1].upper()}" {m[2]} {datetime.date.today()} "linuxenv_init" "Local commands"')
            continue
        if line.startswith("## "):
            out.append(".SH " + inline(line[3:]))
        elif line.strip() == "---":
            out.append(".PP")
        elif line.startswith("- "):
            out += [".IP \\(bu 2", inline(line[2:])]
        elif not line.strip():
            out.append(".PP")
        else:
            if out and not out[-1].startswith("."):
                out.append(".br")
            out.append(inline(line))
    # collapse repeated paragraph macros
    res = []
    for l in out:
        if l == ".PP" and res and (res[-1].startswith((".PP", ".SH", ".TH"))):
            continue
        res.append(l)
    return "\n".join(res) + "\n"

if __name__ == "__main__":
    src, dst = sys.argv[1], sys.argv[2]
    open(dst, "w", encoding="utf-8").write(convert(open(src, encoding="utf-8").read()))
