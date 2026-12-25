' Title: Stars
' Kind: Graphics
' About: Fly among the stars, past planets, and jump to another sky.
' Keys: Arrows steer. Enter changes speed. Space jumps to another sky. Esc ends.
' Touch: Tap or hold where you want to go. Space jumps to another sky, and Enter changes the speed. Buttons: space, enter
'
' How it works: the stars are in a box around you. You never move: the stars
' come at you and turn around you. One that leaves the box on one side comes
' back on the other, so there are always enough of them.
DEFINT A-Z

' Things to try:
CONST STARS = 600             ' Stars in the box
CONST FARSTARS = 420          ' Stars of the Milky Way, too far away to reach
CONST BOX = 1000              ' Half the size of the box
CONST AHEAD = 700             ' How far in front of you the middle of the box is
CONST TOPSPEED = 9
CONST ZOOM = 330              ' How much you see: 200 is a wide view, 800 a narrow one

DIM SHARED x!(STARS + FARSTARS), y!(STARS + FARSTARS), z!(STARS + FARSTARS)       ' Right, down and ahead of you
DIM SHARED oldx(STARS + FARSTARS), oldy(STARS + FARSTARS)            ' Where on the screen it was
DIM SHARED m!(2, 2)                        ' How everything turns in this picture
DIM SHARED px!, py!, pz!, psize!, rings    ' The planet
DIM SHARED speed, turn!, climb!, notice#

RANDOMIZE TIMER
SCREEN 9, , 1, 0              ' Draw on page 1 while page 0 is shown
PEN ON
SetColors
speed = 4
NewSky
px! = 260: py! = -120: pz! = 3000: psize! = 120: rings = 1
notice# = TIMER + 9
now# = TIMER

DO
  before# = now#
  now# = TIMER
  took! = now# - before#      ' So the speed is the same on any computer
  IF took! > .1 OR took! < 0 THEN took! = .1

  k$ = INKEY$
  SELECT CASE k$
    CASE CHR$(0) + "K": turn! = turn! - .35
    CASE CHR$(0) + "M": turn! = turn! + .35
    CASE CHR$(0) + "H": climb! = climb! - .3
    CASE CHR$(0) + "P": climb! = climb! + .3
    CASE CHR$(13): speed = speed MOD TOPSPEED + 1
    CASE " "
      IF jump! = 0 THEN jump! = .01: SOUND 100, 0
  END SELECT
  IF PEN(0) OR PEN(3) THEN    ' Turn just as far as it takes to where a finger is
    turn! = ATN((PEN(4) - 320) / ZOOM) * .9
    climb! = ATN((PEN(5) - 175) / ZOOM / .73) * .9
  END IF
  IF k$ <> "" AND k$ <> " " AND notice# < now# + 3 THEN notice# = now# + 3
  IF ABS(turn!) > 1 THEN turn! = SGN(turn!)
  IF ABS(climb!) > .8 THEN climb! = .8 * SGN(climb!)
  turn! = turn! * (1 - took! * .9)         ' Let go and she flies straight again
  climb! = climb! * (1 - took! * .9)
  IF ABS(turn!) < .01 THEN turn! = 0
  IF ABS(climb!) < .01 THEN climb! = 0

  pace! = speed * 90
  IF jump! > 0 THEN           ' A jump gets faster and faster for two seconds
    jump! = jump! + took!
    pace! = pace! + jump! * jump! * jump! * 700
    IF PLAY(0) < 2 THEN SOUND 80 + jump! * jump! * 400, 1
    IF jump! > 2 THEN jump! = 0: Arrive
  END IF

  CLS
  Turning turn! * took!, climb! * took!, turn! * took! * .6
  DrawFar
  DrawStars pace! * took!
  DrawPlanet pace! * took!
  DrawWords
  PCOPY 1, 0
LOOP UNTIL k$ = CHR$(27)

SCREEN 0: WIDTH 80
PRINT "Welcome back to Earth."

