' Title: Fireworks
' Kind: Graphics
' About: A summer night over the harbor. You light the rockets.
' Keys: Space launches. Left, Right move the boat. Up, Down kind. Enter finale. Esc ends.
' Touch: Tap the sky to send a rocket there. Tap the water for the finale or for another kind.
DEFINT A-Z

' Things to try:
CONST GRAVITY! = .034         ' Try .006, as on the moon
CONST AIR! = .974             ' How much speed the air leaves: 1 is all of it
CONST CROWD = 40              ' Pictures between rockets that start by themselves
CONST SPARKS = 800            ' More are prettier, but slower

CONST KINDS = 7
CONST SHORE = 150             ' Where the city ends and the water begins
CONST TAIL = 3                ' How many dots a spark has behind it

' The sparks: where they are, how fast they go, how long they live, and the
' places on the screen of their last dots.
DIM SHARED x!(SPARKS), y!(SPARKS), vx!(SPARKS), vy!(SPARKS)
DIM SHARED life(SPARKS), span(SPARKS), hue(SPARKS), job(SPARKS)
DIM SHARED spot(SPARKS, TAIL) AS LONG, glint(SPARKS) AS LONG
DIM SHARED nextone
DIM SHARED roof(319)          ' Where the houses begin in each column
DIM SHARED back(199)          ' The colour of the sky or the water in each line
DIM SHARED stars(60) AS LONG
DIM SHARED boat, choice, tick, flash!, flashhue, notice#
DIM SHARED red(9), green(9), blue(9)

RANDOMIZE TIMER
SCREEN 13
PEN ON
DEF SEG = &HA000              ' Where the dots of SCREEN 13 are, for POKE
SetColors
DrawNight
DrawCity
boat = 150: choice = 0
Tell
notice# = TIMER + 10
wait1 = 12

DO
  t# = TIMER
  tick = (tick + 1) MOD 10000
  k$ = INKEY$
  IF PEN(0) THEN
    IF PEN(2) < SHORE THEN    ' A tap on the sky: a rocket that bursts right there
      Launch boat + 12, SHORE + 9, choice
      high = PEN(2): IF high > 100 THEN high = 100
      vy!(nextone) = -SQR(2 * GRAVITY! * (SHORE + 9 - high)) * 1.02
      vx!(nextone) = (PEN(1) - boat - 12) * GRAVITY! / (-vy!(nextone) - .25)
    ELSEIF notice# = 0 THEN   ' On the water: show the words first
      k$ = "?"
    ELSEIF PEN(1) < 150 THEN
      k$ = CHR$(13)
    ELSE
      k$ = CHR$(0) + "H"
    END IF
  END IF
  SELECT CASE k$
    CASE " ": Launch boat + 12, SHORE + 9, choice
    CASE CHR$(13): finale = 150
    CASE CHR$(0) + "K": IF boat > 12 THEN boat = boat - 6
    CASE CHR$(0) + "M": IF boat < 284 THEN boat = boat + 6
    CASE CHR$(0) + "H": choice = (choice + 1) MOD (KINDS + 1)
    CASE CHR$(0) + "P": choice = (choice + KINDS) MOD (KINDS + 1)
  END SELECT
  IF k$ <> "" AND k$ <> " " THEN
    Tell
    IF notice# < t# + 4 THEN notice# = t# + 4
  END IF
  IF notice# > 0 AND t# > notice# THEN
    notice# = 0
    FOR y = 184 TO 199: LINE (0, y)-(319, y), back(y): NEXT
  END IF

  wait1 = wait1 - 1
  IF finale > 0 THEN
    finale = finale - 1
    IF finale MOD 6 = 0 THEN Launch 30 + RND * 260, SHORE - 20, 0
  ELSEIF wait1 <= 0 THEN
    Launch 40 + RND * 240, SHORE - 20, 0
    wait1 = CROWD / 2 + RND * CROWD
  END IF

  MoveSparks
  Twinkle
  DrawBoat
  LightSky
  DO: LOOP WHILE TIMER < t# + .033
