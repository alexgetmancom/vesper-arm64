// Track the bird with an articulated forewing. The humerus leads,
// the outer primaries lag behind, and the tips bend on the recovery.
.set BEAT,744
.set AMPLITUDE,748
.set RAVEN_X,752
.set RAVEN_Y,756
.set RAVEN_SIZE,760
.set RAVEN_ROLL,764
.set TURNHEAD,768
.set RAVEN_IN,772
.set EYE_X,776
.set EYE_Y,780
.set EYE_RS,784
.set EYE_RC,788
.set PUPIL,792
.set FOLD_X,796
.set FOLD_Y,800
.set ULNA_X,804
.set ULNA_Y,808
.set TIP_X,812
.set TIP_Y,816
.set ANGLE,1040
.set YAW_S,1032

// Segments of the spar are rotated around their local forward axis.
// The view from the rear foreshortens a stroke at both extremes.
.macro spar lag,amount,bias,cs,sn
    ldr s0,[x20,#BEAT]
    num s1,\lag
    fsub s0,s0,s1
    bl _sinf
    ldr s1,[x20,#AMPLITUDE]
    fmul s0,s0,s1
    vary s0,\amount,\bias
    bl ___sincosf_stret
    fmov s2,0.8125
    fmul s0,s0,s2
    str s1,[x20,#\cs]
    str s0,[x20,#\sn]
.endm
// (span, chord) -> photograph of the moving wing, in body units.
bone:
    fmov s2,24
    fsub s0,s0,s2
    num s3,148
    fmin s4,s0,s3
    fsub s0,s0,s4
    ldr s5,[x20,#FOLD_X]
    ldr s6,[x20,#FOLD_Y]
    fmadd s2,s5,s4,s2
    fmsub s1,s6,s4,s1
    num s3,160
    fmin s4,s0,s3
    fsub s0,s0,s4
    ldr s5,[x20,#ULNA_X]
    ldr s6,[x20,#ULNA_Y]
    fmadd s2,s5,s4,s2
    fmsub s1,s6,s4,s1
    ldr s5,[x20,#TIP_X]
    ldr s6,[x20,#TIP_Y]
    fmsub s1,s6,s0,s1
    fmadd s0,s5,s0,s2
    ret

// Each record gives the shoulder, tip and vane width. The hand is
// splayed, the secondaries are rounder and lie under the scapulars.
.p2align 2
remiges:
    .short 303,-67,636,-188,50,1
    .short 310,-58,702,-141,58,1
    .short 323,-57,734,-77,61,1
    .short 318,-41,721,-15,66,1
    .short 313,-33,696,44,68,1
    .short 307,-26,649,86,71,1
    .short 294,-23,607,113,73,1
    .short 277,-13,557,128,76,1
    .short 269,-14,505,142,76,1
    .short 253,-18,455,148,74,1
    .short 245,-19,406,151,73,1
    .short 226,-14,361,148,74,0
    .short 207,-9,321,150,68,0
    .short 185,-9,282,149,65,0
    .short 161,-9,246,152,64,0
    .short 145,-12,217,155,60,0
    .short 126,-7,186,159,57,0
    .short 105,-5,155,160,52,0
    .short 84,-8,127,162,50,0
    .short 67,-9,98,157,48,0
    .short 47,-19,71,151,47,0
    .short -1,0

// Pinion in local coordinates. Long feathers have a notch in the leading
// vane, a thin shaft, and oblique splits that catch the sidelight.
pinion:
    scope
    fmov s8,s0
    fmov s9,s1
    fsub s10,s2,s0
    fsub s11,s3,s1
    fmov s12,s4
    mov w23,w0
    save
    fmov s0,s8
    fmov s1,s9
    bl shift
    fneg s0,s10
    fmov s1,s11
    bl _atan2f
    bl spin
    fmul s1,s10,s10
    fmadd s1,s11,s11,s1
    fsqrt s1,s1
    num s2,0.00390625
    fmul s1,s1,s2
    num s0,0.02
    fmul s0,s0,s12
    bl stretch
    cbz w23,LroundVane
    mv -10,-13
    cv -32,19,-34,86,-23,131
    ln -17,142
    ln -20,142
    cv -10,169,-17,189,-3,216
    ln 4,221
    ln 0,221
    qu 5,248,14,256
    cv 23,249,21,206,23,183
    ln 17,176
    ln 23,180
    cv 26,130,38,47,10,1
    grad -29,71,22,82,0x354366ff,0x080c1aff,0x141830ff
    mv -24,114
    cv -15,159,-12,235,14,256
    qu -6,223,-9,166
    fill 0x7986bead
    mv 13,256
    qu 25,239,21,185
    qu 25,248,15,256
    fill 0xffc585d0
    b Lquill
LroundVane:
    mv -11,-22
    cv -31,29,-32,122,-17,197
    ln -12,210
    ln -15,208
    qu -6,255,13,256
    cv 28,239,29,116,22,51
    ln 8,-16
    grad -24,0,27,6,0x1c2442ff,0x050819ff,0x151b33ff
    mv -13,215
    qu -1,262,14,255
    qu -2,249,-13,215
    fill 0x777eac7a
Lquill:
    mv 0,3
    qu 1,130,13,252
    qu 6,166,2,2
    fill 0x667ca7a1
    mv -1,11
    qu 0,125,11,245
    stroke 0x030618bd,0.83
    mov w22,#16
    save
    move 1,37
LvaneBarbs:
    mv 0,0
    qu -12,35,-22,46
    mv 2,0
    qu 18,17,21,35
    mv 1,5
    qu -10,39,-20,48
    move 0,10
    subs w22,w22,#1
    b.gt LvaneBarbs
    stroke 0x899cc32d,0.61
    restore
    mv -8,77
    ln -26,106
    ln -25,111
    mv -6,122
    ln -17,162
    ln -18,158
    mv 11,157
    ln 20,172
    ln 20,166
    fill 0x00010dda
    restore
    endscope

.macro curvedBone x,y,func
    num s0,\x
    num s1,\y
    bl bone
    bl \func
.endm
wing:
    scope
    spar 0,0.826,0.065,FOLD_X,FOLD_Y
    spar 0.396,0.955,0.046,ULNA_X,ULNA_Y
    spar 0.966,1.076,0.164,TIP_X,TIP_Y
    addr x22,remiges
LonePrimary:
    ldrsh w0,[x22]
    cmp w0,#0
    b.lt LwingField
    ldrsh w1,[x22,#2]
    scvtf s0,w0
    scvtf s1,w1
    bl bone
    fmov s8,s0
    fmov s9,s1
    ldrsh w0,[x22,#4]
    ldrsh w1,[x22,#6]
    scvtf s0,w0
    scvtf s1,w1
    bl bone
    fmov s2,s0
    fmov s3,s1
    fmov s0,s8
    fmov s1,s9
    ldrsh w9,[x22,#8]
    scvtf s4,w9
    ldrsh w0,[x22,#10]
    add x22,x22,#12
    bl pinion
    b LonePrimary
LwingField:
    // The thin leading edge stays attached to both moving joints.
    curvedBone 18,-44,go
    curvedBone 69,-42,lineTo
    curvedBone 140,-30,lineTo
    curvedBone 176,-31,lineTo
    curvedBone 288,-91,lineTo
    curvedBone 328,-103,lineTo
    curvedBone 391,-102,lineTo
    curvedBone 487,-98,lineTo
    curvedBone 506,-30,lineTo
    curvedBone 401,54,lineTo
    curvedBone 301,78,lineTo
    curvedBone 162,88,lineTo
    curvedBone 32,65,lineTo
    fill 0x060919ff
    // Rows of overlapping coverts follow the attachment points.
    mov w27,#41175
    mov w24,#0
Lplumes:
    mov w22,#23
Lcovert:
    scvtf s8,w22
    scvtf s9,w24
    fmov s0,s8
    vary s0,16.3,25.8
    fmov s10,s0
    rand s0
    vary s0,7.8,-3.9
    fadd s10,s10,s0
    fmov s0,s10
    num s1,166
    fsub s0,s0,s1
    fmov s1,wzr
    fmax s0,s0,s1
    num s1,137
    fmin s0,s0,s1
    fmov s1,0.5
    fmul s0,s0,s1
    num s1,-21
    fsub s11,s1,s0
    fmov s0,s9
    vary s0,8.5,2
    fadd s1,s11,s0
    fmov s0,s10
    bl bone
    fmov s12,s0
    fmov s13,s1
    fmov s0,s9
    vary s0,-0.096,0.468
    fmadd s14,s10,s0,s10
    rand s0
    vary s0,19,-8
    fadd s14,s0,s14
    fmov s0,s9
    vary s0,-36,134
    fadd s15,s0,s11
    rand s0
    vary s0,22,-11
    fadd s15,s15,s0
    fmov s0,s14
    fmov s1,s15
    bl bone
    fmov s2,s0
    fmov s3,s1
    fmov s0,s12
    fmov s1,s13
    num s4,41
    mov w0,#0
    bl pinion
    subs w22,w22,#1
    b.gt Lcovert
    add w24,w24,#1
    cmp w24,#3
    b.lt Lplumes
    curvedBone 21,-45,go
    curvedBone 73,-47,lineTo
    curvedBone 168,-31,lineTo
    curvedBone 264,-84,lineTo
    curvedBone 310,-104,lineTo
    curvedBone 356,-102,lineTo
    curvedBone 447,-102,lineTo
    curvedBone 354,-85,lineTo
    curvedBone 319,-84,lineTo
    curvedBone 176,-14,lineTo
    curvedBone 134,-12,lineTo
    curvedBone 21,-18,lineTo
    fill 0x10172aff
    curvedBone 39,-46,go
    curvedBone 77,-47,lineTo
    curvedBone 163,-32,lineTo
    curvedBone 179,-35,lineTo
    curvedBone 239,-70,lineTo
    curvedBone 309,-103,lineTo
    curvedBone 352,-102,lineTo
    curvedBone 454,-106,lineTo
    stroke 0xffb873dd,2.4
    curvedBone 115,-33,go
    curvedBone 165,-25,lineTo
    curvedBone 188,-32,lineTo
    curvedBone 288,-86,lineTo
    curvedBone 321,-96,lineTo
    curvedBone 366,-93,lineTo
    stroke 0x849ec999,2.1
    // Fine down along the leading edge, shorter near the wrist.
    mov w22,#392
    mov w27,#6278
LwingLace:
    rand s8
    rand s9
    rand s10
    rand s11
    fmov s0,s8
    vary s0,328,40
    fmov s8,s0
    num s0,173
    fsub s0,s8,s0
    num s1,137
    fmin s0,s0,s1
    fmov s1,wzr
    fmax s0,s0,s1
    num s1,0.531
    num s2,-32
    fmsub s12,s0,s1,s2
    num s0,22
    fmadd s12,s0,s9,s12
    fmov s0,s8
    fmov s1,s12
    bl bone
    bl go
    fmov s0,s10
    vary s0,30,7
    fadd s0,s0,s8
    fmov s1,s11
    vary s1,17,5
    fadd s1,s12,s1
    bl bone
    bl lineTo
    tst w22,#3
    b.eq LwingBright
    stroke 0x3e527b7e,0.88
    b LwingDarker
LwingBright:
    stroke 0x0b1021a6,1.9
LwingDarker:
    subs w22,w22,#1
    b.gt LwingLace
    endscope

rudder:
    scope
    mov w22,#6
Lrudder:
    mov w23,#1
LrudderHalf:
    save
    scvtf s0,w23
    fmov s1,1
    bl stretch
    scvtf s8,w22
    fmov s9,1
    fmov s0,5
    fmul s0,s0,s8
    fmul s0,s0,s9
    num s1,66
    num s2,14.4
    fmul s2,s2,s8
    fmul s2,s2,s9
    num s3,339
    fmov s4,11.0
    fmsub s3,s4,s8,s3
    num s4,53
    mov w0,#0
    bl pinion
    restore
    neg w23,w23
    cmp w23,#0
    b.lt LrudderHalf
    subs w22,w22,#1
    b.ge Lrudder
    endscope
// Rounded hackles at the shoulders, tapering to narrow points on
// the throat. Each seed marks one follicle and remains fixed in flight.
hackles:
    scope
    mov w27,#7643
    mov w22,#669
Lhackle:
    rand s8
    rand s9
    rand s10
    rand s11
    fmov s0,s8
    vary s0,2,-1
    fmov s8,s0
    fmov s0,s9
    vary s0,2,-1
    fmov s9,s0
    fmul s1,s9,s9
    fmadd s1,s8,s8,s1
    fmov s2,1
    fcmp s1,s2
    b.gt LnextHackle
    save
    num s0,61
    fmul s0,s0,s8
    fmov s1,s9
    vary s1,95,11
    bl shift
    fmov s0,s10
    vary s0,0.44,-0.22
    num s1,0.436
    fmsub s0,s8,s1,s0
    bl spin
    fmov s0,s11
    vary s0,0.62,0.65
    bl uniform
    mv -10,-3
    cv -10,7,-4,24,1,29
    qu 13,13,9,-2
    tst w22,#3
    b.eq LhackleDark
    grad -8,12,8,7,0x3540608d,0x17203ae9,0x040713aa
    b LhackleBarbs
LhackleDark:
    fill 0x020519ce
LhackleBarbs:
    mv 1,25
    qu -2,18,-2,7
    mv 1,24
    ln -6,14
    stroke 0x8eabc865,0.64
    restore
LnextHackle:
    subs w22,w22,#1
    b.gt Lhackle
    endscope

mantle:
    scope
    mv -36,-87
    cv -78,-67,-88,59,-42,132
    qu -18,173,0,180
    cv 89,98,93,-48,42,-81
    grad -76,4,70,19,0x334671ff,0x030619ff,0x222342ff
    bl hackles
    mv -37,-73
    cv -89,-35,-61,24,-58,81
    qu -37,105,-14,145
    qu -27,46,3,-76
    grad -68,-18,-9,4,0x182446ed,0x0608178d,0x13092011
    mv 22,-72
    cv 73,-65,86,-7,63,70
    qu 37,35,22,-72
    grad 32,-8,69,-4,0x13092011,0x28243d8c,0xa6583d5d
    glow -2,67,113,0x08081808,0x03041950,0x0c102300
    endscope

// Move the beak from an occluded rear view into a three-quarter profile.
// A curved culmen, nares, and small rictal bristles break its silhouette.
ravenHead:
    scope
    save
    ldr s8,[x20,#TURNHEAD]
    fmov s0,20
    fmul s0,s8,s0
    num s1,-88
    bl shift
    save
    fmov s0,s8
    vary s0,0.971,0.029
    fmov s1,1
    bl stretch
    mv 22,-24
    cv 66,-28,95,-18,121,11
    qu 127,17,125,24
    qu 117,18,104,17
    qu 75,13,45,20
    ln 26,20
    grad 84,-20,75,14,0x93624aff,0x282239ff,0x04040dff
    mv 35,21
    qu 69,9,119,19
    cv 104,20,69,32,25,32
    grad 92,16,92,28,0x0b0914ff,0x302a41ff,0x060a14ff
    mv 42,20
    cv 74,8,105,14,122,20
    stroke 0x010108ff,1.63
    mv 45,-21
    cv 78,-21,113,-4,124,18
    cv 108,-3,79,-10,45,-13
    grad 65,-23,106,7,0xffd490ff,0xb8764cdd,0x6f75a4aa
    mv 67,-7
    cv 88,-2,107,5,116,14
    qu 92,0,67,-7
    fill 0x898cacc8
    mv 47,19
    cv 62,14,87,9,114,17
    stroke 0x8284a591,0.54
    ellipse 56,-8,13,5
    fill 0x0c0815ff
    mv 53,-5
    qu 60,-13,70,-5
    stroke 0xc28b6daf,0.8
    restore

    mv 47,9
    qu 41,41,48,61
    ln 42,52
    ln 39,68
    ln 34,58
    qu 24,76,23,85
    ln 18,74
    qu -3,84,-10,97
    ln -8,85
    qu -21,93,-30,104
    ln -25,82
    ln -48,90
    qu -39,69,-39,64
    ln -57,80
    qu -53,62,-57,46
    qu -65,51,-71,62
    qu -57,34,-56,8
    cv -56,-55,-3,-69,31,-43
    qu 46,-34,61,-16
    ln 49,-18
    ln 65,-8
    ln 47,-8
    ln 60,3
    ln 51,0
    qu 43,7,53,18
    ln 51,15
    radial -17,-27,93,0x243157ff,0x090d20ff,0x020411ff
    mv -57,9
    cv -58,-37,-16,-73,25,-48
    qu 52,-30,60,-14
    qu 31,-39,18,-40
    cv -15,-59,-49,-32,-57,9
    grad -52,-3,21,-40,0x435685ff,0x8394aeff,0xdb7c4cff
    mv -56,5
    qu -52,-49,-13,-50
    stroke 0xffe6c6d6,1.03
    mv 6,-52
    qu 25,-50,37,-36
    stroke 0xffcc92ec,1.38
    // Filaments laid in streamlines from the crown down the nape.
    mov w22,#1409
    mov w27,#37215
Lfilament:
    rand s8
    rand s9
    rand s10
    rand s11
    fmov s0,s8
    vary s0,2,-1
    fmov s8,s0
    fmul s0,s8,s8
    fmov s1,1
    fsub s0,s1,s0
    fsqrt s12,s0
    num s0,48
    fmul s13,s0,s8
    fmov s0,s9
    vary s0,97,-47
    fmul s14,s0,s12
    fmov s0,s10
    vary s0,7,-6
    fadd s13,s13,s0
    fmov s0,s13
    fmov s1,s14
    bl go
    fmov s0,s13
    fmov s1,s14
    fmov s2,s11
    vary s2,11,6
    fmul s2,s2,s12
    fadd s3,s14,s2
    num s4,13
    fmsub s2,s12,s4,s13
    fmov s4,3
    fmsub s0,s4,s12,s0
    fadd s1,s1,s4
    bl quadTo
    tst w22,#15
    b.eq LfilamentShine
    tst w22,#3
    b.eq LfilamentLight
    stroke 0x0102109c,0.9
    b LmoreHair
LfilamentShine:
    stroke 0x8996b677,0.39
    b LmoreHair
LfilamentLight:
    stroke 0x4a63936b,0.49
LmoreHair:
    subs w22,w22,#1
    b.gt Lfilament
    ldr s8,[x20,#TURNHEAD]
    fcmp s8,#0.0
    b.le LheadDone
    fmov s0,s8
    bl opacity
    mv -21,-8
    qu 17,-33,54,-8
    qu 40,12,21,15
    qu 9,11,-21,19
    qu -5,12,2,6
    qu -11,10,-16,10
    qu 5,0,-12,-6
    radial 20,0,36,0x000008ff,0x010212dd,0x00000a00
    mv -4,-4
    cv 7,-20,28,-27,48,-10
    qu 39,-14,36,-13
    qu 11,-17,-4,-4
    grad 11,-19,27,-11,0x6b7896bb,0x2d3f67ff,0x110c16ff
    mv 6,3
    cv 14,17,32,16,36,-3
    qu 23,18,6,3
    fill 0x9c5e50bc
    mv 3,9
    cv 14,17,32,14,36,0
    stroke 0x61658ac2,0.67
    mv 35,-13
    qu 48,-10,60,0
    mv 37,-9
    qu 46,-10,55,-5
    mv 37,-5
    qu 42,-9,53,10
    stroke 0x050516ff,0.62
    mv 39,1
    qu 55,3,75,8
    mv 41,0
    qu 54,1,66,5
    mv 39,3
    qu 52,4,69,14
    stroke 0x181227ff,0.61
    glow 21,0,28,0xff672381,0xff410b38,0xff190000
    ellipse 10,-11,22,22
    radial 21,1,12,0xffaa24ff,0xf3320aff,0x130009ff
    ellipse 15,-6,12,12
    fill 0x090308ff
    ellipse 16,-6,4,3
    fill 0xfffaffff
LheadDone:
    restore
    endscope
// Accelerate into the pupil only after the head turn is complete.
// In the last part of the move the reflection is the next live sky.
ravenInSky:
    scope
    earlier 7.5,LnoCorvus
    later 10.1,LnoCorvus
    realEase 7.514,8.35
    fmov s8,s0
    realEase 8.13,9.37
    fmov s9,s0
    realEase 8.414,9.083
    str s0,[x20,#TURNHEAD]
    realEase 8.876,9.581
    fmov s10,s0
    realEase 9.201,10.135
    fmov s11,s0
    realEase 9.76,10.083
    str s0,[x20,#PUPIL]
    realSince s0,7.5
    vary s0,10.082,1.52
    num s1,2.7
    fmsub s0,s9,s1,s0
    str s0,[x20,#BEAT]
    bl _sinf
    fmov s12,s0
    fmov s0,s9
    vary s0,-0.73,0.895
    str s0,[x20,#AMPLITUDE]
    fmov s0,s8
    vary s0,0.749,-0.423
    num s1,0.587
    fmsub s0,s1,s9,s0
    num s1,0.283
    fmadd s0,s1,s11,s0
    str s0,[x20,#RAVEN_ROLL]
    bl ___sincosf_stret
    fmov s13,s0
    fmov s14,s1
    fmov s0,s8
    vary s0,0.44,0.328
    num s1,0.989
    fmadd s0,s9,s1,s0
    num s1,0.811
    fmadd s0,s10,s1,s0
    fmov s15,s0
    fmov s0,s11
    vary s0,6.638,0
    bl _exp2f
    fmul s15,s0,s15
    str s15,[x20,#RAVEN_SIZE]
    fdiv s0,s13,s15
    fdiv s1,s14,s15
    str s0,[x20,#EYE_RS]
    str s1,[x20,#EYE_RC]
    // The projected position is a smooth blend between the body centre
    // and a pin on the eye. Both retain the same roll and magnification.
    fmov s0,s8
    vary s0,-528,986
    num s1,145
    fmadd s0,s1,s9,s0
    num s1,540
    fsub s1,s1,s0
    fmadd s8,s1,s10,s0
    realEase 7.497,8.432
    vary s0,-1270,2224
    num s1,51
    fmadd s0,s12,s1,s0
    num s1,119
    fmsub s0,s9,s1,s0
    num s1,960
    fsub s1,s1,s0
    fmadd s9,s1,s10,s0
    num s0,41
    num s1,-88
    fmul s2,s0,s14
    fmsub s2,s1,s13,s2
    fmul s3,s0,s13
    fmadd s3,s1,s14,s3
    fmul s2,s2,s15
    fmul s3,s3,s15
    fmsub s8,s10,s2,s8
    fmsub s9,s10,s3,s9
    str s8,[x20,#RAVEN_X]
    str s9,[x20,#RAVEN_Y]
    fadd s0,s8,s2
    fadd s1,s9,s3
    str s0,[x20,#EYE_X]
    str s1,[x20,#EYE_Y]
    earlier 9.258,Locclude
    bl freezeView
Locclude:
    bl exposedRaven
LnoCorvus:
    endscope

// During the orbit one shoulder recedes and the other passes close
// to the lens. Project both spars in the same frame as the tail.
wingPair:
    scope
    mov w22,#1
LwingPair:
    save
    scvtf s8,w22
    ldr s9,[x20,#YAW_S]
    fmul s10,s8,s9
    fmov s0,1
    fmov s1,0.5
    fmsub s0,s9,s1,s0
    fmul s0,s0,s8
    num s1,0.14
    fmadd s0,s1,s9,s0
    num s1,0.336
    fmul s1,s1,s10
    fmov s2,wzr
    fmov s3,1
    num s4,0.069
    fmadd s3,s10,s4,s3
    fmov s4,wzr
    fmov s5,wzr
    bl plane
    bl wing
    restore
    neg w22,w22
    cmp w22,#0
    b.lt LwingPair
    endscope

// The two moves through the eye share the head, lens and feather shader.
exposedRaven:
    enter
    pairin x19,xzr
    ldr x19,[x20,#128]
    cg Flush
    addr x0,_hair
    imm w1,W*H*4
    bl _bzero
    save
    fmov s0,s8
    fmov s1,s9
    bl shift
    ldr s0,[x20,#RAVEN_ROLL]
    bl spin
    fmov s0,s15
    bl uniform
    earlier 19.0,LfirstPass
    num s0,44
    fcmp s15,s0
    b.gt LonlyHead
    b LdrawWings
LfirstPass:
    later 9.728,LonlyHead
LdrawWings:
    save
    fmov s0,s12
    vary s0,0.088,0.012
    bl spin
    bl rudder
    restore
    bl wingPair
    bl mantle
LonlyHead:
    bl ravenHead
    restore
    cg Flush
    pairout x19,xzr
    parallel H,plumeRow
    earlier 9.258,LskipLens
    later 19.785,LskipLens
    cg Flush
    parallel H,corneaRow
LskipLens:
    leave

corneaRow:
    beginRay
    scvtf s9,w1
    ldr s0,[x20,#EYE_Y]
    fsub s9,s9,s0
    ldr s0,[x20,#EYE_X]
    fneg s8,s0
    ldr s10,[x20,#EYE_RC]
    ldr s11,[x20,#EYE_RS]
    fmul s12,s8,s10
    fmadd s12,s9,s11,s12
    fmul s13,s9,s10
    fmsub s13,s8,s11,s13
    ldr s14,[x20,#PUPIL]
LblackPearl:
    fmul s0,s12,s12
    fmadd s0,s13,s13,s0
    fsqrt s15,s0
    num s0,11.1
    fcmp s15,s0
    b.gt LpassedEye
    fmov s0,0.125
    fmax s0,s0,s15
    fdiv s17,s12,s0
    fdiv s18,s13,s0
    num s0,0.615
    num s1,23
    fmadd s1,s15,s0,s1
    fmul s0,s1,s17
    fmul s1,s1,s18
    bl liquidNoise
    fmov s19,s0
    fmov s0,2.25
    num s1,81
    fmadd s1,s15,s0,s1
    fmul s0,s1,s17
    fmul s1,s1,s18
    bl noise
    fmov s1,0.5625
    fmadd s19,s1,s0,s19
    fmov s1,0.1875
    fmadd s20,s19,s1,s15
    num s0,10.25
    fsub s0,s0,s20
    fmov s1,1.5
    fmul s0,s0,s1
    sat s0
    fmov s1,5.25
    fsub s1,s20,s1
    fmov s2,3
    fmul s1,s1,s2
    sat s1
    fmul s0,s0,s1
    fmov s1,0.5
    fmov s2,0.6875
    fmadd s2,s19,s1,s2
    fmul s0,s0,s2
    ldr q16,corneaBlack
    light irisCoal,v0
    pulseAt s0,s20,5.91,2.46
    fmov s1,0.5625
    fmadd s1,s19,s1,s30
    fmul s0,s0,s1
    light irisRing,v0
    pulseAt s0,s15,10.82,5.0
    light irisShell,v0
    spot s0,s12,s13,-3.3,-4.75,0.31,0.52
    fmul s0,s0,s0
    light skyPearl,v0
    spot s0,s12,s13,-3.25,-4.55,0.733,1.166
    fmul s0,s0,s0
    light pearlWhite,v0
    spot s0,s12,s13,2.0,-6.2,2.39,3.8
    light pearlWhite,v0
    // Scale up the moving image in the pupil as the iris slides away.
    fmov s0,13
    fmul s0,s14,s0
    fsub s0,s0,s15
    fmov s1,0.625
    fmul s0,s0,s1
    sat s0
    addr x9,_pixels
    sub x9,x22,x9
    addr x10,_world
    ldr s1,[x10,x9]
    uxtl v1.8h,v1.8b
    uxtl v1.4s,v1.4h
    ucvtf v1.4s,v1.4s
    fsub v1.4s,v1.4s,v16.4s
    fmla v16.4s,v1.4s,v0.s[0]
    num s1,8.75
    fmul s1,s1,s14
    fsub s1,s15,s1
    fmov s2,3
    fmul s1,s2,s1
    invsq s1
    fmul s1,s1,s14
    light amberWarp,v1
    storepixel x22
LpassedEye:
    fadd s12,s12,s10
    fsub s13,s13,s11
    add x22,x22,#4
    subs w23,w23,#1
    b.gt LblackPearl
    pairout x19,x20
    endscope
rgb corneaBlack,2,2,7
rgb irisCoal,245,48,13
rgb irisRing,249,139,42
rgb irisShell,87,40,44
rgb skyPearl,72,93,168
rgb pearlWhite,471,508,603
rgb amberWarp,223,105,19

// A second pass integrates the curved mantle and the folded vanes.
// Resolve the finer barbules in object coordinates, and let the projected
// normal select between blue interference and the red light of the eclipse.
plumeRow:
    scope
    pairin x19,x20
    mov x20,x0
    addr x22,_pixels
    addr x24,_hair
    mov w9,#4320
    madd x22,x1,x9,x22
    madd x24,x1,x9,x24
    mov w23,#W
    fmov s30,1
    fmov s31,wzr
    scvtf s9,w1
    ldr s0,[x20,#RAVEN_Y]
    fsub s9,s9,s0
    ldr s0,[x20,#RAVEN_X]
    fneg s8,s0
    ldr s10,[x20,#EYE_RC]
    ldr s11,[x20,#EYE_RS]
    fmul s12,s8,s10
    fmadd s12,s9,s11,s12
    fmul s13,s9,s10
    fmsub s13,s8,s11,s13
    ldr s0,[x20,#TURNHEAD]
    fmov s1,20
    fmul s14,s0,s1
    ldr s15,[x20,#RAVEN_SIZE]
Lplume:
    ldrb w9,[x24,#3]
    cbz w9,LemptyPlume
    ucvtf s28,w9
    num s0,0.00392156863
    fmul s28,s0,s28
    readpixel x24
    fdiv s0,s30,s28
    fmul v16.4s,v16.4s,v0.s[0]
    fmov s27,s16
    fmov s0,0.25
    fmul s27,s27,s0
    fmov s0,0.625
    mov s1,v16.s[2]
    fmadd s27,s1,s0,s27
    num s0,0.018
    num s1,0.294
    fmadd s27,s0,s27,s1
    sat s27
    // Neck and crown have distinct radii and normals.
    fsub s17,s12,s14
    num s0,88
    fadd s18,s13,s0
    num s0,21
    fsub s0,s17,s0
    fmul s0,s0,s0
    fmadd s0,s18,s18,s0
    num s1,132
    fcmp s0,s1
    b.le LplumeMix
    num s0,0.01899
    fmul s19,s17,s0
    num s0,0.01775
    fmul s20,s18,s0
    fmul s21,s19,s19
    fmadd s21,s20,s20,s21
    fmov s0,1.1875
    fcmp s21,s0
    b.le LcrownShade
    fmov s0,0.5
    fmul s17,s12,s0
    fmov s0,26
    fsub s18,s13,s0
    num s0,0.01346
    fmul s19,s12,s0
    num s0,0.00716
    fmul s20,s18,s0
    fmul s21,s19,s19
    fmadd s21,s20,s20,s21
    fmov s0,1.0625
    fcmp s21,s0
    b.le LneckShade
    // Angled microscratches run along the rachis, not the image axes.
    fabs s17,s12
    fmov s0,0.1875
    fmadd s18,s17,s0,s13
    num s0,168
    fcmp s17,s0
    b.ge LnarrowVane
    fmov s0,s17
    fmov s17,s18
    fmov s18,s0
LnarrowVane:
    num s0,0.0793
    fmul s0,s17,s0
    num s1,0.488
    fmul s1,s1,s18
    bl liquidNoise
    fmov s22,s0
    uvNoise s17,s18,0.173,1.81
    fmov s1,0.5
    fmadd s22,s0,s1,s22
    uvNoise s18,s17,2.095,0.347
    fmov s1,0.5
    fmadd s22,s0,s1,s22
    num s0,0.235
    fmov s1,0.8125
    fmadd s0,s0,s22,s1
    fmul v16.4s,v16.4s,v0.s[0]
    pulseAt s0,s17,198,0.011
    fmov s1,0.5625
    fmadd s1,s22,s1,s30
    fmul s0,s0,s1
    fmul s0,s0,s27
    light armSheen,v0
    fmov s0,0.625
    fmadd s1,s22,s0,s0
    fmul s1,s1,s27
    light copperGlint,v1
    b LfeatherEdge
LneckShade:
    fmov s0,0.375
    fmul s17,s17,s0
    fmov s0,0.375
    fmul s18,s18,s0
    b Lthroat
LcrownShade:
    fmov s0,15
    fadd s17,s17,s0
Lthroat:
    // The local grain arcs back from the bill to the nape.
    fmov s0,0.4375
    fmadd s23,s18,s0,s17
    fmov s0,0.1875
    fmul s1,s17,s0
    fmsub s23,s1,s19,s23
    fmov s0,0.25
    fmsub s24,s17,s0,s18
    waterField s23,s24,0.419,0.113
    fmov s22,s0
    num s1,0.215
    fmadd s23,s1,s22,s23
    uvNoise s23,s24,1.285,0.229
    fmov s1,0.75
    fmadd s22,s1,s0,s22
    uvNoise s23,s24,4.14,0.634
    fmov s1,0.5625
    fmadd s22,s0,s1,s22
    uvNoise s23,s24,9.1,1.32
    fmov s1,0.3125
    fmadd s22,s0,s1,s22
    num s0,0.354
    fmov s1,0.875
    fmadd s0,s0,s22,s1
    fmax s0,s0,s31
    fmul v16.4s,v16.4s,v0.s[0]
    fmov s0,0.5625
    fmadd s0,s22,s0,s30
    fmul s0,s0,s27
    fmov s1,0.375
    fsub s1,s1,s19
    sat s1
    fmul s1,s1,s0
    light ultramarine,v1
    fmov s1,0.4375
    fmul s1,s20,s1
    fsub s1,s19,s1
    fmax s1,s31,s1
    fmul s1,s1,s1
    fmul s1,s1,s0
    light copperGlint,v1
    // A soft edge from the backlight grazes only the exposed side.
    fmov s0,0.6875
    fmul s0,s19,s0
    fmov s1,0.875
    fmsub s0,s1,s20,s0
    sat s0
    fmul s0,s0,s0
    pulseAt s1,s21,0.973,14.4
    fmul s0,s1,s0
    fmov s1,0.5625
    fmadd s1,s1,s22,s30
    fmul s0,s0,s1
    light rimCoal,v0
LfeatherEdge:
    addr x9,_hair
    sub x9,x24,x9
    mov w10,#4320
    cmp x9,x10
    b.lo LplumeMix
    sub x10,x24,x10
    ldrb w10,[x10,#3]
    ucvtf s0,w10
    num s1,0.00392156863
    fmsub s0,s0,s1,s30
    light hotRim,v0
LplumeMix:
    fmul v16.4s,v16.4s,v28.s[0]
    fsub s28,s30,s28
    ldr s0,[x22]
    uxtl v0.8h,v0.8b
    uxtl v0.4s,v0.4h
    ucvtf v0.4s,v0.4s
    fmla v16.4s,v0.4s,v28.s[0]
    storepixel x22
LemptyPlume:
    fadd s12,s12,s10
    fsub s13,s13,s11
    add x22,x22,#4
    add x24,x24,#4
    subs w23,w23,#1
    b.gt Lplume
    pairout x19,x20
    endscope
rgb armSheen,1,6,12
rgb ultramarine,5,11,23
rgb copperGlint,23,6,5
rgb rimCoal,72,27,9
rgb hotRim,190,61,24
