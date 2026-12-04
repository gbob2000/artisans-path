"""Generate the manual-build fallback (control/property lists) from the .pa.yaml screens.
Usage: python3 tools/yaml2tables.py powerapps/screens/scrHome.pa.yaml [...] > out.md"""
import sys, yaml

INSERT = {
    "GroupContainer:AutoLayout": "Insert > Layout > Vertical container (or Horizontal container, as LayoutDirection says)",
    "GroupContainer:ManualLayout": "Insert > Layout > Container",
    "Label": "Insert > Text label (classic)",
    "Classic/Button": "Insert > Button (Classic)",
    "Classic/TextInput": "Insert > Text input (Classic)",
    "Classic/CheckBox": "Insert > Checkbox (Classic)",
    "Classic/DropDown": "Insert > Drop down (Classic)",
    "Gallery:Vertical": "Insert > Vertical gallery (choose the Blank layout)",
}

def kind(c):
    t = c["Control"].split("@")[0]
    v = c.get("Variant")
    return INSERT.get(f"{t}:{v}", INSERT.get(t, t)), t

def emit(name, c, parent, depth):
    how, t = kind(c)
    where = f"inside **{parent}**" if parent else "directly on the screen"
    print(f"{'#'*min(6,4)} {name}\n")
    print(f"*{t.replace('Classic/','')}*, {where}. How to add it: {how}.\n")
    longs = []
    for k, v in (c.get("Properties") or {}).items():
        v = str(v).strip()
        if "\n" in v or len(v) > 90:
            print(f"- **{k}**: see formula below")
            longs.append((k, v))
        else:
            print(f"- **{k}**: `{v}`")
    print()
    for k, v in longs:
        print(f"**{name}.{k}**\n\n```\n{v}\n```\n")
    for ch in c.get("Children") or []:
        for n, cc in ch.items():
            emit(n, cc, name, depth + 1)

for p in sys.argv[1:]:
    for item in yaml.safe_load(open(p)):
        for n, c in item.items():
            emit(n, c, None, 0)