LOOP UNTIL k$ = CHR$(27)

SCREEN 0: WIDTH 80
PRINT "Good night!"

' Makes a spark in the next free place. If there is none, the oldest goes.
SUB AddSpark (x0!, y0!, dx!, dy!, h, time, what)
  nextone = nextone MOD SPARKS + 1
  i = nextone
  IF life(i) > 0 OR spot(i, TAIL) > 0 THEN Rub i
  x!(i) = x0!: y!(i) = y0!: vx!(i) = dx!: vy!(i) = dy!
  hue(i) = h: life(i) = time: span(i) = time: job(i) = what
END SUB

' A rocket has come to its end. What it does there depends on its kind.
SUB Burst (x0!, y0!, what)
  h = INT(RND * 9): h2 = INT(RND * 9)
  flash! = 1: flashhue = h
  power! = 1.7 + RND * .9
  SELECT CASE what
    CASE 1                    ' A ball
      FOR n = 1 TO 140
        Direction dx!, dy!
        IF n > 96 THEN        ' The last ones are its core
          dx! = dx! * .55: dy! = dy! * .55
          AddSpark x0!, y0!, dx! * power!, dy! * power!, h2, 40 + RND * 12, 0
        ELSE
          AddSpark x0!, y0!, dx! * power!, dy! * power!, h, 46 + RND * 16, 0
        END IF
      NEXT
    CASE 2                    ' A ring that lies in the air, around a core
      tilt! = .25 + RND * .5: lean! = RND * 3
      FOR n = 1 TO 54
        a! = n * 6.283 / 54
        dx! = COS(a!) * 2.3: dy! = SIN(a!) * 2.3 * tilt!
        a! = dx! * COS(lean!) - dy! * SIN(lean!)
        dy! = dx! * SIN(lean!) + dy! * COS(lean!)
        AddSpark x0!, y0!, a!, dy!, h, 52, 0
      NEXT
      FOR n = 1 TO 24
        Direction dx!, dy!
        AddSpark x0!, y0!, dx! * .8, dy! * .8, h2, 44, 0
      NEXT
    CASE 3                    ' A golden willow that hangs down to the roofs
      flashhue = 1
      FOR n = 1 TO 85
        Direction dx!, dy!
        AddSpark x0!, y0!, dx! * 2.1, dy! * 1.9 - .4, 1, 95 + RND * 30, 2
      NEXT
    CASE 4                    ' Eight stars that burst once more
      FOR n = 1 TO 8
        a! = n * .7854 + .4
        AddSpark x0!, y0!, COS(a!) * 2.2, SIN(a!) * 2.2, h, 24, 3
      NEXT
    CASE 5                    ' A heart
      FOR n = 0 TO 59
        a! = n * 6.283 / 60
        dx! = 16 * SIN(a!) ^ 3
        dy! = -(13 * COS(a!) - 5 * COS(2 * a!) - 2 * COS(3 * a!) - COS(4 * a!))
        AddSpark x0!, y0!, dx! * .14, dy! * .14, 0, 56, 0
      NEXT
      flashhue = 0
    CASE 6                    ' Silver that crackles
      flashhue = 8
      FOR n = 1 TO 100
        Direction dx!, dy!
        AddSpark x0!, y0!, dx! * 1.9, dy! * 1.9, 8, 34 + RND * 30, 4
      NEXT
    CASE 7                    ' A palm tree: a few thick leaves
      FOR n = 1 TO 9
        a! = n * .698 + RND * .3
        FOR m = 1 TO 8
          AddSpark x0!, y0!, COS(a!) * (1 + m * .19), SIN(a!) * (1 + m * .19) - .5, h, 50 + m * 3, 2
        NEXT
      NEXT
  END SELECT
  IF PLAY(0) < 12 THEN
    SOUND 90, .4
    FOR n = 1 TO 7: SOUND 45 + RND * 70, .3: NEXT
  END IF