' White light, and then another part of space
SUB Arrive
  LINE (0, 0)-(639, 349), 15, BF
  PCOPY 1, 0
  SOUND 100, 0
  SOUND 1200, 1: SOUND 600, 1: SOUND 300, 1: SOUND 150, 2
  NewSky
  NewPlanet
  pz! = 1100
  t# = TIMER: DO: LOOP WHILE TIMER < t# + .08
END SUB

' A ball from flat discs: each is smaller, brighter and nearer to the light.
SUB Ball (sx!, sy!, r!)
  Disc sx!, sy!, r!, 10
  Disc sx! - r! * .13, sy! - r! * .1, r! * .81, 11
  IF r! > 4 THEN Disc sx! - r! * .27, sy! - r! * .2, r! * .55, 12
  IF r! > 9 THEN Disc sx! - r! * .4, sy! - r! * .3, r! * .22, 13
END SUB

' A round spot. Straight lines around it are quicker than CIRCLE.
SUB Disc (sx!, sy!, r!, c)
  IF r! < 1.5 THEN PSET (sx!, sy!), c: EXIT SUB
  sides = 10 + r! / 3
  IF sides > 30 THEN sides = 30
  PSET (sx! + r!, sy!), c
  FOR i = 1 TO sides
    a! = i * 6.283185 / sides
    LINE -(sx! + r! * COS(a!), sy! + r! * SIN(a!) * .73), c
  NEXT
  ' Fill it from a place that is inside and on the screen
  ix! = sx!: iy! = sy!
  IF ix! < 1 THEN ix! = 1
  IF ix! > 638 THEN ix! = 638
  IF iy! < 1 THEN iy! = 1
  IF iy! > 348 THEN iy! = 348
  dx! = ix! - sx!: dy! = (iy! - sy!) / .73
  IF dx! * dx! + dy! * dy! < r! * r! * .85 THEN PAINT (ix!, iy!), c
END SUB

' The Milky Way only turns. It never comes closer.
SUB DrawFar
  moving = (turn! <> 0 OR climb! <> 0)
  FOR i = STARS + 1 TO STARS + FARSTARS
    IF moving OR oldx(i) = -1 THEN
      a! = x!(i): b! = y!(i): c! = z!(i)
      x!(i) = a! * m!(0, 0) + b! * m!(0, 1) + c! * m!(0, 2)
      y!(i) = a! * m!(1, 0) + b! * m!(1, 1) + c! * m!(1, 2)
      z!(i) = a! * m!(2, 0) + b! * m!(2, 1) + c! * m!(2, 2)
      oldx(i) = -2                         ' Not to be seen
      IF z!(i) > 200 THEN
        oldx(i) = 320 + x!(i) * ZOOM / z!(i)
        oldy(i) = 175 + y!(i) * ZOOM * .73 / z!(i)
      END IF
    END IF
    IF oldx(i) >= 0 THEN PSET (oldx(i), oldy(i)), 14 - (i AND 1) * 13
  NEXT
END SUB

SUB DrawPlanet (distance!)
  a! = px!: b! = py!: c! = pz!
  px! = a! * m!(0, 0) + b! * m!(0, 1) + c! * m!(0, 2)
  py! = a! * m!(1, 0) + b! * m!(1, 1) + c! * m!(1, 2)
  pz! = a! * m!(2, 0) + b! * m!(2, 1) + c! * m!(2, 2) - distance!
  IF pz! < -400 OR ABS(px!) + ABS(py!) > 4000 THEN NewPlanet
  IF pz! < 150 THEN EXIT SUB
  sx! = 320 + px! * ZOOM / pz!
  sy! = 175 + py! * ZOOM * .73 / pz!
  r! = psize! * ZOOM / pz!
  IF ABS(sx! - 320) > 320 + r! * 2.4 OR ABS(sy! - 175) > 175 + r! THEN EXIT SUB
  IF rings THEN Ring sx!, sy!, r!, 3.1416
  Ball sx!, sy!, r!
  IF rings THEN Ring sx!, sy!, r!, 0
END SUB

