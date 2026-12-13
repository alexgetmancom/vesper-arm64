// VESPER / Багровое затмение
// Apple Silicon. The renderer emits one full-size RGBA frame at a time.
// x19: Quartz context, x20: animation parameters, x21: sRGB colour space.
.set W,1080
.set H,1920
.set FPS,60
.set SECS,24
.set NOW,704
.set CLOCK,724
.set SX,708
.set SY,712
.set TAP,716
.set SAMPLES,720
.set FRAMES,SECS*FPS
.set RATE,48000
.set TOTAL,RATE*SECS
.set T,0
.set MOONX,184
.set MOONY,188
.set MOONR,192
.set PHASE,4
.set TRAVEL,8
.set BLINK,12
.set WIND,16
.set STORM,20
.set PULSE,24
.set FIELD,28
.set TEAR,32
.set ZOOM,36
.set YFOCUS,40
.set XFOCUS,44
.set OPEN,48
.set WAVES,52
.set IMPACT,56
.set FLIGHT,60

.macro addr reg, sym
    adrp \reg,\sym@PAGE
    add \reg,\reg,\sym@PAGEOFF
.endm
.macro num reg, val
    ldr \reg,Lnum\@
    b Lend\@
Lnum\@: .float \val
Lend\@:
.endm
.macro imm reg,val
    movz \reg,#((\val)&65535)
    movk \reg,#(((\val)>>16)&65535),lsl #16
