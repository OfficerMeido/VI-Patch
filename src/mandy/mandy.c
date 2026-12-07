/* Mandy replaces Lucia - Leonida-style: spawn a real Mandy ped and CHANGE_PLAYER_PED to it.
 * PPSA38500 01.002.001. All addresses are runtime addresses (eboot vaddr + 0x400000). */
typedef unsigned char u8; typedef unsigned short u16; typedef unsigned int u32;
typedef unsigned long long u64; typedef unsigned long uptr;

#define LUCIA_HASH  0x6b13b6b43f959856ULL
#define MANDY_HASH  0x95460bfdb3907738ULL
#define LOCAL_PED   0x0e0dbcb0UL
#define REG_COUNT   0x0e961804UL
#define REG_BUCKETS 0x0e961808UL
#define F_ENTITY_FROM_HANDLE 0x00accc70UL
#define F_HANDLE_FROM_ENTITY 0x00c962f0UL
#define F_PED_CREATE   0x057a8970UL
#define F_PED_INIT     0x023cd9a0UL
#define F_PED_REL      0x01c32910UL
#define F_APP_START    0x01d07e80UL
#define F_APP_CREATE   0x02ec0430UL
#define F_APP_RELEASE  0x02eee7d0UL
#define F_TICKER 0x05712b80UL
#define HUD_OBJ  0x0b3b1b18UL
#define HUD_READY 0x0b3a9500UL
#define FRAME_IDX 0x0eab6fe8UL
#define N_VEH_PED_IS_IN 0x6eeeb50UL
#define N_COORDS        0x6f5d2e0UL
#define N_SET_COORDS    0x6f753e0UL
#define N_DELETE_PED    0x7033b20UL
#define N_PLAYER_PED_ID 0x707c1d0UL
#define N_CHANGE_PED    0x707c7a0UL
#define N_APP_READY     0x6fadd30UL
#define N_MODEL_LOADED  0x70d0cd0UL
#define N_MODEL_VALID   0x70d1c90UL
#define N_REQ_MODEL     0x70d1e10UL
#define N_IS_PED_MODEL  0x70d2250UL
#define N_MODEL_DONE    0x70d6590UL
#define N_APPLY_OUTFIT  0x06facbf0UL
#define F_LOCK        0x00401050UL
#define F_UNLOCK      0x00401000UL
#define SCRIPT_LOCK   0x0eab6f10UL
#define APP_LOCK      0x0b4f8b50UL
#define APP_SLOTS     0x0b506570UL
#define APP_SLOTCNT   0x0b50656cUL
#define PED_POOL      0x0e0ece80UL
#define F_AP_ALLOC    0x02da9870UL
#define F_AP_FILL     0x02dac4b0UL
#define F_AP_FREE     0x02dabd90UL
#define F_AP_APPLY    0x06048470UL
#define F_AP_BUSY     0x03b764f0UL
#define CB_PED        0x080b09d0UL
#define CB_COPY8      0x049ec6e0UL
#define CB_NOOP       0x004012d0UL
#define CB_COMMIT     0x080af3b0UL
#define CB_COPY4      0x00896e40UL
#define F_ASSET_LOOKUP  0x031509d0UL
#define F_ASSET_REQUEST 0x01d08520UL
#define MANDY_STREAM    0xefe7506bu

/* state: same footprint (0xec0a0c0..0xec0a0d3) the old Mandy cave used, plus a 16-byte token slot after it */
typedef struct { uptr lastped; u32 calls; u8 busy, stage, swaps, retries; u32 wait; u8 token[16]; u8 fb; u8 done; u8 pad2[2]; u32 outfit; u32 orig[4]; u32 dg_t6, dg_rem, dg_s9, dg_res, late, dg_rc, dg_kc, dg_rl, dg_rk, dg_rd, dg_np, snapn, snap[128], dg_ty, dg_any, dsn_n, dsn[128], mode, tscms, latems; u64 t0; } State;   /* mode: wardrobe fix-up mode, written by the payload from mandywardrobe.txt (0 first+late pass, 1 off, 2 only when something is missing, 3 late pass only) */   /* dg_*: diagnostics read by the payload (logged as "Mandy state") */
#define ST ((volatile State*)0xec0a0c0UL)

#define GATE      30     /* frames with Lucia as a stable player ped before the first swap */
#define REGATE    15     /* same, once a swap already worked this session (re-swap after a load/respawn) */
#define WAITMAX   400    /* frames to wait for streaming */
#define MAXSWAPS  10
#define LATEWAIT  24     /* frames before the second (late) wardrobe fix-up */

typedef struct { const u64* args; void* result; int argc; u32 dcount; u8 data[0x30]; } Ctx;
typedef struct { u64 s[4]; } NR;
typedef struct { u64 lo; u32 hi; } Tok;
typedef struct { u8 b[64]; } Args64;

__attribute__((noinline)) static void zero(void* p, u32 n){ volatile u8* d=p; for(u32 i=0;i<n;i++) d[i]=0; }
__attribute__((noinline)) static void copy(void* p, const void* q, u32 n){ u8* d=p; const u8* s=q; for(u32 i=0;i<n;i++) d[i]=s[i]; }

