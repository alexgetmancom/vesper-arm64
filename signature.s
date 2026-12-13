// These paths are a formation chart, never composited into the film.
// Each occupied cell of the chart gives exactly one bird a landing point.
.set INSIDE,1056
.set PIVOTX,1024
.set YAW_C,1036
.set ROLL_C,1048
.set WTIME,1012
.set POSE,1016
.set BACK,1020
.set PIVOTY,1028
.set EJECT,1044
.set ROLLING,1052
.set MCOUNT,900
.set MSTART,904
.set MCLOSE,912
.set MBLOW,916
.set MSCALE,920
.set MHAZE,924
.set PEEL,936
.set HEADING,940
.set LINGER,948
.zerofill __DATA,__bss,_roost,12288*48,7
// Each line is a separate flight. The writing is deliberately uneven:
// two different A's, a short loop on R and a drifting baseline.
figures:
    enter
    save
    move 63,602
    mv -1,263
    qu 39,179,60,98
    qu 85,36,110,15
    qu 116,61,126,97
    ln 138,164
    qu 143,200,163,247
    stroke 0xffffffff,35
    mv 34,159
    qu 78,168,146,153
    stroke 0xffffffff,30
    move 205,0
    mv 130,63
    qu 122,42,105,42
    cv 78,39,12,65,21,111
    qu 26,130,67,140
    cv 100,149,134,144,141,186
    cv 146,222,107,246,79,249
    qu 28,258,8,232
    stroke 0xffffffff,35
    move 188,0
    mv 3,23
    qu 33,25,66,15
    qu 103,12,151,-2
    stroke 0xffffffff,37
    mv 75,17
    qu 80,68,76,121
    qu 88,208,85,276
    stroke 0xffffffff,38
    move 190,0
    mv 35,258
    qu 20,222,25,167
    ln 18,94
    ln 14,33
    qu 31,16,76,15
    cv 123,11,151,35,142,71
    qu 140,93,110,111
    qu 65,137,19,130
    ln 68,162
    qu 101,205,136,237
    stroke 0xffffffff,34
    move 198,0
    mv -6,264
    qu 10,173,29,116
    qu 54,43,62,7
    ln 114,107
    qu 140,175,177,242
    stroke 0xffffffff,35
    mv 15,178
    qu 88,164,147,162
    stroke 0xffffffff,30
    restore
    save
    move 299,960
    mv 137,0
    qu 75,19,42,80
    cv 1,133,2,236,64,244
    qu 132,253,155,204
    cv 175,163,164,116,124,111
    qu 63,96,23,156
    stroke 0xffffffff,34
    mv 237,198
    ln 229,211
    stroke 0xffffffff,44
    move 304,0
    mv -2,61
    qu 34,16,90,25
    cv 165,43,112,89,61,111
    qu 41,123,25,124
    cv 73,109,162,126,139,185
    qu 126,231,78,230
    qu 44,235,11,213
    stroke 0xffffffff,34
    restore
    leave