SUB DrawStars (distance!)
  moving = (turn! <> 0 OR climb! <> 0)
  FOR i = 1 TO STARS
    IF moving THEN
      a! = x!(i): b! = y!(i): c! = z!(i)
      x!(i) = a! * m!(0, 0) + b! * m!(0, 1) + c! * m!(0, 2)
      y!(i) = a! * m!(1, 0) + b! * m!(1, 1) + c! * m!(1, 2)
      c! = a! * m!(2, 0) + b! * m!(2, 1) + c! * m!(2, 2) - distance!
      IF ABS(x!(i)) > BOX THEN x!(i) = x!(i) - 2 * BOX * SGN(x!(i)): oldx(i) = -1
      IF ABS(y!(i)) > BOX THEN y!(i) = y!(i) - 2 * BOX * SGN(y!(i)): oldx(i) = -1
    ELSE
      c! = z!(i) - distance!
    END IF
    IF c! < AHEAD - BOX THEN c! = c! + 2 * BOX: oldx(i) = -1
    IF c! > AHEAD + BOX THEN c! = c! - 2 * BOX: oldx(i) = -1
    z!(i) = c!
    IF c! < 12 THEN
      oldx(i) = -1
    ELSE
      a! = 320 + x!(i) * ZOOM / c!
      b! = 175 + y!(i) * ZOOM * .73 / c!
      IF a! < 0 OR a! > 639 OR b! < 0 OR b! > 349 THEN
        ' It may still have left a streak on its way out
        IF oldx(i) >= 0 AND ABS(a!) < 9000 AND ABS(b!) < 9000 THEN LINE (oldx(i), oldy(i))-(a!, b!), 2
        oldx(i) = -1
      ELSE
        sx = a!: sy = b!
        ' Near ones are bright. Colours 1 to 9 are three kinds of star.
        c = 1 + (i AND 1) * 3
        IF i MOD 7 = 0 THEN c = 7
        IF c! < 1200 THEN c = c + 1
        IF c! < 650 THEN c = c + 1
        IF oldx(i) < 0 THEN
          PSET (sx, sy), c
        ELSEIF ABS(sx - oldx(i)) + ABS(sy - oldy(i)) > 3 THEN
          LINE (oldx(i), oldy(i))-(sx, sy), c
          IF c! < 330 THEN LINE (oldx(i) + 1, oldy(i))-(sx + 1, sy), c
        ELSEIF c! < 450 THEN
          LINE (sx, sy)-(sx + 1, sy + 1), c, BF
        ELSE
          PSET (sx, sy), c
        END IF
        oldx(i) = sx: oldy(i) = sy
      END IF
    END IF
  NEXT
END SUB

SUB DrawWords
  IF notice# = 0 THEN EXIT SUB
  IF TIMER > notice# THEN notice# = 0
  COLOR 15
  LOCATE 24, 18: PRINT "Arrows: steer                        Enter: speed";
  LOCATE 25, 18: PRINT "Space: jump to another sky           Esc: go home";
  LOCATE 1, 35: PRINT "SPEED ";
  COLOR 9: PRINT STRING$(speed, 254);
END SUB

' The number of one of the EGA's 64 colours. Red, green and blue go from 0 to 3.
FUNCTION Ega (r, g, b)
  Ega = (r \ 2) * 4 + (g \ 2) * 2 + b \ 2 + (r AND 1) * 32 + (g AND 1) * 16 + (b AND 1) * 8
END FUNCTION

