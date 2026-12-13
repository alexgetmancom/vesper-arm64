// The pupil becomes a window on the eclipse. The red filaments are
// evaluated in moving polar coordinates across both scenes.
thresholdRow:
    scope
    pairin x19,x20
    mov x20,x0
    addr x22,_pixels
    addr x24,_world
    mov x10,#4320
    madd x22,x1,x10,x22
    madd x24,x1,x10,x24
    mov w23,#W
    fmov s30,1
    fmov s31,wzr
    ldr s8,[x20,#PORTAL]
    ldr s9,[x20,#HEAT]
    ldr s10,[x20,#T]
    ldr s11,[x20,#IMPACT]
    sub w9,w1,#960
    scvtf s12,w9
    num s13,-540
    num s14,0.000905
    fmov s0,0.625
    fsub s15,s8,s0
    fmov s0,5
    fmul s15,s15,s0
    invsq s15
    fmul s15,s15,s9
Lthreshold:
    readpixel x22
    fmul s0,s13,s13
    fmadd s0,s12,s12,s0
    fsqrt s0,s0
    fmax s0,s0,s30
    fdiv s17,s13,s0
    fdiv s18,s12,s0
    fmul s19,s0,s14
    fmov s0,1.375
    fmul s0,s0,s8
    fmov s1,0.875
    fmsub s20,s19,s1,s0
    fmov s1,3.5
    fmul s20,s20,s1
    sat s20
    fmul s0,s20,s20
    fmov s1,3
    fsub s1,s1,s20
    fsub s1,s1,s20
    fmul s20,s0,s1
    ldr s1,[x24]
    uxtl v1.8h,v1.8b
    uxtl v1.4s,v1.4h
    ucvtf v1.4s,v1.4s
    fsub v1.4s,v1.4s,v16.4s
    fmla v16.4s,v1.4s,v20.s[0]
    fmov s0,1.25
    fmul s0,s0,s8
    fsub s0,s19,s0
    fmov s1,12
    fmul s0,s0,s1
    invsq s0
    fmul s0,s0,s15
    light eventGlow,v0
    num s1,39
    fmov s0,7
    fmadd s1,s0,s19,s1
    fmov s0,13
    fmsub s1,s0,s10,s1
    fmul s0,s1,s17
    fmul s1,s1,s18
    bl noise
    fmov s21,s0
    num s1,132
    fmov s0,19
    fmadd s1,s0,s19,s1
    num s0,32
    fmsub s1,s0,s10,s1
    fmul s0,s1,s17
    fmul s1,s1,s18
    bl noise
    fmov s1,0.625
    fmadd s21,s0,s1,s21
    num s0,0.226
    fsub s0,s21,s0
    fmax s0,s0,s31
    fmul s0,s0,s0
    fmul s0,s0,s15
    fmul s0,s0,s19
    light eventRays,v0
    storepixel x22
    add x22,x22,#4
    add x24,x24,#4
    fadd s13,s13,s30
    subs w23,w23,#1
    b.gt Lthreshold
    pairout x19,x20
    endscope
rgb eventRays,534,152,91
rgb eventGlow,256,106,82

.macro surge a,width,gain
    num s0,\a
    fsub s0,s9,s0
    num s1,\width
    fmul s0,s1,s0
    fmov s1,1
    fmadd s0,s0,s0,s1
    num s1,\gain
    fdiv s0,s1,s0
    fadd s8,s8,s0
.endm
velocity:
    scope
    ldr s9,[x20,#T]
    fmov s8,wzr
    surge 0.867,10.1,1.21
    surge 1.132,9.5,0.24
    surge 1.375,16.3,0.245
    surge 1.681,12.2,0.61
    surge 1.942,12,0.39
    surge 2.176,12,0.35
    surge 3.16,7.5,0.08
    surge 3.79,9,0.32
    surge 4.53,7.7,0.134
    surge 5.215,9,0.324
    surge 5.962,7,0.191
    surge 6.715,9,0.348
    surge 8.219,8,0.306
    surge 9.705,8,0.32
    surge 11.201,7.6,0.35
    surge 12.715,9,0.241
    surge 14.215,7.8,0.34
    earlier 9.35,LsaveRush
    ldr s9,[x20,#CLOCK]
    surge 10.035,9.3,0.621
    surge 11.595,6.1,0.163
    surge 13.11,4.6,0.208
    surge 14.552,7,0.19
    surge 17.45,3.8,0.185
    realEase 13.82,17.093
    vary s0,-0.884,1
    fmul s8,s8,s0
    realEase 16.25,17.051
    vary s0,-0.695,1
    ldr s1,[x20,#IMPACT]
    fmul s1,s1,s0
    str s1,[x20,#IMPACT]
LsaveRush:
    str s8,[x20,#RUSH]
    ease 2.219,2.913
    vary s0,-0.47,1
    str s0,[x20,#372]
    endscope

// Particles move down a spiral in depth, passing the focal plane one by
// one. The projection is periodic and never changes the particles' seeds.
embers:
    scope
    save
    move 540,960
    mov w27,#60277
    mov w22,#471
    ldr s15,[x20,#RUSH]
    ldr s14,[x20,#IMPACT]
Lembers:
    rand s8
    rand s9
    rand s10
    rand s11
    rand s12
    ldr s0,[x20,#T]
    num s1,0.2
    fmadd s13,s0,s1,s8
    frintm s0,s13
    fsub s13,s13,s0
    fmov s0,1
    fsub s0,s0,s13
    num s1,0.086
    fadd s0,s0,s1
    fmov s1,1
    fdiv s8,s1,s0
    fmov s0,s9
    vary s0,6.2831853,0
    fmov s1,1.25
    fmadd s0,s13,s1,s0
    fmov s1,0.3125
    fmadd s0,s11,s1,s0
    fmov s9,s0
    fmov s1,0.375
    fmadd s0,s15,s1,s0
    bl ___sincosf_stret
    num s2,880
    fmul s2,s2,s10
    num s3,95
    fadd s2,s3,s2
    fmul s2,s2,s8
    fmov s3,0.1875
    fmadd s3,s15,s3,s3
    fmov s4,0.8125
    fadd s3,s3,s4
    fmul s2,s2,s3
    fmul s0,s0,s2
    fmul s1,s1,s2
    fabs s2,s0
    num s3,778
    fcmp s2,s3
    b.gt LemberNext
    fabs s2,s1
    num s3,1260
    fcmp s2,s3
    b.gt LemberNext
    fmov s10,s0
    fmov s9,s1
    save
    fmov s0,s13
    num s1,6.5
    fmul s0,s0,s1
    fmov s1,1
    fmin s0,s0,s1
    fmov s1,0.375
    fmul s2,s14,s1
    fmadd s2,s15,s1,s2
    fmov s1,0.5
    fmadd s1,s12,s1,s2
    fmul s0,s0,s1
    fmov s1,1
    fmin s0,s0,s1
    ldr s1,[x20,#372]
    fmul s0,s0,s1
    bl opacity
    fmov s0,s10
    fmov s1,s9
    bl shift
    fneg s0,s10
    fmov s1,s9
    bl _atan2f
    bl spin
    fmov s0,s11
    fmul s0,s0,s0
    vary s0,2.28,0.41
    fmul s0,s0,s8
    fmov s1,1.125
    fmul s1,s1,s0
    fmov s2,15
    fmadd s1,s2,s15,s1
    bl stretch
    tst w22,#7
    b.ne Lfirefly
    glow 0,0,9,0xffcf9fff,0xff350f58,0xff170000
    mv 0,-6
    ln -1,-1
    ln 0,2
    ln 1,0
    fill 0xffffceff
    b LfireEnd
Lfirefly:
    mv 0,1
    ln -1,0
    ln 0,-4
    ln 1,0
    tst w22,#3
    b.ne Lcoal
    fill 0xffb58af6
    b LfireEnd
Lcoal:
    fill 0xff3d1beb
LfireEnd:
    restore
LemberNext:
    subs w22,w22,#1
    b.gt Lembers
    restore
    endscope
