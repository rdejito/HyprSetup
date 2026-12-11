#!/usr/bin/env python3
"""fastfetch-rice.py - rendering helper for local/bin/fastfetch-rice.

The entry point is a zsh script so that Python is never an ancestor of the
fastfetch process (fastfetch detects its Shell/Terminal modules by walking
the process tree and would otherwise report "python3"). This helper only
transforms already-captured fastfetch output:

  --measure               print the max visible line width of stdin
  --render --mode MODE    center the logo block when stacked (mode=top or
                          --user-top), wrap lines wider than --cols, and
                          center the whole block in a --cols-wide terminal
"""

import re
import sys
import unicodedata

ANSI_RE = re.compile(r"\x1b\[[0-9;?]*[ -/]*[@-~]")


def char_width(ch):
    if not ch:
        return 0
    if unicodedata.combining(ch) or ch == "\ufe0f":
        return 0
    if unicodedata.east_asian_width(ch) in ("W", "F"):
        return 2
    return 1  # includes Nerd Font private-use icons and NBSP (1 cell in kitty)


def visible_width(s):
    return sum(char_width(c) for c in ANSI_RE.sub("", s))


def atoms(s):
    """Split s into (escape-prefix, char) atoms, plus a trailing sentinel atom
    holding any escapes that follow the last visible character."""
    out, pos, pending = [], 0, ""
    for m in ANSI_RE.finditer(s):
        for c in s[pos:m.start()]:
            out.append((pending, c))
            pending = ""
        pending += m.group(0)
        pos = m.end()
    for c in s[pos:]:
        out.append((pending, c))
        pending = ""
    out.append((pending, ""))
    return out


def wrap_line(line, width):
    """Wrap one line (with ANSI escapes) to at most `width` visible columns,
    breaking at spaces where possible. Colour state is re-applied on
    continuation lines."""
    items = atoms(line)
    if sum(char_width(c) for _, c in items) <= width:
        return [line]
    enriched, active = [], ""
    for esc, c in items:
        enriched.append((esc, c, active))
        if esc:
            active = esc

    def render(a, b):
        prefix = enriched[a][2] if a > 0 else ""
        return prefix + "".join(esc + c for esc, c, _ in enriched[a:b])

    result, start, n = [], 0, len(enriched)
    while start < n:
        w, i, last_space = 0, start, -1
        while i < n:
            cw = char_width(enriched[i][1])
            if w + cw > width and i > start:
                break
            w += cw
            if enriched[i][1] == " ":
                last_space = i
            i += 1
            if w >= width:
                break
        if i >= n:
            result.append(render(start, n))
            break
        if last_space > start:
            result.append(render(start, last_space))
            start = last_space + 1
        else:
            result.append(render(start, i))
            start = i
    return result


def center_logo(lines):
    """Center the logo block (leading lines before the title) over the
    widest line. Falls back to detecting NBSP-indented leading lines when
    the output has no title line."""
    stripped = [ANSI_RE.sub("", l) for l in lines]
    plain = [s.replace("\xa0", " ") for s in stripped]
    end = next((i for i, p in enumerate(plain) if re.match(r"\s*\S+@\S+\s*$", p)), None)
    if end is None:
        end = 0
        while end < len(lines) and (stripped[end].strip() == "" or "\xa0" in stripped[end]):
            end += 1
    if end == 0:
        return lines
    logo_w = max(visible_width(l) for l in lines[:end])
    total_w = max(visible_width(l) for l in lines)
    pad = (total_w - logo_w) // 2
    if pad <= 0:
        return lines
    return [" " * pad + l if i < end else l for i, l in enumerate(lines)]


def render(lines, term_w):
    """Center the captured output as a block in the terminal (no border)."""
    content_w = max(visible_width(l) for l in lines)
    margin = " " * max(0, (term_w - content_w) // 2)
    return "\n".join(margin + l for l in lines)


def main(argv):
    mode, cols, user_top, measure = "side", 80, False, False
    i = 0
    while i < len(argv):
        a = argv[i]
        if a == "--measure":
            measure = True
        elif a == "--mode" and i + 1 < len(argv):
            mode = argv[i + 1]
            i += 1
        elif a == "--cols" and i + 1 < len(argv):
            try:
                cols = int(argv[i + 1])
            except ValueError:
                pass
            i += 1
        elif a == "--user-top":
            user_top = True
        i += 1

    data = sys.stdin.buffer.read().decode("utf-8", "surrogateescape")
    lines = data.splitlines()
    if measure:
        print(max((visible_width(l) for l in lines), default=0))
        return 0
    if not lines:
        return 0
    out = "\n".join(lines)
    try:
        if mode == "top" or user_top:
            lines = center_logo(lines)
        if cols >= 10:
            if max(visible_width(l) for l in lines) > cols:
                wrapped = []
                for l in lines:
                    wrapped.extend(wrap_line(l, cols) or [""])
                lines = wrapped
            out = render(lines, cols)
    except Exception:
        out = "\n".join(lines)  # rendering failed: plain output beats a traceback
    sys.stdout.buffer.write((out + "\n").encode("utf-8", "surrogateescape"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
