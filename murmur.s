.include "pinions.s"

// Two streams of companions rise out of the near cloud bank. A common
// centre line keeps the motion coherent; individuals have their own
// stroke frequency, relative drift and distance to the camera.
companions:
    scope
    earlier 10.108,LendConvoy
    later 17.603,LendConvoy
    mov w27,#23787
    mov w22,#64
    realSince s14,10.155
    realEase 16.226,17.582
    vary s0,-1,1
    fmov s15,s0
Ltraveller:
    rand s8
    rand s9
    rand s10
    rand s11
    rand s12
    rand s13
    fmov s0,s8
    fmov s1,4.5
    fmsub s8,s1,s0,s14
    fcmp s8,#0.0
    b.le LnextCompanion
    fmov s0,s8
    fmov s1,wzr
    fmov s2,4.25
    bl smooth
    fmov s1,1
    fsub s0,s1,s0
    fmul s0,s0,s15
    fcmp s0,#0.0
    b.le LnextCompanion
    fmov s1,1.1875
    fmul s0,s1,s0
    fmov s1,1
    fmin s0,s0,s1
    str s0,[x20,#868]
    fmov s0,s8
    vary s0,0.212,0
    fmov s1,1
    fmin s0,s0,s1
    fsub s0,s1,s0
    fmul s0,s0,s0
    fmul s0,s0,s0
    str s0,[x20,#872]
    fmov s0,s8
    vary s0,1.059,0
    fmov s1,3.75
    fmadd s0,s9,s1,s0
    bl ___sincosf_stret
    fmov s2,s10
    vary s2,447,108
    num s3,540
    fmadd s0,s0,s2,s3
    fmov s3,s11
    vary s3,355,-177
    fadd s0,s0,s3
    ldr s4,[x20,#872]
    num s3,646
    fsub s3,s3,s0
    fmov s5,0.375
    fmsub s0,s3,s5,s0
    tst w22,#1
    b.eq LleftBank
    num s3,1080
    fsub s0,s3,s0
    fneg s1,s1
LleftBank:
    str s0,[x20,#876]
    fmov s2,s8
    vary s2,-162,984
    num s3,1305
    fmadd s2,s4,s3,s2
    fmov s3,s10
    vary s3,615,-307
    fadd s2,s2,s3
    str s2,[x20,#880]
    num s2,0.58
    fmul s1,s2,s1
    str s1,[x20,#884]
    fmov s0,s12
    fmul s0,s12,s12
    vary s0,151,47
    fmul s0,s0,s4
    fmov s1,8
    fadd s0,s0,s1
    str s0,[x20,#888]
    fmov s0,s13
    vary s0,5.25,8.4
    fmov s1,7
    fmul s1,s9,s1
    fmadd s0,s8,s0,s1
    bl ___sincosf_stret
    fmov s4,s0
    num s2,0.619
    fmsub s5,s1,s2,s0
    fmov s2,0.8125
    fmul s5,s5,s2
    ldr s0,[x20,#876]
    ldr s1,[x20,#880]
    ldr s2,[x20,#888]
    ldr s3,[x20,#884]
    ldr s6,[x20,#868]
    imm w0,0x0d0515ff
    bl swift
LnextCompanion:
    subs w22,w22,#1
    b.gt Ltraveller
LendConvoy:
    endscope

// Close members of the flock overtake the camera in three dimensions.
// The first two controls give the trajectory projected at unit distance.
// Span is in the same focal plane, depth increases on the way out.
.macro birdPath at,duration,x1,y1,x2,y2,x3,y3,r,depth,bank,beat
    .float \at,\duration,\x1,\y1,\x2,\y2,\x3,\y3,\r,\depth,\bank,\beat
.endm
gliders:
    birdPath 10.161,2.51,-481,2110,542,1437,1441,-436,368,3.83,0.82,10.45
    birdPath 10.388,2.34,1528,1926,696,1656,-385,-240,236,4.27,-0.73,11.38
    birdPath 10.657,2.98,1772,2081,190,1153,615,-468,199,5.77,-0.53,9.95
    birdPath 11.428,2.81,724,2433,-138,1045,484,-570,259,3.53,-0.59,11.47
    birdPath 11.925,2.21,-877,1815,638,1014,1723,319,438,1.3,1.16,9.72
    birdPath 12.167,2.73,-453,2184,755,1178,1296,-445,208,3.17,0.48,10.95
    birdPath 12.43,2.55,1682,2107,995,1227,127,-420,357,2.74,-0.754,11.31
    birdPath 13.353,3.92,591,2291,780,1551,1482,192,284,3.4,0.36,9.91
    birdPath 13.929,3.89,1215,1905,808,1353,755,-306,243,2.68,-0.21,9.51
    birdPath 14.186,4.14,-369,1925,213,1226,-164,257,264,3.91,0.34,9.08
    birdPath 14.845,3.792,257,2337,438,1434,338,-245,192,3.83,-0.123,9.62
    .float -1

closeFlight:
    scope
    earlier 10.159,LflyPast
    later 18.72,LflyPast
    addr x22,gliders
    ldr s8,[x20,#CLOCK]
LoneGlider:
    ldp s0,s1,[x22]
    fcmp s0,#0.0
    b.lt LflyPast
    fsub s9,s8,s0
    fcmp s9,#0.0
    b.le LnextGlider
    fcmp s9,s1
    b.ge LnextGlider
    fdiv s10,s9,s1
    ldr s0,[x22,#44]
    fmov s1,3.25
    fmadd s0,s9,s0,s1
    num s1,2.77
    fmul s1,s1,s10
    fmsub s0,s1,s10,s0
    bl ___sincosf_stret
    fmov s11,s0
    fmov s12,s1
    fmov s0,s10
    vary s0,7.625,0.642
    bl _sinf
    fmov s13,s0
    fmov s0,s10
    vary s0,3.14159265,0
    bl _sinf
    fmov s14,s0
    ldp s0,s1,[x22,#8]
    ldp s2,s3,[x22,#16]
    ldp s4,s5,[x22,#24]
    fsub s4,s4,s2
    fsub s5,s5,s3
    fmadd s4,s4,s10,s2
    fmadd s5,s5,s10,s3
    fsub s2,s2,s0
    fsub s3,s3,s1
    fmadd s0,s2,s10,s0
    fmadd s1,s3,s10,s1
    fsub s4,s4,s0
    fsub s5,s5,s1
    fmadd s0,s4,s10,s0
    fmadd s1,s5,s10,s1
    ldp s2,s3,[x22,#32]
    fmov s6,1
    fmadd s3,s3,s10,s6
    fdiv s2,s2,s3
    num s3,0.105
    fmul s3,s3,s2
    fmadd s1,s11,s3,s1
    ldr s3,[x22,#40]
    num s4,0.317
    fmadd s3,s13,s4,s3
    num s4,0.295
    fmsub s3,s10,s3,s3
    num s5,0.345
    fmov s4,0.625
    fmadd s6,s13,s5,s4
    fmul s4,s11,s6
    fmov s5,0.625
    fmsub s5,s12,s5,s11
    fmul s5,s5,s6
    fmov s6,4
    fmul s6,s6,s14
    fmov s7,1
    fmin s6,s7,s6
    imm w0,0x090413ff
    bl swift
LnextGlider:
    add x22,x22,#48
    b LoneGlider
LflyPast:
    endscope