END SUB

' Any direction in space, as it is seen from here. So the middle of a ball is
' full of slow sparks, as it should be.
SUB Direction (dx!, dy!)
  a! = RND * 6.283
  z! = RND * 2 - 1
  r! = SQR(1 - z! * z!)
  dx! = r! * COS(a!): dy! = z!
END SUB

SUB DrawBoat STATIC
  IF was <> boat AND was > 0 THEN
    FOR y = SHORE + 5 TO SHORE + 15: LINE (was, y)-(was + 24, y), back(y): NEXT
  END IF
  was = boat
  y = SHORE + 13
  LINE (boat, y - 2)-(boat + 24, y - 2), 47
  LINE (boat + 2, y - 1)-(boat + 22, y), 46, BF
  LINE (boat + 4, y - 6)-(boat + 9, y - 3), 47, B
  LINE (boat + 5, y - 5)-(boat + 8, y - 4), 41, BF
  LINE (boat + 12, y - 5)-(boat + 13, y - 3), 47, B
  LINE (boat + 21, y - 7)-(boat + 21, y - 3), 46
  PSET (boat + 21, y - 8), 40 + (tick \ 8 AND 1) * 6
END SUB

SUB DrawCity
  ' Houses far away, then nearer and darker ones
  FOR row = 0 TO 1
    x = -5
    DO WHILE x < 320
      w = 13 + RND * 17
      h = 20 + RND * 27 + (1 - row) * (10 + RND * 14)
      IF row = 1 THEN h = h * .72
      c = 36 - row * 2
      LINE (x, SHORE - h)-(x + w, SHORE), c, BF
      LINE (x, SHORE - h)-(x, SHORE), c + 1
      SELECT CASE INT(RND * 5)
        CASE 0: LINE (x + w \ 2, SHORE - h - 9)-(x + w \ 2, SHORE - h), c
        CASE 1: LINE (x + 3, SHORE - h - 4)-(x + w - 3, SHORE - h), c, BF
        CASE 2
          FOR i = 0 TO w \ 2: LINE (x + i, SHORE - h - i \ 2)-(x + w - i, SHORE - h - i \ 2), c: NEXT
      END SELECT
      FOR wy = SHORE - h + 4 TO SHORE - 5 STEP 5
        FOR wx = x + 3 TO x + w - 3 STEP 4
          IF RND < .4 THEN LINE (wx, wy)-(wx + 1, wy + 1), 40 + INT(RND * 4), BF
        NEXT
      NEXT
      x = x + w + 1 + (RND < .2) * -3
    LOOP
  NEXT
  ' Where the sky ends, for the sparks behind the houses
  FOR x = 0 TO 319
    y = 40
    DO WHILE PEEK(y * 320& + x) = back(y): y = y + 1: LOOP
    roof(x) = y
    ' And the lights on the water
    FOR y = SHORE - 40 TO SHORE - 3
      c = PEEK(y * 320& + x)
      IF c >= 40 AND c <= 43 THEN
        i = SHORE + 2 + (SHORE - y) * .7
        IF RND < .5 THEN POKE i * 320& + x, 44 + (c AND 1)
      END IF
    NEXT
  NEXT
  ' A spark is two dots wide, so both have to be above the roofs
  FOR x = 0 TO 318
    IF roof(x + 1) < roof(x) THEN roof(x) = roof(x + 1)
  NEXT
  LINE (0, SHORE)-(319, SHORE), 34
END SUB

' The sky and the water, each line in its own colour, and the stars
SUB DrawNight
  FOR y = 0 TO 199
    IF y <= SHORE THEN back(y) = 1 + y * 21 \ SHORE ELSE back(y) = 23 + (y - SHORE) \ 5
    LINE (0, y)-(319, y), back(y)
  NEXT
  FOR i = 0 TO 60
    y = RND * RND * 100
    stars(i) = y * 320& + INT(RND * 320)
  NEXT
END SUB

