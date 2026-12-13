// Horizontal, downward and forward basis of a pinhole camera. The same
// transform projects sparks, geometry and the exit to the next chapter.
.set CAMX,480
.set CAMY,484
.set CAMZ,488
.set BANK,492
.set PITCH,496
.set YAW,500
.set FOCUS,504
.set RIGHTX,508
.set RIGHTY,512
.set RIGHTZ,516
.set DOWNX,520
.set DOWNY,524
.set DOWNZ,528
.set AHEADX,532
.set AHEADY,536
.set AHEADZ,540
.set CAMCX,544
.set CAMCY,548
.set GATEZ,552
.set MIRROR,556
.set DRIFT,560
.set LAPS,564
.set CROSS,568
.set SHAFT,572
.set ADVANCE,576
.set TILT,580

basis:
    scope
    ldr s0,[x20,#BANK]
    ldr s1,[x20,#ROLL]
    fadd s0,s0,s1
    bl ___sincosf_stret
    fmov s8,s0
    fmov s9,s1
    ldr s0,[x20,#PITCH]
    bl ___sincosf_stret
    fmov s10,s0
    fmov s11,s1
    ldr s0,[x20,#YAW]
    bl ___sincosf_stret
    fmul s2,s0,s11
    fmul s3,s1,s11
    str s2,[x20,#AHEADX]
    str s10,[x20,#AHEADY]
    str s3,[x20,#AHEADZ]
    fmul s2,s0,s10
    fmul s3,s1,s10
    fmul s4,s1,s9
    fmsub s4,s2,s8,s4
    str s4,[x20,#RIGHTX]
    fmul s4,s11,s8
    str s4,[x20,#RIGHTY]
    fneg s5,s0
    fmul s4,s5,s9
    fmsub s4,s3,s8,s4
    str s4,[x20,#RIGHTZ]
    fneg s4,s1
    fmul s4,s4,s8
    fmsub s4,s2,s9,s4
    str s4,[x20,#DOWNX]
    fmul s4,s11,s9
    str s4,[x20,#DOWNY]
    fmul s4,s0,s8
    fmsub s4,s3,s9,s4
    str s4,[x20,#DOWNZ]
    ldr s0,[x20,#IMPACT]
    num s1,0.036
    fmov s2,1.0
    fmadd s0,s0,s1,s2
    ldr s1,[x20,#FOCUS]
    fmul s0,s0,s1
    str s0,[x20,#FOCUS]
    ldp s0,s1,[x20,#JOLT_X]
    num s2,539.5
    num s3,959.5
    fadd s0,s0,s2
    fadd s1,s1,s3
    ldr s2,[x20,#SX]
    ldr s3,[x20,#SY]
    fadd s0,s0,s2
    fadd s1,s1,s3
    str s0,[x20,#CAMCX]
    str s1,[x20,#CAMCY]
    endscope

// Pixel-centred rays. Store the unnormalized direction once per scanline.
// Tessellating the view plane this way also permits true shutter samples.
.macro rayPart shift,reg
    ldr s3,[x20,#(AHEADX+\shift)]
    ldr s4,[x20,#(DOWNX+\shift)]
    ldr s5,[x20,#(RIGHTX+\shift)]
    fmul \reg,s3,s2
    fmadd \reg,s4,s1,\reg
    fmadd \reg,s5,s0,\reg
.endm
.macro beginRay
    scope
    pairin x19,x20
    mov x20,x0
    addr x22,_pixels
    mov x10,#4320
    madd x22,x1,x10,x22
    mov w23,#W
    fmov s30,1.0
    fmov s31,wzr
    ldr s0,[x20,#CAMCX]
    fneg s0,s0
    ldr s1,[x20,#CAMCY]
    scvtf s2,w1
    fsub s1,s2,s1
    ldr s2,[x20,#FOCUS]
    rayPart 0,s8
    rayPart 4,s9
    rayPart 8,s10
.endm
.macro ray
    fmul s0,s8,s8
    fmadd s0,s9,s9,s0
    fmadd s0,s10,s10,s0
    fsqrt s0,s0
    fdiv s0,s30,s0
    fmul s11,s0,s8
    fmul s12,s0,s9
    fmul s13,s0,s10
.endm
.macro finishRay target
    storepixel x22
    ldr s0,[x20,#RIGHTX]
    ldr s1,[x20,#RIGHTY]
    ldr s2,[x20,#RIGHTZ]
    fadd s8,s8,s0
    fadd s9,s9,s1
    fadd s10,s10,s2
    add x22,x22,#4
    subs w23,w23,#1
    b.gt \target
    pairout x19,x20
    endscope
.endm
.macro pointAt distance
    ldr s17,[x20,#CAMX]
    ldr s18,[x20,#CAMY]
    ldr s19,[x20,#CAMZ]
    fmadd s17,s11,\distance,s17
    fmadd s18,s12,\distance,s18
    fmadd s19,s13,\distance,s19
.endm
.macro normalize a,b,c
    fmul s0,\a,\a
    fmadd s0,\b,\b,s0
    fmadd s0,\c,\c,s0
    fsqrt s0,s0
    num s1,0.000001
    fmax s0,s0,s1
    fdiv s0,s30,s0
    fmul \a,\a,s0
    fmul \b,\b,s0
    fmul \c,\c,s0
.endm
.macro fract a
    frintm s6,\a
    fsub \a,\a,s6
.endm
.macro pulseAt dst,src,mid,width
    num s6,\mid
    num s7,\width
    fsub \dst,\src,s6
    fmul \dst,\dst,s7
    invsq \dst
.endm
.macro deltaTime subject,offset
    ldr \subject,[x20,#T]
    num s6,\offset
    fsub \subject,\subject,s6
.endm
