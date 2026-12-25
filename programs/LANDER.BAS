' Title: Lander
' Kind: Arcade
' About: Set your ship down gently on five moons before the fuel is gone.
' Keys: Up or Space fires the engine, Left and Right push sideways, P pauses. Esc leaves.
' Touch: Hold a finger above the ship to fire the engine, and beside it to push that way.
DEFINT A-Z

' Things to try: more gravity, a stronger engine, a bigger tank, or legs that stand a harder landing.
CONST GRAVITY = .022                ' All of these are in dots for each picture, 30 pictures a second
CONST ENGINE = .065
CONST SIDEJETS = .04
CONST SAFEDOWN = .95                ' Land no faster than this,
CONST SAFESIDE = .6                 ' and drift no faster than this
CONST FULLTANK = 900
CONST FIRSTSHIPS = 3
CONST MOONS = 5

CONST SPARKS = 90, SKYTOP = 30, SHIPW = 27, SHIPH = 20
CONST LEFTKEY = 1075, RIGHTKEY = 1077, UPKEY = 1072, ENTER = 13, ESC = 27, SPACEBAR = 32, TAP = 2000

DIM SHARED ground(640)              ' How far down the ground is, for each column of dots
DIM SHARED padLeft(2), padRight(2)  ' 1 is the wide landing pad, 2 is the narrow one
DIM SHARED shipPic(180), shipMask(180), under(400)
DIM SHARED x!, y!, dx!, dy!, wind!, fuel, moon, moon$, ships, score&, best&
DIM SHARED burning, pushing, pushTime, touching, boxX, boxY

RANDOMIZE TIMER
PLAY "MB"                           ' Let sounds play while the game goes on
SCREEN 9, , 1, 0                    ' Draw on page 1. PCOPY shows it when it's ready
PEN ON
LoadBest
MakeShip
DO
  TitleScreen answer
  IF answer = ESC THEN EXIT DO
  DO
    PlayGame answer
  LOOP UNTIL answer = ESC
LOOP
SCREEN 0: WIDTH 80
PRINT "Thanks for playing Lander. Your best score was"; best&

' The ship. A dot is nothing, and 1 to f are the colours of COLOR 1 to 15.
ShipPicture:
DATA "..........fffffff.........."
DATA "........fff77777fff........"
DATA ".......ff777777777f8......."
DATA "......ff77bbb7bbb7788......"
DATA "......f777b3b7b3b7778......"
DATA "......f777bbb7bbb7778......"
DATA "......ff7777777777788......"
DATA ".......f777777777778......."
DATA "......666666666666666......"
DATA "....eeeeeeeeeeeeeeeeeee...."
DATA "....e66e666e666e666e66e...."
DATA "....e66e666e666e666e66e...."
DATA "....eeeeeeeeeeeeeeeeeee...."
DATA "...77..6666666666666..77..."
DATA "...7.7.....77777.....7.7..."
DATA "..7...7....77777....7...7.."
DATA "..7....7..7777777..7....7.."
DATA ".7......7.........7......7."
DATA ".7.......................7."
DATA "7777...................7777"

' For each moon: its name, how rough it is, the widths of its two pads, its wind, and its colours
' (dark, middle and light, as numbers for PALETTE from 0 to 63).
MoonList:
DATA "the Moon", 14, 110, 60, 0, 56, 7, 63
DATA "Europa", 22, 96, 52, .5, 1, 11, 59
DATA "Titan", 30, 84, 46, .9, 4, 38, 54
DATA "Io", 38, 72, 42, 1.3, 20, 52, 62
DATA "Triton", 46, 64, 38, 1.7, 5, 41, 61

' Writes in big letters, made of the small ones: it prints them and looks which dots are lit.
' With size 1 it writes small letters without a black box around them.
SUB BigText (text$, atX, atY, size, colour)
  LOCATE 1, 1: COLOR 15: PRINT text$;
  FOR row = 0 TO 13
    FOR column = 0 TO LEN(text$) * 8 - 1
      IF POINT(column, row) = 15 THEN
        LINE (atX + column * size, atY + row * (size - size \ 3))-STEP(size - 1, size - size \ 3 - 1), colour, BF
      END IF
    NEXT
  NEXT
  LINE (0, 0)-(LEN(text$) * 8, 13), 0, BF
END SUB

SUB Center (row, text$)
  LOCATE row, 41 - LEN(text$) \ 2
  PRINT text$;
END SUB

