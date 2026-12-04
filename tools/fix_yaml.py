import re,sys,yaml
for p in sys.argv[1:]:
    out=[]
    for line in open(p).read().split('\n'):
        m=re.match(r'^(\s+)(\w+): (=.*)$',line)
        if m and (': ' in m.group(3) or ' #' in m.group(3)):
            ind,k,v=m.groups()
            out.append(f'{ind}{k}: |-'); out.append(f'{ind}  {v}')
        else: out.append(line)
    open(p,'w').write('\n'.join(out))
    try:
        d=yaml.safe_load(open(p)); print(p,'OK')
    except Exception as e: print(p,'ERR',e)
