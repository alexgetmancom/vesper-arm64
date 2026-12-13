// A 12-lobed rose with a trefoil in each lancet, carved on the sanctuary's
// local axes. Fine leadwork remains sharp as the lens crosses the nave.
roseAxes:
    enter
    ldr s0,[x20,#340]
    ldr s1,[x20,#344]
    bl shift
    ldr s0,[x20,#KEEPA]
    bl spin
    ldr s0,[x20,#KEEPR]
    vary s0,0.16333334,0
    bl uniform
    leave
cathedralGlass:
    scope
    save
    bl roseAxes
    ellipse -331,-331,662,662
    radial -35,-60,364,0x56131aff,0x3f1121ff,0x060811ff
    ellipse -319,-319,638,638
    stroke 0x726474ee,5.6
    ellipse -313,-313,626,626
    stroke 0xbb88716e,2.1
    ellipse -297,-297,594,594
    radial 0,0,298,0xff7846ff,0xff0f1aff,0x2e020cff
    ellipse -298,-298,596,596
    ellipse -281,-281,562,562
    stroke 0x0d0914ff,5.5
    ellipse -289,-289,578,578
    stroke 0xe59a75df,2.08
    mov w22,#12
LrosePetal:
    save
    // Recesses between the spokes.
    turn 0.261799388
    mv 0,-105
    cv -5,-156,-20,-221,-53,-277
    qu 0,-296,53,-277
    cv 17,-219,8,-156,0,-105
    grad -33,-270,35,-197,0x0c0815ff,0x3b242bff,0x0b0813ff
    ellipse -22,-281,44,44
    radial 0,-257,23,0xffd681ff,0xfa321dff,0x5e0112ff
    ellipse -26,-285,52,52
    stroke 0x0a0712ff,7.2
    ellipse -23,-282,46,46
    stroke 0xaf6954ff,1.3
    mv 0,-276
    ln 11,-263
    ln 0,-241
    ln -11,-263
    cg ClosePath
    stroke 0x460711ff,2.6
    mv 0,-230
    ln 0,-183
    stroke 0x9d8b8dba,2.3
    restore
    mv 0,-54
    cv -41,-128,-66,-209,0,-281
    cv 64,-212,44,-129,0,-54
    grad -11,-204,29,-67,0x94031aff,0xfc3621ff,0xfab342ff
    mv 0,-54
    cv -41,-128,-66,-209,0,-281
    cv 64,-212,44,-129,0,-54
    stroke 0x110b16ff,14
    mv 0,-64
    cv -38,-135,-60,-199,0,-271
    cv 60,-199,38,-135,0,-64
    stroke 0x9f4b39ff,2.1
    mv 0,-153
    cv -23,-193,-15,-208,0,-244
    cv 15,-211,24,-191,0,-153
    grad -10,-235,12,-158,0xffd994ff,0xe54512ff,0x9b030aff
    mv 0,-61
    ln 0,-153
    cv 15,-198,17,-210,0,-245
    cv -19,-211,-14,-191,0,-153
    qu -3,-176,-32,-166
    mv 0,-153
    qu 4,-178,31,-165
    mv -17,-115
    ln 17,-141
    mv -28,-141
    ln 15,-115
    mv -33,-213
    ln -14,-203
    mv 14,-204
    ln 32,-213
    mv -1,-245
    ln 0,-272
    stroke 0x220b15ff,3.8
    ellipse -5,-207,10,10
    ellipse -4,-171,8,8
    fill 0xffdfaec9
    ellipse -13,-314,26,26
    radial -4,-304,16,0xffbb7eff,0x49303cff,0x18111fff
    turn 0.52359878
    subs w22,w22,#1
    b.gt LrosePetal
    ellipse -72,-72,144,144
    radial 0,0,75,0xffffeeff,0xff812eff,0x530713ff
    ellipse -78,-78,156,156
    ellipse -59,-59,118,118
    stroke 0x130912ff,7.5
    ellipse -68,-68,136,136
    stroke 0xf19665ff,2.5
    save
    scale 0.336,0.336
    bl astrolabe
    restore
    glow 0,0,202,0xffefa8fd,0xf8240a67,0xff000000
    glow 0,0,429,0xff392532,0xf7191333,0xff000000
    save
    scale 1,0.048
    glow 0,0,566,0xfff8d7ce,0xff715255,0xff000000
    restore
    restore
    endscope

.include "fracture.s"