' The ship bursts into sparks. Each one keeps the dots that it covers, and puts them back.
SUB Crash
  DIM sparkX!(SPARKS), sparkY!(SPARKS), sparkDX!(SPARKS), sparkDY!(SPARKS)
  DIM spotX(SPARKS), spotY(SPARKS), behind(SPARKS, 1)
  FOR i = 1 TO SPARKS
    way! = RND * 6.28: fast! = RND * 5
    sparkX!(i) = x! + 13: sparkY!(i) = y! + 10
    sparkDX!(i) = fast! * COS(way!) + dx!: sparkDY!(i) = fast! * SIN(way!) * .7 - 1
  NEXT
  FOR t = 1 TO 50
    IF t < 5 THEN PALETTE 0, 32 ELSE PALETTE 0, 0   ' The sky turns red for a moment
    FOR i = 1 TO SPARKS
      sparkX!(i) = sparkX!(i) + sparkDX!(i)
      sparkY!(i) = sparkY!(i) + sparkDY!(i)
      sparkDY!(i) = sparkDY!(i) + .12
      spotX(i) = 0
      IF t < 50 AND ABS(sparkX!(i) - 320) < 318 AND sparkY!(i) > SKYTOP THEN
        IF sparkY!(i) < ground(sparkX!(i)) THEN
          spotX(i) = sparkX!(i): spotY(i) = sparkY!(i)
          behind(i, 0) = POINT(spotX(i), spotY(i)): behind(i, 1) = POINT(spotX(i) + 1, spotY(i))
          LINE (spotX(i), spotY(i))-STEP(1, 0), VAL(MID$("151412", (i MOD 3) * 2 + 1, 2))
        END IF
      END IF
    NEXT
    PCOPY 1, 0
    FOR i = SPARKS TO 1 STEP -1
      IF spotX(i) THEN PSET (spotX(i), spotY(i)), behind(i, 0): PSET (spotX(i) + 1, spotY(i)), behind(i, 1)
    NEXT
    IF t < 25 THEN SOUND 40 + INT(RND * 120), .7
    Pace .033
  NEXT
END SUB

' Draws a part of the ground: light on top, then darker.
SUB DrawGround (from, upTo)
  IF from < 0 THEN from = 0
  IF upTo > 639 THEN upTo = 639
  FOR column = from TO upTo
    h = ground(column)
    LINE (column, h)-(column, h + 2), 2
    LINE (column, h + 3)-(column, h + 16 + (column * 7) MOD 5), 5
    LINE (column, h + 17 + (column * 7) MOD 5)-(column, 349), 1
  NEXT
  FOR pad = 1 TO 2
    h = ground(padLeft(pad))
    LINE (padLeft(pad), h)-(padRight(pad), h + 3), 10, BF
    LINE (padLeft(pad), h + 1)-(padRight(pad), h + 3), 0, , &HF0F0
  NEXT
END SUB

SUB DrawNumbers
  COLOR 7
  LOCATE 1, 2: PRINT "Fuel"; : LOCATE 1, 27: PRINT "Down"; : LOCATE 1, 38: PRINT "Drift";
  LOCATE 1, 50: PRINT "Height"; : LOCATE 1, 64: PRINT "Wind";
  LINE (46, 2)-(196, 11), 7, B
  colour = 10: IF fuel < 300 THEN colour = 14
  IF fuel < 120 THEN colour = 12
  full = 148& * fuel \ FULLTANK
  LINE (47, 3)-(47 + full, 10), colour, BF
  IF full < 148 THEN LINE (48 + full, 3)-(195, 10), 0, BF
  IF dy! > SAFEDOWN THEN COLOR 12 ELSE COLOR 10
  LOCATE 1, 32: PRINT USING "###"; dy! * 20;
  IF ABS(dx!) > SAFESIDE THEN COLOR 12 ELSE COLOR 10
  LOCATE 1, 44: PRINT USING "###"; ABS(dx!) * 20;
  COLOR 15
  high = ground(x! + 13) - y! - SHIPH: IF high < 0 THEN high = 0
  LOCATE 1, 57: PRINT USING "###"; high;
  arrow$ = "none  "
  IF wind! > 0 THEN arrow$ = STRING$(1 + INT(wind! * 2), 26) + "    "
  IF wind! < 0 THEN arrow$ = STRING$(1 + INT(-wind! * 2), 27) + "    "
  LOCATE 1, 69: PRINT LEFT$(arrow$, 6);
  COLOR 11
  LOCATE 2, 2: PRINT "Moon"; moon; "of"; MOONS;
  LOCATE 2, 27: PRINT "Ships"; ships;
  LOCATE 2, 50: PRINT "Score"; score&;
  LOCATE 2, 64: PRINT "Best"; best&;
