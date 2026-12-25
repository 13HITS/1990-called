' Title: Solids
' Kind: Graphics
' About: A cube, a soccer ball, a star and more, turning over a black mirror.
' Keys: Space next shape. Enter next look. Arrows spin it. Esc ends.
' Touch: Slide to turn the shape. Tap it for the next one, or tap the word Enter for another look.
'
' How it works: a shape is a list of points and a list of flat sides. In each
' picture the points turn, the sides that look away are left out, the others
' get a shade from the light on them, and the farthest one is drawn first.
DEFINT A-Z

' Things to try:
CONST SHAPES = 7
CONST SIZE = 82               ' How big a shape is, in dots, up to 90

CONST GOLDEN = 1.618034       ' The golden ratio. Only this number makes the twelve and twenty sides fit

' The picture for PUT: its size, and then 200 lines of 100 numbers. Each
' number holds two dots.
CONST LONGLINE = 100
DIM SHARED pic(20001)
DIM SHARED two(255), upper(255)            ' A colour for both dots, for the right one
DIM SHARED px!(199), py!(199), pz!(199), points
DIM SHARED sx!(199), sy!(199), sz!(199)    ' The points on the screen
DIM SHARED corner(199, 7), corners(199), hue(199), sides
DIM SHARED nx!(199), ny!(199), nz!(199), nd!(199)       ' Which way a side looks
DIM SHARED order(199), depth!(199)
DIM SHARED leftx(199), rightx(199)
DIM SHARED shape, look, hollow
DIM SHARED turnx!, turny!, grow!, notice#

SCREEN 13
PEN ON
FOR i = 0 TO 255
  two(i) = i * 257& + 65536 * (i > 127)    ' As a signed 16-bit number
  upper(i) = i * 256& + 65536 * (i > 127)
NEXT
shape = 1: look = 1
spinx! = .7: spiny! = 1.1
SetColors
MakeShape
Caption
notice# = TIMER + 8
now# = TIMER

DO
  before# = now#: now# = TIMER
  took! = now# - before#
  IF took! < 0 OR took! > .1 THEN took! = .1
  IF held < 2 THEN
    turnx! = turnx! + spinx! * took!
    turny! = turny! + spiny! * took!
  END IF

  k$ = INKEY$
  ' A finger turns the shape and gives it a push. If it only taps, the next one comes.
  IF PEN(0) THEN held = 1: lastx = PEN(1): lasty = PEN(2)
  IF held THEN
    IF ABS(PEN(4) - PEN(1)) + ABS(PEN(5) - PEN(2)) > 9 THEN held = 2
    IF held = 2 AND took! > 0 THEN
      byx! = (lasty - PEN(5)) / SIZE: byy! = (PEN(4) - lastx) / SIZE
      turnx! = turnx! + byx!: turny! = turny! + byy!
      spinx! = spinx! * .7 + byx! / took! * .3
      spiny! = spiny! * .7 + byy! / took! * .3
      lastx = PEN(4): lasty = PEN(5)
    END IF
    IF PEN(3) = 0 THEN
      IF held = 1 THEN k$ = " "
      IF held = 1 AND PEN(2) > 175 AND PEN(1) > 111 AND PEN(1) < 216 THEN k$ = CHR$(13)
      held = 0
    END IF
  END IF
  SELECT CASE k$
    CASE " ": IF leaving = 0 THEN leaving = 1
    CASE CHR$(13)
      look = look MOD 6 + 1
      SetColors
    CASE CHR$(0) + "H": spinx! = spinx! - .4
    CASE CHR$(0) + "P": spinx! = spinx! + .4
    CASE CHR$(0) + "K": spiny! = spiny! - .4
    CASE CHR$(0) + "M": spiny! = spiny! + .4
  END SELECT
  IF ABS(spinx!) > 4 THEN spinx! = 4 * SGN(spinx!)
  IF ABS(spiny!) > 4 THEN spiny! = 4 * SGN(spiny!)

  ' A shape shrinks away, and the next one grows
  IF leaving THEN
    grow! = grow! - took! * 4
    IF grow! < .05 THEN
      grow! = .05
      leaving = 0
      shape = shape MOD SHAPES + 1
      MakeShape
      SetColors
      Caption
      IF notice# < now# + 3 THEN notice# = now# + 3
    END IF
  ELSEIF grow! < 1 THEN
    grow! = grow! + took! * 3
    IF grow! > 1 THEN grow! = 1
  END IF

  DrawShape
  Show
