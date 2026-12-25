' Title: Tunnel
' Kind: Graphics
' About: Rush down a tunnel that twists and turns and never ends.
' Keys: Space next wall. Enter colors. Up, Down speed. Left, Right roll. Esc ends.
' Touch: Tap for another wall in other colors. The arrows are for the speed and for rolling. Buttons: arrows
'
' How it works: a tunnel is a row of hoops, each a bit farther away. It is
' painted from near to far, and what can still be seen gets smaller with each
' hoop. For every line of the picture it is enough to know the left end and
' the right end of that. So a bend hides what is behind it.
DEFINT A-Z

' Things to try:
CONST CURVES! = 1             ' How sharp the bends are: 0 is straight, 1.6 is wild
CONST HOOPS = 11              ' How many hoops you can see
CONST LAMPS = 7               ' From one lamp to the next, in hoops
CONST WALLS = 5               ' How many walls FUNCTION WallPaint knows
CONST TINTS = 5               ' How many lines of colours the DATA has

CONST HIGH = 144              ' Lines in the picture. Each has 80 numbers,
CONST LONGLINE = 80           ' and each number holds four dots.
CONST NEAR! = 230             ' How large a hoop is when it is one step away

DIM SHARED pic(11520) AS LONG              ' The picture for PUT
DIM SHARED seenl(143, 1), seenr(143, 1)    ' What can still be seen of each line:
DIM SHARED before, after                   ' before this hoop, and after it
DIM SHARED leftx(143), rightx(143)         ' The ends of a panel
' The colour in use, in four dots, and in the ones from the start or to the end
DIM SHARED four AS LONG, front(3) AS LONG, back(3) AS LONG
DIM SHARED keepl(3) AS LONG, keepr(3) AS LONG           ' The other dots
DIM SHARED cx!(HOOPS + 7), cy!(HOOPS + 7), size!(HOOPS + 7)     ' The hoops: middle and radius
DIM SHARED sidex!(HOOPS + 7, 23), sidey!(HOOPS + 7, 23)         ' Where the panels' edges are on them
DIM SHARED place!, turn!, kind, tint, notice#
DIM SHARED panels, broad!, ribs            ' How the wall is made

SCREEN 13
PEN ON
keepl(0) = 0: keepl(1) = &HFF: keepl(2) = &HFFFF&: keepl(3) = &HFFFFFF
keepr(0) = &HFFFFFF00: keepr(1) = &HFFFF0000: keepr(2) = &HFF000000: keepr(3) = 0
kind = 1: tint = 1: speed = 4: roll = 1
SetColors
SetWall
Caption
notice# = TIMER + 9
now# = TIMER

DO
  last# = now#: now# = TIMER
  took! = now# - last#
  IF took! < 0 OR took! > .2 THEN took! = .1
  pace! = pace! + (speed * 1.2 - pace!) * took! * 2    ' Speed up gently
  place! = place! + pace! * took!
  IF place! > 9000 OR place! < 0 THEN place! = 4500
  turn! = turn! + roll * took! * .3

  k$ = INKEY$
  ' A tap brings another wall and other colors, each fifth time by one more
  IF PEN(0) THEN k$ = " ": tint = (tint + kind \ WALLS) MOD TINTS + 1: SetColors
  SELECT CASE k$
    CASE " "
      kind = kind MOD WALLS + 1
      SetWall
    CASE CHR$(13)
      tint = tint MOD TINTS + 1
      SetColors
    CASE CHR$(0) + "H": IF speed < 9 THEN speed = speed + 1
    CASE CHR$(0) + "P": IF speed > 0 THEN speed = speed - 1
    CASE CHR$(0) + "K": IF roll > -6 THEN roll = roll - 1
    CASE CHR$(0) + "M": IF roll < 6 THEN roll = roll + 1
  END SELECT
  IF k$ <> "" AND notice# < now# + 3 THEN Caption: notice# = now# + 3
  IF notice# > 0 AND now# > notice# THEN
    notice# = 0
    LINE (0, 184)-(319, 199), 0, BF
  END IF

  PlaceHoops
  DrawTunnel
  PUT (0, 28), pic, PSET