END SUB

' Puts the ship on page 1, with its flames, after saving what is behind it.
SUB DrawShip
  boxX = x! - 6: boxY = y!
  IF boxX < 0 THEN boxX = 0
  IF boxX > 600 THEN boxX = 600
  IF boxY > 312 THEN boxY = 312
  GET (boxX, boxY)-(boxX + 39, boxY + 36), under
  PUT (x!, y!), shipMask, AND
  PUT (x!, y!), shipPic, OR
  IF burning > 0 AND fuel > 0 THEN
    flame = 4 + INT(RND * 12)
    LINE (x! + 10, y! + 17)-(x! + 13, y! + 17 + flame), 14
    LINE -(x! + 16, y! + 17), 14
    LINE (x! + 11, y! + 17)-(x! + 15, y! + 17 + flame \ 2), 12, BF
  END IF
  IF pushTime > 0 AND fuel > 0 THEN
    flame = 2 + INT(RND * 4)
    side = x! + 22: IF pushing > 0 THEN side = x! + 4: flame = -flame
    LINE (side, y! + 10)-(side + flame, y! + 11), 15, BF
  END IF
END SUB

' Shows how the game went, and waits for Enter or Esc.
SUB GameOver (won, answer)
  IF score& > best& THEN best& = score&: SaveBest: record = -1
  DrawNumbers
  LINE (180, 112)-(459, 237), 0, BF
  LINE (180, 112)-(459, 237), 15, B
  LINE (183, 114)-(456, 235), 11, B
  IF won THEN
    PLAY "MB T160 O3 L8 C E G > C < G > L4 C"
    COLOR 10: Center 10, "ALL" + STR$(MOONS) + " MOONS ARE YOURS!"
  ELSE
    PLAY "MB T120 O2 L8 E D C < L4 G"
    COLOR 12: Center 10, "NO SHIPS LEFT"
  END IF
  COLOR 15: Center 12, "Score" + STR$(score&)
  IF record THEN COLOR 14: Center 13, "Your best yet"
  COLOR 11: Center 15, "Enter  again     Esc  leave"
  PCOPY 1, 0
  FOR i = 1 TO 12: Pace .05: NEXT
  DO WHILE ReadKey: LOOP            ' Forget the keys from before
  DO: answer = ReadKey: LOOP UNTIL answer = ENTER OR answer = ESC OR answer = TAP
  IF answer = TAP AND ABS(PEN(6) - 15) < 2 AND PEN(7) > 42 THEN answer = ESC           ' On "Esc  leave"
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "LANDER.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "LANDER.DAT" FOR INPUT AS #1
  IF NOT EOF(1) THEN INPUT #1, best&
  CLOSE #1
END SUB

' Makes the ship's sprite and its mask, which keeps a place free for it.
SUB MakeShip
  RESTORE ShipPicture
  FOR row = 0 TO SHIPH - 1
    READ part$
    FOR column = 0 TO SHIPW - 1
      dot$ = MID$(part$, column + 1, 1)
      IF dot$ = "." THEN PSET (column + 40, row), 15 ELSE PSET (column, row), VAL("&H" + dot$)
    NEXT
  NEXT
  GET (0, 0)-(SHIPW - 1, SHIPH - 1), shipPic
  GET (40, 0)-(39 + SHIPW, SHIPH - 1), shipMask
END SUB

' Makes up the ground of a moon and draws the whole picture.
SUB MoonScreen (number)
  RESTORE MoonList
  FOR i = 1 TO number
    READ moon$, rough, wide, narrow, mostWind!, dark, middle, light
  NEXT
  wind! = mostWind!: IF RND < .5 THEN wind! = -wind!
  PALETTE 1, dark: PALETTE 5, middle: PALETTE 2, light

  padLeft(1) = 40 + INT(RND * 180)
  padLeft(2) = 370 + INT(RND * 150)
  IF RND < .5 THEN SWAP padLeft(1), padLeft(2)
  padRight(1) = padLeft(1) + wide: padRight(2) = padLeft(2) + narrow
  h = 270
  FOR column = 0 TO 639
    IF column MOD 16 = 0 THEN       ' Every 16 dots the slope changes
      goal = 230 + INT(RND * 4 * rough) - rough
      IF goal > 325 THEN goal = 325
      slope! = (goal - h) / 24
      height! = h
    END IF
    flat = 0
    FOR pad = 1 TO 2
      IF column > padLeft(pad) AND column <= padRight(pad) THEN flat = -1
    NEXT
    IF flat THEN slope! = 0: height! = h ELSE height! = height! + slope!
    h = height!
    ground(column) = h
  NEXT

  CLS
  FOR i = 1 TO 90
    PSET (INT(RND * 640), SKYTOP + INT(RND * 200)), 7 + INT(RND * 2) * 8
  NEXT
  CIRCLE (540, 74), 26, 3           ' A planet far away
  PAINT (540, 74), 3
  CIRCLE (533, 70), 14, 11, 1.2, 3.4
  CIRCLE (540, 74), 46, 7, 3.3, 6.1, .2
  DrawGround 0, 639
  BigText "x1", (padLeft(1) + padRight(1)) \ 2 - 8, ground(padRight(1)) + 7, 1, 15
  BigText "x3", (padLeft(2) + padRight(2)) \ 2 - 8, ground(padRight(2)) + 7, 1, 14
