// The palace is built in receding arcades around a central sanctuary.
// Each element keeps its own local frame as the camera passes the ledges.
.macro belfry x,y,sx,sy
    save
    move \x,\y
    scale \sx,\sy
    bl spire
    restore
.endm
.macro lancet x,y,sx,sy
    save
    move \x,\y
    scale \sx,\sy
    bl litArch
    restore
.endm
litArch:
    enter
    mv -10,0
    ln -10,-60
    qu -9,-73,0,-80
    qu 10,-73,10,-60
    ln 10,0
    grad -10,0,10,0,0x41404aff,0x7d626aff,0x241322ff
    mv -8,0
    ln -8,-60
    qu -7,-70,0,-77
    qu 8,-70,8,-60
    ln 8,0
    fill 0x09040aff
    mv -5,0
    ln -5,-58
    qu -4,-68,0,-73
    qu 5,-68,5,-58
    ln 5,0
    ldr w9,[x20,#232]
    eor w9,w9,w9,lsl #13
    eor w9,w9,w9,lsr #17
    eor w9,w9,w9,lsl #5
    str w9,[x20,#232]
    tst w9,#3
    b.eq Lcandle
    tbnz w9,#4,Lshut
    grad 0,-74,0,0,0x120910ff,0x77262aff,0x280916ff
    b LframeArch
Lshut:
    grad 0,-74,0,0,0x080714ff,0x332333ff,0x100c19ff
    b LframeArch
Lcandle:
    grad 0,-74,0,0,0x3e0613ff,0xff6843ff,0xbc0613ff
LframeArch:
    rect -1,-68,2,68
    rect -6,-52,12,2
    rect -6,-15,12,2
    fill 0x17091ae6
    mv -10,-2
    ln -10,-60
    qu -9,-73,0,-80
    stroke 0xbb9a95aa,0.84
    leave
spire:
    scope
    // Vanes and weathered copper ribs around a steep, faceted slate roof.
    mv -44,0
    ln -44,-281
    ln -51,-300
    ln -22,-362
    ln 0,-525
    ln 20,-370
    ln 48,-292
    ln 43,-261
    ln 43,0
    grad -47,0,44,0,0x553237ff,0x12101cff,0x292a37ff
    mv -42,-297
    ln -12,-375
    ln 0,-525
    ln 0,-302
    fill 0x0b0913ff
    mv 1,-302
    ln 0,-501
    ln 9,-360
    ln 23,-302
    grad 0,-495,17,-301,0x38222bff,0x575361ff,0x1d1521ff
    mv -20,-365
    ln 0,-525
    ln 20,-370
    mv -11,-294
    ln 0,-518
    mv -42,-292
    ln -15,-375
    stroke 0xd95142ca,1.35
    mv 0,-508
    ln 22,-295
    mv 2,-310
    ln 1,-467
    stroke 0xa39ca8bc,0.96
    rect -1,-556,2,54
    rect -8,-539,16,2
    fill 0x31131cff
    ellipse -2,-558,4,4
    fill 0xffc7a6ff
    rect -8,-475,16,4
    rect -12,-449,24,3
    rect -16,-413,32,5
    rect -21,-381,42,6
    rect -32,-341,64,5
    rect -40,-319,80,4
    grad -32,0,28,0,0x682b33ff,0x151221ff,0x413744ff
    // Narrow galleries of windows separated by articulated buttresses.
    rect -48,-294,96,23
    rect -48,-164,96,12
    rect -51,-79,102,18
    grad -44,0,45,0,0x563444ff,0x1d1521ff,0x05060dff
    rect -40,-271,81,104
    rect -42,-150,82,69
    fill 0x0b0810ff
    mov w22,#0
LtowerCol:
    save
    scvtf s8,w22
    fmov s0,s8
    vary s0,17,-34
    fmov s1,wzr
    bl shift
    lancet 0,-181,0.65,1.08
    lancet 0,-93,0.57,0.68
    lancet 0,-1,0.57,0.68
    rect -11,-294,5,294
    grad -11,0,-6,0,0x6a6774ff,0x29232cff,0x060610ff
    mv -10,-302
    ln -7,-333
    ln -5,-301
    ln -2,-281
    ln -13,-281
    grad -12,0,-4,0,0xae494aff,0x363140ff,0x090714ff
    rect -12,-285,9,3
    rect -12,-171,9,4
    rect -13,-80,10,5
    fill 0x6c5a5fff
    restore
    add w22,w22,#1
    cmp w22,#5
    b.lt LtowerCol
    mv -50,-301
    ln 47,-301
    mv -50,-295
    ln 48,-295
    mv -48,-165
    ln 49,-165
    mv -51,-80
    ln 51,-80
    stroke 0x917980d2,1.31
    mv -47,-293
    ln -47,-1
    mv -44,-196
    ln -44,-1
    stroke 0xef4535cd,1.15
    mv 44,-288
    ln 44,-24
    stroke 0x7d777bbb,1.65
    endscope

// Oblique arches with open, thinning ribs and a line of pinnacles.
bridge:
    scope
    mv -4,-4
    ln 111,-4
    ln 111,231
    ln 102,232
    cv 101,137,109,66,54,24
    cv -3,65,6,137,6,224
    ln -4,225
    grad 0,0,80,74,0x51404aff,0x141522ff,0x060710ff
    mv 5,214
    cv 5,130,-2,68,54,24
    cv 106,63,102,121,102,231
    stroke 0xb03535d9,2.1
    mv 11,217
    cv 8,91,16,63,54,31
    qu 99,65,96,167
    stroke 0x1d1b27ff,3.8
    mv 12,213
    cv 9,92,16,62,54,32
    stroke 0x656371d9,0.93
    mv 54,38
    ln 50,50
    ln 53,74
    ln 58,50
    fill 0x340a18ff
    rect -5,-8,118,8
    grad 0,-8,0,0,0x6d616eff,0x191620ff,0x080814ff
    rect -6,-10,120,2
    rect -6,6,120,2
    fill 0x795654ff
    save
    mov w22,#12
LbridgePost:
    rect -1,-24,3,14
    rect -2,-25,5,3
    fill 0x201423ff
    mv 0,-23
    ln 1,-36
    ln 2,-23
    fill 0x722e32ff
    move 9,0
    subs w22,w22,#1
    b.gt LbridgePost
    restore
    mv 0,-18
    ln 108,-18
    stroke 0x4d464eff,1.5
    endscope

.macro bridgeAt x,y,sx,sy,r
    save
    move \x,\y
    turn \r
    scale \sx,\sy
    bl bridge
    restore
.endm

// An irregular basalt pendant below the fortress. Each shard is faceted
// around a common tip so the underside breaks into a forest of silhouettes.
shard:
    enter
    mv -54,-6
    ln -41,92
    ln -33,108
    ln -18,256
    ln -7,264
    ln 0,337
    ln 16,213
    ln 39,127
    ln 51,-8
    grad -49,36,45,31,0x473745ff,0x15131dff,0x040411ff
    mv -49,15
    ln -19,-7
    ln -9,129
    ln -22,187
    ln -32,103
    grad -40,8,-20,166,0x635662ff,0x161220ff,0x080815ff
    mv -6,0
    ln 29,80
    ln 0,324
    ln 12,110
    fill 0x090612ff
    mv 27,7
    ln 51,-8
    ln 7,251
    ln 19,104
    grad 41,0,22,125,0x352e39ff,0x111217ff,0x23131bff
    mv -51,0
    ln -32,110
    ln -18,250
    mv -8,257
    ln 0,337
    mv 50,24
    ln 19,180
    stroke 0x9b2325d1,1.6
    mv -14,0
    ln -11,93
    ln -17,161
    mv 16,124
    ln 11,186
    stroke 0x544d61b0,1.25
    leave

basalt:
    scope
    mov w22,#0
    mov w27,#21849
Lbasalt:
    rand s8
    rand s9
    rand s10
    rand s11
    save
    vary s8,2,-1
    num s0,394
    fmul s0,s0,s8
    fmov s1,s9
    vary s1,95,-64
    bl shift
    fmov s0,s10
    vary s0,0.16,-0.08
    bl spin
    fmov s0,s11
    vary s0,0.72,0.17
    fabs s1,s8
    fmov s2,1.25
    fsub s1,s2,s1
    fmov s2,1.25
    num s3,0.28
    fmadd s2,s9,s2,s3
    fmul s1,s1,s2
    bl stretch
    bl shard
    restore
    add w22,w22,#1
    cmp w22,#89
    b.lt Lbasalt
    endscope

apse:
    scope
    mv -100,6
    ln -100,-283
    ln -73,-334
    ln -53,-338
    ln 0,-443
    ln 49,-353
    ln 100,-309
    ln 100,7
    grad -97,-27,96,-22,0x51474eff,0x191725ff,0x060915ff
    mv -91,-45
    ln -84,-296
    ln 0,-419
    ln 82,-292
    ln 86,-41
    grad -68,-250,70,-250,0x050710ff,0x351423ff,0x080810ff
    mv -85,-274
    ln 0,-433
    ln 84,-276
    stroke 0x58525fff,6.2
    mv -88,-271
    ln 0,-433
    ln 84,-276
    stroke 0xd98870d9,1.4
    mv -61,-154
    ln -61,-259
    qu -57,-327,0,-353
    qu 57,-327,61,-259
    ln 61,-156
    grad -61,0,62,0,0x49444cff,0xe03025ff,0x211c28ff
    mv -55,-155
    ln -55,-259
    qu -55,-315,0,-349
    qu 55,-315,55,-259
    ln 55,-155
    fill 0x110813ff
    glow 0,-240,138,0xff4631d2,0xf2131544,0xff000000
    mov w22,#0
LapseCol:
    mov w9,#4
    str w9,[x20,#232]
    save
    scvtf s8,w22
    fmov s0,s8
    vary s0,15,-45
    num s1,-159.0
    bl shift
    scale 0.715,1.33
    bl litArch
    restore
    add w22,w22,#1
    cmp w22,#7
    b.lt LapseCol
    save
    move 0,-290
    ellipse -48,-48,96,96
    radial 0,0,48,0xffd469ff,0xe7181eff,0x3c0410ff
    ellipse -43,-43,86,86
    ellipse -48,-48,96,96
    ellipse -13,-13,26,26
    stroke 0x130b16ff,3.8
    mov w22,#12
Lrose:
    mv 0,-10
    qu -12,-29,0,-44
    qu 11,-28,0,-10
    stroke 0x150810ff,2.7
    ellipse -3,-39,6,6
    fill 0xffdb9bc2
    turn 0.52359878
    subs w22,w22,#1
    b.gt Lrose
    restore
    rect -100,-162,200,12
    rect -103,-140,206,15
    grad -104,-145,88,-137,0x59505dff,0x271f2bff,0x0d0a13ff
    mov w22,#6
    save
    move -80,0
Lnave:
    lancet 0,-22,1.36,1.16
    rect -18,-134,6,134
    grad -18,0,-12,0,0xa59396ff,0x29242dff,0x0a0712ff
    move 32,0
    subs w22,w22,#1
    b.gt Lnave
    restore
    mv -100,-164
    ln 100,-164
    mv -103,-143
    ln 103,-143
    mv -103,-129
    ln 103,-129
    stroke 0x92878fe4,1.24
    glow 0,-234,101,0xff53284e,0xff221521,0xff210000
    endscope

parapet:
    scope
    save
    move -365,-41
    mov w22,#30
Lrampart:
    rect -13,-3,26,93
    grad -14,0,11,0,0x685560ff,0x1b1525ff,0x060712ff
    mv -11,2
    ln -11,47
    qu 0,76,11,47
    ln 11,2
    fill 0x100b17ff
    rect -14,0,27,6
    rect -15,-17,30,4
    fill 0x322635ff
    rect -13,-19,26,2
    rect -14,0,27,2
    fill 0x8b7b78ff
    tst w22,#1
    b.eq LrampartsEven
    lancet 0,52,0.68,0.515
LrampartsEven:
    rect -14,-31,5,32
    rect -16,-35,9,5
    fill 0x1d1521ff
    move 25,0
    subs w22,w22,#1
    b.gt Lrampart
    restore
    endscope

backSpines:
    scope
    mov w27,#42861
    mov w22,#29
Lslate:
    rand s8
    rand s9
    rand s10
    save
    vary s8,2,-1
    num s0,370
    fmul s0,s0,s8
    fmov s1,s9
    vary s1,100,-129
    bl shift
    fmov s0,s10
    vary s0,0.487,0.16
    fabs s1,s8
    fmov s2,1.625
    fmov s3,0.875
    fmsub s1,s3,s1,s2
    fmov s2,0.625
    fmov s3,0.4375
    fmadd s2,s9,s2,s3
    fmul s1,s1,s2
    bl stretch
    bl spire
    restore
    subs w22,w22,#1
    b.gt Lslate
    endscope

sideVault:
    enter
    bridgeAt 93,-468,1.36,1.34,0.47
    bridgeAt 192,-331,1.27,1.0,0.27
    bridgeAt 295,-207,1.25,1.24,0.23
    bridgeAt 394,-119,1.36,1.26,0.09
    bridgeAt 97,-264,0.89,0.8,0.28
    bridgeAt 181,-213,1.27,0.81,0.21
    bridgeAt 302,-112,1.15,0.87,0.24
    belfry 527,-97,0.48,0.417
    belfry 402,-34,0.474,0.578
    belfry 303,-51,0.61,0.823
    belfry 242,-11,0.46,0.747
    belfry 187,-43,0.652,1.014
    belfry 121,-44,0.63,1.135
    save
    move 531,-99
    scale 0.61,1.22
    bl shard
    restore
    save
    move 404,-39
    scale 0.79,1.25
    bl shard
    restore
    mv 333,-312
    qu 394,-129,520,-202
    mv 337,-308
    qu 411,-90,520,-202
    mv 264,-423
    qu 296,-255,403,-221
    stroke 0x160b16fe,2.1
    leave

fortress:
    scope
    mov w9,#15871
    str w9,[x20,#232]
    bl basalt
    save
    wave 3,1.34
    num s1,52
    fmul s0,s0,s1
    fmov s1,wzr
    bl shift
    bl backSpines
    restore
    save
    wave 3,1.34
    num s1,28
    fmul s0,s0,s1
    fmov s1,wzr
    bl shift
    belfry 0,-95,1.22,1.55
    belfry -64,-80,0.521,1.337
    belfry 55,-82,0.616,1.225
    belfry 5,-90,1.05,1.22
    restore
    mov w22,#0
LsideKeep:
    save
    cbz w22,LkeepEven
    scale -1,1
LkeepEven:
    bl sideVault
    restore
    add w22,w22,#1
    cmp w22,#2
    b.lt LsideKeep
    bl apse
    belfry -94,-35,0.43,0.914
    belfry 92,-26,0.43,0.838
    belfry 367,12,0.64,0.684
    belfry -346,14,0.655,0.645
    bridgeAt -328,-132,1.31,0.75,-0.18
    bridgeAt -190,-159,0.996,0.74,0.17
    bridgeAt 95,-166,1.317,0.84,0.31
    bridgeAt 229,-114,1.05,0.74,0.203
    belfry -195,-21,0.515,0.715
    belfry 223,-11,0.45,0.59
    bl parapet
    belfry -291,30,0.423,0.49
    belfry 295,30,0.423,0.5
    belfry -149,13,0.51,0.574
    belfry 148,13,0.51,0.59
    endscope
