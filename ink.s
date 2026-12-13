// Short coordinate pairs immediately follow the call that consumes them.
// This keeps hand-drawn Béziers readable while retaining a normal call ABI.
.macro cg method
    mov x0,x19
    bl _CGContext\method
.endm
.macro save
    cg SaveGState
.endm
.macro restore
    cg RestoreGState
.endm
.macro mv a,b
    bl point
    .short \a,\b
.endm
.macro ln a,b
    bl segment
    .short \a,\b
.endm
.macro qu a,b,c,d
    bl quadratic
    .short \a,\b,\c,\d
.endm
.macro cv a,b,c,d,e,f
    bl cubic
    .short \a,\b,\c,\d,\e,\f
.endm
.macro ellipse a,b,c,d
    bl oval
    .short \a,\b,\c,\d
.endm
.macro rect a,b,c,d
    bl rectangle
    .short \a,\b,\c,\d
.endm
.macro move a,b
    bl translate
    .short \a,\b
.endm
.macro scale a,b
    num s0,\a
    num s1,\b
    bl stretch
.endm
.macro turn a
    num s0,\a
    bl spin
.endm
.macro fill col
    imm w0,\col
    bl color_fill
.endm
.macro stroke col,width
    imm w0,\col
    num s0,\width
    bl color_line
.endm
.macro grad x1,y1,x2,y2,c1,c2,c3
    mov w9,#0
    bl shade
    .short \x1,\y1,\x2,\y2
    .long \c1,\c2,\c3
.endm
.macro radial x1,y1,r,c1,c2,c3
    mov w9,#1
    bl shade
    .short \x1,\y1,\r,0
    .long \c1,\c2,\c3
.endm
.macro glow x1,y1,r,c1,c2,c3
    ellipse (\x1-\r),(\y1-\r),(2*\r),(2*\r)
    radial \x1,\y1,\r,\c1,\c2,\c3
.endm
.macro alpha a
    num s0,\a
    bl opacity
.endm
.macro deco col,w
    save
    imm w0,\col
    num s0,\w
    bl color_line
    restore
.endm
.macro joint a,b
    ldrsh w10,[x30],#2
    ldrsh w11,[x30],#2
    scvtf \a,w10
    scvtf \b,w11
.endm
.macro toDouble
    fcvt d0,s0
    fcvt d1,s1
.endm
.macro quadDouble
    toDouble
    fcvt d2,s2
    fcvt d3,s3
.endm
.p2align 2
point:
    joint d0,d1
    mov x0,x19
    b _CGContextMoveToPoint
segment:
    joint d0,d1
    mov x0,x19
    b _CGContextAddLineToPoint
quadratic:
    joint d0,d1
    joint d2,d3
    mov x0,x19
    b _CGContextAddQuadCurveToPoint
cubic:
    joint d0,d1
    joint d2,d3
    joint d4,d5
    mov x0,x19
    b _CGContextAddCurveToPoint
oval:
    joint d0,d1
    joint d2,d3
    mov x0,x19
    b _CGContextAddEllipseInRect
rectangle:
    joint d0,d1
    joint d2,d3
    mov x0,x19
    b _CGContextAddRect
translate:
    joint d0,d1
    mov x0,x19
    b _CGContextTranslateCTM
shift:
    toDouble
    mov x0,x19
    b _CGContextTranslateCTM
stretch:
    toDouble
    mov x0,x19
    b _CGContextScaleCTM
uniform:
    fcvt d0,s0
    fmov d1,d0
    mov x0,x19
    b _CGContextScaleCTM
spin:
    fcvt d0,s0
    mov x0,x19
    b _CGContextRotateCTM
opacity:
    fcvt d0,s0
    mov x0,x19
    b _CGContextSetAlpha
go:
    toDouble
    mov x0,x19
    b _CGContextMoveToPoint
lineTo:
    toDouble
    mov x0,x19
    b _CGContextAddLineToPoint
quadTo:
    quadDouble
    mov x0,x19
    b _CGContextAddQuadCurveToPoint
curveTo:
    quadDouble
    fcvt d4,s4
    fcvt d5,s5
    mov x0,x19
    b _CGContextAddCurveToPoint
ovalAt:
    quadDouble
    mov x0,x19
    b _CGContextAddEllipseInRect
width:
    fcvt d0,s0
    mov x0,x19
    b _CGContextSetLineWidth

// Unpack an sRGB hexadecimal literal (red first, opacity last).
rgba:
    lsr w10,w0,#24
    ubfx w11,w0,#16,#8
    ubfx w12,w0,#8,#8
    and w13,w0,#255
    ucvtf d0,w10
    ucvtf d1,w11
    ucvtf d2,w12
    ucvtf d3,w13
    mov w10,#255
    ucvtf d4,w10
    fdiv d0,d0,d4
    fdiv d1,d1,d4
    fdiv d2,d2,d4
    fdiv d3,d3,d4
    ret
color_fill:
    enter
    bl rgba
    cg SetRGBFillColor
    cg FillPath
    leave
color_line:
    enter
    pairin x22,xzr
    mov w22,w0
    bl width
    mov w0,w22
    bl rgba
    cg SetRGBStrokeColor
    cg StrokePath
    pairout x22,xzr
    leave

shade:
    mov x10,x30
    add x30,x30,#20
    enter
    pairin x22,x23
    pairin x24,x25
    mov x22,x10
    mov w23,w9
    sub sp,sp,#96
    ldr w0,[x22,#8]
    bl rgba
    stp d0,d1,[sp]
    stp d2,d3,[sp,#16]
    ldr w0,[x22,#12]
    bl rgba
    stp d0,d1,[sp,#32]
    stp d2,d3,[sp,#48]
    ldr w0,[x22,#16]
    bl rgba
    stp d0,d1,[sp,#64]
    stp d2,d3,[sp,#80]
    mov x0,x21
    mov x1,sp
    mov x2,#0
    mov x3,#3
    bl _CGGradientCreateWithColorComponents
    mov x24,x0
    add sp,sp,#96
    save
    cg Clip
    ldrsh w9,[x22]
    ldrsh w10,[x22,#2]
    ldrsh w11,[x22,#4]
    ldrsh w12,[x22,#6]
    scvtf d0,w9
    scvtf d1,w10
    scvtf d2,w11
    scvtf d3,w12
    mov x1,x24
    mov x2,#3
    cbnz w23,Lradial
    cg DrawLinearGradient
    b LendShade
Lradial:
    fmov d5,d2
    fmov d3,d0
    fmov d4,d1
    fmov d2,xzr
    cg DrawRadialGradient
LendShade:
    restore
    mov x0,x24
    bl _CGGradientRelease
    pairout x24,x25
    pairout x22,x23
    leave

makecontext:
    enter
    mov x1,#W
    mov x2,#H
    mov x3,#8
    mov x4,#(W*4)
    mov x5,x21
    mov x6,#1
    bl _CGBitmapContextCreate
    cbz x0,Lfail
    mov x19,x0
    fmov d0,xzr
    mov w9,#H
    scvtf d1,w9
    bl _CGContextTranslateCTM
    mov x0,x19
    fmov d0,1.0
    fmov d1,-1.0
    bl _CGContextScaleCTM
    mov x0,x19
    mov x1,#1
    bl _CGContextSetLineJoin
    mov x0,x19
    mov x1,#1
    bl _CGContextSetLineCap
    leave
