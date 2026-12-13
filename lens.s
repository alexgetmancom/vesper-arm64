finish:
    enter
    parallel GH,collect
    bl scatter
    parallel H,expose
    parallel H,speedRow
    addr x0,_pixels
    addr x1,_scratch
    imm w2,W*H*4
    bl _memcpy
    leave

// A moving integer box sum with edge extension. The two directions are
// independent, so each pass can run concurrently over screen-space lines.
.macro defocus input,rad
    addr x9,\input
    str x9,[x20,#136]
    mov w9,#\rad
    str w9,[x20,#144]
    parallel H,boxAcross
    parallel W,boxDown
.endm
boxAcross:
    mov w2,#W
    mov w3,#4
    mov w4,#(W*4)
    ldr x5,[x0,#136]
    addr x6,_scratch
    b boxAxis
boxDown:
    mov w2,#H
    mov w3,#(W*4)
    mov w4,#4
    addr x5,_scratch
    addr x6,_blur
boxAxis:
    ldr w7,[x0,#144]
    madd x5,x1,x4,x5
    madd x6,x1,x4,x6
    sub w8,w2,#1
    mul w8,w8,w3
    lsl w9,w7,#1
    add w9,w9,#1
    mov w10,#65536
    udiv w10,w10,w9
    dup v3.4h,w10
    ldr s0,[x5]
    uxtl v0.8h,v0.8b
    add w9,w7,#1
    dup v1.4h,w9
    mul v0.4h,v0.4h,v1.4h
    mov x10,#0
    mul w11,w7,w3
LpreBox:
    add x10,x10,x3
    ldr s1,[x5,x10]
    uaddw v0.8h,v0.8h,v1.8b
    cmp x10,x11
    b.lt LpreBox
    neg x12,x11
LpostBox:
    umull v1.4s,v0.4h,v3.4h
    rshrn v1.4h,v1.4s,#16
    uqxtn v1.8b,v1.8h
    str s1,[x6]
    add x6,x6,x3
    cmp x12,#0
    csel x13,x12,xzr,gt
    add x12,x12,x3
    add x11,x11,x3
    cmp x11,x8
    csel x14,x11,x8,lt
    ldr s1,[x5,x13]
    ldr s2,[x5,x14]
    usubw v0.8h,v0.8h,v1.8b
    uaddw v0.8h,v0.8h,v2.8b
    subs w2,w2,#1
    b.gt LpostBox
    ret

// Extract highlights before reducing resolution, so a single thin neon tube
// can light its surroundings. A 4x4 tile contributes one sample to the halo.
.set GW, W / 4
.set GH, H / 4
.set GS, GW*4
.zerofill __DATA,__bss,_energy,GW*GH*4,7
.zerofill __DATA,__bss,_near,GW*GH*4,7
.zerofill __DATA,__bss,_far,GW*GH*4,7
.p2align 4
collect:
    addr x2,_pixels
    mov x3,#(W*4)
    lsl x4,x1,#2
    madd x2,x4,x3,x2
    addr x4,_energy
    mov x5,#GS
    madd x4,x1,x5,x4
    mov w6,#GW
    movi v6.16b,#143
    movi v7.16b,#0
    movi v16.8h,#8
    add x10,x2,x3
    add x11,x10,x3
    add x12,x11,x3
LbTile:
    ldr q0,[x2],#16
    ldr q1,[x10],#16
    ldr q2,[x11],#16
    ldr q3,[x12],#16
    uqsub v0.16b,v0.16b,v6.16b
    uqsub v1.16b,v1.16b,v6.16b
    uqsub v2.16b,v2.16b,v6.16b
    uqsub v3.16b,v3.16b,v6.16b
    uaddl v4.8h,v0.8b,v1.8b
    uaddl2 v5.8h,v0.16b,v1.16b
    uaddw v4.8h,v4.8h,v2.8b
    uaddw2 v5.8h,v5.8h,v2.16b
    uaddw v4.8h,v4.8h,v3.8b
    uaddw2 v5.8h,v5.8h,v3.16b
    add v4.8h,v4.8h,v5.8h
    ext v5.16b,v4.16b,v4.16b,#8
    add v4.4h,v4.4h,v5.4h
    uqrshrn v4.8b,v4.8h,#3
    str s4,[x4],#4
    subs w6,w6,#1
    b.gt LbTile
    ret

// Each pass is separable. Increasing the radius preserves the fine halo while
// a second, wider blur adds atmospheric haze without re-reading the full frame.
scatter:
    enter
    addr x0,_energy
    addr x1,_far
    mov w2,#1
    mov w3,#0
    bl spread
    addr x0,_far
    addr x1,_near
    mov w2,#1
    mov w3,#1
    bl spread
    addr x0,_near
    addr x1,_energy
    mov w2,#2
    mov w3,#0
    bl spread
    addr x0,_energy
    addr x1,_far
    mov w2,#2
    mov w3,#1
    bl spread
    addr x0,_far
    addr x1,_energy
    mov w2,#4
    mov w3,#0
    bl spread
    addr x0,_energy
    addr x1,_far
    mov w2,#4
    mov w3,#1
    bl spread
    leave
spread:
    mov w4,#GH
    mov w5,#GW
    mov w6,#4
    mov w7,#GS
    cbz w3,Lhorizontal
    mov w4,#GW
    mov w5,#GH
    mov w6,#GS
    mov w7,#4
Lhorizontal:
    mul w8,w6,w2
    sub w9,w5,w2
    sub w9,w9,#1
    mul w9,w9,w6
    mul w10,w5,w6
LblurLine:
    mov x11,#0
Ltap:
    subs x12,x11,x8
    csel x12,x12,xzr,hs
    cmp x11,x9
    csel x13,x11,x9,lo
    add x13,x13,x8
    ldr s0,[x0,x12]
    ldr s1,[x0,x13]
    ldr s2,[x0,x11]
    uaddl v0.8h,v0.8b,v1.8b
    uaddw v0.8h,v0.8h,v2.8b
    uaddw v0.8h,v0.8h,v2.8b
    rshrn v0.8b,v0.8h,#2
    str s0,[x1,x11]
    add x11,x11,x6
    cmp x11,x10
    b.lo Ltap
    add x0,x0,x7
    add x1,x1,x7
    subs w4,w4,#1
    b.ne LblurLine
    ret

// Interpolate both scales, then use a screen blend to retain detail in the rim.
.macro getHalo dst
    ldr s0,[x5,x9]
    ldr s1,[x6,x9]
    ldr s2,[x7,x9]
    ldr s3,[x8,x9]
    uaddl v0.8h,v0.8b,v2.8b
    uaddl v1.8h,v1.8b,v3.8b
    mul v0.4h,v0.4h,v24.4h
    mla v0.4h,v1.4h,v25.4h
    urshr \dst\().4h,v0.4h,#3
.endm
.p2align 4
expose:
    addr x2,_pixels
    mov x3,#(W*4)
    madd x2,x1,x3,x2
    addr x5,_near
    addr x7,_far
    sub w3,w1,#2
    asr w4,w3,#2
    and w3,w3,#3
    mov w10,#4
    sub w10,w10,w3
    dup v24.4h,w10
    dup v25.4h,w3
    add w10,w4,#1
    cmp w4,#0
    csel w4,w4,wzr,ge
    mov w11,#(GH-1)
    cmp w10,w11
    csel w10,w11,w10,ge
    mov w11,#GS
    madd x6,x10,x11,x5
    madd x8,x10,x11,x7
    madd x5,x4,x11,x5
    madd x7,x4,x11,x7
    mov x9,#0
    getHalo v20
    ldr q21,firstFour
    ldr q22,lastFour
    movi v23.4s,#0xff,lsl #24
    sub w12,w1,#960
    mul w12,w12,w12
    mov w13,#256
    sub w13,w13,w12,lsr #14
    mov w14,#-538
    mov w15,#GS
Ldevelop:
    add x9,x9,#4
    cmp x9,x15
    b.ge LlastHalo
    getHalo v19
    b Lmix
LlastHalo:
    mov v19.16b,v20.16b
Lmix:
    zip1 v16.2d,v20.2d,v20.2d
    zip1 v17.2d,v19.2d,v19.2d
    mov v20.16b,v19.16b
    mul v0.8h,v16.8h,v21.8h
    mla v0.8h,v17.8h,v22.8h
    mul v1.8h,v16.8h,v22.8h
    mla v1.8h,v17.8h,v21.8h
    ext v1.16b,v1.16b,v1.16b,#8
    urshr v0.8h,v0.8h,#3
    urshr v1.8h,v1.8h,#3
    ldr q2,[x2]
    mvn v3.16b,v2.16b
    uxtl v4.8h,v3.8b
    uxtl2 v5.8h,v3.16b
    mul v0.8h,v0.8h,v4.8h
    mul v1.8h,v1.8h,v5.8h
    rshrn v0.8b,v0.8h,#8
    rshrn2 v0.16b,v1.8h,#8
    uqadd v0.16b,v0.16b,v2.16b
    mul w12,w14,w14
    sub w12,w13,w12,lsr #12
    dup v2.8h,w12
    uxtl2 v1.8h,v0.16b
    uxtl v0.8h,v0.8b
    mul v0.8h,v0.8h,v2.8h
    mul v1.8h,v1.8h,v2.8h
    uqrshrn v0.8b,v0.8h,#8
    uqrshrn2 v0.16b,v1.8h,#8
    orr v0.16b,v0.16b,v23.16b
    str q0,[x2],#16
    add w14,w14,#4
    cmp x9,x15
    b.lt Ldevelop
    ret

.p2align 4
firstFour: .short 7,7,7,7,5,5,5,5
lastFour:  .short 1,1,1,1,3,3,3,3

// Short radial shutter. Rays bend slightly in the direction of roll, with
// a different response for each colour of the projected light.
speedRow:
    scope
    pairin x19,x20
    mov x20,x0
    addr x22,_pixels
    addr x24,_scratch
    mov w10,#4320
    madd x23,x1,x10,x22
    madd x24,x1,x10,x24
    mov w25,#W
    ldr s8,[x20,#260]
    ldr s9,[x20,#IMPACT]
    num s0,0.015
    fmul s10,s8,s0
    num s0,0.0027
    fmadd s10,s9,s0,s10
    fmul s11,s10,s10
    fmov s0,5
    fmul s11,s11,s0
    sub w9,w1,#960
    scvtf s12,w9
    num s13,-540
    fmov s30,1
    fmov s31,wzr
    fmov s0,0.375
    fmadd s14,s9,s0,s8
    sat s14
    fmov s0,0.5
    fmadd s14,s0,s14,s0
    ucvtf s15,w1
    mov w26,#W*4
    fmov s17,wzr
    num s18,1079
    num s19,1919
    ldr q20,radialStart
    ldr q21,radialStep
    fmov s22,0.125
    num s0,0.191
    num s1,0.146
    fmul s1,s1,s9
    fmadd s23,s0,s8,s1
    fadd s23,s23,s30
LshutterSample:
    fmul s0,s13,s10
    fmadd s0,s12,s11,s0
    fmul s1,s12,s10
    fmsub s1,s13,s11,s1
    fmov s2,s17
    fmov s3,s15
    movi v4.4s,#0
    mov v5.16b,v20.16b
    mov w11,#8
LradialTap:
    fcvtas w9,s2
    fcvtas w10,s3
    lsl w9,w9,#2
    madd w9,w10,w26,w9
    ldr s6,[x22,x9]
    uxtl v6.8h,v6.8b
    uxtl v6.4s,v6.4h
    ucvtf v6.4s,v6.4s
    fmla v4.4s,v6.4s,v5.4s
    fadd v5.4s,v5.4s,v21.4s
    fsub s2,s2,s0
    fsub s3,s3,s1
    fmin s2,s2,s18
    fmax s2,s2,s31
    fmin s3,s3,s19
    fmax s3,s3,s31
    subs w11,w11,#1
    b.gt LradialTap
    readpixel x23
    fmul v4.4s,v4.4s,v22.s[0]
    fsub v4.4s,v4.4s,v16.4s
    fmla v16.4s,v4.4s,v14.s[0]
    fmul v16.4s,v16.4s,v23.s[0]
    storepixel x24
    add x23,x23,#4
    add x24,x24,#4
    fadd s13,s13,s30
    fadd s17,s17,s30
    subs w25,w25,#1
    b.gt LshutterSample
    pairout x19,x20
    endscope
rgb radialStart,1.875,1.0,0.125
rgb radialStep,-0.25,0,0.25