static inline u64 rdtsc(void){ u32 lo,hi; __asm__ volatile("rdtsc":"=a"(lo),"=d"(hi)); return ((u64)hi<<32)|lo; }
static inline float fbits(u32 b){ float f; __asm__("movd %1,%0":"=x"(f):"r"(b)); return f; }
static NR nat(uptr h, const u64* a, int n){
    u64 e[4]={0,0,0,0}; NR r; Ctx c; zero(&r,sizeof r); zero(&c,sizeof c);
    c.args = a ? a : e; c.result=&r; c.argc=n;
    ((void(*)(Ctx*))h)(&c); return r;
}
static u64 nat1(uptr h,u64 a){ u64 v[1]={a}; return nat(h,v,1).s[0]; }
__attribute__((noinline,section(".text.c"))) static u64 nat2(uptr h,u64 a,u64 b){ u64 v[2]={a,b}; return nat(h,v,2).s[0]; }

__attribute__((noinline,section(".text.c"))) static u32 reg_index(u64 hash){
    u32 count=*(u32*)REG_COUNT; if(!count) return 0;
    u8* b=(u8*)REG_BUCKETS + (hash%count)*0x58;
    u32 n=*(u32*)(b+4); u64* keys=*(u64**)(b+8); u32* vals=*(u32**)(b+0x18);
    if(!n||!keys||!vals) return 0;
    for(u32 i=0;i<n;i++){
        if(keys[i]!=hash) continue;
        u32 v=vals[i]; u32 ec=*(u32*)(b+0x24); u32* ex=*(u32**)(b+0x28);
        if(ex&&ec) for(u32 j=0;j<ec;j++) if(!((ex[j]^v)&0x3fffff)) return 0;
        v&=0x3fffff; return v==0x3fffff?0:v;
    }
    return 0;
}
static uptr ent_ptr(const u64* id){ if(!(id[0]|id[1])) return 0; return ((uptr(*)(const u64*))F_ENTITY_FROM_HANDLE)(id); }
__attribute__((noinline,section(".text.e"))) static u64 set_pos(const u64* id,float x,float y,float z){
    u32 a[16]; zero(a,sizeof a);
    *(u64*)&a[0]=id[0]; *(u64*)&a[2]=id[1];
    ((float*)a)[4]=x; ((float*)a)[5]=y; ((float*)a)[6]=z; a[7]=0; a[8]=0x4e6e6b28u;
    return nat(N_SET_COORDS,(u64*)a,8).s[0];
}
__attribute__((noinline,section(".text.c"))) static void ped_delete(u64* id){
    u64 c[2]={id[0],id[1]};
    if((c[0]|c[1]) && ent_ptr(c)){ u64 a[1]={(u64)(uptr)c}; nat(N_DELETE_PED,a,1); }
    id[0]=id[1]=0;
}

__attribute__((noinline,section(".text.d"))) static uptr create_ped(u32 index,uptr cam,const float* pos){
    _Alignas(32) u8 p[0x400]; zero(p,sizeof p);
    copy(p+0x10,(void*)(cam+0x40),0x30);
    float q[3]={pos[0]+fbits(0x3fc00000u),pos[1],pos[2]}; copy(p+0x40,q,12);
    *(u16*)(p+0)=1; *(u32*)(p+4)=7; *(u16*)(p+8)=6; *(u32*)(p+0xc)=index;
    copy(p+0x54,(const void*)ST->token,12);
    p[0x64]=1; p[0x69]=1;
    *(u64*)(p+0x78)=0x0dffffffffULL; *(u32*)(p+0xa4)=0x10; *(u32*)(p+0x10c)=0x1ffff;
    *(u64*)(p+0x128)=0xffffffff0001ffffULL; *(u32*)(p+0x15c)=0x0001ffffu; *(u32*)(p+0x160)=0; *(u32*)(p+0x164)=0x0001ffffu; *(u32*)(p+0x168)=0xffffffffu;
    uptr ped=((uptr(*)(void*))F_PED_CREATE)(p);
    if(ped) ((void(*)(uptr,int,int))F_PED_INIT)(ped,0,0);
    uptr aux=*(uptr*)(p+0x130);
    if(aux) ((void(*)(uptr,void*))F_PED_REL)(aux,p+0x130);
    uptr ref=*(uptr*)(p+0x110);
    if(ref>0x100000 && (ref>>39)==0) (*(void(***)(uptr))(ref))[2](ref);
    return ped;
}

/* on-screen feed message "MANDY: <code>" (letter codes, see notes) built from immediates (code pages are execute-only) */
__attribute__((noinline,section(".text.c"))) static void msg(char c){ (void)c; }   /* HUD messages removed (they were diagnostics) */
__attribute__((noinline,section(".text.e"))) static void fail(char why){ msg(why); nat1(N_MODEL_DONE,MANDY_HASH); ST->stage=0; ST->calls=0; if(ST->swaps<255) ST->swaps++; }