LOOP UNTIL k$ = CHR$(27)

SCREEN 0: WIDTH 80
PRINT "Everything stands still again."

' Adds a side by its corners, seen from outside and clockwise.
SUB AddSide (n, a, b, c, d, colour)
  corner(sides, 0) = a: corner(sides, 1) = b
  corner(sides, 2) = c: corner(sides, 3) = d
  corners(sides) = n
  hue(sides) = colour
  sides = sides + 1
END SUB

SUB AddPoint (x!, y!, z!)
  px!(points) = x!: py!(points) = y!: pz!(points) = z!
  points = points + 1
END SUB

' Finds the side of a shape that looks a certain way: all points that are
' farthest in that direction, sorted around it.
SUB AddFlat (x!, y!, z!, colour)
  DIM around!(9)
  most! = -9
  FOR i = 0 TO points - 1
    d! = px!(i) * x! + py!(i) * y! + pz!(i) * z!
    IF d! > most! THEN most! = d!
  NEXT
  ' Two directions along the side
  IF ABS(x!) > .1 OR ABS(z!) > .1 THEN
    ax! = z!: ay! = 0: az! = -x!
  ELSE
    ax! = 1: ay! = 0: az! = 0
  END IF
  bx! = y! * az! - z! * ay!: by! = z! * ax! - x! * az!: bz! = x! * ay! - y! * ax!
  a! = SQR(ax! * ax! + ay! * ay! + az! * az!)
  b! = SQR(bx! * bx! + by! * by! + bz! * bz!)
  n = 0
  FOR i = 0 TO points - 1
    IF px!(i) * x! + py!(i) * y! + pz!(i) * z! > most! - .01 THEN
      u! = (px!(i) * ax! + py!(i) * ay! + pz!(i) * az!) / a!
      v! = (px!(i) * bx! + py!(i) * by! + pz!(i) * bz!) / b!
      at! = Angle!(u!, v!)
      j = n
      DO WHILE j > 0
        IF around!(j - 1) <= at! THEN EXIT DO
        around!(j) = around!(j - 1)
        corner(sides, j) = corner(sides, j - 1)
        j = j - 1
      LOOP
      around!(j) = at!
      corner(sides, j) = i
      n = n + 1
    END IF
  NEXT
  corners(sides) = n
  hue(sides) = colour
  sides = sides + 1
END SUB

FUNCTION Angle! (u!, v!)
  IF ABS(u!) < .0001 THEN
    a! = 1.5708 * SGN(v!)
  ELSE
    a! = ATN(v! / u!)
    IF u! < 0 THEN a! = a! + 3.14159
  END IF
  Angle! = a!
END FUNCTION

SUB Caption
  LINE (0, 184)-(319, 199), 0, BF
  COLOR 255
  SELECT CASE shape
    CASE 1: t$ = "Cube, 6 sides"
    CASE 2: t$ = "Soccer ball, 32 sides"
    CASE 3: t$ = "Star, 60 sides"
    CASE 4: t$ = "Dodecahedron, 12 sides"
    CASE 5: t$ = "Ring," + STR$(sides) + " sides"
    CASE 6: t$ = "Icosahedron, 20 sides"
    CASE 7: t$ = "Cut stone," + STR$(sides) + " sides"
  END SELECT
  LOCATE 24, 21 - LEN(t$) \ 2: PRINT t$;
  COLOR 254
  LOCATE 25, 2: PRINT "Space: shape  Enter: look  Arrows: spin";
END SUB