LOOP UNTIL k$ = CHR$(27)

SCREEN 0: WIDTH 80
PRINT "Daylight!"

' Where the tunnel goes: from a place on its way, how far aside and down.
FUNCTION Aside! (way!)
  Aside! = (4.4 * SIN(way! * .12) + 2.6 * SIN(way! * .23)) * CURVES!
END FUNCTION

FUNCTION Below! (way!)
  Below! = (3.4 * SIN(way! * .1 + 1) + 1.6 * SIN(way! * .19)) * CURVES!
END FUNCTION

SUB Caption
  LINE (0, 184)-(319, 199), 0, BF
  COLOR 127
  LOCATE 24, 3: PRINT "Space: wall      Up, Down: speed";
  LOCATE 25, 3: PRINT "Enter: colors   Left, Right: roll";
END SUB

' Paints the picture from near to far.
SUB DrawTunnel
  before = 0: after = 1
  FOR y = 0 TO HIGH - 1
    seenl(y, 0) = 0: seenr(y, 0) = 319
  NEXT
  top = 0: bottom = HIGH - 1
  FOR h = 1 TO HOOPS - ribs * 7            ' With ribs each piece has two hoops
    number = INT(place!) + h               ' Which piece of the tunnel this is
    IF ribs THEN number = (INT(place!) + h \ 2) * 2 + (h AND 1)
    light! = 1.3 * size!(h) / (size!(h) + 70)
    IF (number \ (1 - ribs)) MOD LAMPS = 0 THEN light! = light! * 1.5

    TakeColor Shade(WallPaint(-1, number), light!)
    WallPiece h, top, bottom
    FOR p = 0 TO panels - 1
      c = Shade(WallPaint(p, number), light!)
      IF c > 0 THEN TakeColor c: Panel h, p, top, bottom
    NEXT

    ' From here on you look through this hoop
    SWAP before, after
    DO WHILE top < bottom AND seenl(top, before) > 319: top = top + 1: LOOP
    DO WHILE top < bottom AND seenl(bottom, before) > 319: bottom = bottom - 1: LOOP
    IF top >= bottom THEN EXIT FOR
  NEXT
  ' The dark at the end
  TakeColor 0
  FOR y = top TO bottom
    IF seenl(y, before) <= 319 THEN Fill seenl(y, before), seenr(y, before), 1 + y * LONGLINE
  NEXT
  pic(0) = 2560 + 65536 * HIGH
END SUB

' Paints a piece of a line, four dots at a time. The dots at both ends may
' share a number with others, which have to stay.
SUB Fill (x1, x2, first)
  a = first + x1 \ 4: b = first + x2 \ 4
  m = x1 AND 3: n = x2 AND 3
  IF a = b THEN
    pic(a) = (pic(a) AND (keepl(m) OR keepr(n))) OR (front(m) AND back(n))
  ELSE
    pic(a) = (pic(a) AND keepl(m)) OR front(m)
    pic(b) = (pic(b) AND keepr(n)) OR back(n)
    FOR a = a + 1 TO b - 4 STEP 4
      pic(a) = four: pic(a + 1) = four: pic(a + 2) = four: pic(a + 3) = four
    NEXT
    FOR a = a TO b - 1: pic(a) = four: NEXT
  END IF
END SUB

' What the wall is painted with: 10 times the colour, from 0 to 2, plus the
' strength, from 1 to 9. 0 leaves it black. Panel -1 is all that is between.
FUNCTION WallPaint (p, number)
  c = 0
  SELECT CASE kind
    CASE 1                    ' Tiles
      IF p < 0 THEN
        c = 4 + (number AND 1) * 2
      ELSEIF ((p + number) AND 1) = 0 THEN
        c = 18
      END IF
    CASE 2                    ' Neon light: rails and hoops
      IF (number AND 1) = 0 THEN
        IF p < 0 THEN c = 9
      ELSEIF p >= 0 THEN
        c = 19 + (p AND 1) * 10
      END IF
    CASE 3                    ' A screw
      IF p < 0 THEN
        c = 4
      ELSE
        SELECT CASE (p + number) AND 3
          CASE 0: c = 18
          CASE 2: c = 27
        END SELECT
      END IF
    CASE 4                    ' Stripes that twist
      IF p < 0 THEN
        c = 17 + (number AND 1)
      ELSEIF (p AND 1) = 0 THEN
        c = 7 + (number AND 1)
      END IF
    CASE 5                    ' A pipe with windows and ribs
      IF p < 0 THEN
        c = 8 - (number AND 1) * 4
      ELSEIF (number AND 1) THEN
        c = 28
      END IF
  END SELECT
  WallPaint = c
