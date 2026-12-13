// The flying buttresses are closer to the lens than the keep. Project them
// at three different depths to open the view as the lens clears each gate.
footTower:
    enter
    pairin x22,xzr
    rect -44,-22,88,942
    grad -44,0,44,0,0x522430ff,0x131320ff,0x03040dff
    rect -53,-6,106,13
    grad -53,0,53,0,0x7d4242ff,0x201c2bff,0x050511ff
    rect -41,3,7,880
    rect 10,2,4,898
    rect 19,4,6,890
    fill 0x0b0813ef
    rect -46,7,2,876
    rect -33,1,1,879
    fill 0xc13e2dad
    mov w22,#5
    save
Lpilaster:
    rect -44,0,88,7
    grad -44,0,44,0,0x743c31ff,0x080714ff,0x120c19ff
    rect -52,7,104,4
    grad -52,0,52,0,0xfcc485ff,0x230f18ff,0x151324ff
    rect -49,12,98,3
    fill 0x08060cff
    lancet -21,141,1.1,1.43
    lancet 1,141,1.1,1.43
    lancet 23,141,1.1,1.43
    rect -45,17,5,129
    rect -36,22,6,118
    rect 35,19,8,121
    grad -46,94,46,99,0xce7052ff,0x160d17ff,0x170c1dff
    move 0,156
    subs w22,w22,#1
    b.gt Lpilaster
    restore
    bl spire
    pairout x22,xzr
    leave
