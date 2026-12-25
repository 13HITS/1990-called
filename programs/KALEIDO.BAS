' Title: Kaleidoscope
' Kind: Graphics
' About: Colored glass between mirrors, never the same twice.
' Keys: Space new glass. Enter colors. Left, Right mirrors. Up, Down speed. Esc ends.
' Touch: Tap the glass for another look. Tap the words in a corner to do what they say.
'
' How it works: the glass is a flat pattern of 128 x 128 dots. A table tells
' for each dot of the picture where in the pattern the mirrors send your eye.
' Two layers of the same glass slide over each other, and their colours mix.
DEFINT A-Z

' Things to try:
CONST PIECES = 15             ' Pieces of glass in the pattern
CONST TINTS = 6               ' How many lines of colours the DATA has
CONST PI! = 3.141593

DIM SHARED glass(16383)       ' The pattern: 8 times the colour, plus the shade
DIM SHARED look(9600)         ' Where the mirrors send you, for a quarter
DIM SHARED wide(99)           ' How many pairs of dots each line of it has
DIM SHARED pic(24001)         ' 240 x 200 dots for PUT, two to a number
DIM SHARED hues!(14, 2)       ' The colours of the mixed glass
DIM SHARED mirrors, tint, speed, notice#
DIM SHARED leave              ' Esc while the glass is being cut

RANDOMIZE TIMER
SCREEN 13
PEN ON
mirrors = 6: tint = 1: speed = 3
SetHues
SetColors TIMER
CutGlass
SetMirrors
Tell
notice# = TIMER + 8
now# = TIMER

DO
  last# = now#: now# = TIMER
  took! = now# - last#
  IF took! < 0 OR took! > .2 THEN took! = .1
  way! = way! + took! * speed * .35

  k$ = INKEY$
  IF PEN(0) THEN              ' A tap: on one of the corners, or on the glass
    IF PEN(1) < 60 AND PEN(2) < 100 THEN
      k$ = " "
    ELSEIF PEN(1) < 60 THEN
      k$ = CHR$(0) + "M": IF mirrors = 12 THEN mirrors = 0
    ELSEIF PEN(1) >= 260 AND PEN(2) >= 100 THEN
      k$ = CHR$(0) + "H": IF speed = 9 THEN speed = -1
    ELSE
      k$ = CHR$(13)
      IF PEN(1) < 260 THEN tint = tint + mirrors \ 12: mirrors = mirrors MOD 12 + 2: SetMirrors
    END IF
  END IF
  SELECT CASE k$
    CASE " ": CutGlass
    CASE CHR$(13)
      tint = tint MOD TINTS + 1
      SetHues
    CASE CHR$(0) + "M": IF mirrors < 12 THEN mirrors = mirrors + 2: SetMirrors
    CASE CHR$(0) + "K": IF mirrors > 2 THEN mirrors = mirrors - 2: SetMirrors
    CASE CHR$(0) + "H": IF speed < 9 THEN speed = speed + 1
    CASE CHR$(0) + "P": IF speed > 0 THEN speed = speed - 1
  END SELECT
  IF k$ <> "" THEN Tell: IF notice# < now# + 4 THEN notice# = now# + 4
  IF notice# > 0 AND now# > notice# THEN
    LINE (0, 0)-(39, 199), 0, BF
    LINE (280, 0)-(319, 199), 0, BF
    notice# = 0
  END IF

  ' Both layers wander about, each on its own way
  one = Offset(300 + 9 * way! + 60 * SIN(way! * .11), 300 + 70 * SIN(way! * .071))
  two = Offset(900 - 7 * way! + 50 * COS(way! * .09), 200 + 90 * COS(way! * .053))
  Reflect one, two
  PUT (40, 0), pic, PSET
  SetColors now#
LOOP UNTIL k$ = CHR$(27) OR leave

SCREEN 0: WIDTH 80
PRINT "You put the tube down."

' Makes new glass: each dot belongs to the piece whose middle is nearest.
' Near the edge of a piece it gets darker. You can watch how it is made.
SUB CutGlass
  DIM px(PIECES), py(PIECES), pc(PIECES)
  LINE (40, 0)-(279, 199), 0, BF
  LINE (94, 34)-(225, 165), 255, B
  COLOR 255
  LOCATE 23, 13: PRINT "Cutting glass...";
  FOR i = 1 TO PIECES
    px(i) = RND * 127: py(i) = RND * 127: pc(i) = INT(RND * 8) * 8
  NEXT
  FOR y = 0 TO 127
    ' Other keys don't count now, but Esc always does
    DO
      k$ = INKEY$
      IF k$ = CHR$(27) THEN leave = 1: EXIT SUB
    LOOP UNTIL k$ = ""
    FOR x = 0 TO 127
      d1& = 99999: d2& = 99999
      FOR i = 1 TO PIECES
        dx = x - px(i): dy = y - py(i)
        ' The pattern has no end: right of it, it starts again one line lower
        IF dx > 64 THEN dx = dx - 128: dy = dy + 1
        IF dx < -64 THEN dx = dx + 128: dy = dy - 1
        IF dy > 64 THEN dy = dy - 128
        IF dy < -64 THEN dy = dy + 128
        d& = dx * dx + dy * dy
        IF d& < d1& THEN
          d2& = d1&: d1& = d&: c = pc(i)
        ELSEIF d& < d2& THEN
          d2& = d&
        END IF
      NEXT
      edge! = SQR(d2&) - SQR(d1&)
      s = 3
      IF edge! < 14 THEN s = 2
      IF edge! < 6 THEN s = 1
      IF edge! < 1.8 THEN s = 0
      glass(y * 128 + x) = c + s
      PSET (96 + x, 36 + y), c + s * 2
    NEXT
  NEXT
  early = PEN(0)              ' Taps don't count, either