END FUNCTION

' Paints one flat panel between a hoop and the one before.
SUB Panel (h, p, top, bottom)
  DIM x!(4), y(4)
  one = p * 2                 ' Its first and its second edge
  two = one + 1
  ' A flat panel in a round pipe has to start a bit farther out
  r! = size!(h - 1) * 1.02 / COS(3.14159 * broad! / panels)
  x!(0) = cx!(h - 1) + r! * sidex!(h - 1, one): y(0) = cy!(h - 1) + r! * sidey!(h - 1, one)
  x!(1) = cx!(h - 1) + r! * sidex!(h - 1, two): y(1) = cy!(h - 1) + r! * sidey!(h - 1, two)
  r! = size!(h)
  x!(2) = cx!(h) + r! * sidex!(h, two): y(2) = cy!(h) + r! * sidey!(h, two)
  x!(3) = cx!(h) + r! * sidex!(h, one): y(3) = cy!(h) + r! * sidey!(h, one)
  x!(4) = x!(0): y(4) = y(0)
  high1 = bottom: low1 = top
  FOR i = 0 TO 3
    IF y(i) < high1 THEN high1 = y(i)
    IF y(i) > low1 THEN low1 = y(i)
    ' Going around, the edges that go down are on the right
    IF y(i + 1) > y(i) THEN
      slope! = (x!(i + 1) - x!(i)) / (y(i + 1) - y(i))
      a = y(i): b = y(i + 1): x! = x!(i)
      IF a < top THEN x! = x! + slope! * (top - a): a = top
      IF b > bottom THEN b = bottom
      FOR y = a TO b: rightx(y) = x!: x! = x! + slope!: NEXT
    ELSEIF y(i + 1) < y(i) THEN
      slope! = (x!(i + 1) - x!(i)) / (y(i + 1) - y(i))
      a = y(i + 1): b = y(i): x! = x!(i + 1)
      IF a < top THEN x! = x! + slope! * (top - a): a = top
      IF b > bottom THEN b = bottom
      FOR y = a TO b: leftx(y) = x!: x! = x! + slope!: NEXT
    END IF
  NEXT
  IF high1 < top THEN high1 = top
  IF low1 > bottom THEN low1 = bottom
  FOR y = high1 TO low1
    a = leftx(y): b = rightx(y)
    IF a < seenl(y, before) THEN a = seenl(y, before)
    IF b > seenr(y, before) THEN b = seenr(y, before)
    IF a <= b THEN Fill a, b, 1 + y * LONGLINE
  NEXT
END SUB

' The hoops as they are seen from where you are, looking straight ahead
SUB PlaceHoops
  x0! = Aside!(place!): y0! = Below!(place!)
  xs! = Aside!(place! + 1) - x0!: ys! = Below!(place! + 1) - y0!
  FOR h = 0 TO HOOPS - ribs * 7
    IF ribs THEN way! = INT(place!) + h \ 2 + (h AND 1) * .86 ELSE way! = INT(place!) + h
    d! = way! - place!                     ' How far away it is
    IF d! < .3 THEN d! = .3
    size!(h) = NEAR! / d!
    cx!(h) = 160 + (Aside!(way!) - x0! - xs! * d!) * size!(h)
    cy!(h) = HIGH / 2 + (Below!(way!) - y0! - ys! * d!) * size!(h) * .83
    angle! = turn! + SIN(way! * .07) * 3
    IF kind = 4 THEN angle! = angle! + way! * .16
    FOR p = 0 TO panels - 1
      FOR i = 0 TO 1
        a! = angle! + (p + i * broad!) * 6.283185 / panels
        sidex!(h, p * 2 + i) = COS(a!)
        sidey!(h, p * 2 + i) = SIN(a!) * .83
      NEXT
    NEXT
  NEXT