gallery:
    scope
    testafter 2.02,LgalleryDone
    ldr s8,[x20,#KEEPR]
    mov w22,#0
Lgate:
    save
    ldr s0,[x20,#340]
    ldr s1,[x20,#344]
    bl shift
    ldr s0,[x20,#KEEPA]
    bl spin
    cbz w22,LgateSide
    scale -1,1
LgateSide:
    fmov s0,s8
    bl uniform
    save
    fmov s0,s8
    vary s0,0.56,0.53
    bl uniform
    move 483,558
    scale 1.86,1.71
    bl footTower
    restore
    save
    fmov s0,s8
    vary s0,0.38,0.63
    bl uniform
    move 216,623
    scale 1.148,1.088
    bl footTower
    restore
    save
    fmov s0,s8
    vary s0,0.24,0.74
    bl uniform
    move 113,326
    scale 0.46,0.819
    bl footTower
    restore
    restore
    add w22,w22,#1
    cmp w22,#2
    b.lt Lgate
    save
    ease 1.344,1.74
    vary s0,600,0
    fmov s1,s0
    fmov s0,wzr
    bl shift
    rect 0,1207,1080,1100
    grad 0,1207,0,1983,0x0e0a1a00,0x170f20a5,0x060610ff
    restore
LgalleryDone:
    endscope

// A forked silhouette, with the wrist leading and the flight feathers
// lagging behind it. s8 is the stroke phase, s9 is the phase at the tips.
raven:
    scope
    mv -10,7
    ln -17,37
    ln -7,32
    ln 0,40
    ln 13,32
    ln 19,33
    ln 9,5
    fill 0x0b0812ff
    mov w26,#0
LravenBoth:
    save
    cbz w26,LravenRight
    scale -1,1
LravenRight:
    move 5,0
    fmov s0,s8
    vary s0,0.88,-0.23
    bl spin
    mv -3,-6
    qu 28,-14,54,-6
    ln 54,20
    qu 34,16,24,27
    ln 24,20
    ln 17,25
    ln 1,16
    grad 0,-12,1,25,0x201727ff,0x070512ff,0x09040dff
    mv 1,-7
    qu 24,-14,48,-7
    stroke 0xc13e3cce,1.35
    move 47,-5
    fsub s0,s9,s8
    vary s0,0.834,0.145
    bl spin
    mv -7,6
    qu 26,-9,80,-24
    qu 76,-12,47,-5
    ln 81,-12
    qu 75,2,41,3
    ln 78,0
    qu 72,11,40,11
    ln 66,11
    qu 61,18,33,19
    ln 52,21
    qu 31,26,3,25
    ln -12,22
    grad 20,-14,20,20,0x322337ff,0x090713ff,0x06040cff
    mv -5,3
    qu 19,-7,79,-24
    stroke 0xa64644df,1
    mv 1,6
    qu 26,8,68,-7
    mv 7,12
    ln 50,11
    stroke 0x4c3b53b0,1.03
    restore
    add w26,w26,#1
    cmp w26,#2
    b.lt LravenBoth
    mv -8,12
    qu -17,-1,-10,-15
    qu -4,-26,8,-19
    ln 11,-14
    ln 17,-6
    ln 10,-7
    qu 15,0,9,13
    qu 4,25,-8,12
    grad -12,-9,7,6,0x4d3845ff,0x120f1aff,0x06050cff
    ellipse 3,-15,3,3
    fill 0xe6492aff
    endscope

flock:
    scope
    testbefore 1.08,LnoFlock
    testafter 2.19,LnoFlock
    mov w27,#28837
    mov w22,#49
Lflock:
    rand s8
    rand s9
    rand s10
    rand s11
    rand s12
    rand s13
    ldr s14,[x20,#T]
    fmov s0,0.5
    fmsub s14,s8,s0,s14
    num s0,1.08
    fsub s14,s14,s0
    fmov s0,0.375
    fmov s1,1.8125
    fmadd s0,s10,s0,s1
    fmul s14,s14,s0
    fcmp s14,#0.0
    b.le LnextBird
    num s0,0.974
    fcmp s14,s0
    b.hs LnextBird
    fmov s0,1
    fsub s1,s0,s14
    fdiv s15,s0,s1
    save
    fmov s0,10
    fmul s0,s14,s0
    fmov s1,1
    fmin s0,s0,s1
    bl opacity
    // Rays diverge to the sides with a little cross wind.
    num s0,379
    num s1,33
    fmadd s0,s9,s0,s1
    fmul s0,s0,s15
    tbnz w22,#0,LflyRight
    fneg s0,s0
LflyRight:
    ldr s1,[x20,#340]
    fadd s0,s1,s0
    fmov s1,s11
    vary s1,618,-491
    num s2,186
    fmsub s1,s14,s2,s1
    fmul s1,s1,s15
    ldr s2,[x20,#344]
    fadd s1,s1,s2
    bl shift
    fmov s0,s12
    vary s0,1.35,-0.676
    bl spin
    fmov s0,s13
    vary s0,0.123,0.02
    fmul s0,s0,s15
    bl uniform
    num s0,24
    num s1,6.283185
    fmul s1,s1,s8
    fmadd s0,s0,s14,s1
    fmov s14,s0
    bl _sinf
    fmov s8,s0
    num s1,0.919
    fsub s0,s14,s1
    bl _sinf
    fmov s9,s0
    bl raven
    restore
LnextBird:
    subs w22,w22,#1
    b.gt Lflock
LnoFlock:
    endscope

// The foreground bridge is in front of the waterfall. Its arches sweep
// past at the rate dictated by the distance to the facade.
arcades:
    scope
    ldr s8,[x20,#SKIM]
    num s0,55
    fsub s8,s8,s0
    num s0,107
    fcmp s8,s0
    b.lt LarchesDone
    num s0,880
    fdiv s8,s0,s8
    mov x28,x19
    ldr x19,[x20,#128]
    addr x0,_hair
    imm w1,W*H*4
    bl _bzero
    mov w22,#0
Larches:
    save
    ldr s0,[x20,#340]
    ldr s1,[x20,#344]
    bl shift
    ldr s0,[x20,#KEEPA]
    bl spin
    fmov s0,s8
    bl uniform
    cbz w22,LarchFacing
    scale -1,1
LarchFacing:
    // Recessed voussoirs, a brass rim and the slender ribs in its reveal.
    mv -1,-617
    cv 218,-472,296,-237,297,-61
    ln 354,135
    ln 392,-104
    cv 315,-334,233,-496,-1,-693
    cg ClosePath
    grad 210,-443,347,-574,0x211c28ff,0x05040aff,0x322434ff
    mv -2,-658
    cv 177,-514,261,-370,326,-148
    stroke 0x726368ff,4.7
    mv -2,-680
    cv 166,-541,264,-399,338,-167
    stroke 0x090812ff,7.8
    mv -1,-671
    cv 177,-522,263,-389,333,-156
    stroke 0x925957ff,2.1
    mv -1,-620
    cv 212,-479,301,-246,300,-51
    stroke 0x0d0710ff,13
    mv -1,-619
    cv 212,-478,296,-246,296,-51
    stroke 0xfe7544ff,2
    mv -1,-625
    cv 209,-485,302,-249,302,-57
    stroke 0x793538ff,3
    mv -1,-640
    cv 193,-510,297,-290,310,-69
    stroke 0x8e7675fa,4
    mv 13,-655
    ln 27,-671
    mv 62,-597
    ln 79,-625
    mv 111,-552
    ln 131,-578
    mv 159,-505
    ln 184,-530
    mv 202,-446
    ln 226,-469
    mv 231,-395
    ln 267,-408
    mv 263,-325
    ln 299,-339
    mv 284,-253
    ln 328,-268
    stroke 0x08070bff,4.8
    save
    move 359,119
    scale 1.44,1.42
    bl footTower
    restore
    save
    move 283,288
    scale 0.634,0.963
    bl footTower
    restore
    mv 276,93
    ln 304,7
    ln 351,-69
    ln 320,64
    ln 331,374
    ln 283,375
    grad 280,93,339,97,0x734139ff,0x090913ff,0x0c0811ff
    mv 285,343
    ln 286,104
    ln 300,51
    stroke 0xf77547b0,2
    mv 257,-144
    ln 269,-181
    ln 280,-141
    ln 274,-93
    ln 263,-91
    cg ClosePath
    grad 258,-129,282,-133,0xff842aff,0x6a1412ff,0x1c0c14ff
    glow 268,-128,72,0xffedbaff,0xff5d2394,0xff2a0000
    save
    scale 1,0.26
    glow 268,-492,118,0xffefb5ee,0xfb3d2049,0xff120000
    restore
    restore
    add w22,w22,#1
    cmp w22,#2
    b.lt Larches
    cg Flush
    mov x19,x28
    parallel H,archStone
LarchesDone:
    endscope

// Inverse-project the near masonry. A shallow relief and a warm grazing
// highlight give the lower gallery the same material as the keep.
archStone:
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
    ldr s8,[x20,#340]
    fneg s8,s8
    ldr s9,[x20,#344]
    scvtf s0,w1
    fsub s9,s0,s9
    ldr s10,[x20,#SKIM]
    num s0,55
    fsub s10,s10,s0
    num s0,880
    fdiv s10,s10,s0
    ldr s11,[x20,#KEEPA]
LarchTex:
    ldrb w9,[x24,#3]
    cbz w9,LarchNext
    readpixel x24
    num s0,0.003921569
    ucvtf s17,w9
    fmul s17,s17,s0
    fmadd s18,s9,s11,s8
    fmsub s19,s8,s11,s9
    fmul s18,s18,s10
    fmul s19,s19,s10
    waterField s18,s19,0.108,0.061
    fmov s20,s0
    uvNoise s18,s19,0.332,0.457
    fmov s1,0.75
    fmadd s20,s0,s1,s20
    uvNoise s18,s19,1.152,1.328
    fmov s1,0.5625
    fmadd s20,s0,s1,s20
    fmov s0,0.3125
    fmadd s0,s20,s0,s30
    fmul v16.4s,v16.4s,v0.s[0]
    fmov s0,0.25
    fsub s0,s20,s0
    fmax s0,s0,s31
    fmul s0,s0,s0
    fmul s0,s0,s17
    light patina,v0
    fabs s18,s18
    num s0,247
    fsub s0,s18,s0
    num s1,0.012
    fmul s0,s0,s1
    invsq s0
    fmov s1,0.375
    fmadd s1,s1,s20,s30
    fmul s0,s0,s1
    fmul s0,s0,s17
    light viaduct,v0
    num s0,304
    fsub s0,s19,s0
    num s1,0.0061
    fmul s0,s0,s1
    invsq s0
    fmul s0,s0,s17
    light archHaze,v0
    fsub s17,s30,s17
    mov v29.16b,v16.16b
    readpixel x22
    fmla v29.4s,v16.4s,v17.s[0]
    mov v16.16b,v29.16b
    storepixel x22
LarchNext:
    add x22,x22,#4
    add x24,x24,#4
    fadd s8,s8,s30
    subs w23,w23,#1
    b.gt LarchTex
    pairout x19,x20
    endscope
rgb patina,31,37,44
rgb viaduct,26,6,12
rgb archHaze,84,17,11