SUB NewPlanet
  side! = RND * 6.28
  px! = COS(side!) * (230 + RND * 250)
  py! = SIN(side!) * (170 + RND * 150)
  pz! = 4000 + RND * 3000
  psize! = 60 + RND * 60
  rings = (RND < .5)
  SELECT CASE INT(RND * 5)
    CASE 0: PALETTE 10, Ega(1, 0, 0): PALETTE 11, Ega(2, 1, 0): PALETTE 12, Ega(3, 2, 1): PALETTE 13, Ega(3, 3, 2)
    CASE 1: PALETTE 10, Ega(0, 0, 1): PALETTE 11, Ega(0, 1, 2): PALETTE 12, Ega(1, 2, 3): PALETTE 13, Ega(2, 3, 3)
    CASE 2: PALETTE 10, Ega(0, 1, 0): PALETTE 11, Ega(0, 2, 1): PALETTE 12, Ega(1, 3, 2): PALETTE 13, Ega(3, 3, 3)
    CASE 3: PALETTE 10, Ega(1, 0, 1): PALETTE 11, Ega(2, 0, 2): PALETTE 12, Ega(3, 1, 2): PALETTE 13, Ega(3, 2, 3)
    CASE 4: PALETTE 10, Ega(1, 0, 0): PALETTE 11, Ega(2, 0, 0): PALETTE 12, Ega(3, 1, 0): PALETTE 13, Ega(3, 2, 1)
  END SELECT
END SUB

' Puts all stars somewhere else, and the Milky Way in a band around the sky.
SUB NewSky
  FOR i = 1 TO STARS
    x!(i) = (RND * 2 - 1) * BOX
    y!(i) = (RND * 2 - 1) * BOX
    z!(i) = (RND * 2 - 1) * BOX + AHEAD
    oldx(i) = -1
  NEXT
  tilt! = RND * 2 - 1
  FOR i = STARS + 1 TO STARS + FARSTARS
    a! = RND * 6.283185
    wide! = (RND - RND) * 260
    x!(i) = 1000 * COS(a!)
    z!(i) = 1000 * SIN(a!)
    y!(i) = wide! + x!(i) * tilt!
    oldx(i) = -1
  NEXT
END SUB

' Half a ring, from an angle on. The other half is behind the planet.
SUB Ring (sx!, sy!, r!, from!)
  IF r! < 3 THEN EXIT SUB
  FOR n = 0 TO 2
    wide! = r! * (1.55 + n * .22)
    IF n = 1 THEN c = 12 ELSE c = 11
    FOR i = 0 TO 12
      a! = from! + i * 3.14159 / 12
      dx! = wide! * COS(a!): dy! = wide! * SIN(a!) * .2
      IF i = 0 THEN
        PSET (sx! + dx!, sy! + dy! - dx! * .22), c
      ELSE
        LINE -(sx! + dx!, sy! + dy! - dx! * .22), c
      END IF
    NEXT
  NEXT
END SUB

SUB SetColors
  PALETTE 1, Ega(1, 1, 1): PALETTE 2, Ega(2, 2, 2): PALETTE 3, Ega(3, 3, 3)
  PALETTE 4, Ega(0, 1, 2): PALETTE 5, Ega(1, 2, 3): PALETTE 6, Ega(2, 3, 3)
  PALETTE 7, Ega(2, 1, 0): PALETTE 8, Ega(3, 2, 0): PALETTE 9, Ega(3, 3, 1)
  PALETTE 10, Ega(1, 0, 0): PALETTE 11, Ega(2, 1, 0): PALETTE 12, Ega(3, 2, 1)
  PALETTE 13, Ega(3, 3, 2): PALETTE 14, Ega(0, 1, 2): PALETTE 15, Ega(3, 3, 3)
END SUB

' A matrix that turns a little to the side, up or down, and over.
SUB Turning (side!, up!, roll!)
  c1! = COS(side!): s1! = SIN(side!)
  c2! = COS(up!): s2! = SIN(up!)
  c3! = COS(roll!): s3! = SIN(roll!)
  m!(0, 0) = c3! * c1! - s3! * s2! * s1!: m!(0, 1) = s3! * c2!: m!(0, 2) = -c3! * s1! - s3! * s2! * c1!
  m!(1, 0) = -s3! * c1! - c3! * s2! * s1!: m!(1, 1) = c3! * c2!: m!(1, 2) = s3! * s1! - c3! * s2! * c1!
  m!(2, 0) = c2! * s1!: m!(2, 1) = s2!: m!(2, 2) = c2! * c1!
END SUB