flightChart:
    scope
    pairin x19,xzr
    ldr x19,[x20,#128]
    cg Flush
    addr x0,_hair
    imm w1,W*H*4
    bl _bzero
    bl figures
    cg Flush
    addr x22,_hair
    addr x23,_roost
    mov w24,#562
    mov w26,#0
    mov w27,#11331
    mov w28,#4320
LmapRow:
    mov w25,#32
LmapCell:
    rand s0
    rand s1
    fmov s2,3.625
    scvtf s3,w24
    scvtf s4,w25
    fmadd s8,s0,s2,s4
    fmadd s9,s1,s2,s3
    fcvtzu w9,s9
    fcvtzu w10,s8
    madd x9,x9,x28,x22
    ldr w9,[x9,x10,lsl #2]
    tbz w9,#31,LunusedCell
    stp s8,s9,[x23]
    rand s0
    rand s1
    rand s2
    rand s3
    rand s4
    rand s5
    vary s0,6.283185307,0
    vary s1,931,336
    vary s2,0.986,0
    vary s3,2.75,4.125
    vary s4,6.7,7.88
    vary s5,6.283185307,0
    stp s0,s1,[x23,#8]
    stp s2,s3,[x23,#16]
    stp s4,s5,[x23,#24]
    rand s0
    rand s1
    rand s2
    rand s3
    vary s0,0.77,-0.385
    vary s1,516,-258
    vary s2,0.64,0.77
    vary s3,1.58,-0.79
    stp s0,s1,[x23,#32]
    stp s2,s3,[x23,#40]
    add x23,x23,#48
    add w26,w26,#1
    cmp w26,#12288
    b.ge LchartReady
LunusedCell:
    add w25,w25,#4
    cmp w25,#1056
    b.lt LmapCell
    add w24,w24,#4
    cmp w24,#1217
    b.lt LmapRow
LchartReady:
    str w26,[x20,#MCOUNT]
    pairout x19,xzr
    endscope
// Two ribbons of birds converge around the lead. Their residual momentum
// decreases continuously as each individual arrives at its own mark.
murmuration:
    scope
    earlier 13.102,LmurmurDone
    ldr w22,[x20,#MCOUNT]
    cbnz w22,LhaveChart
    bl flightChart
    ldr w22,[x20,#MCOUNT]
LhaveChart:
    cg Flush
    parallel H,redDawn
    addr x23,_roost
    ldr s14,[x20,#MSTART]
Lstream:
    ldp s8,s9,[x23]
    ldp s10,s11,[x23,#8]
    ldp s12,s13,[x23,#16]
    // Travelling waves of spacing run through the flock. A handful
    // of birds take a wider line and arrive just outside the stream.
    ldr s0,[x23]
    num s1,0.0173
    fmul s0,s0,s1
    ldr s2,[x23,#4]
    num s1,0.0092
    fmadd s0,s2,s1,s0
    num s1,1.284
    fmadd s0,s1,s14,s0
    bl ___sincosf_stret
    fmov s2,6.25
    fmadd s8,s0,s2,s8
    fmov s2,8.5
    fmadd s9,s1,s2,s9
    fmov s0,s14
    num s1,2.284
    fmul s0,s0,s1
    ldr s1,[x23,#32]
    fmov s2,18
    fmadd s0,s2,s1,s0
    bl ___sincosf_stret
    ldr s2,[x23,#40]
    fmul s2,s2,s2
    fmul s2,s2,s2
    fmul s2,s2,s2
    fmov s3,0.625
    fmul s2,s3,s2
    fmov s3,1
    fadd s2,s2,s3
    tst w22,#31
    b.ne Lcourse
    fmov s3,13
    fadd s2,s2,s3
Lcourse:
    fmadd s8,s0,s2,s8
    fmadd s9,s1,s2,s9
    // The roost occupies two planes of an oblique, slowly banking fan.
    // Tilt both words about the same optical centre before projection.
    num s0,540
    fsub s8,s8,s0
    num s0,930
    fcmp s9,s0
    b.gt LlowerWord
    fmov s0,s9
    vary s0,1.203,-1007.77
    fmov s9,s0
    num s0,0.998
    fmul s8,s8,s0
    b LleanWord
LlowerWord:
    fmov s0,s9
    vary s0,0.832,-675.41
    fmov s9,s0
    num s0,0.924
    fmul s8,s8,s0
LleanWord:
    ldr s0,[x20,#MCLOSE]
    vary s0,-0.076,0.095
    fmov s1,s8
    fmadd s8,s0,s9,s8
    fmsub s9,s0,s1,s9
    num s0,-0.000019
    fmov s1,1
    fmadd s1,s8,s0,s1
    num s0,0.000024
    fmadd s1,s9,s0,s1
    fdiv s8,s8,s1
    fdiv s9,s9,s1
    fdiv s13,s13,s1
    num s0,535
    fadd s8,s8,s0
    num s0,960
    fadd s9,s9,s0
    // Two flanks converge from their own side of the lens. Express the
    // distance to travel in apparent wing spans so the inside rank never
    // races across the frame when its depth approaches zero.
    num s1,1.658
    fmul s1,s12,s1
    fcmp s14,s1
    b.le LstreamNext
    num s2,3.396
    num s3,1.076
    fmadd s2,s12,s3,s2
    ldr s0,[x23,#32]
    num s3,0.244
    fmadd s2,s0,s3,s2
    fmov s0,s14
    bl smooth
    fmov s2,1
    fsub s4,s2,s0
    str s0,[x20,#928]
    str s4,[x20,#932]
    num s6,540
    fsub s8,s8,s6
    num s7,960
    fsub s9,s9,s7
    ldr s7,[x20,#MSCALE]
    fmadd s8,s8,s7,s6
    num s6,933
    fmadd s9,s9,s7,s6
    // The left stroke of the last A passes through the lead bird.
    // The roost undulates in depth. Its thickness becomes visible
    // inside the formation and collapses only along the final sightline.
    num s0,848
    fsub s1,s8,s0
    num s0,820
    fsub s2,s9,s0
    num s0,0.0155
    fmul s0,s2,s0
    num s3,0.0186
    fmadd s0,s1,s3,s0
    bl _sinf
    num s1,0.0186
    fmul s15,s0,s1
    ldr s1,[x23,#32]
    num s2,0.088
    fmadd s15,s2,s1,s15
    str wzr,[x20,#PEEL]
    str wzr,[x20,#HEADING]
    ldr s0,[x20,#INSIDE]
    fcmp s0,#0.0
    b.le Lsettled
    // Look up the stroke towards its crown. The letter plane
    // becomes the floor of a canyon, with birds at different depths.
    num s0,848
    fsub s1,s8,s0
    num s0,820
    fsub s2,s9,s0
    num s0,0.983844
    num s3,0.17903
    fmul s8,s1,s0
    fmadd s8,s2,s3,s8
    fmul s1,s1,s3
    fmsub s1,s2,s0,s1
    num s3,24
    fcmp s1,s3
    b.le LstreamNext
    num s3,625
    fdiv s3,s3,s1
    fmul s8,s8,s3
    num s2,804
    fmul s9,s15,s2
    fmul s9,s9,s3
    fmov s2,0.78125
    fmul s3,s2,s3
    num s2,14
    fmin s3,s3,s2
    fmul s13,s13,s3
    num s2,0.04
    fmul s1,s1,s2
    num s2,0.96
    fsub s1,s1,s2
    fmov s2,1
    fmin s1,s1,s2
    fmul s13,s1,s13
    // The two prongs describe tilted bands fading into the distance.
    num s0,0.655
    num s2,0.7556289
    fmul s1,s8,s2
    fmsub s1,s0,s9,s1
    fmul s9,s2,s9
    fmadd s9,s0,s8,s9
    fmov s8,s1
    // Assign the lane using the stable seat, never the projected
    // location of a flapping bird as it crosses the centre line.
    ldp s1,s2,[x23]
    num s3,872
    fsub s1,s1,s3
    num s3,764
    fsub s2,s2,s3
    num s3,0.261
    fmadd s1,s2,s3,s1
    ldr s2,[x23,#32]
    num s3,59
    fmsub s1,s2,s3,s1
    num s2,96
    fmadd s2,s1,s1,s2
    fsqrt s2,s2
    fdiv s1,s1,s2
    ldr s0,[x20,#932]
    ldr s3,[x23,#36]
    num s2,0.739
    num s4,143
    fmadd s2,s2,s11,s4
    fmov s4,0.8125
    fmadd s2,s4,s3,s2
    fmul s2,s2,s1
    fmul s2,s2,s0
    ldr s4,[x20,#928]
    fmul s5,s4,s0
    num s6,410
    fmul s6,s6,s5
    fmsub s2,s6,s1,s2
    fadd s8,s8,s2
    num s5,541
    num s2,1.66
    fmadd s5,s3,s2,s5
    num s2,0.344
    fmadd s5,s11,s2,s5
    fmadd s9,s0,s5,s9
    num s1,504
    fadd s8,s1,s8
    num s1,665
    fadd s9,s1,s9
    b LscreenBird
Lsettled:
    // Each bird exits along a tangent to the rising stream. The near
    // side fans out towards the lens and grows faster in perspective.
    ldr s0,[x20,#EJECT]
    fcmp s0,#0.0
    b.le LinFormation
    num s1,0.137
    fmul s1,s1,s12
    num s2,0.000105
    num s3,1080
    fsub s3,s3,s8
    fmadd s1,s3,s2,s1
    num s2,0.725
    num s3,0.514
    fmadd s2,s12,s3,s2
    bl smooth
    str s0,[x20,#PEEL]
    fcmp s0,#0.0
    b.le LinFormation
    fmov s0,s10
    bl ___sincosf_stret
    num s2,540
    fsub s2,s8,s2
    num s3,1267
    fsub s3,s9,s3
    num s4,381
    fmadd s2,s4,s0,s2
    num s4,298
    fmadd s3,s4,s1,s3
    fmul s4,s2,s2
    fmadd s4,s3,s3,s4
    fsqrt s4,s4
    fmov s5,1
    fmax s4,s4,s5
    fdiv s2,s2,s4
    fdiv s3,s3,s4
    ldr s4,[x20,#PEEL]
    fsub s5,s5,s4
    fmul s5,s5,s4
    fmov s6,2.5
    fmul s5,s5,s6
    fmov s6,s2
    fmadd s2,s5,s3,s2
    fmsub s3,s5,s6,s3
    fmov s5,s4
    num s6,1700
    fadd s6,s6,s11
    fmul s6,s6,s5
    fmadd s8,s6,s2,s8
    fmadd s9,s6,s3,s9
    fmov s6,1.625
    fmul s6,s4,s6
    fmul s6,s6,s2
    str s6,[x20,#HEADING]
    num s6,0.00121
    fmul s6,s11,s6
    fmul s6,s6,s4
    fmul s6,s6,s6
    fmov s0,12.0
    fmadd s13,s0,s6,s13
    tst w22,#31
    b.ne LinFormation
    num s0,412
    fmadd s13,s5,s0,s13
LinFormation:
    bl orbitProject
    cbz w0,LstreamNext
LscreenBird:
    num s0,-424
    fcmp s8,s0
    b.lt LstreamNext
    fcmp s9,s0
    b.lt LstreamNext
    num s0,1504
    fcmp s8,s0
    b.gt LstreamNext
    num s0,2344
    fcmp s9,s0
    b.gt LstreamNext
    // Aerodynamic drift continues after the formation becomes legible.
    ldp s0,s1,[x23,#24]
    ldr s2,[x20,#WTIME]
    fmadd s0,s0,s2,s1
    bl ___sincosf_stret
    fmov s4,s0
    fmov s5,0.625
    fmsub s5,s1,s5,s0
    fmov s6,0.8125
    fmul s5,s5,s6
    ldr s2,[x20,#932]
    ldr s3,[x20,#928]
    fmov s6,0.5
    fmul s6,s6,s3
    fmadd s8,s1,s6,s8
    fmov s6,0.875
    fmul s6,s6,s3
    fmadd s9,s0,s6,s9
    fmov s0,0.28125
    fmul s0,s0,s2
    ldr s1,[x20,#BACK]
    fmov s2,0.75
    num s3,0.54
    fmadd s1,s1,s3,s2
    ldr s3,[x20,#928]
    fadd s0,s1,s0
    fmul s2,s0,s13
    ldr s0,[x23,#44]
    num s1,0.407
    fmul s3,s1,s3
    fmsub s3,s0,s3,s0
    fmov s1,0.25
    fmadd s3,s1,s4,s3
    ldr s6,[x20,#928]
    fmov s1,3
    fmul s6,s6,s1
    fmov s1,1
    fmin s6,s1,s6
    ldr s1,[x23,#40]
    fmov s0,1.25
    fmul s1,s1,s0
    fmul s6,s1,s6
    fmov s1,1
    fmin s6,s1,s6
    ldr s1,[x20,#HEADING]
    fadd s3,s1,s3
    ldr s0,[x20,#PEEL]
    fmov s1,1
    fsub s1,s1,s0
    fmov s7,0.5
    fmov s0,1
    fmsub s1,s7,s1,s0
    fmul s4,s4,s1
    fmul s5,s5,s1
    ldr s1,[x20,#LINGER]
    fmul s6,s6,s1
    // The roost has the same black plumage as the flock in flight.
    imm w0,0x04030aff
    fmov s0,s8
    fmov s1,s9
    bl swift
LstreamNext:
    add x23,x23,#48
    subs w22,w22,#1
    b.gt Lstream
LmurmurDone:
    endscope

// The bird clock comes to rest before the camera clock. The second
// curve measures optical distance in stops, from the cornea to orbit.
.p2align 2
stilled:
    .float 13.0,-3.106,1
    .float 18.925,2.819,1
    .float 19.095,2.904,0
    .float 22.44,2.904,0
    .float 22.555,3.012,1.66
    .float 24.01,5.195,1.38
departure:
    .float 13.0,14.55,0
    .float 19.108,14.55,0
    .float 19.314,11.24,-18.3
    .float 19.586,7.828,-8.32
    .float 19.841,6.17,-6.45
    .float 20.106,4.14,-8.8
    .float 20.398,2.035,-4.41
    .float 20.635,1.552,-0.65
    .float 20.89,1.241,-2.131
    .float 21.32,0.294,-1.47
    .float 21.74,-0.001,-0.104
    .float 22.44,0.016,0.05
    .float 23.2,0.0,0
    .float 24.01,0,0
bankAround:
    .float 13.0,0,0
    .float 19.339,0,0
    .float 19.85,0.876,2.34
    .float 20.251,1.432,0
    .float 20.651,0.699,-1.465
    .float 21.07,0.487,-0.49
    .float 21.80,0.014,-0.306
    .float 22.10,-0.018,0.094
    .float 22.44,0,0
    .float 24.01,0,0
followX:
    .float 13.0,534,0
    .float 19.325,534,0
    .float 19.886,311,-565
    .float 20.344,195,0
    .float 20.664,278,510
    .float 21.122,637,764
    .float 21.799,843,54
    .float 22.44,848,0
    .float 24.01,848,0
.macro cameraSpline table
    ldr s0,[x20,#CLOCK]
    addr x9,\table
    ldp s1,s2,[x9]
    ldr s3,[x9,#8]
    bl Lsegment
.endm
holdFlight:
    scope
    cameraSpline stilled
    str s0,[x20,#WTIME]
    num s1,1.578
    fmul s2,s0,s1
    vary s0,0.775,2.331912
    fmax s0,s0,s2
    str s0,[x20,#MSTART]
    cameraSpline departure
    fneg s0,s0
    bl _exp2f
    str s0,[x20,#BACK]
    realEase 19.289,19.294
    vary s0,-1,1
    str s0,[x20,#INSIDE]
    realEase 19.35,20.78
    str s0,[x20,#POSE]
    num s0,0.590
    str s0,[x20,#MCLOSE]
    vary s0,0.041,0.934
    str s0,[x20,#MSCALE]
    realEase 19.48,21.675
    vary s0,-118,938
    str s0,[x20,#PIVOTY]
    cameraSpline followX
    str s0,[x20,#PIVOTX]
    cameraSpline bankAround
    str s0,[x20,#ANGLE]
    bl ___sincosf_stret
    str s0,[x20,#YAW_S]
    str s1,[x20,#YAW_C]
    realEase 19.29,21.899
    vary s0,3.14159265,0
    bl _sinf
    vary s0,0.186,0
    bl ___sincosf_stret
    str s0,[x20,#ROLLING]
    str s1,[x20,#ROLL_C]
    realEase 22.452,23.681
    str s0,[x20,#MBLOW]
    realSince s0,22.446
    str s0,[x20,#EJECT]
    realEase 18.051,20.371
    ldr s1,[x20,#MBLOW]
    fmsub s0,s1,s0,s0
    str s0,[x20,#MHAZE]
    realEase 23.031,23.957
    vary s0,-1.0,1.0
    str s0,[x20,#LINGER]
    endscope

// Turn the distant horizon with the camera. It has no local parallax.
orbitSky:
    ldr s0,[x20,#ANGLE]
    ldr s1,[x20,#YAW]
    num s2,0.488
    fmsub s1,s2,s0,s1
    str s1,[x20,#YAW]
    ldr s0,[x20,#ROLLING]
    ldr s1,[x20,#BANK]
    fadd s1,s0,s1
    str s1,[x20,#BANK]
    ret

// Local offsets for the two companions share the anchor of the hero.
recede:
    num s4,534
    fsub s8,s8,s4
    b Lanchor
orbitProject:
    num s4,848
    fsub s8,s8,s4
Lanchor:
    num s5,820
    fsub s9,s9,s5
    ldr s0,[x20,#BACK]
    fmov s1,1
    fsub s1,s1,s15
    fmul s0,s0,s1
    ldr s1,[x20,#YAW_C]
    ldr s2,[x20,#YAW_S]
    num s3,0.0012437810945
    fmul s3,s8,s3
    fmadd s0,s15,s1,s0
    fmsub s0,s3,s2,s0
    num s3,0.014
    fcmp s0,s3
    b.lt Lbehind
    fmov s3,1
    fdiv s0,s3,s0
    num s6,804
    fmul s6,s6,s15
    fmul s8,s8,s1
    fmadd s8,s2,s6,s8
    ldr s5,[x20,#ROLLING]
    ldr s3,[x20,#ROLL_C]
    fmov s6,s8
    fmul s8,s8,s3
    fmul s9,s9,s3
    fmadd s8,s5,s9,s8
    fmsub s9,s5,s6,s9
    ldr s4,[x20,#PIVOTX]
    ldr s5,[x20,#PIVOTY]
    fmadd s8,s0,s8,s4
    fmadd s9,s0,s9,s5
    fmov s6,1
    num s1,0.014
    fmsub s1,s1,s0,s6
    fmov s2,1.6875
    fmul s1,s1,s2
    fmin s1,s1,s6
    fmul s13,s13,s1
    fmul s13,s13,s0
    mov w0,#1
    ret
Lbehind:
    mov w0,#0
    ret

// Forward scatter of dawn in a bank of thin high cloud. Light only
// enters the background. Every silhouette is drawn afterwards.
redDawn:
    scope
    pairin x19,x20
    mov x20,x0
    ldr s8,[x20,#MHAZE]
    fcmp s8,#0.0
    b.le LroseDone
    addr x22,_pixels
    mov w9,#4320
    madd x22,x1,x9,x22
    mov w23,#W
    fmov s30,1
    fmov s31,wzr
    sub w9,w1,#888
    scvtf s9,w9
    num s10,-540
    realSince s11,20.595
    num s0,40
    fmadd s11,s11,s0,s9
LroseCloud:
    readpixel x22
    num s0,0.216
    fmadd s12,s10,s0,s11
    fmov s13,s10
    waterField s13,s12,0.00274,0.00639
    fmov s14,s0
    num s1,91
    fmadd s12,s14,s1,s12
    num s1,132
    fmsub s13,s14,s1,s13
    waterField s13,s12,0.0071,0.0157
    fmov s1,0.625
    fmadd s14,s0,s1,s14
    num s1,28
    fmadd s12,s0,s1,s12
    uvNoise s13,s12,0.0183,0.0473
    fmov s1,0.375
    fmadd s14,s0,s1,s14
    uvNoise s13,s12,0.043,0.097
    fmov s1,0.1875
    fmadd s14,s0,s1,s14
    uvNoise s13,s12,0.098,0.206
    fmov s1,0.125
    fmadd s14,s0,s1,s14
    num s0,0.155
    fmadd s0,s10,s0,s9
    num s1,59
    fmadd s0,s14,s1,s0
    num s1,0.00222
    fmul s0,s0,s1
    num s1,0.001077
    fmul s1,s1,s10
    fmul s0,s0,s0
    fmadd s0,s1,s1,s0
    fmov s17,s0
    fmul s0,s0,s0
    fmul s0,s0,s17
    fadd s0,s30,s0
    fdiv s18,s8,s0
    num s1,0.167
    num s2,0.789
    fmadd s0,s1,s14,s2
    fmul s0,s0,s18
    light roseDust,v0
    fmov s0,1.5
    fmadd s0,s17,s0,s30
    fdiv s0,s8,s0
    fmov s1,0.25
    fmadd s1,s1,s14,s30
    fmul s0,s0,s1
    light roseSun,v0
    storepixel x22
    fadd s10,s10,s30
    add x22,x22,#4
    subs w23,w23,#1
    b.gt LroseCloud
LroseDone:
    pairout x19,x20
    endscope
rgb roseDust,169,32,28
rgb roseSun,47,83,56