SUB DrawShape
  ERASE pic                   ' All black
  c1! = COS(turny!): s1! = SIN(turny!)
  c2! = COS(turnx!): s2! = SIN(turnx!)
  FOR i = 0 TO points - 1
    x! = px!(i) * c1! + pz!(i) * s1!
    z! = pz!(i) * c1! - px!(i) * s1!
    y! = py!(i) * c2! - z! * s2!
    z! = py!(i) * s2! + z! * c2!
    f! = SIZE * grow! * 4.5 / (4.5 - z!)     ' Near things are larger
    sx!(i) = 100 + x! * f!
    sy!(i) = 77 + y! * f! * .83              ' Dots are higher than wide
    sz!(i) = z!
  NEXT

  ' Turning the light and the eye back is less work than turning all sides
  lx! = -.42: ly! = -.62: lz! = .66
  Back lx!, ly!, lz!, c1!, s1!, c2!, s2!
  ex! = 0: ey! = 0: ez! = 4.5
  Back ex!, ey!, ez!, c1!, s1!, c2!, s2!
  hx! = -.23: hy! = -.34: hz! = .91          ' Between both: the bright spot
  Back hx!, hy!, hz!, c1!, s1!, c2!, s2!

  ' The sides that can be seen, sorted by how far away they are
  seen = 0
  FOR s = 0 TO sides - 1
    IF nx!(s) * ex! + ny!(s) * ey! + nz!(s) * ez! > nd!(s) THEN
      d! = 0
      FOR j = 0 TO corners(s) - 1: d! = d! + sz!(corner(s, j)): NEXT
      d! = d! / corners(s)
      j = seen
      DO WHILE j > 0
        IF depth!(j - 1) <= d! THEN EXIT DO
        depth!(j) = depth!(j - 1)
        order(j) = order(j - 1)
        j = j - 1
      LOOP
      depth!(j) = d!
      order(j) = s
      seen = seen + 1
    END IF
  NEXT
  FOR n = 0 TO seen - 1
    s = order(n)
    shine! = nx!(s) * lx! + ny!(s) * ly! + nz!(s) * lz!
    IF shine! < 0 THEN shine! = 0
    gleam! = nx!(s) * hx! + ny!(s) * hy! + nz!(s) * hz!
    IF gleam! > .8 THEN gleam! = (gleam! - .8) * 70 ELSE gleam! = 0
    FillSide s, 8 + shine! * 21 + gleam!
  NEXT
END SUB

' Fills one side with a shade from 0 to 39, and its mirror image below it.
SUB FillSide (s, shade!)
  n = corners(s)
  gap! = 1
  IF hollow THEN              ' Draw it smaller, so that seams stay open
    gap! = .88
    FOR j = 0 TO n - 1
      mx! = mx! + sx!(corner(s, j)) / n
      my! = my! + sy!(corner(s, j)) / n
    NEXT
  END IF
  high = 199: low = 0
  k = corner(s, n - 1)
  x1! = mx! * (1 - gap!) + sx!(k) * gap!
  y1 = my! * (1 - gap!) + sy!(k) * gap!
  FOR j = 0 TO n - 1
    k = corner(s, j)
    x2! = mx! * (1 - gap!) + sx!(k) * gap!
    y2 = my! * (1 - gap!) + sy!(k) * gap!
    IF y2 < high THEN high = y2
    IF y2 > low THEN low = y2
    ' Going around, the edges that go down are on the right
    IF y2 > y1 THEN
      slope! = (x2! - x1!) / (y2 - y1)
      x! = x1!
      FOR y = y1 TO y2: rightx(y) = x!: x! = x! + slope!: NEXT
    ELSEIF y2 < y1 THEN
      slope! = (x2! - x1!) / (y2 - y1)
      x! = x2!
      FOR y = y2 TO y1: leftx(y) = x!: x! = x! + slope!: NEXT
    END IF
    x1! = x2!: y1 = y2
  NEXT
  IF high = low THEN EXIT SUB

  first = 1 + hue(s) * 40
  FOR y = high TO low
    ' A bit brighter at the top of the picture than at the bottom
    v = shade! + (77 - y) / 11 + (y AND 1) * .5
    IF v < 0 THEN v = 0
    IF v > 39 THEN v = 39
    FillLine leftx(y), rightx(y), y, first + v
    IF y > 52 AND (y AND 1) = 0 THEN FillLine leftx(y), rightx(y), 225 - y \ 2, first + v + 120
  NEXT
END SUB

SUB FillLine (x1, x2, y, c)
  a = 2 + y * LONGLINE + x1 \ 2
  b = 2 + y * LONGLINE + x2 \ 2
  IF x1 AND 1 THEN pic(a) = (pic(a) AND 255) OR upper(c): a = a + 1
  IF (x2 AND 1) = 0 THEN
    IF b >= a THEN pic(b) = (pic(b) AND &HFF00) OR c: b = b - 1
  END IF
  v = two(c)
  FOR a = a TO b: pic(a) = v: NEXT
END SUB

' Turns a direction the opposite way of the shape.
SUB Back (x!, y!, z!, c1!, s1!, c2!, s2!)
  b! = y! * c2! + z! * s2!
  c! = z! * c2! - y! * s2!
  y! = b!
  z! = c! * c1! + x! * s1!
  x! = x! * c1! - c! * s1!
END SUB