void stage9(void);
static u32 polluted(u32 K,u32 L);
static u32 req_items(u32 h,u32** a);
#ifndef F_SET_ITEM
#define F_SET_ITEM      0x060349e0UL
#endif
/* the save had real items on Lucia (a hat, picked clothes): put them ON Mandy's look. Never apply Lucia's own request: that brings Lucia back and uses the request up */
__attribute__((noinline,section(".text.z"))) static void merge_saved(u32 outfit,u32 L){
    const u32 BASE=0x44e21c90u, SHORTS=0xf7b47268u; u32 *la; u32 lc=req_items(L,&la), real=0, hs=0;
    for(u32 i=0;i<lc;i++){ if(la[i*2+1]==BASE) continue; real++; if(la[i*2]==SHORTS) hs=1; ((u8(*)(const u32*,u32,int,int))F_SET_ITEM)(&la[i*2],outfit,0,0); }
    if(real && !hs){ u32 pr[2]; pr[0]=SHORTS; pr[1]=BASE; ((u8(*)(const u32*,u32,int,int))F_SET_ITEM)(pr,outfit,0,0); }   /* the save had no shorts on: keep them off */
}

static void pdiag(u32 K,u32 L);
/* runs unlocked (natives take the locks themselves) */

/* ---- outfit "preset": capture a ped's full outfit into an appearance request, apply it to another ped later ---- */
typedef struct { const void* ctx; uptr invoke, copy, destroy; } Closure;
#define SECC __attribute__((noinline,section(".text.c")))
#define SECF __attribute__((noinline,section(".text.b")))
SECC static void lk(uptr o){ ((void(*)(uptr))F_LOCK)(o); }
SECC static void unlk(uptr o){ ((void(*)(uptr))F_UNLOCK)(o); }
SECC static u32 slot_claim(u32 h){
    u32 ok=0; lk(APP_LOCK);
    u32 idx=(u16)h;
    if(idx < *(u32*)APP_SLOTCNT){
        u8* sl=(u8*)APP_SLOTS+(uptr)idx*0x80;
        if(*(u16*)(sl+0x78)==(u16)(h>>16) && !sl[0x7c]){
            u32 busy = *(u32*)sl && (((u8(*)(u64,u32))F_AP_BUSY)(*(u64*)sl,*(u32*)(sl+8))&1);
            if(!busy){ sl[0x7b]=1; ok=1; }
        }
    }
    unlk(APP_LOCK); return ok;
}
/* pool handle + parking tag of a ped (same maths as the No clothing cave) */
SECF static u32 ped_handle(uptr ped,u32* handle,u32* tag){
    uptr pool=*(uptr*)PED_POOL; if(!pool) return 0;
    u32 isz=*(u32*)(pool+8); if(!isz) return 0;
    uptr idx=((ped-*(uptr*)pool)/isz)&0x1ffff;
    uptr refs=*(uptr*)(pool+0x20); if(!refs) return 0;
    *handle=(((u32*)refs)[idx]&0xfffe0000u)|(u32)idx; *tag=((u32)idx&0x7f)|0x80; return 1;
}
/* identity of a ped: pointer + pool generation, so a new ped reusing the same address after a load/respawn is detected */
__attribute__((noinline,section(".text.g"))) static u64 pedkey(uptr ped){ u32 h,t; if(!ped||!ped_handle(ped,&h,&t)) return (u64)ped; return (u64)ped^((u64)h<<32); }
SECF static u32 capture(uptr ped){            /* returns request handle, 0xFFFF on failure */
    u32 h,tag; if(!ped_handle(ped,&h,&tag)) return 0xFFFF;
    u8 shared=0; h=0xFFFF;
    ((void(*)(u32*,u8*,int))F_AP_ALLOC)(&h,&shared,2);
    if((u16)h==0xFFFF) return 0xFFFF;
    if(!slot_claim(h) || !(((u8(*)(uptr,u32,int))F_AP_FILL)(ped,h,2)&1)){ if(!shared) ((void(*)(u32))F_AP_FREE)(h); return 0xFFFF; }
    ((u8*)APP_SLOTS)[(uptr)(u16)h*0x80+0x60]=(u8)tag;
    return h;
}
__attribute__((noinline,section(".text.i"))) static u32 apply_to(uptr ped,u32 req){
    u32 ph,tag; if(!ped_handle(ped,&ph,&tag)) return 0;
    ((u8*)APP_SLOTS)[(uptr)(u16)req*0x80+0x60]=2;
    slot_claim(req);
    u32 block[3]={ph,req,req};
    Closure on_load={block,CB_PED,CB_COPY8,CB_NOOP};
    Closure on_done={&block[2],CB_COMMIT,CB_COPY4,CB_NOOP};
    ((void(*)(u32,int,Closure,Closure))F_AP_APPLY)(req,1,on_load,on_done);
    return 1;
}