END SUB

' Three colours of 42 shades each
SUB SetColors
  RESTORE
  FOR i = 1 TO (tint - 1) * 9: READ r: NEXT
  FOR n = 0 TO 2
    READ r, g, b
    FOR i = 0 TO 41
      p! = i / 34: w! = 0
      IF p! > 1 THEN w! = (p! - 1) * 3: p! = 1
      r& = r * p! + (63 - r) * w!
      g& = g * p! + (63 - g) * w!
      b& = b * p! + (63 - b) * w!
      PALETTE n * 42 + i + 1, b& * 65536 + g& * 256 + r&
    NEXT
  NEXT
  PALETTE 127, 63 * 65536 + 52 * 256& + 50
END SUB

DATA 8,26,60, 62,34,4, 50,60,63
DATA 60,4,44, 4,50,62, 62,58,10
DATA 6,44,20, 60,58,14, 10,60,60
DATA 50,16,8, 60,50,34, 62,30,4
DATA 28,28,38, 60,8,12, 60,60,63

' How many panels a wall has, how broad they are, and whether it has ribs
SUB SetWall
  ribs = 0: broad! = 1
  SELECT CASE kind
    CASE 1: panels = 10
    CASE 2: panels = 6: broad! = .08: ribs = -1
    CASE 3: panels = 8
    CASE 4: panels = 8
    CASE 5: panels = 6: broad! = .5: ribs = -1
  END SELECT
END SUB

' The number of a colour in the palette for a paint in some light
FUNCTION Shade (paint1, light!)
  IF paint1 = 0 THEN
    Shade = 0
  ELSE
    i = (paint1 MOD 10) * light! * 4.7
    IF i > 41 THEN i = 41
    Shade = 1 + (paint1 \ 10) * 42 + i
  END IF
END FUNCTION

SUB TakeColor (c)
  four = c * 16843009
  FOR i = 0 TO 3
    front(i) = four AND NOT keepl(i)
    back(i) = four AND NOT keepr(i)
  NEXT
END SUB

' Paints all of the wall between a hoop and the one before, and finds out
' what is seen through the hoop. It may paint a few dots too many there,
' because the pieces behind come later. That saves a lot of time.
SUB WallPiece (h, top, bottom)
  r! = size!(h) * size!(h): x! = cx!(h): y! = cy!(h)
  first = 1 + top * LONGLINE
  FOR y = top TO bottom
    one = seenl(y, before): two = seenr(y, before)
    d! = (y - y!) * 1.2
    d! = r! - d! * d!
    a = 320: b = -1
    IF d! > 0 THEN d! = SQR(d!): a = x! - d!: b = x! + d!
    IF a < one THEN a = one
    IF b > two THEN b = two
    IF b - a < 4 THEN                      ' Nothing to see through here
      IF one <= two THEN Fill one, two, first
      a = 320
    ELSE
      IF a > one THEN
        i = first + one \ 4: m = one AND 3
        pic(i) = (pic(i) AND keepl(m)) OR front(m)
        FOR i = i + 1 TO first + (a - 1) \ 4 - 3 STEP 4
          pic(i) = four: pic(i + 1) = four: pic(i + 2) = four: pic(i + 3) = four
        NEXT
        FOR i = i TO first + (a - 1) \ 4: pic(i) = four: NEXT
      END IF
      IF b < two THEN
        n = first + two \ 4: m = two AND 3
        pic(n) = (pic(n) AND keepr(m)) OR back(m)
        FOR i = first + (b + 1) \ 4 TO n - 4 STEP 4
          pic(i) = four: pic(i + 1) = four: pic(i + 2) = four: pic(i + 3) = four
        NEXT
        FOR i = i TO n - 1: pic(i) = four: NEXT
      END IF
    END IF
    seenl(y, after) = a: seenr(y, after) = b
    first = first + LONGLINE
  NEXT
END SUB
