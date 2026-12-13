// Each lock has a rooted cubic guide, two wind phases and a tapered ribbon
// of finer filaments. Fibre positions are deterministic in local coordinates.
.macro lock a,b,c,d,e,f,g,h,r,wind,id,style
    bl tress
    .short \a,\b,\c,\d,\e,\f,\g,\h,\r,\wind,\id,\style
.endm
tress:
    mov x10,x30
    add x30,x30,#24
    scope
    mov x22,x10
    ldrh w27,[x22,#20]
    ldrh w23,[x22,#22]
    ldrsh w9,[x22,#16]
    scvtf s8,w9
    ldrsh w9,[x22,#18]
    scvtf s9,w9
    ldr w9,[x20,#108]
    cmp w9,#0
    fneg s0,s9
    fcsel s9,s0,s9,eq
    ldr s0,[x20,#PHASE]
    ucvtf s1,w27
    num s2,0.00115
    fmov s3,3.0
    fmul s1,s1,s2
    fmadd s11,s0,s3,s1
    fmov s0,s11
    bl _sinf
    fmul s10,s0,s9
    fmov s0,1.375
    fsub s0,s11,s0
    bl _sinf
    fmul s11,s0,s9
    ldr s0,[x20,#WIND]
    fmov s1,0.375
    fmul s0,s0,s1
    fmadd s10,s9,s0,s10
    fmadd s11,s9,s0,s11
    fmov s15,wzr
    fmov s0,6.0
    fcmp s8,s0
    b.lt Lfilaments
    fmov s12,-1.0
    bl guide
    bl go
    bl guide
    fmov s0,s2
    fmov s1,s3
    fmov s2,s4
    fmov s3,s5
    fmov s4,s6
    fmov s5,s7
    bl curveTo
    fmov s12,1.0
    bl guide
    fmov s6,s0
    fmov s7,s1
    fmov s0,s4
    fmov s1,s5
    fmov s4,s6
    fmov s5,s7
    bl curveTo
    cmp w23,#2
    b.eq LcrownLock
    cmp w23,#1
    b.eq Lsilvery
    cmp w23,#3
    b.eq Lglaze
    grad 195,-124,344,447,0x211c38ff,0x8c86a5ff,0x17142cff
    b Lfilaments
LcrownLock:
    grad 20,-390,122,-80,0x29233fff,0xe3dae8ff,0x37314dff
    b Lfilaments
Lsilvery:
    grad 182,-220,350,311,0xe7dbecff,0x7f7898ff,0x21182fff
    b Lfilaments
Lglaze:
    grad 135,-248,307,275,0x453b5fca,0xdedff3b0,0x55395b20
Lfilaments:
    mov w24,#0
    mov w25,#104
    fmov s0,17.0
    fcmp s8,s0
    b.hs LhairLoop
    mov w25,#26
    fmov s0,6.0
    fcmp s8,s0
    b.hs LhairLoop
    mov w25,#4
LhairLoop:
    rand s12
    vary s12,2.1,-1.05
    rand s15
    vary s15,0.48,-0.24
    bl guide
    bl go
    bl guide
    fmov s0,s2
    fmov s1,s3
    fmov s2,s4
    fmov s3,s5
    fmov s4,s6
    fmov s5,s7
    bl curveTo
    cmp w25,#4
    b.ne LsolidTress
    tst w24,#1
    b.ne LfineDark
    stroke 0xc3bbc885,0.23
    b LnextFibre
LfineDark:
    stroke 0x190f3188,0.27
    b LnextFibre
LsolidTress:
    tst w24,#1
    b.eq LlightHair
    stroke 0x160d2d62,0.57
    b LnextFibre
LlightHair:
    tst w24,#3
    b.eq LpaleHair
    stroke 0xffdce667,0.42
    b LnextFibre
LpaleHair:
    stroke 0xe7eeff8d,0.68
LnextFibre:
    add w24,w24,#1
    cmp w24,w25
    b.lt LhairLoop
    endscope

// Construct all four points together. The tip lags the mid-point to transmit
// the gust along the strand without sliding its roots.
guide:
    ldr d0,[x22]
    ldr d1,[x22,#8]
    sshll v0.4s,v0.4h,#0
    sshll v1.4s,v1.4h,#0
    scvtf v16.4s,v0.4s
    scvtf v17.4s,v1.4s
    mov s0,v16.s[0]
    mov s1,v16.s[1]
    mov s2,v16.s[2]
    mov s3,v16.s[3]
    mov s4,v17.s[0]
    mov s5,v17.s[1]
    mov s6,v17.s[2]
    mov s7,v17.s[3]
    fmul s18,s8,s12
    fmul s19,s8,s15
    fmov s20,0.375
    fmov s21,0.25
    cmp w23,#2
    b.eq Ltemple
    fmadd s0,s18,s20,s0
    fadd s2,s2,s18
    fmadd s2,s10,s21,s2
    fmsub s3,s18,s20,s3
    fadd s4,s4,s18
    fmadd s4,s10,s20,s4
    fadd s6,s6,s11
    fadd s6,s6,s19
    fmsub s7,s11,s21,s7
    fadd s7,s7,s19
    ret
Ltemple:
    fmadd s1,s18,s20,s1
    fadd s3,s3,s18
    fadd s5,s5,s18
    fadd s4,s4,s10
    fadd s6,s6,s11
    fadd s7,s7,s19
    ret

behindFace:
    scope
    mov w22,#0
LrearSide:
    str w22,[x20,#108]
    save
    cbz w22,LrearUnflip
    scale -1,1
LrearUnflip:
    mv -10,-380
    cv 218,-423,405,-178,343,94
    cv 356,378,483,645,619,900
    ln -11,1008
    ln -11,-380
    grad 390,185,121,243,0xafa0c8ff,0x514b6cff,0x181026ff
    lock 141,-286,567,8,194,658,1116,640,104,224,4227,0
    lock 189,-244,436,43,331,526,974,265,90,175,4811,1
    lock 214,-262,411,4,270,655,1369,351,49,312,4592,0
    lock 214,-262,440,117,356,719,1432,761,62,222,4337,1
    lock 189,-218,346,32,279,843,861,1070,87,327,4391,0
    lock 253,-220,384,13,91,520,1225,1221,43,234,3856,1
    lock 180,-291,428,23,111,752,1110,779,69,178,3682,0
    lock 240,-270,487,219,196,460,1070,-4,23,325,3394,1
    lock 251,-90,477,137,231,347,1186,187,17,284,3790,3
    restore
    add w22,w22,#1
    cmp w22,#2
    b.lt LrearSide
    endscope

framingHair:
    scope
    mov w22,#0
LforeSide:
    str w22,[x20,#108]
    save
    cbz w22,LforeNormal
    scale -1,1
LforeNormal:
    // The parting covers the cranial edge and frames the temples.
    mv -4,-169
    cv 66,-245,177,-186,221,-64
    cv 242,0,254,25,237,182
    cv 337,134,392,-162,275,-287
    cv 172,-421,34,-448,-13,-400
    ln -4,-169
    grad 0,-359,82,-100,0x4c446aff,0xdad7e7ff,0x282038ff
    lock 1,-317,151,-434,253,-247,364,-22,71,7,1872,2
    lock 1,-283,128,-379,254,-199,329,46,57,9,2752,2
    lock 2,-254,97,-336,184,-216,304,-33,56,12,3076,2
    lock -4,-185,103,-216,204,-271,278,100,37,11,2209,2
    lock 193,-251,331,-13,149,208,433,628,43,94,3207,1
    lock 223,-220,325,-53,164,293,785,558,27,90,2806,3
    lock 192,-141,242,-70,222,149,395,327,10,77,3723,1
    lock 164,-197,216,-104,260,82,338,242,14,68,2630,3
    lock 177,-218,241,-118,166,45,279,264,16,44,2928,1
    lock 104,-228,219,-196,166,123,353,434,2,85,2733,3
    lock 103,-246,173,-162,233,-85,260,307,4,51,1938,3
    lock 95,-214,189,-148,122,-56,334,109,2,34,1702,3
    lock 123,-219,202,-91,162,100,412,241,4,54,1902,3
    lock 66,-213,164,-146,117,-82,331,167,5,111,3812,3
    lock 163,-189,226,-4,121,22,332,357,3,126,3863,3
    lock 58,-214,204,-166,168,45,230,173,2,71,2563,3
    restore
    add w22,w22,#1
    cmp w22,#2
    b.lt LforeSide
    endscope

// Separate the foreground tresses from the skin to offset their penumbra
// and light each fibre with an anisotropic strip of moonlight.
illuminateHair:
    scope
    cg Flush
    mov x22,x19
    ldr x19,[x20,#128]
    addr x0,_hair
    imm w1,W*H*4
    bl _bzero
    save
    bl faceCamera
    bl framingHair
    restore
    cg Flush
    mov x19,x22
    defocus _hair,5
    parallel H,hairRow
    endscope

hairRow:
    scope
    pairin x19,x20
    mov x20,x0
    inverseRow
    mov w9,#4320
    addr x24,_hair
    addr x25,_blur
    madd x24,x1,x9,x24
    madd x25,x1,x9,x25
    ldr s0,[x20,#ZOOM]
    fmov s1,3.0
    fmul s1,s1,s0
    fcvtas w28,s1
    fmov s1,5.0
    fmul s0,s0,s1
    fcvtas w10,s0
    cmp w1,w10
    csel w10,w10,w1,hs
    msub x26,x10,x9,x25
    add x26,x26,x28,lsl #2
    num s12,0.003921569
    ldr s13,[x20,#WIND]
LhairPix:
    ldrb w9,[x25,#3]
    cmp w23,w28
    csel x11,x26,x25,gt
    ldrb w10,[x11,#3]
    orr w11,w9,w10
    ldrb w12,[x24,#3]
    orr w11,w11,w12
    cbz w11,LhairSkip
    readpixel x22
    ldrb w9,[x25,#3]
    ucvtf s0,w10
    ucvtf s1,w9
    fmov s2,0.375
    fmadd s0,s1,s2,s0
    num s1,0.0016
    fmsub s0,s1,s0,s30
    fmul v17.4s,v16.4s,v0.s[0]
    ldr s1,[x24]
    ldr s2,[x25]
    uxtl v1.8h,v1.8b
    uxtl v2.8h,v2.8b
    uxtl v1.4s,v1.4h
    uxtl v2.4s,v2.4h
    ucvtf v1.4s,v1.4s
    ucvtf v2.4s,v2.4s
    fsub v2.4s,v2.4s,v1.4s
    fmov s3,0.1875
    fmla v1.4s,v2.4s,v3.s[0]
    mov s14,v1.s[3]
    fmul s14,s14,s12
    fmls v17.4s,v17.4s,v14.s[0]
    fabs s15,s10
    fmov s0,0.375
    fmul v16.4s,v1.4s,v0.s[0]
    fmov s0,27.0
    fmadd s18,s0,s13,s11
    spot s0,s15,s18,251,119,0.0086,0.023
    fmul s0,s0,s0
    fmov s2,1.5
    fmul s0,s0,s2
    fmla v16.4s,v16.4s,v0.s[0]
    spot s0,s15,s18,121,-275,0.0086,0.018
    fmov s2,1.5
    fmul s0,s0,s2
    fmla v16.4s,v16.4s,v0.s[0]
    spot s0,s15,s18,218,-111,0.016,0.03
    fmul s0,s0,s14
    light silkBlue,v0
    fmov s0,0.375
    fmsub s19,s11,s0,s15
    spot s0,s19,s18,226,-5,0.054,0.0065
    fmul s0,s0,s14
    light silkRed,v0
    fadd v16.4s,v16.4s,v17.4s
    storepixel x22
LhairSkip:
    add x24,x24,#4
    add x25,x25,#4
    add x26,x26,#4
    nextRowSample LhairPix
    pairout x19,x20
    endscope
rgb silkBlue,55,61,83
rgb silkRed,153,16,24
