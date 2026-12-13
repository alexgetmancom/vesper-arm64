.macro waterField x,y,k1,k2
    num s0,\k1
    num s1,\k2
    fmul s0,s0,\x
    fmul s1,s1,\y
    bl liquidNoise
.endm
// A tiled value field gives continuous variations in the clouds and on the water.
// s0,s1 -> s0, scratch x8..x14 and s1..s7.
.p2align 4
liquidNoise:
    frintm s2,s0
    frintm s3,s1
    fcvtms w8,s0
    fcvtms w9,s1
    fsub s0,s0,s2
    fsub s1,s1,s3
    fmov s2,3
    fsub s4,s2,s0
    fsub s4,s4,s0
    fsub s5,s2,s1
    fsub s5,s5,s1
    fmul s0,s0,s0
    fmul s1,s1,s1
    fmul s0,s0,s4
    fmul s1,s1,s5
    b LfieldRead
noise:
    frintm s2,s0
    frintm s3,s1
    fcvtms w8,s0
    fcvtms w9,s1
    fsub s0,s0,s2
    fsub s1,s1,s3
LfieldRead:
    and w8,w8,#255
    and w9,w9,#255
    add w10,w8,#1
    add w11,w9,#1
    and w10,w10,#255
    and w11,w11,#255
    addr x12,_field
    add x13,x12,x9,lsl #10
    add x14,x12,x11,lsl #10
    ldr s2,[x13,x8,lsl #2]
    ldr s3,[x13,x10,lsl #2]
    ldr s4,[x14,x8,lsl #2]
    ldr s5,[x14,x10,lsl #2]
    fsub s3,s3,s2
    fsub s5,s5,s4
    fmadd s2,s3,s0,s2
    fmadd s4,s5,s0,s4
    fsub s4,s4,s2
    fmadd s0,s4,s1,s2
    ret

// Cubic ease, with the first derivative zero at both endpoints.
smooth:
    fsub s0,s0,s1
    fsub s2,s2,s1
    fdiv s0,s0,s2
    fmov s1,wzr
    fmax s0,s0,s1
    fmov s1,1.0
    fmin s0,s0,s1
    fmov s1,3.0
    fsub s1,s1,s0
    fsub s1,s1,s0
    fmul s0,s0,s0
    fmul s0,s0,s1
    ret

.macro ease a,b
    ldr s0,[x20,#T]
    num s1,\a
    num s2,\b
    bl smooth
.endm
.macro clockEase a,b
    ldr s0,[x20,#NOW]
    num s1,\a
    num s2,\b
    bl smooth
.endm
.macro since reg,sec
    ldr \reg,[x20,#NOW]
    num s6,\sec
    fsub \reg,\reg,s6
.endm
.macro beforeTime sec,label
    ldr s0,[x20,#NOW]
    num s1,\sec
    fcmp s0,s1
    b.lt \label
.endm
.macro afterTime sec,label
    ldr s0,[x20,#NOW]
    num s1,\sec
    fcmp s0,s1
    b.ge \label
.endm
.macro wave n,shift=0
    ldr s0,[x20,#PHASE]
    num s1,\n
    num s2,\shift
    fmadd s0,s0,s1,s2
    bl _sinf
.endm
.macro vary sreg,scale,base
    num s6,\scale
    num s7,\base
    fmadd \sreg,\sreg,s6,s7
.endm
.macro rand dest
    eor w27,w27,w27,lsl #13
    eor w27,w27,w27,lsr #17
    eor w27,w27,w27,lsl #5
    ucvtf \dest,w27,#32
.endm
.macro testbefore sec,label
    ldr s0,[x20,#T]
    num s1,\sec
    fcmp s0,s1
    b.lt \label
.endm
.macro testafter sec,label
    ldr s0,[x20,#T]
    num s1,\sec
    fcmp s0,s1
    b.ge \label
.endm

// Shader convention: v16 is linear working colour in 8-bit channel units,
// s30 = 1, s31 = 0. v0..v7 and x8..x14 are scratch for the value field.
.macro rgb name,r,g,b
    .p2align 4
\name: .float \r,\g,\b,0
.endm
.macro light name,src
    ldr q7,\name
    fmla v16.4s,v7.4s,\src\().s[0]
.endm
.macro mix name,src
    ldr q7,\name
    fsub v7.4s,v7.4s,v16.4s
    fmla v16.4s,v7.4s,\src\().s[0]
.endm
.macro sat reg
    fmin \reg,\reg,s30
    fmax \reg,\reg,s31
.endm
.macro invsq reg
    fmadd \reg,\reg,\reg,s30
    fdiv \reg,s30,\reg
.endm
.macro spot dst,x,y,cx,cy,ix,iy
    num s0,\cx
    fsub s0,\x,s0
    num s1,\cy
    fsub s1,\y,s1
    num s2,\ix
    num s3,\iy
    fmul s0,s0,s2
    fmul s1,s1,s3
    fmadd s0,s0,s0,s30
    fmadd s1,s1,s1,s0
    fdiv \dst,s30,s1
.endm
.macro uvNoise x,y,k1,k2
    num s0,\k1
    num s1,\k2
    fmul s0,s0,\x
    fmul s1,s1,\y
    bl noise
.endm
.macro storepixel ptr
    fcvtnu v16.4s,v16.4s
    uqxtn v16.4h,v16.4s
    uqxtn v16.8b,v16.8h
    fmov w9,s16
    orr w9,w9,#0xff000000
    str w9,[\ptr]
.endm
.macro readpixel ptr
    ldr s16,[\ptr]
    uxtl v16.8h,v16.8b
    uxtl v16.4s,v16.4h
    ucvtf v16.4s,v16.4s
.endm
.macro axis k, off, a
    num s6,\k
    num s7,\off
    fmadd s0,\a,s6,s7
.endm
.macro inverseRow
    addr x22,_pixels
    mov x10,#4320
    madd x22,x1,x10,x22
    mov w23,#W
    sub w9,w1,#960
    scvtf s0,w9
    ldp s8,s9,[x20,#64]
    ldp s11,s10,[x20,#YFOCUS]
    num s1,-540
    fmadd s10,s1,s8,s10
    fmadd s10,s0,s9,s10
    fmsub s11,s1,s9,s11
    fmadd s11,s0,s8,s11
    fmov s30,1.0
    fmov s31,wzr
.endm
.macro nextRowSample target
    fadd s10,s10,s8
    fsub s11,s11,s9
    add x22,x22,#4
    subs w23,w23,#1
    b.gt \target
.endm

// Both rows of follicles follow these lid margins. The inner corner tucks
// behind the small mound of the caruncle, especially when the eye closes.
lid:
    fmov s6,1.0
    fmsub s2,s0,s0,s6
    fmov s7,wzr
    fmax s2,s2,s7
    fmov s3,-13.0
    fmov s4,5.0
    fmadd s3,s0,s3,s4
    fmov s4,0.625
    fadd s4,s4,s0
    fmov s5,6.0
    fmul s4,s4,s5
    fmadd s4,s4,s4,s6
    fmov s5,-9.0
    fdiv s4,s5,s4
    fmov s5,19.0
    fadd s4,s4,s5
    fmov s5,4.0
    fmadd s4,s5,s0,s4
    fmadd s5,s4,s2,s3
    num s7,30
    fmov s6,2.0
    fmadd s6,s0,s6,s7
    fadd s4,s6,s4
    fmul s4,s4,s2
    fmsub s1,s1,s4,s5
    fmov s0,s5
    ret
.macro realEase a,b
    ldr s0,[x20,#CLOCK]
    num s1,\a
    num s2,\b
    bl smooth
.endm
.macro realSince a,b
    ldr \a,[x20,#CLOCK]
    num s6,\b
    fsub \a,\a,s6
.endm
.macro earlier sec,label
    ldr s0,[x20,#CLOCK]
    num s1,\sec
    fcmp s0,s1
    b.lt \label
.endm
.macro later sec,label
    ldr s0,[x20,#CLOCK]
    num s1,\sec
    fcmp s0,s1
    b.ge \label
.endm