/* keep Mandy's face/appearance dependency streamed (VI-Patch cave 0x936ac29 / Leonida nc_mandy_stream) */
__attribute__((noinline,section(".text.f"))) static void mstream(void){
    u64 sl[8]; for(int i=0;i<8;i++) sl[i]=0;
    u32* sid=(u32*)((u8*)sl+0x18);
    if(!((u64(*)(u64,u32*,u32))F_ASSET_LOOKUP)(MANDY_HASH,sid,0)) return;
    lk(SCRIPT_LOCK);
    ((void(*)(void*,u32*,void*,u32,u32,u32,u32,void*))F_ASSET_REQUEST)(&sl[0],sid,&sl[1],MANDY_STREAM,6,1,1,&sl[4]);
    unlk(SCRIPT_LOCK);
}
__attribute__((noinline,section(".text.f"))) static void finish(u32 ok){ ST->orig[3]=0; ST->stage=0; ST->done=1; ST->lastped=pedkey(*(volatile uptr*)LOCAL_PED); ST->calls=0; *(volatile u64*)(void*)ST->orig = ok ? (u64)*(volatile uptr*)LOCAL_PED : 0; if(ok){ ST->swaps=0; ST->pad2[0]=1; } else if(ST->swaps<255) ST->swaps++; }
/* stages 4-5: save Mandy's full outfit as a preset, switch back to the real Lucia ped, delete the temporary Mandy ped, load the preset on Lucia */
__attribute__((noinline,section(".text.b"))) static void step2(void){
    u32 stage=ST->stage;
    if(stage==4){
        u32 w4=++ST->wait; if((w4&7)==1) mstream();
        if(w4<4) return;
        u64 orig[2]; copy(orig,(void*)ST->orig,16);
        NR cur=nat(N_PLAYER_PED_ID,0,0);
        if(!ent_ptr(orig)){ msg('I'); finish(0); return; }
        uptr mp=ent_ptr(cur.s); u32 req=0xFFFF;
        u32 kreq=0xFFFF, lreq=0xFFFF; uptr lp0=ent_ptr(orig);
        if(mp){ lk(SCRIPT_LOCK); req=capture(mp); kreq=capture(mp); lreq=capture(lp0); unlk(SCRIPT_LOCK); }
        if((u16)req==0xFFFF){ msg('N'); finish(0); return; }   /* could not save the outfit: stay as Mandy */
        ST->outfit=req; ST->orig[2]=((u16)kreq==0xFFFF)?0:kreq; *(volatile u32*)(void*)ST->token=((u16)lreq==0xFFFF)?0:lreq; ST->pad2[1]=(u8)polluted(ST->orig[2],*(volatile u32*)(void*)ST->token);
        u64 pa[3]={cur.s[0],cur.s[1],1}; NR pv=nat(N_COORDS,pa,3); float pos[3]; copy(pos,&pv,12);
        u64 ch[6]={0,orig[0],orig[1],0,0,0};
        if(!nat(N_CHANGE_PED,ch,6).s[0]){ msg('I'); finish(0); return; }
        set_pos(orig,pos[0],pos[1],pos[2]);
        if(cur.s[0]|cur.s[1]) ped_delete(cur.s);
        ST->stage=5; ST->wait=0; return;
    }
    /* stage 5 */
    u32 w=++ST->wait; if((w&7)==1) mstream();
    if(w<14) return;
    NR pl=nat(N_PLAYER_PED_ID,0,0); uptr lp=ent_ptr(pl.s);
    if(!lp){ if(w>150){ msg('L'); finish(0); } return; }
    pdiag(ST->orig[2],*(volatile u32*)(void*)ST->token); lk(SCRIPT_LOCK); u32 pol=ST->pad2[1], ok=0;
    if(pol) merge_saved(ST->outfit,*(volatile u32*)(void*)ST->token);
    ok=apply_to(lp,ST->outfit); unlk(SCRIPT_LOCK);
    msg(ok?(pol?'R':'M'):'L'); if(!ok) ST->pad2[1]=0; finish(ok);
}

static void step(void){
    u32 stage=ST->stage;
    if(stage==9){ stage9(); return; }
    if(stage==7){ mstream(); ST->stage=0; return; }
    if(stage>=4){ step2(); return; }
    if(stage==0){
        NR pl=nat(N_PLAYER_PED_ID,0,0); if(!(pl.s[0]|pl.s[1])) return;
        u64 a[3]={pl.s[0],pl.s[1],0};
        NR v=nat(N_VEH_PED_IS_IN,a,3); if(v.s[0]|v.s[1])return;
        if(!(nat2(N_MODEL_VALID,MANDY_HASH,0)&1)||!(nat2(N_IS_PED_MODEL,MANDY_HASH,0)&1)){ msg('B'); ST->swaps=MAXSWAPS; return; }
        msg('A'); nat2(N_REQ_MODEL,MANDY_HASH,0); ST->wait=0; ST->retries=0; ST->stage=1; return;
    }
    if(stage==1){
        u32 w=++ST->wait;
        if(!(nat2(N_MODEL_LOADED,MANDY_HASH,0)&1)){
            if(w>WAITMAX){ fail('C'); return; }
            if(w%30==0) nat2(N_REQ_MODEL,MANDY_HASH,0);
            return;
        }
        Tok t=((Tok(*)(u64,int))F_APP_CREATE)(MANDY_HASH,0);
        *(u64*)(void*)ST->token=t.lo; *(u32*)(void*)(ST->token+8)=t.hi;
        if(!(u32)t.lo){ fail('D'); return; }
        u8 z[16]; zero(z,16); Args64 args; zero(&args,sizeof args);
        ((void(*)(Tok*,int,void*,Args64))F_APP_START)((Tok*)(void*)ST->token,0,z,args);
        ST->stage=3; ST->wait=0; return;
    }
    if(stage==3){
        Tok* t=(Tok*)(void*)ST->token;
        if(nat2(N_APP_READY,t->lo,t->hi)&1){ ST->stage=2; ST->retries=0; return; }
        if(++ST->wait>WAITMAX){ ((void(*)(Tok*))F_APP_RELEASE)(t); fail('E'); }
        return;
    }
    if(stage!=2){ ST->stage=0; return; }
    /* stage 2: spawn Mandy and become her (same as Leonida's become) */
    NR pl=nat(N_PLAYER_PED_ID,0,0);
    if(!(pl.s[0]|pl.s[1])||!ent_ptr(pl.s)) { return; }
    u64 pa[3]={pl.s[0],pl.s[1],1};
    NR pv=nat(N_COORDS,pa,3); float pos[3]; copy(pos,&pv,12);
    uptr cam=*(uptr*)LOCAL_PED; u32 index=reg_index(MANDY_HASH);
    uptr ped= (cam&&index)? create_ped(index,cam,pos):0;
    if(!ped){ if(ST->retries++<10) return; ((void(*)(Tok*))F_APP_RELEASE)((Tok*)(void*)ST->token); fail('F'); return; }
    ((void(*)(Tok*))F_APP_RELEASE)((Tok*)(void*)ST->token);
    u64 ent[2]={0,0}; ((void(*)(uptr,u64*,int))F_HANDLE_FROM_ENTITY)(ped,ent,2);
    nat1(N_MODEL_DONE,MANDY_HASH);
    u64 ch[6]={0,ent[0],ent[1],0,0,0};
    if(!nat(N_CHANGE_PED,ch,6).s[0]){ msg('G'); ped_delete(ent); ST->stage=0; ST->calls=0; if(ST->swaps<255) ST->swaps++; return; }
    set_pos(ent,pos[0],pos[1],pos[2]);
    if(ent_ptr(pl.s)) set_pos(pl.s,pos[0]+fbits(0x3fc00000u),pos[1],pos[2]);
    copy((void*)ST->orig,pl.s,16);
    msg('H'); ST->stage=4; ST->wait=0;
}