.endm
.macro pairin a,b
    stp \a,\b,[sp,#-16]!
.endm
.macro pairout a,b
    ldp \a,\b,[sp],#16
.endm
.macro enter
    pairin x29,x30
    mov x29,sp
.endm
.macro leave
    pairout x29,x30
    ret
.endm
.macro scope
    enter
    pairin d8,d9
    pairin d10,d11
    pairin d12,d13
    pairin d14,d15
    pairin x22,x23
    pairin x24,x25
    pairin x26,x27
    pairin x28,xzr
.endm
.macro endscope
    pairout x28,xzr
    pairout x26,x27
    pairout x24,x25
    pairout x22,x23
    pairout d14,d15
    pairout d12,d13
    pairout d10,d11
    pairout d8,d9
    leave
.endm
.macro parallel size, fn
    mov x0,#\size
    mov x1,#0
    mov x2,x20
    addr x3,\fn
    bl _dispatch_apply_f
.endm

.zerofill __DATA,__bss,_anim,4096,7
.zerofill __DATA,__bss,_pixels,W*H*4,7
.zerofill __DATA,__bss,_field,256*256*4,7
.zerofill __DATA,__bss,_hair,W*H*4,7
.zerofill __DATA,__bss,_scratch,W*H*4,7
.zerofill __DATA,__bss,_blur,W*H*4,7
.zerofill __DATA,__bss,_world,W*H*4,7
.zerofill __DATA,__bss,_exposure,W*H*8,7
.zerofill __DATA,__bss,_song,TOTAL*8,7
.text
.globl _main
.p2align 2
_main:
    enter
    pairin x19,x20
    pairin x21,x22
    pairin x23,x24
    pairin x25,x26
    addr x20,_anim
    mov w22,#0
    mov w23,#1
    mov w24,#1
    mov x25,x0
    mov x26,x1
    cmp w25,#2
    b.lt Lbegin
    ldr x0,[x26,#8]
    ldrb w9,[x0]
    cmp w9,#'a'
    b.eq LmusicOnly
    bl _atoi
    mov w22,w0
    cmp w25,#3
    b.lt Lbegin
    ldr x0,[x26,#16]
    bl _atoi
    mov w23,w0
    cmp w25,#4
    b.lt Lbegin
    ldr x0,[x26,#24]
    bl _atoi
    mov w24,w0
    cmp w25,#5
    b.lt Lbegin
    ldr x0,[x26,#32]
    bl _atoi
    str w0,[x20,#SAMPLES]
Lbegin:
    adrp x9,_kCGColorSpaceSRGB@GOTPAGE
    ldr x9,[x9,_kCGColorSpaceSRGB@GOTPAGEOFF]
    ldr x0,[x9]
    bl _CGColorSpaceCreateWithName
    mov x21,x0
    addr x0,_hair
    bl makecontext
    str x19,[x20,#128]
    addr x0,_pixels
    bl makecontext
    bl seed
    bl prepare_scene
Lframe:
    str wzr,[x20,#SX]
    str wzr,[x20,#SY]
    mov w25,#1
    ldr w9,[x20,#SAMPLES]
    cmp w9,#4
    b.eq LfullShutter
    cbnz w9,Lsingle
    cmp w22,#144
    b.lt Lsingle
    cmp w22,#193
    b.le LfullShutter
    cmp w22,#1146
    b.lt Lsingle
    cmp w22,#1290
    b.ge Lsingle
LfullShutter:
    mov w25,#4
    addr x0,_exposure
    imm w1,W*H*8
    bl _bzero
Lsingle:
    mov w26,#0
LshutterTap:
    mov w9,#FRAMES
    udiv w10,w22,w9
    msub w9,w10,w9,w22
    ucvtf s0,w9
    cmp w25,#4
    b.ne LsampleMoment
    addr x10,tapOffsets
    add x10,x10,x26,lsl #4
    ldp s1,s2,[x10]
    ldr s3,[x10,#8]
    // A longer shutter covers the changing perspective between birds.
    // The final head-on view is exposed at one instant.
    cmp w22,#1146
    b.lt LtapReady
    fmov s1,wzr
    fmov s2,wzr
    fmov s4,1.6875
    fmul s3,s3,s4
LtapReady:
    str s1,[x20,#SX]
    str s2,[x20,#SY]
    fadd s0,s0,s3
    fmov s1,wzr
    fmax s0,s0,s1
LsampleMoment:
    num s1,60
    fdiv s0,s0,s1
    str s0,[x20,#CLOCK]
    num s1,1.125
    fadd s1,s1,s0
    str s1,[x20,#NOW]
    bl retime
    str s0,[x20,#T]
    bl animate
    bl stage
    mov x0,x19
    bl _CGContextFlush
    cmp w25,#4
    b.ne LdevelopFrame
    bl integrateTap
    add w26,w26,#1
    cmp w26,#4
    b.lt LshutterTap
LdevelopFrame:
    bl finish
    addr x1,_pixels
    imm w2,(W*H*4)
    bl emit
    add w22,w22,w24
    subs w23,w23,#1
    b.gt Lframe
    mov x0,x19
    bl _CGContextRelease
    ldr x0,[x20,#128]
    bl _CGContextRelease
    ldr x0,[x20,#240]
    cbz x0,LnoKeepRelease
    bl _CGContextRelease
LnoKeepRelease:
    mov x0,x21
    bl _CGColorSpaceRelease
    b Ldone
LmusicOnly:
    bl compose
    addr x1,_song
    imm w2,(TOTAL*8)
    bl emit
Ldone:
    mov w0,#0
    pairout x25,x26
    pairout x23,x24
    pairout x21,x22
    pairout x19,x20
    leave
emit:
    enter
    pairin x19,x20
    mov x19,x1
    mov x20,x2
Lemit:
    mov x0,#1
    mov x1,x19
    mov x2,x20
    bl _write
    cmp x0,#1
    b.lt Lfail
    add x19,x19,x0
    subs x20,x20,x0
    b.gt Lemit
    pairout x19,x20
    leave
Lfail:
    mov w0,#1
    bl _exit
seed:
    addr x9,_field
    mov w10,#65536
    mov w11,#63871
Lrng:
    eor w11,w11,w11,lsl #13
    eor w11,w11,w11,lsr #17
    eor w11,w11,w11,lsl #5
    scvtf s0,w11,#31
    str s0,[x9],#4
    subs w10,w10,#1
    b.ne Lrng
    ret
// Four samples of the moving geometry, on a rotated subpixel lattice.
// Develop the accumulated exposure once, before bloom and the lens.
.p2align 4
tapOffsets:
    .float -0.375,-0.125,-0.105,0
    .float 0.125,-0.375,-0.035,0
    .float -0.125,0.375,0.035,0
    .float 0.375,0.125,0.105,0
integrateTap:
    addr x9,_pixels
    addr x10,_exposure
    imm w11,W*H/4
Laccum:
    ldr q0,[x9]
    ldp q1,q2,[x10]
    uaddw v1.8h,v1.8h,v0.8b
    uaddw2 v2.8h,v2.8h,v0.16b
    stp q1,q2,[x10],#32
    cmp w26,#3
    b.ne LnextTap
    rshrn v0.8b,v1.8h,#2
    rshrn2 v0.16b,v2.8h,#2
    str q0,[x9]
LnextTap:
    add x9,x9,#16
    subs w11,w11,#1
    b.gt Laccum
    ret

.include "math.s"
.include "ink.s"
.include "lens.s"
.include "sequence.s"
.include "iris.s"
.include "linework.s"
.include "silk.s"
.include "world.s"
.include "tide.s"
.include "rose.s"
.include "sea.s"
.include "flight.s"
.include "camera.s"
.include "corvus.s"
.include "passage.s"
.include "firmament.s"
.include "vapour.s"
.include "celestial.s"
.include "murmur.s"
.include "signature.s"
.include "escape.s"
.include "requiem.s"
