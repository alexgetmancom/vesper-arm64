// The camera leaves the same eye it crossed above the spire. The
// shoulder pivot is a seat on the rising stroke of the final A.
escape:
    scope
    earlier 15.075,Lfree
    bl wingmates
    later 19.6,LfreeOfBill
    bl firstPerson
LfreeOfBill:
    earlier 19.108,Lfree
    later 23.45,Lfree
    realEase 19.141,19.293
    vary s0,-1,1
    str s0,[x20,#PUPIL]
    realEase 19.438,19.973
    fmov s10,s0
    vary s0,-0.83,1
    str s0,[x20,#TURNHEAD]
    realEase 22.453,23.297
    fmov s11,s0
    fmul s11,s11,s11
    ldr s0,[x20,#WTIME]
    vary s0,9.42,-25.97
    str s0,[x20,#BEAT]
    bl _sinf
    fmov s12,s0
    fmov s0,0.6875
    str s0,[x20,#AMPLITUDE]
    fmov s0,s10
    vary s0,0.36,-0.275
    ldr s1,[x20,#ROLLING]
    fsub s0,s0,s1
    num s1,0.86
    fmsub s0,s11,s1,s0
    str s0,[x20,#RAVEN_ROLL]
    bl ___sincosf_stret
    fmov s13,s0
    fmov s14,s1
    ldr s1,[x20,#BACK]
    num s15,0.0105
    fdiv s15,s15,s1
    num s0,0.072
    fmadd s15,s11,s0,s15
    str s15,[x20,#RAVEN_SIZE]
    fdiv s0,s13,s15
    fdiv s1,s14,s15
    str s0,[x20,#EYE_RS]
    str s1,[x20,#EYE_RC]
    ldr s8,[x20,#PIVOTX]
    ldr s9,[x20,#PIVOTY]
    num s0,921
    fmsub s8,s11,s0,s8
    num s0,1241
    fmsub s9,s11,s0,s9
    ldr s0,[x20,#TURNHEAD]
    vary s0,20,21
    num s1,-88
    fmul s2,s0,s14
    fmsub s2,s1,s13,s2
    fmul s3,s0,s13
    fmadd s3,s1,s14,s3
    fmul s2,s2,s15
    fmul s3,s3,s15
    fmov s1,1
    fsub s10,s1,s10
    fmsub s8,s10,s2,s8
    fmsub s9,s10,s3,s9
    str s8,[x20,#RAVEN_X]
    str s9,[x20,#RAVEN_Y]
    fadd s0,s8,s2
    fadd s1,s9,s3
    str s0,[x20,#EYE_X]
    str s1,[x20,#EYE_Y]
    later 19.785,LnoEcho
    bl freezeView
LnoEcho:
    bl exposedRaven
Lfree:
    endscope
// The first two neighbours describe separate curves into seats on
// opposite sides of the lead bird. Positions and depths at the stop
// remain in the same coordinate system as the distant flock.
wingmates:
    scope
    earlier 15.075,LreturnPair
    later 23.45,LreturnPair
    mov w22,#1
LtwoMates:
    scvtf s14,w22
    ldr s10,[x20,#WTIME]
    fmov s0,s10
    fmov s1,s14
    vary s1,-0.202,-0.805
    fmov s2,s14
    vary s2,-0.081,2.736
    bl smooth
    fmov s11,s0
    fmov s0,s10
    fmov s1,s14
    vary s1,0.481,9.246
    fmadd s0,s0,s1,s14
    str s0,[x20,#BEAT]
    bl _sinf
    fmov s12,s0
    fmov s0,s11
    vary s0,-0.347,0.932
    str s0,[x20,#AMPLITUDE]
    fmov s0,s10
    fmov s1,1.5
    fmov s2,2.75
    bl smooth
    vary s0,0.69,0.173
    str s0,[x20,#TURNHEAD]
    fmov s0,s11
    vary s0,-1,1
    fmul s1,s0,s0
    fmov s8,s14
    vary s8,7.23,-2.015
    fmov s9,s14
    vary s9,-6.47,3.54
    fmov s15,s14
    vary s15,-0.0065,0.0327
    num s2,18
    fmul s2,s2,s14
    fmadd s8,s2,s1,s8
    num s2,33
    fmadd s9,s0,s2,s9
    fmul s2,s11,s0
    num s3,7
    fmsub s9,s2,s3,s9
    num s3,5.8
    fmul s3,s14,s3
    fmsub s8,s2,s3,s8
    num s3,1.29
    fmul s3,s3,s0
    fmadd s9,s12,s3,s9
    num s3,534
    fadd s8,s8,s3
    num s3,820
    fadd s9,s9,s3
    ldr s0,[x20,#EJECT]
    fmov s1,wzr
    fmov s2,0.9375
    bl smooth
    num s1,1799
    fmul s1,s0,s1
    fmadd s8,s14,s1,s8
    num s1,1194
    fmsub s9,s0,s1,s9
    num s13,0.0105
    bl recede
    cbz w0,LotherMate
    fmov s0,s11
    vary s0,0.796,-0.593
    num s1,0.116
    fmadd s0,s12,s1,s0
    ldr s1,[x20,#POSE]
    num s2,-0.248
    fmadd s0,s1,s2,s0
    fmul s11,s0,s14
    save
    fmov s0,s8
    fmov s1,s9
    bl shift
    fmov s0,s11
    bl spin
    fneg s0,s14
    fmul s0,s0,s13
    fmov s1,s13
    bl stretch
    bl rudder
    bl wingPair
    bl mantle
    bl ravenHead
    restore
LotherMate:
    neg w22,w22
    cmp w22,#0
    b.lt LtwoMates
LreturnPair:
    endscope

// The leading edges, visible at the bottom of the field of view, are
// driven by the same joints and clock as the bird seen on departure.
firstPerson:
    scope
    earlier 15.409,LnoBill
    later 19.298,LnoBill
    realEase 15.41,17.832
    fmov s8,s0
    ldr s0,[x20,#WTIME]
    vary s0,9.42,-25.97
    str s0,[x20,#BEAT]
    bl _sinf
    fmov s9,s0
    fmov s0,0.6875
    str s0,[x20,#AMPLITUDE]
    save
    num s0,540
    fmov s1,s8
    vary s1,-821,2714
    num s2,32
    fmadd s1,s2,s9,s1
    bl shift
    fmov s0,s9
    vary s0,0.062,-0.056
    bl spin
    mov w22,#1
Lshoulder:
    save
    scvtf s0,w22
    fmov s1,1
    bl stretch
    move 151,84
    turn -0.375
    scale 1.235,1.12
    bl wing
    restore
    neg w22,w22
    cmp w22,#0
    b.lt Lshoulder
    // A foreshortened culmen, with the eclipse grazing the ridge.
    mv -100,177
    cv -77,41,-21,-119,-4,-137
    cv 1,-147,10,-134,14,-112
    qu 73,56,89,177
    grad -81,0,83,8,0x353048ff,0x070817ff,0x141327ff
    mv -4,-137
    cv -2,-130,-19,16,-46,105
    qu -33,-47,-4,-137
    grad -8,-139,-23,76,0xc5786cff,0x444464ff,0x14172fff
    mv -51,4
    qu -42,-44,-14,-115
    stroke 0x9b6b7098,2
    restore
LnoBill:
    endscope
