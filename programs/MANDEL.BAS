' Title: Mandelbrot
' Kind: Graphics
' About: Zoom into the Mandelbrot set, a billion times and more.
' Keys: Arrows move the box. Space zooms in, Enter out. C colors, F flow, 1-7 places.
' Touch: Tap a place to zoom in there. Enter zooms out, C changes the colors, and F lets them flow. Buttons: enter, C, F
'
' How it works: each dot is a number c. Start with z = 0 and put z * z + c in
' the place of z, over and over. Where z never gets away the dot is black. The
' other dots have a colour that says how soon it got away.
DEFINT A-Z

' Things to try:
CONST DEPTH = 90              ' More steps show more detail, but take longer
CONST MORE = 55               ' Steps to add each time you zoom in
CONST BANDS! = 20             ' How fast the colours change

CONST WIDE = 320, HIGH = 184  ' The picture. Below it are two lines of text.
CONST BOXW = 80, BOXH = 46    ' The box is a quarter of the picture
CONST WHOLE# = .0107          ' From one dot to the next in the whole set
CONST GOALX# = -.7756837680090538#         ' A spiral without an end. The box goes
CONST GOALY# = .1364673682946901#          ' there by itself until you move it.

DIM SHARED leftc#, topc#, dot#             ' The part of the plane that is seen
DIM SHARED boxx, boxy, moved               ' The box, and if you have moved it
DIM SHARED pass, atx, aty, known, steps    ' How far the drawing is
DIM SHARED latest!                         ' The most steps that a dot took to get away
DIM SHARED pal(255) AS LONG, tint, shift
DIM SHARED block(641), shrunk(1841)        ' Small pictures for PUT

SCREEN 13
PEN ON
DEF SEG = &HA000              ' Where the dots of SCREEN 13 are
SetColors
leftc# = -2.4: topc# = -HIGH / 2 * WHOLE# * 1.2: dot# = WHOLE#
boxx = 111: boxy = 80
NewPicture 8
Status

DO
  k$ = INKEY$
  SELECT CASE UCASE$(k$)
    CASE CHR$(0) + "H": MoveBox 0, -8: moved = 1
    CASE CHR$(0) + "P": MoveBox 0, 8: moved = 1
    CASE CHR$(0) + "K": MoveBox -8, 0: moved = 1
    CASE CHR$(0) + "M": MoveBox 8, 0: moved = 1
    CASE " ": ZoomIn
    CASE CHR$(13): ZoomOut
    CASE "C"
      tint = (tint + 1) MOD 5
      SetColors
    CASE "F": flow = 1 - flow
    CASE "1" TO "7": GoPlace VAL(k$)
  END SELECT
  IF PEN(0) AND PEN(2) < HIGH THEN         ' A tap: put the box there and zoom in
    MoveBox PEN(1) - BOXW \ 2 - boxx, PEN(2) - BOXH \ 2 - boxy
    ZoomIn
    early = PEN(0)            ' A second tap was meant for the last picture
  END IF

  IF pass > 0 THEN
    DrawSome
    MarkBox 128
  ELSE
    t# = TIMER: DO: LOOP WHILE TIMER < t# + .02
  END IF
  IF flow AND TIMER > nextflow# THEN
    shift = (shift + 1) MOD 126
    ShowColors
    nextflow# = TIMER + .04
  END IF
LOOP UNTIL k$ = CHR$(27)

SCREEN 0: WIDTH 80
PRINT "You are back at zoom 1."