END SUB

' A place in the pattern as one number. It may lie outside.
FUNCTION Offset (x!, y!)
  Offset = (INT(x!) AND 127) + (INT(y!) AND 127) * 128
END FUNCTION

' Looks into the tube. Only a quarter is worked out, two dots at a time, and
' goes to four places.
SUB Reflect (one, two)
  i = 0
  FOR y = 0 TO 99
    right1 = 2 + (100 + y) * 120 + 60      ' To the right of the middle,
    right2 = 2 + (99 - y) * 120 + 60       ' below it and above it
    left1 = right1 - 1: left2 = right2 - 1
    FOR n = 0 TO wide(y) - 1
      k = look(i)
      a = glass((k + one) AND 16383) + glass((k + two) AND 16383)
      k = look(i + 1)
      b = glass((k + one) AND 16383) + glass((k + two) AND 16383)
      i = i + 2
      c = a + b * 256
      pic(right1 + n) = c: pic(right2 + n) = c
      c = b + a * 256
      pic(left1 - n) = c: pic(left2 - n) = c
    NEXT
  NEXT
END SUB

' 15 colours of 8 shades. They turn slowly into each other as time goes by.
SUB SetColors (t#)
  a! = (t# * .15) - INT(t# * .15 / 15) * 15
  n = INT(a!): part! = a! - n
  FOR h = 0 TO 14
    i = (h + n) MOD 15: j = (i + 1) MOD 15
    r! = hues!(i, 0) + (hues!(j, 0) - hues!(i, 0)) * part!
    g! = hues!(i, 1) + (hues!(j, 1) - hues!(i, 1)) * part!
    b! = hues!(i, 2) + (hues!(j, 2) - hues!(i, 2)) * part!
    FOR s = 0 TO 6
      IF s < 6 THEN
        p! = .06 + s * .19: IF p! > 1 THEN p! = 1
        w! = 0
      ELSE
        p! = 1: w! = .3
      END IF
      r& = r! * p! + (63 - r!) * w!
      g& = g! * p! + (63 - g!) * w!
      b& = b! * p! + (63 - b!) * w!
      IF h + s > 0 THEN PALETTE h * 8 + s, b& * 65536 + g& * 256 + r&
    NEXT
  NEXT
  PALETTE 255, 65536 * 60 + 256& * 50 + 46
END SUB

' Five colours of a tint, spread over 15 with what is between them
SUB SetHues
  DIM c(5, 2)
  RESTORE
  FOR i = 1 TO (tint - 1) * 15: READ r: NEXT
  FOR i = 0 TO 4
    READ c(i, 0), c(i, 1), c(i, 2)
  NEXT
  FOR i = 0 TO 14
    a = i \ 3: b = (a + 1) MOD 5: part! = (i MOD 3) / 3
    FOR j = 0 TO 2
      hues!(i, j) = c(a, j) + (c(b, j) - c(a, j)) * part!
    NEXT
  NEXT
END SUB

DATA 63,6,14, 63,48,4, 4,50,24, 4,34,63, 44,8,60
DATA 8,12,56, 6,54,60, 58,60,63, 60,20,50, 28,6,44
DATA 60,10,4, 63,34,4, 63,60,20, 40,6,10, 16,10,40
DATA 4,30,14, 30,56,8, 60,60,24, 8,50,44, 4,20,34
DATA 62,44,50, 40,60,58, 63,62,46, 50,46,63, 44,62,46
DATA 60,60,63, 8,8,12, 60,4,8, 20,20,26, 63,50,8

' Fills the table: for each dot of a quarter, how far it is along the mirror
' and away from it, after all the reflections.
SUB SetMirrors
  slice! = PI! / mirrors
  i = 0
  FOR y = 0 TO 99
    dy! = y + .5
    wide(y) = INT(SQR(99.9 * 99.9 - dy! * dy!) * .6)
    FOR n = 0 TO wide(y) * 2 - 1
      dx! = (n + .5) / 1.2    ' Dots are higher than wide: this makes it round
      far! = SQR(dx! * dx! + dy! * dy!)
      a! = ATN(dy! / dx!)
      a! = a! - INT(a! / (2 * slice!)) * 2 * slice!
      IF a! > slice! THEN a! = 2 * slice! - a!
      look(i) = (INT(far! * COS(a!)) AND 127) + INT(far! * SIN(a!)) * 128
      i = i + 1
    NEXT
  NEXT
  ERASE pic
  pic(0) = 1920: pic(1) = 200
END SUB

' The keys, in the corners beside the round picture
SUB Tell
  COLOR 255
  LOCATE 1, 1: PRINT "Space";
  LOCATE 2, 1: PRINT "glass";
  LOCATE 1, 36: PRINT "Enter";
  LOCATE 2, 36: PRINT " tint";
  LOCATE 23, 1: PRINT "Folds";
  LOCATE 24, 1: PRINT CHR$(27); " "; CHR$(26);
  LOCATE 25, 1: PRINT LTRIM$(STR$(mirrors)); " ";
  LOCATE 23, 36: PRINT "Speed";
  LOCATE 24, 38: PRINT CHR$(24); " "; CHR$(25);
  LOCATE 25, 40: PRINT LTRIM$(STR$(speed));
END SUB