END SUB

' Moves the ship, and tells whether it has touched the ground.
SUB MoveShip (touched)
  dy! = dy! + GRAVITY
  dx! = dx! + (wind! - dx!) * .004
  IF burning > 0 AND fuel > 0 THEN
    dy! = dy! - ENGINE
    fuel = fuel - 2
    IF PLAY(0) < 1 THEN SOUND 45 + INT(RND * 25), .6
  END IF
  IF pushTime > 0 AND fuel > 0 THEN
    dx! = dx! + SIDEJETS * pushing
    fuel = fuel - 1
    IF PLAY(0) < 1 THEN SOUND 2500 + INT(RND * 500), .1
  END IF
  IF burning > 0 THEN burning = burning - 1
  IF pushTime > 0 THEN pushTime = pushTime - 1
  IF fuel < 0 THEN fuel = 0
  x! = x! + dx!: y! = y! + dy!
  IF x! < 0 THEN x! = 0: dx! = 0
  IF x! > 639 - SHIPW THEN x! = 639 - SHIPW: dx! = 0
  IF y! < SKYTOP THEN y! = SKYTOP: dy! = 0
  touched = 0
  FOR column = 0 TO SHIPW - 1 STEP 2
    IF y! + SHIPH > ground(x! + column) THEN touched = -1
  NEXT
END SUB

' Waits until this many seconds have gone by since the last time it was called.
SUB Pace (seconds!)
  STATIC last#
  DO: LOOP WHILE TIMER >= last# AND TIMER < last# + seconds!
  last# = TIMER
END SUB

SUB PlayGame (answer)
  score& = 0: ships = FIRSTSHIPS
  moon = 1
  DO
    MoonScreen moon
    DO
      PlayMoon landed, answer
      IF answer = ESC THEN
        IF score& > best& THEN best& = score&: SaveBest
        EXIT SUB
      END IF
      IF landed = 0 THEN ships = ships - 1
    LOOP UNTIL landed OR ships = 0
    moon = moon + 1
  LOOP UNTIL ships = 0 OR moon > MOONS
  won = ships > 0
  moon = moon - 1
  GameOver won, answer
END SUB

' One try to land. Landed is the pad it stands on, or 0 after a crash.
SUB PlayMoon (landed, answer)
  answer = 0: landed = 0
  x! = 300: y! = SKYTOP + 4: dx! = 0: dy! = 0
  burning = 0: pushTime = 0: touching = 0
  fuel = FULLTANK
  LINE (160, 100)-(479, 150), 0, BF
  COLOR 15: Center 8, "Land on " + moon$
  COLOR 7: Center 10, "Green numbers mean slow enough"
  DrawNumbers
  DrawShip
  PCOPY 1, 0
  FOR i = 1 TO 34
    Pace .05
    ReadKeys pressed
    IF pressed = ESC THEN answer = ESC: EXIT SUB
  NEXT
  LINE (160, 100)-(479, 150), 0, BF
  DO
    ReadKeys pressed
    IF pressed = ESC THEN answer = ESC: EXIT SUB
    IF pressed = 80 OR pressed = 112 THEN           ' The letter P
      COLOR 15: Center 8, "Paused": PCOPY 1, 0
      DO: LOOP UNTIL ReadKey
      Center 8, "      ": burning = 0: pushTime = 0
    END IF
    PUT (boxX, boxY), under, PSET   ' Take the ship away, which also puts back what was behind it
    downSpeed! = dy!: sideSpeed! = dx!
    MoveShip touched
    DrawShip
    DrawNumbers
    PCOPY 1, 0
    Pace .033
  LOOP UNTIL touched

  FOR pad = 1 TO 2
    IF x! + 1 >= padLeft(pad) AND x! + SHIPW - 2 <= padRight(pad) THEN landed = pad
  NEXT
  why$ = "The ship must stand on a pad with both feet"
  IF landed > 0 AND downSpeed! > SAFEDOWN THEN landed = 0: why$ = "Too fast"
  IF landed > 0 AND ABS(sideSpeed!) > SAFESIDE THEN landed = 0: why$ = "Too much drift"
  PUT (boxX, boxY), under, PSET
  IF landed THEN
    burning = 0: pushTime = 0: dx! = 0: dy! = 0
    y! = ground(padRight(landed)) - SHIPH
    DrawShip
    prize = (100 + 25 * (moon - 1)) * (landed * 2 - 1)
    score& = score& + prize + fuel \ 3
    PLAY "MB T200 O3 L16 C E G > C E L8 G"
    COLOR 10: Center 8, "A SOFT LANDING"
    COLOR 15: Center 10, "Pad" + STR$(prize) + "    Fuel" + STR$(fuel \ 3)
    DrawNumbers
  ELSE
    dy! = 0: dx! = dx! / 3
    Crash
    COLOR 12: Center 8, "THE SHIP IS LOST"
    COLOR 15: Center 10, why$
  END IF
  PCOPY 1, 0
  FOR i = 1 TO 50: Pace .05: NEXT
  LINE (130, 98)-(509, 140), 0, BF
