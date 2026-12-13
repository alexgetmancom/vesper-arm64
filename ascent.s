// The last span leads to an octagonal bell tower. The path is tangent
// to the horizontal and vertical axes. Up remains -Y for the entire shot.
climb:
    scope
    since s8,5.75
    fmov s0,s8
    vary s0,0.8620689655,0
    fmov s1,1
    fmin s9,s0,s1
    num s0,1.570796327
    fmul s10,s9,s0
    fmov s0,s10
    bl ___sincosf_stret
    num s2,5.4439
    num s3,20.7061
    fmadd s0,s0,s2,s3
    str s0,[x20,#CAMZ]
    num s3,5.681
    fmsub s11,s1,s2,s3
    since s0,6.91
    fmov s1,wzr
    fmax s0,s0,s1
    num s1,7.372
    fmadd s11,s1,s0,s11
    clockEase 6.91,8.22
    fmov s12,s0
    num s1,4.676
    fmadd s11,s0,s1,s11
    fneg s11,s11
    str s11,[x20,#CAMY]
    fmov s0,s9
    vary s0,0.262,-0.262
    str s0,[x20,#CAMX]
    fmov s0,s9
    vary s0,-0.03,0.03
    str s0,[x20,#YAW]
    fmov s0,s9
    vary s0,0.189,-0.189
    fsub s0,s0,s10
    str s0,[x20,#PITCH]
    fmov s0,s9
    vary s0,0.205,0.027
    num s1,-3.762
    fmadd s0,s12,s1,s0
    str s0,[x20,#BANK]
    fmov s0,s9
    vary s0,108,547
    num s1,79
    fmsub s0,s12,s1,s0
    str s0,[x20,#FOCUS]
    endscope

// The nave and belfry are united in object space. Match chamfered
// octagons to eight circular shafts and three receding brass galleries.
belfryDistance:
    fmov s4,16
    fcmp s19,s4
    b.lt LbelfryDone
    num s4,26.15
    fsub s4,s4,s19
    fmin s0,s0,s4
    fabs s4,s4
    fabs s5,s17
    fadd s6,s4,s5
    num s7,0.70710678
    fmul s6,s6,s7
    fmax s3,s4,s5
    fmax s6,s3,s6
    fsub s3,s4,s5
    fabs s3,s3
    fmul s3,s7,s3
    fmin s4,s4,s5
    fmin s3,s3,s4
    num s5,3.9375
    fsub s6,s5,s6
    fmov s7,-4.0
    fsub s7,s7,s18
    fmax s7,s7,s31
    num s5,0.065
    fmsub s6,s7,s5,s6
    fmov s4,0.75
    fadd s4,s6,s4
    fmov s7,0.125
    fsub s7,s6,s7
    fmul s7,s7,s7
    fmadd s7,s3,s3,s7
    fsqrt s7,s7
    fmov s5,0.34375
    fsub s7,s7,s5
    fmin s4,s4,s7
    fmov s7,0.4375
    fsub s7,s3,s7
    fmul s7,s7,s7
    fmadd s7,s6,s6,s7
    fsqrt s7,s7
    fmov s5,0.15625
    fsub s7,s7,s5
    fmin s4,s4,s7
    // A row of nested ogives narrows to the base of the lantern.
    fmov s7,-17
    fsub s7,s7,s18
    fmax s7,s7,s31
    fmov s5,0.28125
    fmsub s4,s7,s5,s4
    fmov s7,0.1875
    fmul s7,s7,s18
    fmov s5,0.5
    fadd s7,s7,s5
    frintn s5,s7
    fsub s7,s7,s5
    fabs s7,s7
    num s5,5.333333333
    fmul s7,s7,s5
    fmov s5,0.21875
    fsub s7,s7,s5
    fmov s5,0.59375
    fsub s5,s6,s5
    fmax s5,s7,s5
    fmin s4,s4,s5
    fcmp s4,s0
    fcsel s1,s6,s1,ge
    fcsel s2,s3,s2,ge
    fmax s0,s0,s4
LbelfryDone:
    ret

upperSky:
    enter
    earlier 13.102,LbeforeOrbit
    bl holdFlight
LbeforeOrbit:
    bl firmament
    bl ravenInSky
    bl companions
    bl murmuration
    bl closeFlight
    bl escape
    leave
