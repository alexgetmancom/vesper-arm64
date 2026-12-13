faceInk:
    scope
    bl mouth
    mov w22,#0
Lpair:
    save
    cbz w22,Lnormal
    scale -1,1
Lnormal:
    move 118,0
    bl eyeInk
    restore
    add w22,w22,#1
    cmp w22,#2
    b.lt Lpair
    endscope

eyeInk:
    scope
    ldr s15,[x20,#BLINK]
    bl aurora
    // The brow tapers at both ends. Two layers of angled filaments have
    // different lengths and opacity so that some of the skin remains visible.
    mov w27,#11353
    mov w22,#0
Lbrow:
    rand s8
    rand s9
    rand s14
    rand s13
    fmul s10,s8,s8
    fmov s0,s8
    vary s0,176,-102
    fmov s1,s8
    vary s1,-85,-48
    num s2,35
    fmadd s1,s10,s2,s1
    fmov s2,11.0
    fmadd s1,s2,s9,s1
    fmov s2,5.0
    fmadd s1,s2,s13,s1
    fmov s10,s0
    fmov s11,s1
    bl go
    num s0,9.0
    fmadd s0,s0,s9,s10
    fmov s2,21.0
    fmadd s0,s2,s8,s0
    fmov s1,-15.0
    fadd s1,s1,s11
    fmov s3,17.0
    fmadd s1,s3,s8,s1
    fmov s3,5.0
    fmsub s1,s3,s14,s1
    fmov s2,19.0
    fadd s2,s2,s10
    fmov s3,18.0
    fmadd s2,s3,s8,s2
    fmov s3,19.0
    fmadd s2,s3,s14,s2
    fmov s3,-18.0
    fadd s3,s11,s3
    num s4,28
    fmadd s3,s4,s8,s3
    fmov s4,9.0
    fmsub s3,s4,s14,s3
    bl quadTo
    tst w22,#7
    b.eq LbrowLight
    tst w22,#1
    b.eq LbrowFine
    stroke 0x160d17c6,0.375
    b LbrowNext
LbrowFine:
    stroke 0x100b16c1,0.25
    b LbrowNext
LbrowLight:
    stroke 0x7467779c,0.16
LbrowNext:
    add w22,w22,#1
    cmp w22,#518
    b.lt Lbrow
    // Elongated eyeliner and a vermilion vow beneath each eye.
    save
    move 86,-8
    fmov s0,s15
    vary s0,-0.43,0.43
    bl spin
    mv -10,-4
    qu 13,-6,28,-27
    qu 12,-3,-1,2
    qu -8,0,-10,-4
    grad -4,0,26,-32,0x0a0412d8,0x130819ff,0x270c2332
    restore
    mv 102,31
    cv 83,81,39,106,-18,127
    qu 42,111,76,80
    qu 67,104,10,158
    cv 48,129,100,81,102,31
    grad 93,57,51,134,0x3e001bf0,0x810822de,0x80032364
    mv 85,76
    qu 68,102,38,127
    stroke 0xff72785c,0.65
    mv 0,128
    qu 44,107,55,96
    stroke 0x40011c85,0.55
    // At a blink the follicle stays on the analytical lid boundary. A
    // different length and curvature per hair prevents a comb-like silhouette.
    mov w22,#0
    mov w27,#44313
Llash:
    rand s0
    scvtf s8,w22
    fadd s8,s8,s0
    vary s8,0.01232,-0.904
    num s0,89
    fmul s9,s8,s0
    fmov s0,s8
    fmov s1,s15
    bl lid
    fmov s12,s2
    fmov s11,s0
    fmov s10,s1
    rand s13
    rand s14
    save
    fmov s0,s9
    fmov s1,-1.5
    fmadd s1,s1,s12,s10
    bl shift
    fmov s0,s8
    vary s0,0.93,0.31
    fmov s1,0.375
    fmadd s0,s1,s14,s0
    bl spin
    fmov s0,s13
    vary s0,0.37,0.151
    fmov s1,s14
    vary s1,0.73,0.49
    fmov s2,0.3125
    fmadd s1,s8,s2,s1
    fmov s2,1.375
    fmov s3,-0.375
    fmadd s2,s15,s2,s3
    fmul s1,s1,s2
    bl stretch
    mv -2,0
    cv -1,-11,2,-14,-4,-27
    cv 2,-20,3,-11,2,1
    qu 0,4,-2,0
    fill 0x090610e4
    tst w22,#3
    b.ne LlashDone
    mv -1,-6
    qu 2,-17,-4,-27
    stroke 0x757aa36a,0.54
LlashDone:
    restore
    tbnz w22,#0,LlashNext
    save
    fmov s0,s9
    fmov s1,5.25
    fmadd s1,s1,s12,s11
    bl shift
    fmov s0,s8
    vary s0,-1.15,-0.22
    fmov s1,0.4375
    fmadd s0,s1,s13,s0
    bl spin
    fmov s0,s14
    vary s0,0.34,0.11
    fmov s1,s13
    vary s1,0.85,0.28
    fmov s2,0.375
    fmov s3,0.75
    fmadd s2,s8,s2,s3
    fmul s1,s1,s2
    bl stretch
    mv -1,-1
    cv -1,6,3,12,0,26
    qu 5,6,1,-1
    fill 0x130714d3
    restore
LlashNext:
    add w22,w22,#1
    cmp w22,#151
    b.lt Llash

    // Minute glints of moisture follow the lower rim.
    mov w22,#68
Ldew:
    rand s8
    vary s8,1.81,-0.91
    fmov s0,s8
    fmov s1,s15
    bl lid
    fmov s1,4.0
    fmadd s9,s1,s2,s0
    rand s0
    fmov s1,3.75
    fmadd s9,s1,s0,s9
    rand s2
    vary s2,0.87,0.21
    fmov s3,0.375
    fmul s3,s2,s3
    num s0,89
    fmul s0,s8,s0
    fmov s1,s9
    bl ovalAt
    fill 0xe9efffa1
    subs w22,w22,#1
    b.gt Ldew
    endscope
mouth:
    enter
    mv -69,201
    cv -42,205,-33,197,-9,202
    qu 0,204,9,202
    cv 27,197,47,205,69,201
    cv 50,202,34,208,0,207
    cv -34,208,-50,202,-69,201
    fill 0x21051dcc
    mv -31,219
    qu -21,221,-15,219
    stroke 0xffc7cf94,1.25
    ellipse -11,217,5,2
    ellipse -3,217,3,1
    fill 0xfffffacb
    leave
// Radial seal reflected in the cornea. Clip it against the instantaneous
// upper and lower lid curves even when the pupil is following the light.
aurora:
    scope
    ldr s8,[x20,#HEAT]
    fcmp s8,#0.0
    b.le LsealDone
    save
    mov w22,#0
LsealPath:
    scvtf s9,w22
    vary s9,0.03125,-1
    fmov s0,s9
    fmov s1,s15
    bl lid
    num s0,89
    fmul s0,s0,s9
    cbnz w22,LsealNext
    bl go
    b LsealAlign
LsealNext:
    bl lineTo
LsealAlign:
    add w22,w22,#1
    cmp w22,#64
    b.le LsealPath
    mov w22,#64
LsealUnder:
    scvtf s9,w22
    vary s9,0.03125,-1
    fmov s0,s9
    fmov s1,s15
    bl lid
    fmov s1,s0
    num s0,89
    fmul s0,s0,s9
    bl lineTo
    subs w22,w22,#1
    b.ge LsealUnder
    cg ClosePath
    cg Clip
    ldp s0,s1,[x20,#76]
    bl shift
    ldr s0,[x20,#IMPACT]
    vary s0,0.014,0.084
    bl uniform
    fmov s0,s8
    bl opacity
    ldr s0,[x20,#T]
    vary s0,-2.14,0
    bl spin
    bl astrolabe
    restore
LsealDone:
    endscope

astrolabe:
    scope
    ellipse -206,-206,412,412
    ellipse -245,-245,490,490
    ellipse -261,-261,522,522
    stroke 0xffab607e,1.1
    ellipse -180,-180,360,360
    stroke 0xff380fd7,3.8
    ellipse -185,-185,370,370
    ellipse -276,-276,552,552
    stroke 0xffdca9d0,1.62
    save
    mov w22,#80
Ltick:
    mv 0,-246
    ln 0,-255
    stroke 0xff8641a7,2.4
    tst w22,#7
    b.ne LtickEnd
    mv 0,-278
    ln -11,-252
    ln 0,-212
    ln 11,-252
    cg ClosePath
    stroke 0xffd6afe2,2.3
    mv 0,-183
    ln 0,-236
    stroke 0xffcd9efc,1.62
    ellipse -3,-211,6,6
    fill 0xffe6ceff
LtickEnd:
    turn 0.078539816
    subs w22,w22,#1
    b.gt Ltick
    restore
    save
    ldr s0,[x20,#T]
    vary s0,3.38,0
    bl spin
    mov w22,#6
Lstarch:
    mv 0,-203
    qu 20,-124,178,-100
    ln 100,-171
    qu 33,-141,0,-203
    stroke 0xffb67d91,1.62
    ellipse -3,-184,6,6
    fill 0xfff0ceff
    turn 1.04719755
    subs w22,w22,#1
    b.gt Lstarch
    restore
    endscope