SUB MakeShape
  points = 0: sides = 0
  g! = GOLDEN
  SELECT CASE shape
    CASE 1
      Mirrored 1, 1, 1
      AddFlat 1, 0, 0, 0: AddFlat -1, 0, 0, 0
      AddFlat 0, 1, 0, 1: AddFlat 0, -1, 0, 1
      AddFlat 0, 0, 1, 2: AddFlat 0, 0, -1, 2
    CASE 2                    ' 12 black sides and 20 white ones
      Mirrored 0, 1, 3 * g!: Mirrored 1, 3 * g!, 0: Mirrored 3 * g!, 0, 1
      Mirrored 1, 2 + g!, 2 * g!: Mirrored 2 + g!, 2 * g!, 1: Mirrored 2 * g!, 1, 2 + g!
      Mirrored 2, 1 + 2 * g!, g!: Mirrored 1 + 2 * g!, g!, 2: Mirrored g!, 2, 1 + 2 * g!
      Flats12 0, 0
      Flats20 1
    CASE 3                    ' A peak on each of 12 sides
      Mirrored 1, 1, 1
      Mirrored 1 / g!, 0, g!: Mirrored 0, g!, 1 / g!: Mirrored g!, 1 / g!, 0
      Flats12 0, 1
      Peaks 2.3
    CASE 4
      Mirrored 1, 1, 1
      Mirrored 1 / g!, 0, g!: Mirrored 0, g!, 1 / g!: Mirrored g!, 1 / g!, 0
      Flats12 0, 1
    CASE 5
      Rings 18, 8
    CASE 6
      Mirrored 0, 1, g!: Mirrored 1, g!, 0: Mirrored g!, 0, 1
      Flats20 0
    CASE 7
      Stone
  END SELECT

  ' Make it as large as the others, and find out where its sides look
  most! = 0
  FOR i = 0 TO points - 1
    d! = SQR(px!(i) * px!(i) + py!(i) * py!(i) + pz!(i) * pz!(i))
    IF d! > most! THEN most! = d!
  NEXT
  FOR i = 0 TO points - 1
    px!(i) = px!(i) / most!: py!(i) = py!(i) / most!: pz!(i) = pz!(i) / most!
  NEXT
  FOR s = 0 TO sides - 1
    a = corner(s, 0): b = corner(s, 1): c = corner(s, 2)
    x1! = px!(b) - px!(a): y1! = py!(b) - py!(a): z1! = pz!(b) - pz!(a)
    x2! = px!(c) - px!(b): y2! = py!(c) - py!(b): z2! = pz!(c) - pz!(b)
    x! = y1! * z2! - z1! * y2!
    y! = z1! * x2! - x1! * z2!
    z! = x1! * y2! - y1! * x2!
    d! = SQR(x! * x! + y! * y! + z! * z!)
    nx!(s) = x! / d!: ny!(s) = y! / d!: nz!(s) = z! / d!
    nd!(s) = nx!(s) * px!(a) + ny!(s) * py!(a) + nz!(s) * pz!(a)
  NEXT
END SUB

' A point and its mirror images, up to eight of them.
SUB Mirrored (x!, y!, z!)
  FOR i = 0 TO 7
    a! = x! * (1 - (i AND 1) * 2)
    b! = y! * (1 - (i AND 2))
    c! = z! * (1 - (i AND 4) \ 2)
    IF (x! <> 0 OR (i AND 1) = 0) AND (y! <> 0 OR (i AND 2) = 0) AND (z! <> 0 OR (i AND 4) = 0) THEN
      AddPoint a!, b!, c!
    END IF
  NEXT
END SUB

' The sides of a shape with 12 of them, and of one with 20
SUB Flats12 (colour, more)
  n = 0
  FOR i = -1 TO 1 STEP 2
    FOR j = -1 TO 1 STEP 2
      AddFlat 0, (i), j * GOLDEN, colour
      AddFlat (i), j * GOLDEN, 0, colour + more
      AddFlat j * GOLDEN, 0, (i), colour + more * 2
    NEXT
  NEXT
END SUB

SUB Flats20 (colour)
  FOR i = -1 TO 1 STEP 2
    FOR j = -1 TO 1 STEP 2
      AddFlat (i), (j), -1, colour
      AddFlat (i), (j), 1, colour
      AddFlat i / GOLDEN, 0, j * GOLDEN, colour
      AddFlat 0, i * GOLDEN, j / GOLDEN, colour
      AddFlat i * GOLDEN, j / GOLDEN, 0, colour
    NEXT
  NEXT
