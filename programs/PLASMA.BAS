' Title: Plasma
' Kind: Graphics
' About: Colors that flow forever through seven painted fields.
' Keys: Left, Right field. Space colors. Up, Down speed. Enter new one. Esc ends.
' Touch: Tap for the next field in other colors. Tap the words at the bottom to do what they say.
'
' How it works: each dot gets a number from 1 to 254 and never changes again.
' What moves is the palette. A single PALETTE USING gives every number the
' colour of its neighbour, and all 64000 dots flow at once.
DEFINT A-Z

' Things to try:
CONST SHOWTIME = 25           ' Seconds before the next field comes by itself
CONST KINDS = 7               ' How many fields SUB Field knows
CONST TINTS = 7               ' How many lines of colours the DATA has
CONST PI = 3.14159265#

DIM SHARED kind, tint, speed
DIM SHARED pal(511) AS LONG   ' The colours, twice in a row, so that any 256 fit
DIM SHARED was(253, 2), want(253, 2)     ' Red, green, blue: the old and the new
DIM SHARED p1!, p2!, p3!, p4!, p5!       ' Random numbers that shape a field
DIM SHARED spotx(8), spoty(8)
DIM SHARED cloud(32, 32)

RANDOMIZE TIMER
SCREEN 13
PEN ON
DEF SEG = &HA000              ' Where the dots of SCREEN 13 are, for POKE
kind = 4: tint = 1            ' Marble comes first
NewColors
NewField
speed = 3
fade = 0                      ' From 0 to 20 while the colours change
row = 0                       ' How many rows of the field are there
notice# = TIMER + 7           ' When the words at the bottom go away
nextone# = TIMER + SHOWTIME
Caption

DO
  t# = TIMER
  k$ = INKEY$
  tapped = PEN(0)             ' A tap on the picture brings the next field and other colors
  IF tapped THEN
    IF notice# = 0 OR PEN(2) < 172 THEN
      nextone# = -1
    ELSEIF PEN(1) < 116 THEN  ' And one on the words does what they say
      k$ = " "
    ELSEIF PEN(1) < 232 THEN
      k$ = CHR$(13)
    ELSE
      k$ = CHR$(0) + "H": IF speed = 9 THEN speed = -10
    END IF
  END IF
  IF k$ <> "" THEN nextone# = t# + SHOWTIME * 2
  IF t# > nextone# THEN k$ = CHR$(0) + "M": auto = 1 ELSE auto = 0
  SELECT CASE k$
    CASE CHR$(0) + "M", CHR$(0) + "K", CHR$(13)
      IF k$ = CHR$(0) + "M" THEN kind = kind MOD KINDS + 1
      IF k$ = CHR$(0) + "K" THEN kind = (kind + KINDS - 2) MOD KINDS + 1
      NewField
      row = 0
      IF auto THEN nextone# = t# + SHOWTIME: k$ = " "
  END SELECT
  SELECT CASE k$
    CASE " "
      tint = tint MOD TINTS + 1
      NewColors
      fade = 0
    CASE CHR$(0) + "H"
      IF speed < 9 THEN speed = speed + 1
    CASE CHR$(0) + "P"
      IF speed > -9 THEN speed = speed - 1
  END SELECT
  IF k$ <> "" AND (auto = 0 OR tapped) THEN Caption: notice# = t# + 3
  IF notice# > 0 AND t# > notice# THEN
    notice# = 0
    FOR y = 184 TO 199: PaintRow y: NEXT
  END IF

  ' New rows come all over the screen, not from the top down
  DO WHILE row < 200 AND TIMER < t# + .024
    y = (row * 77&) MOD 200
    IF notice# = 0 OR y < 184 THEN PaintRow y
    row = row + 1
  LOOP

  IF fade < 20 THEN fade = fade + 1: BlendColors fade / 20
  shift = (shift + speed + 254) MOD 254
  PALETTE USING pal(shift)
  PALETTE 0, 0                ' Black and white stay, for the words
  PALETTE 255, 65536 * 63 + 256& * 63 + 63
  DO: LOOP WHILE TIMER < t# + .03
LOOP UNTIL k$ = CHR$(27)

SCREEN 0: WIDTH 80
PRINT "The colors have stopped."

' Red, green and blue of a few colours, which run into each other. -1 ends one.
' The last colour runs into the first.
DATA 0,0,8, 0,20,63, 0,60,63, 63,63,63, 63,40,0, 50,0,20, 20,0,40, -1
DATA 63,0,0, 63,45,0, 40,63,0, 0,63,30, 0,40,63, 30,0,63, 63,0,50, -1
DATA 4,0,2, 50,4,0, 63,30,0, 63,60,20, 63,30,0, 50,4,0, -1
DATA 0,4,10, 0,30,40, 10,63,50, 0,30,40, 0,4,10, 40,56,63, -1
DATA 63,56,40, 30,8,0, 63,40,10, 10,2,8, 63,20,30, 30,0,30, -1
DATA 0,8,2, 10,40,6, 50,63,10, 2,24,20, 0,8,2, 0,50,30, -1
DATA 0,0,0, 63,10,40, 0,0,0, 20,30,63, 0,0,0, 10,63,40, 0,0,0, 63,50,10, -1

' Colours that are part of the way from the old ones to the new ones.
SUB BlendColors (part!)
  FOR i = 0 TO 253
    r& = was(i, 0) + (want(i, 0) - was(i, 0)) * part!
    g& = was(i, 1) + (want(i, 1) - was(i, 1)) * part!
    b& = was(i, 2) + (want(i, 2) - was(i, 2)) * part!
    pal(i) = b& * 65536 + g& * 256 + r&
    pal(i + 254) = pal(i)
  NEXT
  pal(508) = pal(0): pal(509) = pal(1): pal(510) = pal(2)