/* runs UNDER the game's lock (like the original Mandy cave): validate the local ped, decide whether to act.
 * Returns 1 when step() should run (and marks busy). */
__attribute__((used)) u32 mandy_check(void){
    u8 fb=*(volatile u8*)FRAME_IDX & 1;       /* run at most once per frame, like Leonida's script_hook */
    if(fb==ST->fb) return 0;
    ST->fb=fb;
    if(ST->busy) return 0;
    if(ST->token[13]){ ST->token[13]=0; if(ST->done && ST->mode!=1){ ST->retries=0; if(ST->stage!=7){ ST->stage=9; ST->wait=0; ST->late=(ST->mode==3); ST->t0=rdtsc(); }   /* a pass already waiting keeps its timer: the wardrobe preview fires requests nonstop */ } }
    if(ST->stage){ ST->busy=1; return 1; }
    uptr ped=*(uptr*)LOCAL_PED;
    if(!ped){ ST->lastped=0; ST->calls=0; return 0; }
    uptr vt=*(uptr*)ped; if(!vt) return 0;
    if(!(((u8(*)(uptr,u32))(*(uptr*)(vt+0x10)))(ped,0x94821659u)&1)) return 0;   /* must be a ped */
    u64 key=pedkey(ped);
    if(key!=ST->lastped){ ST->lastped=key; ST->calls=0; ST->done=0; ST->swaps=0; ST->pad2[1]=0; ST->orig[3]=0; *(volatile u64*)(void*)ST->orig=0; }   /* new ped (load, respawn, script swap) */
    uptr mi=*(uptr*)(ped+0x20); if(!mi){ ST->calls=0; return 0; }
    if(*(u64*)(mi+0x60)!=LUCIA_HASH){ ST->calls=0; return 0; }
    if(ST->done){ if(((++ST->calls)&63)==0){ ST->stage=7; ST->busy=1; return 1; } return 0; }
    if(ST->calls<(ST->pad2[0]?REGATE:GATE)){ ST->calls++; return 0; }
    if(ST->swaps>=MAXSWAPS) return 0;
    ST->busy=1; return 1;
}
__attribute__((used)) void mandy_act(void){ step(); ST->busy=0; }

/* entry: replaces the `call 0x401050` (lock) in the PLAYER_PED_ID handler. Same pattern as the original cave:
 * take the lock, inspect, release, then fall through to the original lock call. */
__asm__(".section .text.entry,\"ax\"\n.globl entry\nentry:\n"
 "push %rbx\npush %rdi\npush %rsi\npush %rdx\npush %rcx\npush %r8\npush %r9\npush %r10\npush %r11\npush %rax\n"
 "sub $8,%rsp\n"
 "movabs $0x401050,%r11\ncall *%r11\n"
 "call mandy_check\n"
 "mov %eax,%ebx\n"
 "mov 0x48(%rsp),%rdi\n"
 "movabs $0x401000,%r11\ncall *%r11\n"
 "test %ebx,%ebx\njz 1f\n"
 "call mandy_act\n"
 "1:\n"
 "add $8,%rsp\n"
 "pop %rax\npop %r11\npop %r10\npop %r9\npop %r8\npop %rcx\npop %rdx\npop %rsi\npop %rdi\npop %rbx\n"
 "movabs $0x401050,%r11\njmp *%r11\n.text\n");

/* ---- wardrobe fix-up (Leonida Outfit Changer pattern) ----
 * A story script rebuilds the player's outfit from Lucia's data (type 6 request) when the player changes clothes, so Mandy's head/hair/body
 * are lost. Its request is compiled/started long before the apply function, so it can't be edited there. Instead the hook at 0x5c38f5f
 * (XML 0x06038f5f, rbx = ped, r14 = request entry) only records that a type 6 request is being applied to the ped we dressed as Mandy.
 * A few frames later (stage 9) we take the ped's CURRENT look (Lucia + the new clothes) into a fresh request, force Mandy's non-clothing
 * items from her outfit record 0x8241e9c0 onto it with SET_ITEM, and apply it again. The nine clothing slots are left alone. */