' A rocket: kind 0 is a surprise.
SUB Launch (x0, y0, kind)
  what = kind
  IF what = 0 THEN what = 1 + INT(RND * KINDS)
  high! = 28 + RND * 42
  up! = -SQR(2 * GRAVITY! * (y0 - high!)) * 1.02
  AddSpark x0 * 1!, y0 * 1!, (160 - x0) * .003 + RND - .5, up!, 9, 400, 10 + what
  IF PLAY(0) < 6 THEN
    FOR i = 1 TO 6: SOUND 280 + i * i * 22, .22: NEXT
  END IF
END SUB

' A burst lights up the sky and the water for a moment.
SUB LightSky STATIC
  IF flash! < .02 AND dark = 1 THEN EXIT SUB
  dark = (flash! < .02) * -1
  r! = red(flashhue) * flash! * .2: g! = green(flashhue) * flash! * .2: b! = blue(flashhue) * flash! * .2
  FOR i = 1 TO 33
    IF i < 23 THEN
      p! = i / 22
      Dye i, 1 + 13 * p! * p! + r!, 1 + 5 * p! * p! + g!, 7 + 11 * p! + b!
    ELSE
      p! = (33 - i) / 11
      Dye i, 1 + 5 * p! + r! * p!, 2 + 3 * p! + g! * p!, 7 + 7 * p! + b! * p!
    END IF
  NEXT
  flash! = flash! * .86
END SUB

SUB MoveSparks
  FOR i = 1 TO SPARKS
    IF life(i) > 0 THEN
      ' The oldest dot goes, and the others get older
      p& = spot(i, TAIL)
      IF p& > 0 THEN n = back(p& \ 320): POKE p&, n: POKE p& + 1, n
      IF glint(i) > 0 THEN POKE glint(i), back(glint(i) \ 320): glint(i) = 0
      spot(i, 3) = spot(i, 2): spot(i, 2) = spot(i, 1): spot(i, 1) = spot(i, 0)

      IF job(i) < 10 THEN
        vx!(i) = vx!(i) * AIR!: vy!(i) = vy!(i) * AIR! + GRAVITY!
      ELSE
        vy!(i) = vy!(i) + GRAVITY!
        IF RND < .7 THEN AddSpark x!(i), y!(i), (RND - .5) * .4, RND * .5, 1, 10 + RND * 8, 0
        IF vy!(i) > -.25 THEN life(i) = 1: Burst x!(i), y!(i), job(i) - 10
      END IF
      x!(i) = x!(i) + vx!(i): y!(i) = y!(i) + vy!(i)
      life(i) = life(i) - 1
      IF job(i) = 3 AND life(i) = 1 THEN
        FOR n = 1 TO 11
          a! = n * .5712
          AddSpark x!(i), y!(i), COS(a!) * 1.2, SIN(a!) * 1.2, (hue(i) + 3) MOD 9, 30, 0
        NEXT
      END IF

      ' Bright at first, then darker and darker
      s = life(i) * 13 \ span(i)
      IF s > 11 THEN s = 11
      IF job(i) = 2 AND RND < .3 THEN s = s \ 2
      IF job(i) = 4 AND life(i) < 22 THEN
        IF RND < .2 THEN s = 11 ELSE s = 1
      END IF
      c = 64 + hue(i) * 12
      x = x!(i): y = y!(i)
      spot(i, 0) = 0
      IF x >= 0 AND x < 319 AND y >= 0 THEN
        IF y < roof(x) THEN
          p& = y * 320& + x
          spot(i, 0) = p&
          POKE p&, c + s: POKE p& + 1, c + s
        END IF
        IF y < SHORE THEN                  ' The water shows it, too
          p& = SHORE + 2 + (SHORE - y) \ 4
          IF p& < 184 OR notice# = 0 THEN
            p& = p& * 320 + x + INT(RND * 3) - 1
            glint(i) = p&
            POKE p&, c + s \ 2
          END IF
        END IF
      END IF
      p& = spot(i, 1): IF p& > 0 THEN n = c + s * 3 \ 4: POKE p&, n: POKE p& + 1, n
      p& = spot(i, 2): IF p& > 0 THEN n = c + s \ 2: POKE p&, n: POKE p& + 1, n
      p& = spot(i, 3): IF p& > 0 THEN POKE p&, c + s \ 4: POKE p& + 1, back(p& \ 320)
      IF life(i) = 0 THEN Rub i
    END IF
  NEXT