END SUB

' Puts a peak on every side, so that it turns into as many as it has corners.
SUB Peaks (height!)
  old = sides
  FOR s = 0 TO old - 1
    x! = 0: y! = 0: z! = 0
    n = corners(s)
    FOR j = 0 TO n - 1
      x! = x! + px!(corner(s, j)) / n
      y! = y! + py!(corner(s, j)) / n
      z! = z! + pz!(corner(s, j)) / n
    NEXT
    AddPoint x! * height!, y! * height!, z! * height!
    FOR j = 1 TO n - 1
      AddSide 3, corner(s, j), corner(s, (j + 1) MOD n), points - 1, 0, hue(s)
    NEXT
    corner(s, 2) = points - 1
    corners(s) = 3
  NEXT
END SUB

' A ring: so many pieces around, and so many around each piece.
SUB Rings (around, thick)
  FOR i = 0 TO around - 1
    a! = i * 6.283185 / around
    FOR j = 0 TO thick - 1
      b! = j * 6.283185 / thick
      AddPoint (1 + .42 * COS(b!)) * COS(a!), (1 + .42 * COS(b!)) * SIN(a!), .42 * SIN(b!)
      i2 = (i + 1) MOD around: j2 = (j + 1) MOD thick
      AddSide 4, i * thick + j, i2 * thick + j, i2 * thick + j2, i * thick + j2, (i \ 3) MOD 3
    NEXT
  NEXT
END SUB

' Rings of eight corners from the top to the point below
SUB Stone
  RESTORE StoneData
  FOR i = 0 TO 3
    READ r!, y!, twist!
    FOR j = 0 TO 7
      a! = (j + twist!) * .785398
      AddPoint r! * COS(a!), y!, r! * SIN(a!)
    NEXT
  NEXT
  AddFlat 0, -1, 0, 0
  FOR j = 0 TO 7
    k = (j + 1) MOD 8
    AddSide 3, k, j, 8 + j, 0, 0
    AddSide 3, k, 8 + j, 8 + k, 0, 0
    AddSide 3, 8 + k, 8 + j, 16 + k, 0, 0
    AddSide 3, 16 + k, 8 + j, 16 + j, 0, 0
    AddSide 3, 16 + k, 16 + j, 24 + j, 0, 0
  NEXT
END SUB

StoneData:
DATA .55, -.62, 0, .9, -.38, .5, 1, -.25, 0, 0, .8, 0

' Three colours of 40 shades each, and the same again, darker, for the mirror
SUB SetColors
  hollow = (look MOD 2 = 0)
  RESTORE Tints
  FOR i = 1 TO ((shape - 1 + (look - 1) \ 2) MOD 7) * 9: READ r: NEXT
  FOR h = 0 TO 2
    READ r, g, b
    FOR i = 0 TO 39
      IF i < 28 THEN
        a! = .1 + i * .0333: w! = 0
      ELSE
        a! = 1: w! = (i - 27) / 13
      END IF
      r1& = r * a! + (63 - r * a!) * w!
      g1& = g * a! + (63 - g * a!) * w!
      b1& = b * a! + (63 - b * a!) * w!
      PALETTE 1 + h * 40 + i, b1& * 65536 + g1& * 256 + r1&
      PALETTE 121 + h * 40 + i, (b1& * 4 \ 10 + 3) * 65536 + (g1& \ 3) * 256 + r1& \ 3
    NEXT
  NEXT
  PALETTE 254, 45 * 65536 + 32 * 256& + 30
  PALETTE 255, 63 * 65536 + 63 * 256& + 63
END SUB

Tints:
' Red, green, blue for three colours. Shape 1 starts with the first line.
DATA 60,8,14, 6,34,60, 60,44,6
DATA 14,14,22, 56,56,60, 10,50,30
DATA 60,46,8, 60,18,30, 30,14,60
DATA 4,44,52, 54,20,8, 16,24,60
DATA 60,24,4, 60,54,14, 50,6,24
DATA 24,18,62, 50,50,60, 10,52,56
DATA 6,54,24, 58,40,10, 60,10,20

' Puts the picture on the screen, but not over the words
SUB Show
  pic(0) = 1600: pic(1) = 200
  IF notice# > 0 THEN
    pic(1) = 184
    IF TIMER > notice# THEN
      notice# = 0
      LINE (0, 184)-(319, 199), 0, BF
      pic(1) = 200
    END IF
  END IF
  PUT (60, 0), pic, PSET
END SUB
