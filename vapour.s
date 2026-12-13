// A 3D C1 field. Slice offsets are co-prime to the width of the seeded
// scalar lattice. The cell corners all share the same interpolants.
.macro corner a,b,c
    add w8,w12,#\a
    and w8,w8,#65535
    ldr \b,[x13,x8,lsl #2]
    add w9,w8,#1
    and w9,w9,#65535
    ldr \c,[x13,x9,lsl #2]
    fsub \c,\c,\b
    fmadd \b,\c,s0,\b
.endm
.p2align 4
stratus:
    fcvtms w8,s0
    fcvtms w9,s1
    fcvtms w10,s2
    frintm s3,s0
    frintm s4,s1
    frintm s5,s2
    fsub s0,s0,s3
    fsub s1,s1,s4
    fsub s2,s2,s5
    add w11,w8,w9,lsl #8
    mov w12,#16483
    madd w12,w12,w10,w11
    addr x13,_field
    fmov s7,3
    fsub s3,s7,s0
    fsub s4,s7,s1
    fsub s5,s7,s2
    fsub s3,s3,s0
    fsub s4,s4,s1
    fsub s5,s5,s2
    fmul s0,s0,s0
    fmul s1,s1,s1
    fmul s2,s2,s2
    fmul s0,s0,s3
    fmul s1,s1,s4
    fmul s2,s2,s5
    corner 0,s3,s4
    corner 256,s4,s5
    fsub s4,s4,s3
    fmadd s3,s4,s1,s3
    mov w11,#16483
    add w12,w12,w11
    corner 0,s4,s5
    corner 256,s5,s6
    fsub s5,s5,s4
    fmadd s4,s5,s1,s4
    fsub s4,s4,s3
    fmadd s0,s4,s2,s3
    ret

.macro octave x,y,z,k
    num s3,\k
    fmul s0,\x,s3
    fmul s1,\y,s3
    fmul s2,\z,s3
    bl stratus
.endm
.macro band x,y,z,k,gain,acc
    octave \x,\y,\z,\k
    num s1,\gain
    fmadd \acc,s0,s1,\acc
.endm
.macro fetchSky
    addr x9,_pixels
    sub x9,x22,x9
    addr x10,_world
    add x10,x10,x9
    readpixel x10
.endm

// Forward scattering through the cloud banks. At first there is a gap
// overhead. Higher still, the narrow channel gives way to a sunlit cap.
// Half-resolution integration stores premultiplied light and transmission.
mistRow:
    lsl x1,x1,#1
    beginRay
    addr x22,_scratch
    mov w9,#1080
    madd x22,x1,x9,x22
    mov w23,#540
LmistRay:
    ray
    fmov s14,0.125
    fmov s15,1
    movi v29.4s,#0
    num s0,0.19
    fadd s0,s11,s0
    fmul s0,s0,s0
    num s1,0.495
    fsub s1,s13,s1
    fmadd s0,s1,s1,s0
    num s1,4.35
    fmadd s0,s0,s1,s30
    fdiv s28,s30,s0
    ldr s26,[x20,#GUST]
    fmov s0,4
    fmul s26,s0,s26
    // Jitter in pixel space. An absolute pointer would make the sampling
    // pattern depend on the load address of each independent film segment.
    addr x9,_scratch
    sub x9,x22,x9
    lsr x9,x9,#2
    mov w10,#27371
    mul w9,w9,w10
    eor w9,w9,w9,lsr #9
    and w9,w9,#255
    ucvtf s0,w9,#8
    num s1,0.262
    fmadd s14,s0,s1,s14
    mov w24,#49
LmistDepth:
    pointAt s14
    fneg s18,s18
    num s0,61.0
    fcmp s18,s0
    b.gt LmistResolve
    fadd s17,s17,s26
    num s0,0.059
    fmov s1,0.4375
    fmadd s25,s14,s0,s1
    // The opening follows the axis of the tower, not the camera.
    fmov s0,0.25
    fmsub s1,s18,s0,s19
    fmov s0,0.125
    fmadd s0,s18,s0,s17
    fmul s1,s1,s1
    fmadd s1,s0,s0,s1
    fsqrt s1,s1
    num s0,0.128
    fmadd s1,s18,s0,s1
    num s0,19.5
    fsub s1,s1,s0
    num s0,0.157
    fmul s27,s0,s1
    fmov s0,0.1875
    fmin s27,s0,s27
    num s0,53
    fsub s0,s0,s18
    fmov s1,0.1875
    fmul s0,s1,s0
    fmin s27,s0,s27
    fmov s0,0.1875
    fsub s27,s27,s0
    fmov s0,-1.25
    fcmp s27,s0
    b.lt LclearLane
    octave s17,s18,s19,0.079
    fadd s20,s0,s27
    num s0,-0.79
    fcmp s20,s0
    b.lt Lthin
    band s19,s18,s17,0.162,0.514,s20
    fmov s0,-0.5
    fcmp s20,s0
    b.lt Lthin
    band s17,s19,s18,0.396,0.261,s20
    band s19,s17,s18,0.957,0.129,s20
    band s18,s19,s17,2.214,0.068,s20
    fcmp s20,#0.0
    b.le LmistStep
    // Differential occlusion towards the distant sun.
    num s0,0.59
    fsub s21,s17,s0
    fmov s0,2.375
    fadd s22,s18,s0
    fmov s0,1.5625
    fadd s23,s19,s0
    octave s21,s22,s23,0.079
    fadd s24,s0,s27
    band s23,s22,s21,0.162,0.514,s24
    band s21,s23,s22,0.396,0.261,s24
    fsub s0,s20,s24
    fmov s1,1.4375
    fmul s0,s0,s1
    fmov s1,0.21875
    fadd s0,s0,s1
    sat s0
    fmov s1,0.625
    fmsub s1,s20,s1,s30
    sat s1
    fmul s0,s0,s1
    fmov s23,s0
    ldr q21,cloudNight
    ldr q22,cloudDay
    fmla v21.4s,v22.4s,v23.s[0]
    fmov s0,0.4375
    fmadd s0,s23,s0,s0
    fmul s0,s0,s28
    ldr q22,cloudSun
    fmla v21.4s,v22.4s,v0.s[0]
    fmul s0,s23,s23
    fmul s0,s0,s23
    ldr q22,cloudTops
    fmla v21.4s,v22.4s,v0.s[0]
    num s0,0.0197
    fmul s0,s14,s0
    invsq s0
    // Sunlight penetrates farther as the camera approaches the upper lid.
    num s1,0.016
    fmul s1,s18,s1
    sat s1
    fmul s1,s1,s1
    fmul s1,s1,s1
    ldr q22,skyWhite
    fmla v21.4s,v22.4s,v1.s[0]
    // Integrate transmission using the optical depth of this step.
    fmul s0,s0,s20
    fmul s0,s0,s25
    fmov s1,0.625
    fmadd s0,s1,s0,s30
    fdiv s0,s30,s0
    fmul s1,s15,s0
    fsub s0,s15,s1
    fmov s15,s1
    fmla v29.4s,v21.4s,v0.s[0]
    num s1,0.017
    fcmp s15,s1
    b.le LmistResolve
    b LmistStep
LclearLane:
    fmov s0,0.8125
    fmsub s25,s0,s27,s25
    b LmistStep
Lthin:
    fmov s0,0.5625
    fmsub s25,s20,s0,s25
LmistStep:
    fadd s14,s14,s25
    num s0,85
    fcmp s14,s0
    b.gt LmistResolve
    subs w24,w24,#1
    b.gt LmistDepth
LmistResolve:
    num s1,255
    fmul s1,s15,s1
    mov v29.s[3],v1.s[0]
    fcvtnu v29.4s,v29.4s
    uqxtn v29.4h,v29.4s
    uqxtn v29.8b,v29.8h
    str s29,[x22],#4
    ldr s0,[x20,#RIGHTX]
    ldr s1,[x20,#RIGHTY]
    ldr s2,[x20,#RIGHTZ]
    fmov s3,2
    fmadd s8,s0,s3,s8
    fmadd s9,s1,s3,s9
    fmadd s10,s2,s3,s10
    subs w23,w23,#1
    b.gt LmistRay
    pairout x19,x20
    endscope
rgb cloudNight,18,6,22
rgb cloudDay,129,42,66
rgb cloudSun,151,28,21
rgb cloudTops,286,148,125
rgb skyWhite,225,84,86

combineMist:
    addr x2,_pixels
    mov w9,#4320
    madd x2,x1,x9,x2
    addr x3,_scratch
    mov w9,#2160
    lsr w10,w1,#1
    madd x3,x10,x9,x3
    and w11,w1,#1
    add w10,w10,w11
    mov w12,#960
    cmp w10,w12
    csel w11,w11,wzr,lo
    madd x4,x11,x9,x3
    mov w5,#540
    num s7,0.00392156862745
    ldr s0,[x3]
    ldr s1,[x4]
    urhadd v0.8b,v0.8b,v1.8b
LmixCloud:
    fmov w9,s0
    cmp w5,#1
    b.eq LlastCloud
    ldr s0,[x3,#4]!
    ldr s1,[x4,#4]!
    urhadd v0.8b,v0.8b,v1.8b
LlastCloud:
    fmov s2,w9
    urhadd v3.8b,v0.8b,v2.8b
    zip1 v1.2s,v2.2s,v3.2s
    uxtl v1.8h,v1.8b
    uxtl2 v2.4s,v1.8h
    uxtl v1.4s,v1.4h
    ucvtf v1.4s,v1.4s
    ucvtf v2.4s,v2.4s
    ldr d3,[x2]
    uxtl v3.8h,v3.8b
    uxtl2 v4.4s,v3.8h
    uxtl v3.4s,v3.4h
    ucvtf v3.4s,v3.4s
    ucvtf v4.4s,v4.4s
    fmul v3.4s,v3.4s,v7.s[0]
    fmul v4.4s,v4.4s,v7.s[0]
    fmla v1.4s,v3.4s,v1.s[3]
    fmla v2.4s,v4.4s,v2.s[3]
    fcvtnu v1.4s,v1.4s
    fcvtnu v2.4s,v2.4s
    uqxtn v1.4h,v1.4s
    uqxtn2 v1.8h,v2.4s
    uqxtn v1.8b,v1.8h
    movi v2.2s,#255,lsl #24
    orr v1.8b,v1.8b,v2.8b
    str d1,[x2],#8
    subs w5,w5,#1
    b.gt LmixCloud
    ret