END SUB

' Takes a spark off the screen.
SUB Rub (i)
  FOR n = 0 TO TAIL
    p& = spot(i, n)
    IF p& > 0 THEN POKE p&, back(p& \ 320): POKE p& + 1, back(p& \ 320): spot(i, n) = 0
  NEXT
  IF glint(i) > 0 THEN POKE glint(i), back(glint(i) \ 320): glint(i) = 0
  life(i) = 0
END SUB

' 1 to 33 sky and water, 34 to 39 houses, 40 to 45 windows and their light on
' the water, 46 and 47 the boat, 64 to 183 ten colours of sparks with 12 shades each
SUB SetColors
  RESTORE
  FOR h = 0 TO 9
    READ red(h), green(h), blue(h)
    FOR s = 0 TO 11
      p! = (s + 2) / 10: w! = 0
      IF p! > 1 THEN w! = (p! - 1) * 2.4: p! = 1
      r! = 2 + (red(h) - 2) * p! + (63 - red(h)) * w!
      g! = 3 + (green(h) - 3) * p! + (63 - green(h)) * w!
      b! = 12 + (blue(h) - 12) * p! + (63 - blue(h)) * w!
      Dye 64 + h * 12 + s, r!, g!, b!
    NEXT
  NEXT
  FOR i = 34 TO 39: Dye i, (i - 34) * 2, (i - 34) * 2, 3 + (i - 34) * 3: NEXT
  Dye 40, 60, 46, 14: Dye 41, 63, 54, 26: Dye 42, 50, 34, 8: Dye 43, 40, 46, 52
  Dye 44, 34, 24, 8: Dye 45, 26, 20, 14
  Dye 46, 30, 14, 12: Dye 47, 46, 36, 28
  Dye 254, 30, 32, 44: Dye 255, 54, 56, 63
END SUB

DATA 63,10,20, 63,44,8, 16,63,20, 14,40,63, 50,16,63, 63,24,50
DATA 63,63,16, 10,60,54, 54,56,60, 60,40,20

SUB Dye (n, r!, g!, b!)
  r& = r!: g& = g!: b& = b!
  PALETTE n, b& * 65536 + g& * 256 + r&
END SUB

SUB Tell
  LINE (0, 184)-(319, 199), 0, BF
  COLOR 255
  names$ = "any    ball   ring   willow stars  heart  cracklepalm   "
  LOCATE 24, 2: PRINT "Space: launch      Up, Down: "; MID$(names$, choice * 7 + 1, 7);
  COLOR 254
  LOCATE 25, 2: PRINT "Enter: finale      Left, Right: boat";
END SUB

' Some stars shine and others don't, by turns. Windows go on and off.
SUB Twinkle
  FOR i = 0 TO 60
    p& = stars(i)
    c = PEEK(p&)
    IF c = back(p& \ 320) OR c >= 254 THEN
      IF (tick + i * 7) MOD 50 < 40 THEN POKE p&, 254 - (i MOD 5 = 0) ELSE POKE p&, back(p& \ 320)
    END IF
  NEXT
  x = RND * 319: y = 90 + RND * 55
  c = PEEK(y * 320& + x)
  IF c >= 40 AND c <= 42 AND RND < .3 AND x > 0 THEN
    IF PEEK(y * 320& + x - 1) = c AND PEEK(y * 320& - 320 + x) = c THEN LINE (x - 1, y - 1)-(x, y), 40 + INT(RND * 3), BF
  END IF
END SUB
