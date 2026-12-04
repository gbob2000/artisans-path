import sys, docx
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
d=docx.Document(sys.argv[1])
for t in d.tables:
    tblPr=t._tbl.tblPr
    b=OxmlElement('w:tblBorders')
    for e in ('top','left','bottom','right','insideH','insideV'):
        el=OxmlElement(f'w:{e}'); el.set(qn('w:val'),'single'); el.set(qn('w:sz'),'4'); el.set(qn('w:color'),'999999'); b.append(el)
    tblPr.append(b)
d.save(sys.argv[1])

# Smaller code font so fewer lines wrap (wrapping is visual only; copy/paste keeps real lines).
from docx.shared import Pt
d = docx.Document(sys.argv[1])
for name in ("Source Code", "Verbatim Char"):
    try: d.styles[name].font.size = Pt(8)
    except KeyError: pass
d.save(sys.argv[1])
