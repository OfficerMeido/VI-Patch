import re,struct,subprocess
P='../patches.h'
t=open(P,newline='').read(); EOL='\r\n' if '\r\n' in t else '\n'
if 'gCRM[]' in t: raise SystemExit('gCRM already in patches.h: run breast/gen.py first (it starts from patches.h.orig)')
code=open('mandy.bin','rb').read()
BASE=0xe808000                       # RVA of the block (runtime 0xEC08000)
sym={}
for l in subprocess.run(['nm','mandy.elf'],capture_output=True,text=True).stdout.split('\n'):
    p=l.split()
    if len(p)==3: sym[p[2]]=int(p[0],16)-0x400000
assert sym['guard']>=BASE and sym['guard']<BASE+len(code)
# hook 1 calls 'entry' (start of .texta: saves the registers, takes the script lock, runs the swap step); the XML build had it at 0x936B3C0
HOOK1,HOOK1_ORIG=0x6c7c29b,bytes.fromhex('e8b04d38f9')      # call script lock (0x401050) -> entry
HOOK2,HOOK2_ORIG=0x5c38f5f,bytes.fromhex('4889df31f6')      # mov rdi,rbx / xor esi,esi (5 B) -> jmp guard
for rva,o in ((HOOK1,HOOK1_ORIG),(HOOK2,HOOK2_ORIG)):      # the stock bytes as shipped by the other groups
    assert re.search(r'\{0x%x, 5, "%s"'%(rva,o.hex()),t),hex(rva)
h1=b'\xe8'+struct.pack('<i',sym['entry']-(HOOK1+5)); h2=b'\xe9'+struct.pack('<i',sym['guard']-(HOOK2+5))
def fmt(rva,new,orig=None,comment=''):
    orig=orig if orig is not None else b'\0'*len(new)
    return '  {0x%x, %d, "%s", "%s"},%s'%(rva,len(new),orig.hex(),new.hex(),comment)+EOL
body=''
for k in range(0,len(code),2000): body+=fmt(BASE+k,code[k:k+2000])
body+='#if CRMV & 1'+EOL+fmt(HOOK2,h2,HOOK2_ORIG,'   /* guard: remembers the wardrobe request */')+'#endif'+EOL
body+='#if CRMV & 2'+EOL+fmt(HOOK1,h1,HOOK1_ORIG,'   /* script lock call -> the swap code (last line: live-safe) */')+'#endif'+EOL
blk=('#ifndef CRMV'+EOL+'#define CRMV 3   /* bisect: 1 = guard hook, 2 = call hook */'+EOL+'#endif'+EOL+'/* Combat Ready Mandy (vipatch.txt "Combat Ready Mandy"): play as Mandy instead of Lucia by spawning a real Mandy ped like the Leonida Model Changer.'+EOL+
     '   The standalone PPSA38500.xml entry "Mandy replaces Lucia (Leonida method)" (23.18-w1), relinked into the payload\'s own memory block (mandy/). Payload only.'+EOL+
     '   Hooks the same two game sites as "No clothing" / "Mandy replaces Lucia" / "Vicky replaces Lucia": those are switched off when this one is on. */'+EOL+
     'static const struct pline gCRM[] = {'+EOL+body+'};'+EOL)
i=t.index('static const struct pline gNB[]'); t=t[:i]+blk+t[i:]
m=re.search(r'  \{"Vicky replaces Lucia", 0, [^\r\n]*\},\r?\n',t); assert m
t=t[:m.end()]+'  {"Combat Ready Mandy", 0, sizeof gCRM / sizeof gCRM[0], gCRM},'+EOL+t[m.end():]
open(P,'w',newline='').write(t)
print('gCRM: %d B code in %d lines at RVA %#x..%#x, guard %#x, hooks %s %s'%(len(code),(len(code)+1999)//2000,BASE,BASE+len(code),sym['guard'],h1.hex(),h2.hex()))