END SUB

SUB Caption
  LINE (0, 184)-(319, 199), 0, BF
  COLOR 255
  names$ = "Silk     WhirlpoolRipples  Marble   Rose     Hall     Bubbles"
  LOCATE 24, 2: PRINT "< "; RTRIM$(MID$(names$, kind * 9 - 8, 9)); " >";
  LOCATE 24, 31: PRINT "Speed "; LTRIM$(STR$(speed));
  LOCATE 25, 2: PRINT "Space: colors  Enter: another of it";
END SUB

' A number for a dot. It may be any size: only what is left after dividing by
' 254 counts, so a pattern can go round and round without a seam.
FUNCTION Field! (x!, y!)
  dx! = x! - 160
  dy! = (y! - 100) * 1.2      ' Dots are a bit higher than they are wide
  far! = SQR(dx! * dx! + dy! * dy!) + .001
  SELECT CASE kind
    CASE 1
      a! = SIN(x! / 38 + 2 * SIN(y! / (30 + p1! * 20) + p2! * 6))
      b! = SIN(y! / 27 + 2 * SIN(x! / (40 + p3! * 20) + p4! * 6))
      Field! = 90 * (a! + b!) + 70 * SIN(far! / 30)
    CASE 2
      Field! = Turn!(dx!, dy!) * 254 * INT(2 + p1! * 4) + (60 + 90 * p2!) * LOG(far!) + 18 * SIN(far! / 7)
    CASE 3
      total! = 0
      FOR i = 0 TO 2
        a! = x! - spotx(i): b! = y! - spoty(i)
        total! = total! + SIN(SQR(a! * a! + b! * b!) / (8 + i * 2))
      NEXT
      Field! = total! * 62 + far!
    CASE 4
      a! = Cloudy!(x! / 70, y! / 60) / 14            ' Clouds that bend other clouds
      Field! = Cloudy!(x! / 43 + a!, y! / 37 - a!) * 6 + Cloudy!(x! / 13 - a!, y! / 12) * .8
    CASE 5
      a! = Turn!(dx!, dy!) * 2 * PI
      Field! = far! * 2 + 70 * SIN(a! * INT(4 + p1! * 6) + far! / 22) + 40 * SIN(a! * INT(3 + p2! * 5) - far! / 15)
    CASE 6
      a! = 6000 / (ABS(dy!) + 6)
      b! = dx! * a! / 130
      Field! = (INT(a! + 1000) XOR INT(b! + 1000)) * 2 + 400 / (ABS(dy!) + 6)
    CASE 7
      best! = 1E+09
      FOR i = 0 TO 8
        a! = x! - spotx(i): b! = y! - spoty(i)
        a! = a! * a! + b! * b! * 1.44
        IF a! < best! THEN best! = a!
      NEXT
      Field! = SQR(best!) * 4.2
  END SELECT
END FUNCTION

' Soft random hills, from 0 to 99, by mixing the four corners around a place.
FUNCTION Cloudy! (x!, y!)
  i = INT(x!): j = INT(y!)
  a! = x! - i: b! = y! - j
  a! = a! * a! * (3 - 2 * a!): b! = b! * b! * (3 - 2 * b!)
  i = i AND 31: j = j AND 31
  top! = cloud(i, j) + (cloud(i + 1, j) - cloud(i, j)) * a!
  low! = cloud(i, j + 1) + (cloud(i + 1, j + 1) - cloud(i, j + 1)) * a!
  Cloudy! = top! + (low! - top!) * b!
END FUNCTION

' Reads the colours of a tint and works out the 254 steps between them.
SUB NewColors
  FOR i = 0 TO 253
    FOR c = 0 TO 2: was(i, c) = want(i, c): NEXT
  NEXT
  DIM stops(20, 2)
  RESTORE
  FOR line1 = 1 TO tint
    n = 0
    DO
      READ r
      IF r < 0 THEN EXIT DO
      stops(n, 0) = r
      READ stops(n, 1), stops(n, 2)
      n = n + 1
    LOOP
  NEXT
  FOR i = 0 TO 253
    place! = i * n / 254
    a = INT(place!): b = (a + 1) MOD n
    part! = place! - a
    FOR c = 0 TO 2
      want(i, c) = stops(a, c) + (stops(b, c) - stops(a, c)) * part!
    NEXT
  NEXT
END SUB

SUB NewField
  p1! = RND: p2! = RND: p3! = RND: p4! = RND: p5! = RND
  FOR i = 0 TO 8
    spotx(i) = RND * 319: spoty(i) = RND * 199
  NEXT
  FOR i = 0 TO 32
    FOR j = 0 TO 32
      cloud(i, j) = RND * 99
      IF i = 32 THEN cloud(i, j) = cloud(0, j)
      IF j = 32 THEN cloud(i, j) = cloud(i, 0)
    NEXT
  NEXT
END SUB

SUB PaintRow (y)
  first& = y * 320&
  FOR x = 0 TO 319
    POKE first& + x, INT(Field!(CSNG(x), CSNG(y)) + 25400) MOD 254 + 1
  NEXT
END SUB

' The direction of a point, from 0 to 1 for a full circle.
FUNCTION Turn! (dx!, dy!)
  IF ABS(dx!) < .001 THEN dx! = .001
  a! = ATN(dy! / dx!) / (2 * PI)
  IF dx! < 0 THEN a! = a! + .5
  IF a! < 0 THEN a! = a! + 1
  Turn! = a!
END FUNCTION
