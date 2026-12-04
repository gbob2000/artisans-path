"""Insert a blank line before a list that directly follows a paragraph (pandoc needs it)."""
import re, sys
for p in sys.argv[1:]:
    L = open(p).read().split("\n"); out = []; fence = False; n = 0
    item = re.compile(r"^\s*([-*]|\d+\.)\s")
    for i, l in enumerate(L):
        if l.startswith("```"): fence = not fence
        if not fence and item.match(l) and out:
            prev = out[-1]
            if prev.strip() and not item.match(prev) and not prev.startswith("|") and not prev.startswith(" ") and not prev.startswith(">"):
                out.append(""); n += 1
        out.append(l)
    open(p, "w").write("\n".join(out)); print(p, "fixed", n)