#define F_SET_ITEM      0x060349e0UL
#define SECH __attribute__((noinline,section(".text.j")))
/* items of a request: array of 8-byte {slot, variant} pairs at entry+0x50, count at entry+0x4c (see SET_ITEM) */
__attribute__((noinline,section(".text.i"))) static u32 req_items(u32 h,u32** a){
    *a=0; u32 idx=(u16)h; if(!h||idx>=*(u32*)APP_SLOTCNT) return 0;
    u8* sl=(u8*)APP_SLOTS+(uptr)idx*0x80; if(*(u16*)(sl+0x78)!=(u16)(h>>16)) return 0;
    *a=*(u32**)(sl+0x50); return *a ? *(u32*)(sl+0x4c) : 0;
}
__attribute__((noinline,section(".text.d"))) static u32 find_var(const u32* a,u32 n,u32 item){ for(u32 i=0;i<n;i++) if(a[i*2]==item) return a[i*2+1]; return 0xFFFFFFFFu; }
/* K = parked copy of Mandy's look, L = parked copy of Lucia's original look (both taken at swap time).
 * R = the ped's current look (Lucia + the clothes the player just chose), taken into a fresh request.
 * The request's item array is rebuilt in this order: first all of Mandy's items (K), then every item of R that is NOT part of Lucia's
 * original look (i.e. what the player added/changed). Items are keyed per garment, so a garment added later wins over Mandy's in the
 * same slot (as seen when Mandy's items were appended after the player's). Then R is applied. */