' Works out some more dots. It stops when it has done enough for a moment, so
' that no key has to wait.
SUB DrawSome
  most = steps \ 4
  work = 0
  DO
    skip = 0
    IF pass < 8 THEN
      IF (atx AND pass * 2 - 1) = 0 AND (aty AND pass * 2 - 1) = 0 THEN skip = 1
    END IF
    c = 0
    IF pass = known THEN
      ' The dots that come from the last picture are right, but the black ones
      ' may not be, now that there are more steps
      IF (PEEK(aty * 320& + atx) AND 127) > 0 THEN skip = 1 ELSE skip = 0
    ELSEIF skip = 0 AND pass < 4 THEN
      ' In the middle of black it is all black
      p& = aty * 320& + atx
      IF atx >= 4 AND aty >= 4 AND atx < 316 AND aty < HIGH - 4 THEN
        IF ((PEEK(p& - 1284) OR PEEK(p& - 1276) OR PEEK(p& + 1284) OR PEEK(p& + 1276)) AND 127) = 0 THEN
          IF ((PEEK(p& - 4) OR PEEK(p& + 4) OR PEEK(p& - 1280) OR PEEK(p& + 1280)) AND 127) = 0 THEN skip = 2
        END IF
      END IF
    END IF

    IF skip = 0 THEN
      a# = leftc# + atx * dot#
      b# = topc# + aty * dot# * 1.2
      ' Two large parts of the set are known: a heart and a circle
      q# = (a# - .25) * (a# - .25) + b# * b#
      IF q# * (q# + a# - .25) >= .25 * b# * b# AND (a# + 1) * (a# + 1) + b# * b# > .0625 THEN
        x# = 0: y# = 0: x2# = 0: y2# = 0
        ' Asking whether z got away takes time as well, so do it after four steps
        FOR n = 1 TO most
          y# = (x# + x#) * y# + b#: x# = x2# - y2# + a#: x2# = x# * x#: y2# = y# * y#
          y# = (x# + x#) * y# + b#: x# = x2# - y2# + a#: x2# = x# * x#: y2# = y# * y#
          y# = (x# + x#) * y# + b#: x# = x2# - y2# + a#: x2# = x# * x#: y2# = y# * y#
          y# = (x# + x#) * y# + b#: x# = x2# - y2# + a#: x2# = x# * x#: y2# = y# * y#
          IF x2# + y2# > 40 THEN EXIT FOR
        NEXT
        work = work + n
        IF n <= most THEN
          ' How far it got tells a part of a step, so the colours are smooth
          when! = n * 4 + 3 - LOG(LOG(x2# + y2#)) * 1.442695
          IF when! < 0 THEN when! = 0
          c = INT(SQR(when!) * BANDS!) MOD 126 + 1
          IF when! > latest! THEN latest! = when!
        END IF
      END IF
    END IF

    IF skip <> 1 THEN
      SELECT CASE pass
        CASE 1
          POKE aty * 320& + atx, c
        CASE 2
          p& = aty * 320& + atx
          POKE p&, c: POKE p& + 1, c: POKE p& + 320, c: POKE p& + 321, c
        CASE ELSE
          LINE (atx, aty)-(atx + pass - 1, aty + pass - 1), c, BF
          work = work + 10
      END SELECT
    END IF
    work = work + 1

    atx = atx + pass
    IF atx >= WIDE THEN
      atx = 0
      aty = aty + pass
      IF aty >= HIGH THEN     ' On to dots of half the size
        aty = 0
        IF pass = 8 AND latest! > steps * .6 AND steps < 4000 THEN
          steps = steps * 2                ' Too few steps here: once again
          most = steps \ 4
          pass = 16: latest! = -1
        ELSEIF moved = 0 AND pass > 2 THEN
          FindPlace
        END IF
        pass = pass \ 2
        IF pass = 0 THEN EXIT DO
      END IF
    END IF
  LOOP UNTIL work > 1200
END SUB

' Puts the box on a promising place: the goal if it is in the picture, or else
' where the colours change, but not wildly, and where little is black.
SUB FindPlace
  MarkBox 0
  IF GoalSeen = 0 THEN
    best = -9999
    FOR y = 8 TO HIGH - BOXH - 8 STEP 16
      FOR x = 16 TO WIDE - BOXW - 16 STEP 16
        good = 0
        FOR j = y + 4 TO y + 44 STEP 8
          FOR i = x + 4 TO x + 68 STEP 8
            p& = j * 320& + i
            c = PEEK(p&)
            d = ABS(c - PEEK(p& + 8))
            IF d > 63 THEN d = 126 - d
            IF c = 0 THEN good = good - 3
            IF d > 3 AND d < 25 THEN good = good + 2
          NEXT
        NEXT
        IF good > best THEN best = good: boxx = x: boxy = y
      NEXT
    NEXT
  END IF
  MoveBox 0, 0
  moved = 1
END SUB

' Puts the box around the goal, if it is in the picture. -1 means that it is.
FUNCTION GoalSeen
  gx# = (GOALX# - leftc#) / dot#
  gy# = (GOALY# - topc#) / dot# / 1.2
  IF ABS(gx# - 160) < 120 AND ABS(gy# - HIGH / 2) < 69 THEN
    boxx = gx# - BOXW / 2: boxy = gy# - BOXH / 2
    GoalSeen = -1
  ELSE
    GoalSeen = 0
  END IF
END FUNCTION

' A white frame that grows or shrinks between the box and the whole picture
SUB Frames (from, last)
  MarkBox 0
  keepx = boxx: keepy = boxy
  FOR i = from TO last STEP SGN(last - from)
    x1 = keepx * (8 - i) / 8: y1 = keepy * (8 - i) / 8
    x2 = keepx + 79 + (319 - 79 - keepx) * i / 8
    y2 = keepy + 45 + (HIGH - 46 - keepy) * i / 8
    LINE (x1, y1)-(x2, y2), 255, B
    t# = TIMER: DO: LOOP WHILE TIMER < t# + .015
  NEXT
END SUB

SUB GoPlace (n)
  RESTORE
  FOR i = 1 TO n: READ midx#, midy#, w#: NEXT
  MarkBox 0
  dot# = w# / WIDE
  leftc# = midx# - 160 * dot#
  topc# = midy# - HIGH / 2 * dot# * 1.2
  boxx = 120: boxy = 69
  NewPicture 8
  Status
END SUB

' The middle and the width of some good places
DATA -.689, 0, 3.424
DATA -.7453, .1127, .0065
DATA .2775, .0075, .024
DATA -.761574, -.0847596, .0014
DATA -1.75488, 0, .06
DATA -.0884, .65435, .004
DATA -.743643887037151, .13182590420533, .0000513

' Shows the box, by adding 128 to the colour of its dots. Colours from 128 on
' are all white, and taking the 128 away gives back what was there.
SUB MarkBox (bit)
  p& = boxy * 320& + boxx
  q& = p& + (BOXH - 1) * 320&
  FOR i = 0 TO BOXW - 1
    POKE p& + i, (PEEK(p& + i) AND 127) OR bit
    POKE q& + i, (PEEK(q& + i) AND 127) OR bit
  NEXT
  q& = p& + BOXW - 1
  FOR i = 1 TO BOXH - 2
    p& = p& + 320: q& = q& + 320
    POKE p&, (PEEK(p&) AND 127) OR bit
    POKE q&, (PEEK(q&) AND 127) OR bit
  NEXT
END SUB

SUB MoveBox (dx, dy)
  MarkBox 0
  boxx = boxx + dx: boxy = boxy + dy
  IF boxx < 0 THEN boxx = 0
  IF boxy < 0 THEN boxy = 0
  IF boxx > WIDE - BOXW THEN boxx = WIDE - BOXW
  IF boxy > HIGH - BOXH THEN boxy = HIGH - BOXH
  MarkBox 128
END SUB

' Starts to draw, with dots of 8 or, if every fourth dot is there, of 4
SUB NewPicture (size)
  pass = size: atx = 0: aty = 0
  IF size = 4 THEN known = 4 ELSE known = 0
  latest! = -1: moved = 0
  steps = DEPTH + MORE * LOG(WHOLE# / dot#) / LOG(4)
  IF steps < DEPTH THEN steps = DEPTH
END SUB

' Five palettes: smooth waves of red, green and blue, 126 steps to a round
SUB SetColors
  RESTORE Waves
  FOR i = 0 TO tint: READ r1!, r2!, g1!, g2!, b1!, b2!: NEXT
  FOR i = 0 TO 125
    a! = i * 6.283185 / 126
    r& = 31.5 + 31 * SIN(a! * r1! + r2!)
    g& = 31.5 + 31 * SIN(a! * g1! + g2!)
    b& = 31.5 + 31 * SIN(a! * b1! + b2!)
    pal(i + 1) = b& * 65536 + g& * 256 + r&
  NEXT
  FOR i = 128 TO 255: pal(i) = 4144959: NEXT
  pal(127) = 65536 * 50 + 256& * 44 + 40
  ShowColors
END SUB

Waves:
DATA 1, -4.4, 1, -3.7, 1, -2.7
DATA 1, -1.4, 1, -2, 2, -1.9
DATA 2, -1.6, 2, -.6, 1, .4
DATA 1, 2.6, 2, 1.8, 3, -1.5
DATA 3, -1.5, 3, -1.5, 3, -1

SUB ShowColors
  DIM now1(255) AS LONG
  FOR i = 1 TO 126
    now1(i) = pal((i + 125 - shift) MOD 126 + 1)
  NEXT
  FOR i = 127 TO 255: now1(i) = pal(i): NEXT
  PALETTE USING now1(0)
END SUB

SUB Status
  LINE (0, HIGH)-(319, 199), 0, BF
  COLOR 127
  LOCATE 24, 2: PRINT "Arrows: box    Space: in    Enter: out";
  zoom# = WHOLE# / dot#
  LOCATE 25, 2
  SELECT CASE zoom#
    CASE IS < 1000000: PRINT "x"; INT(zoom# + .5);
    CASE IS < 1E+09: PRINT "x"; INT(zoom# / 100000 + .5) / 10; "million";
    CASE IS < 1E+12: PRINT "x"; INT(zoom# / 1E+08 + .5) / 10; "billion";
    CASE ELSE: PRINT "x"; INT(zoom# / 1E+11 + .5) / 10; "trillion";
  END SELECT
  LOCATE 25, 18: PRINT "C: tint F: flow 1-7: go";
END SUB

' The box becomes the whole picture. Its dots are four times as large at
' first, and then the ones between them are worked out.
SUB ZoomIn
  IF dot# < 4E-15 THEN SOUND 100, 2: EXIT SUB      ' Numbers aren't finer than that
  MarkBox 0
  done = (pass = 0)
  leftc# = leftc# + boxx * dot#
  topc# = topc# + boxy * dot# * 1.2
  dot# = dot# / 4
  DIM part(BOXW - 1, BOXH - 1)
  FOR y = 0 TO BOXH - 1
    p& = (boxy + y) * 320& + boxx
    FOR x = 0 TO BOXW - 1: part(x, y) = PEEK(p& + x) AND 127: NEXT
  NEXT
  Frames 1, 8
  block(0) = 2560: block(1) = 4
  FOR y = 0 TO BOXH - 1
    i = 2
    FOR x = 0 TO BOXW - 1
      v = part(x, y) * 257
      block(i) = v: block(i + 160) = v: block(i + 320) = v: block(i + 480) = v
      i = i + 1
      block(i) = v: block(i + 160) = v: block(i + 320) = v: block(i + 480) = v
      i = i + 1
    NEXT
    PUT (0, y * 4), block, PSET
  NEXT
  boxx = 120: boxy = 69
  seen = GoalSeen             ' At once, for those who can't wait to go on
  IF done THEN NewPicture 4 ELSE NewPicture 8
  Status
END SUB

' The picture becomes the box of a larger one.
SUB ZoomOut
  IF dot# > WHOLE# * .9 THEN EXIT SUB
  MarkBox 0
  FOR y = 0 TO BOXH - 1       ' Every fourth dot, in the top left corner first
    FOR x = 0 TO BOXW - 1
      POKE y * 320& + x, PEEK(y * 1280& + x * 4)
    NEXT
  NEXT
  GET (0, 0)-(BOXW - 1, BOXH - 1), shrunk
  LINE (0, 0)-(319, HIGH - 1), 0, BF
  PUT (120, 69), shrunk, PSET
  leftc# = leftc# - 120 * dot# * 4
  topc# = topc# - 69 * dot# * 4 * 1.2
  dot# = dot# * 4
  boxx = 120: boxy = 69
  NewPicture 8
  moved = 1
  Status
END SUB