END SUB

' The number of the key that was pressed: 0 for none, and 1000 more for arrows and the like. A finger or the
' mouse arrives as the touch of a light pen, and gives TAP.
FUNCTION ReadKey
  k$ = INKEY$
  IF LEN(k$) = 1 THEN ReadKey = ASC(k$)
  IF LEN(k$) = 2 THEN ReadKey = 1000 + ASC(RIGHT$(k$, 1))
  IF LEN(k$) = 0 THEN IF PEN(0) THEN ReadKey = TAP
END FUNCTION

' A jet burns for as long as its key is down. Port 96 of the keyboard gives a key's number, plus 128
' when it comes up: 75 is Left, 77 Right, 72 Up and 57 Space. Buttons on a screen give nothing there,
' so then each touch is a short push. A finger on the picture draws the ship toward it.
SUB ReadKeys (pressed)
  code = INP(96)
  IF code = 75 + 128 AND pushing = -1 THEN pushTime = 0
  IF code = 77 + 128 AND pushing = 1 THEN pushTime = 0
  IF code = 72 + 128 OR code = 57 + 128 THEN burning = 0
  pressed = 0
  DO
    k = ReadKey
    SELECT CASE k
      CASE LEFTKEY, RIGHTKEY
        pushing = 1: IF k = LEFTKEY THEN pushing = -1
        pushTime = 8: IF code THEN pushTime = 2000
      CASE UPKEY, SPACEBAR
        burning = 10: IF code THEN burning = 2000
      CASE TAP: touching = -1
      CASE IS > 0: pressed = k
    END SELECT
  LOOP WHILE k
  IF touching THEN
    IF PEN(5) < y! THEN burning = 3
    aside = PEN(4) - x! - 13
    IF ABS(aside) > 30 THEN pushing = SGN(aside): pushTime = 3
    touching = PEN(3)
  END IF
END SUB

SUB SaveBest
  OPEN "LANDER.DAT" FOR OUTPUT AS #1
  PRINT #1, best&
  CLOSE #1
END SUB

SUB TitleScreen (answer)
  MoonScreen 1
  BigText "LANDER", 176, 40, 6, 15
  COLOR 7
  Center 11, "Five moons, two pads on each. The narrow one is worth more."
  Center 13, CHR$(24) + " or Space  engine      " + CHR$(27) + " " + CHR$(26) + "  push sideways"
  COLOR 11: Center 15, "Enter starts.  Esc leaves."
  IF best& > 0 THEN COLOR 14: Center 2, "Best score" + STR$(best&)
  x! = 70: y! = 60: fuel = 100: burning = 1: pushTime = 0
  DrawShip
  DO WHILE ReadKey: LOOP
  DO
    PUT (boxX, boxY), under, PSET
    t! = t! + .05                   ' The ship floats up and down
    y! = 60 + 14 * SIN(t!)
    x! = 70 + 40 * SIN(t! * .4)
    DrawShip
    PCOPY 1, 0
    Pace .033
    answer = ReadKey
  LOOP UNTIL answer = ENTER OR answer = SPACEBAR OR answer = ESC OR answer = TAP
END SUB