__attribute__((noinline,section(".text.h"))) static void remember(uptr ped,const u32* buf,u32 rc,const u32* la,u32 lc){
    const u32 BASE=0x44e21c90u, SHORTS=0xf7b47268u; u32 M=ST->orig[3];
    u32 m2=0xFFFF; u8 sh2=0; ((void(*)(u32*,u8*,int))F_AP_ALLOC)(&m2,&sh2,2);
    if((u16)m2==0xFFFF) return;
    if(slot_claim(m2) && (((u8(*)(uptr,u32,int))F_AP_FILL)(ped,m2,2)&1)){
        *(u32*)((u8*)APP_SLOTS+(uptr)(u16)m2*0x80+0x4c)=0;
        for(u32 j=0;j<rc;j++){ u32 it=buf[j*2],vr=buf[j*2+1]; if(vr!=BASE && it!=SHORTS && find_var(la,lc,it)!=vr) ((u8(*)(const u32*,u32,int,int))F_SET_ITEM)(&buf[j*2],m2,0,0); }
        if(M) ((void(*)(u32))F_AP_FREE)(M);
        ST->orig[3]=m2;
    } else if(!sh2) ((void(*)(u32))F_AP_FREE)(m2);
}
__attribute__((noinline,section(".text.b"))) static u32 misscount(const u32* ka,u32 kc,const u32* b,u32 n,const u32* ma,u32 mc){
    u32 miss=0; for(u32 i=0;i<kc;i++){ if(ka[i*2]==0xf7b47268u) continue; if(find_var(b,n,ka[i*2])!=ka[i*2+1]) miss++; }
    for(u32 i=0;i<mc;i++) if(find_var(b,n,ma[i*2])!=ma[i*2+1]) miss++;
    return miss;
}
/* a save made with this patch: the clothes Lucia is loaded with already hold most of Mandy's look, so L (taken at load) is no longer only Lucia's own look */
__attribute__((noinline,section(".text.y"))) static u32 polluted(u32 K,u32 L){
    const u32 BASE=0x44e21c90u; u32 *la; u32 lc=req_items(L,&la); (void)K;
    for(u32 i=0;i<lc;i++) if(la[i*2+1]!=BASE) return 1;   /* the game loaded Lucia in real wardrobe items: that is what it believes she wears, so show it */
    return 0;
}
/* did the wardrobe request(s) since the last fix-up touch this garment? (mask filled by the guard) */
__attribute__((noinline,section(".text.h"))) static void pdiag(u32 K,u32 L){
    const u32 BASE=0x44e21c90u; u32 *ka,*la; u32 kc=req_items(K,&ka), lc=req_items(L,&la); u32 nb=0,m=0,ln=0;
    if(kc&&lc) for(u32 i=0;i<kc;i++){ if(ka[i*2+1]==BASE) continue; nb++; if(find_var(la,lc,ka[i*2])==ka[i*2+1]) m++; }
    for(u32 i=0;i<lc;i++) if(la[i*2+1]!=BASE) ln++;
    nb=nb>35?35:nb; m=m>35?35:m; ln=ln>35?35:ln;
    msg(nb<10?'0'+nb:'a'+nb-10); msg(m<10?'0'+m:'a'+m-10); msg(ln<10?'0'+ln:'a'+ln-10);
}
/* pm = handle of the wardrobe request (with real items) that the guard saw: is this garment one of its real picks? */
/* 1.9.9j: the picks are copied by the guard at the moment the game applies the wardrobe request (the request itself is gone a frame later: np was always 0) */
static u32 *snap_a(u32* n){ u32 c=ST->snapn; if(c>64) c=64; *n=c; return (u32*)(void*)ST->snap; }
__attribute__((noinline,section(".text.y"))) static u32 touched(u32 pm,u32 it){ (void)pm; u32 qc; u32 *qa=snap_a(&qc); if(!qc) return 0; u32 v=find_var(qa,qc,it); return v!=0xFFFFFFFFu && v!=0x44e21c90u; }
__attribute__((noinline,section(".text.y"))) static u32 npicked(u32 pm){ (void)pm; u32 qc; u32 *qa=snap_a(&qc), n=0; for(u32 i=0;i<qc;i++) if(qa[i*2+1]!=0x44e21c90u && qa[i*2]!=0xf7b47268u) n++; return n; }
__attribute__((noinline,section(".text.y"))) static void addpicked(u32 pm,u32 r){ (void)pm; u32 qc; u32 *qa=snap_a(&qc); for(u32 i=0;i<qc;i++) if(qa[i*2+1]!=0x44e21c90u) ((u8(*)(const u32*,u32,int,int))F_SET_ITEM)(&qa[i*2],r,0,0); }
SECH static u32 restyle(uptr ped){
    u32 K=ST->orig[2], L=*(volatile u32*)(void*)ST->token; u32 *ka,*la,*ra; u32 kc=req_items(K,&ka), lc=req_items(L,&la);
    u32 h,tag; if(!kc||!lc||!ped_handle(ped,&h,&tag)) return 0;
    u8 shared=0; u32 r=0xFFFF;
    ((void(*)(u32*,u8*,int))F_AP_ALLOC)(&r,&shared,2);
    if((u16)r==0xFFFF) return 0;
    if(!slot_claim(r) || !(((u8(*)(uptr,u32,int))F_AP_FILL)(ped,r,2)&1)){ if(!shared) ((void(*)(u32))F_AP_FREE)(r); return 0; }
    u32 rc=req_items(r,&ra); u32 buf[128];
    if(!rc||rc>64){ return apply_to(ped,r)?2:0; }
    for(u32 i=0;i<rc*2;i++) buf[i]=ra[i];
    *(u32*)((u8*)APP_SLOTS+(uptr)(u16)r*0x80+0x4c)=0;               /* start the item list over */
    const u32 BASE=0x44e21c90u, SHORTS=0xf7b47268u;
    u32 pol=0, pm=ST->orig[3];   /* v23.16: always rebuild Mandy's look (K) first; the saved items arrive through the game's own late request (pm) */
    if(pol){   /* a patched save: Lucia was put back in the clothes the save had, so the current look is the truth. Keep it, only take the denim shorts off when something was picked */
        u32 tn=0; for(u32 j=0;j<rc;j++){ u32 it=buf[j*2]; if(buf[j*2+1]!=BASE && it!=SHORTS && touched(pm,it)) tn++; }
        u32 kv=find_var(ka,kc,SHORTS);
        for(u32 j=0;j<rc;j++){
            if(buf[j*2]==SHORTS && tn && kv!=0xFFFFFFFFu && buf[j*2+1]==kv){ u32 pr[2]; pr[0]=SHORTS; pr[1]=BASE; ((u8(*)(const u32*,u32,int,int))F_SET_ITEM)(pr,r,0,0); }
            else ((u8(*)(const u32*,u32,int,int))F_SET_ITEM)(&buf[j*2],r,0,0);
        }
        addpicked(pm,r);
        return apply_to(ped,r)?2:0;
    }
    { u32 rl=0,rk=0,rd=0; for(u32 j=0;j<rc;j++){ u32 it=buf[j*2],vr=buf[j*2+1]; if(find_var(la,lc,it)==vr) rl++; if(find_var(ka,kc,it)==vr) rk++; if(vr!=BASE && it!=SHORTS && find_var(la,lc,it)!=vr) rd++; }
      ST->dg_rc=rc; ST->dg_kc=kc; ST->dg_rl=rl; ST->dg_rk=rk; ST->dg_rd=rd; ST->dg_np=npicked(pm); }
    if(ST->mode==2){   /* nothing of Mandy's look and none of the picks is missing from the ped's current look: leave it alone */
        u32 miss=0, qc; u32 *qa=snap_a(&qc);
        for(u32 i=0;i<kc;i++){ u32 it=ka[i*2]; if(it==SHORTS) continue; u32 v=find_var(buf,rc,it); if(v!=ka[i*2+1] && !(v==0xFFFFFFFFu && ka[i*2+1]==BASE)) miss++; }
        for(u32 i=0;i<qc;i++) if(qa[i*2+1]!=BASE && find_var(buf,rc,qa[i*2])!=qa[i*2+1]) miss++;
        if(!miss) return 1;
    }
    u32 nreal=npicked(pm); for(u32 j=0;j<rc;j++){ u32 it=buf[j*2],vr=buf[j*2+1]; if(vr!=BASE && it!=SHORTS && (find_var(la,lc,it)!=vr || touched(pm,it))) nreal++; }
    for(u32 i=0;i<kc;i++){
        if(nreal && ka[i*2]==SHORTS) continue;                        /* when you picked something new, Mandy's denim shorts must not cover it */
        ((u8(*)(const u32*,u32,int,int))F_SET_ITEM)(&ka[i*2],r,0,0);
    }
    for(u32 j=0;j<rc;j++){
        u32 item=buf[j*2];
        if(find_var(la,lc,item)==buf[j*2+1] && !touched(pm,item)) continue;   /* part of Lucia's original look and not picked just now: leave out */
        if(nreal && item==SHORTS) continue;
        ((u8(*)(const u32*,u32,int,int))F_SET_ITEM)(&buf[j*2],r,0,0);
    }
    /* a save made with this patch keeps Mandy's denim shorts as part of Lucia's saved look, so they stay on unless the slot is set empty */
    { u32 sv=find_var(la,lc,SHORTS); if(nreal && sv!=0xFFFFFFFFu && sv==find_var(ka,kc,SHORTS)){ u32 pr[2]; pr[0]=SHORTS; pr[1]=BASE; ((u8(*)(const u32*,u32,int,int))F_SET_ITEM)(pr,r,0,0); } }
    addpicked(pm,r);   /* whatever the wardrobe request really set goes on, even if the game has not dressed the ped with it yet */
    return apply_to(ped,r)?2:0;
}
/* stage 9: wait for the script's re-dress to finish, then restyle */
__attribute__((used,noinline,section(".text.h"))) void stage9(void){
    u32 lt=ST->late;   /* 1.9.9h: after the first fix-up a second one runs LATE (the game's own request may still be landing and can undo the first one) */
    u32 w=++ST->wait; if(lt && (w&7)==1) mstream();   /* start streaming Mandy's face/hair at once, not only when the fix-up runs */
    if(lt && ST->tscms && ST->latems){ if(rdtsc()-ST->t0 < (u64)ST->tscms*ST->latems) return; }   /* 1.9.9q: the wait is real time (the script calls this about twice a second, 24 calls were ~12 s) */
    else if(w<(lt?LATEWAIT:1)) return;
    uptr ped=*(volatile uptr*)LOCAL_PED; uptr dressed=(uptr)*(volatile u64*)(void*)ST->orig;
    ST->stage=0; ST->late=0;
    if(!ped||ped!=dressed){ ST->dg_res=100+(ped!=0); return; }
    ST->dg_s9++; u32 np=npicked(ST->orig[3]); lk(SCRIPT_LOCK); u32 ok=restyle(ped); unlk(SCRIPT_LOCK); if(!lt || ST->mode==3){ ST->orig[3]=0; ST->snapn=0; } ST->dg_res=(lt?20:0)+ok+1;
    if(ok==2 && !lt){ ST->late=1; ST->stage=9; ST->wait=0; ST->t0=rdtsc(); }
    if(ok==2){ msg('W'); if(np) msg('P'); } else if(!ok && !ST->retries) msg('X');
}
__asm__(".section .text.gd,\"ax\"\n.globl guard\nguard:\n"
 "movq 0xec0a0ec,%rax\n"
 "cmp %rax,%rbx\njne 1f\n"
 "mov 0x20(%rbx),%rax\ntest %rax,%rax\njz 1f\n"
 "mov 0x60(%rax),%rcx\n"
 "movabs $0x6b13b6b43f959856,%rdx\ncmp %rdx,%rcx\nje 2f\n"
 "movabs $0x95460bfdb3907738,%rdx\ncmp %rdx,%rcx\njne 1f\n"
 "2:\nmovzbl 0x60(%r14),%ecx\nmovl %ecx,0xec0a32c\nincl 0xec0a330\nmov 0x4c(%r14),%ecx\nmov 0x50(%r14),%rsi\ntest %rsi,%rsi\njz 6f\nlea -1(%rcx),%edx\ncmp $63,%edx\nja 6f\nmovl %ecx,0xec0a334\nmov $0xec0a338,%edi\n7:\nmov (%rsi),%rax\nmov %rax,(%rdi)\nadd $8,%rsi\nadd $8,%rdi\ndec %ecx\njnz 7b\n6:\nmov 0x60(%r14),%al\ncmp $6,%al\njne 1f\nincl 0xec0a0fc\norb $0x80,%al\nmovb %al,0xec0a0e1\n"
 /* remember the latest wardrobe request that really sets something (one with a non-empty variant): its handle (slot | gen<<16) goes to orig[3] */
 "mov 0x4c(%r14),%ecx\nmov 0x50(%r14),%rsi\ntest %rsi,%rsi\njz 1f\n"
 "lea -1(%rcx),%eax\ncmp $63,%eax\nja 1f\n"
 "3:\ncmpl $0x44e21c90,4(%rsi)\njne 4f\nadd $8,%rsi\ndec %ecx\njnz 3b\njmp 1f\n"
 "4:\nmov %r14,%rax\nsub $0xb506570,%rax\nshr $7,%eax\nmovzwl 0x78(%r14),%edx\nshl $16,%edx\nor %edx,%eax\nmovl %eax,0xec0a0f8\nincl 0xec0a100\n"
 "mov 0x4c(%r14),%ecx\nmov 0x50(%r14),%rsi\nmovl %ecx,0xec0a128\nmov $0xec0a12c,%edi\n5:\nmov (%rsi),%rax\nmov %rax,(%rdi)\nadd $8,%rsi\nadd $8,%rdi\ndec %ecx\njnz 5b\n"
 "1:\n"
 "mov %rbx,%rdi\nxor %esi,%esi\n"
 "movabs $0x6038f64,%rax\njmp *%rax\n.text\n");
