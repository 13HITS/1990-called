' Title: Cave
' Kind: Arcade
' About: Fly through a cave that gets narrower and narrower, with one key.
' Keys: Hold Space to rise and let go to sink. P pauses. Esc leaves.
' Touch: Hold a finger anywhere to rise, and let go to sink.
DEFINT A-Z

' Things to try: a shorter cave, a wider way out, more shields, or a heavier plane.
CONST GOAL = 3000                   ' The way out is so many metres away
CONST WIDEST = 205                  ' How high the cave is at the start, in dots,
CONST NARROWEST = 84                ' and at its end
CONST FIRSTSHIELDS = 2
CONST LIFT = .4, WEIGHT = .32       ' How fast the plane rises and sinks

CONST ROCK = 40, AIR = 24           ' Each piece of wall is 40 dots of rock and 24 of air
CONST HIGHEST = 58, LOWEST = 307    ' The cave stays between these lines
CONST PLANEX = 160, PLANEW = 28, PLANEH = 12, PUFFS = 7, ZONE = 600
CONST LEFTCOLUMN = PLANEX \ 8 - 1, RIGHTCOLUMN = (PLANEX + PLANEW) \ 8 + 1
CONST UPKEY = 1072, ENTER = 13, ESC = 27, SPACEBAR = 32, TAP = 2000

DIM SHARED roof(80), bed(80)        ' The cave in columns of 8 dots: where the air begins and ends
DIM SHARED oldRoof(80), oldBed(80)  ' The same as it is on page 1
DIM SHARED roofPic(130, 3), bedPic(130, 3), planePic(100), planeMask(100), gemPic(60)
DIM SHARED middle!, height!, wander!, metres, best, shields, safe, zoneName$
DIM SHARED planeY!, planeDY!, rising, kick, puffY(PUFFS), gemX, gemY

RANDOMIZE TIMER
PLAY "MB"                           ' Let sounds play while the game goes on
SCREEN 9, , 1, 0                    ' Draw on page 1. PCOPY shows it when it's ready
PEN ON
LoadBest
MakePictures
DO
  TitleScreen answer
  IF answer = ESC THEN EXIT DO
  DO
    PlayGame answer
  LOOP UNTIL answer = ESC
LOOP
SCREEN 0: WIDTH 80
PRINT "Thanks for playing Cave. Your longest flight was"; best; "meters."

' The plane. A dot is nothing, and 7 to f are the colours of COLOR 7 to 15.
Plane:
DATA "cc.........................."
DATA "ccc........................."
DATA "cccc......bbbbb............."
DATA "ccccc....bbffbbb............"
DATA ".cccc..ffffffffffffff......."
DATA "..fffffffffffffffffffff....."
DATA ".ffffffffffffffffffffffff..."
DATA "ffffffffffccccccccffffffffe."
DATA ".77777777ccccccccc77777777.."
DATA "...777777777777777777777...."
DATA "......cccccc................"
DATA ".......ccccc................"

' Every 600 metres the cave looks different: a name and six colours from dark to light, as numbers for PALETTE.
Zones:
DATA "The Grotto", 24, 3, 19, 27, 59, 63
DATA "The Deep", 8, 1, 9, 11, 27, 63
DATA "The Amethyst Hall", 40, 5, 13, 45, 61, 63
DATA "The Furnace", 32, 4, 36, 52, 38, 55
DATA "The Green Way Out", 16, 2, 18, 22, 54, 63

' Writes in big letters, made of the small ones: it prints them and looks which dots are lit.
SUB BigText (text$, atX, atY)
  LOCATE 1, 1: COLOR 15: PRINT text$;
  FOR row = 0 TO 13
    FOR column = 0 TO LEN(text$) * 8 - 1
      IF POINT(column, row) = 15 THEN
        colour = 6 - ABS(row - 6) \ 2
        LINE (atX + column * 8, atY + row * 5)-STEP(7, 4), colour, BF
      END IF
    NEXT
  NEXT
  LINE (0, 0)-(LEN(text$) * 8, 13), 0, BF
END SUB

SUB Center (row, text$)
  LOCATE row, 41 - LEN(text$) \ 2
  PRINT text$;
END SUB

' Fills the cave with rock and starts with a straight piece.
SUB ClearCave (high)
  CLS
  LINE (0, 16)-(639, 349), 1, BF
  middle! = 184: height! = high: wander! = 0
  FOR i = 0 TO 79
    roof(i) = middle! - high \ 2 + INT(RND * 5): bed(i) = middle! + high \ 2 + INT(RND * 5)
    oldRoof(i) = -1
    LINE (i * 8, roof(i))-(i * 8 + 7, bed(i)), 0, BF
  NEXT
  gemX = 0
  FOR i = 1 TO PUFFS: puffY(i) = 0: NEXT
END SUB

' The plane falls apart.
SUB Crash
  DIM bitX!(60), bitY!(60), bitDX!(60), bitDY!(60)
  FOR i = 1 TO 60
    way! = RND * 6.28: fast! = 1 + RND * 6
    bitX!(i) = PLANEX + 14: bitY!(i) = planeY! + 6
    bitDX!(i) = fast! * COS(way!): bitDY!(i) = fast! * SIN(way!) * .7
  NEXT
  FOR t = 1 TO 26
    FOR i = 1 TO 60
      IF t > 1 THEN LINE (bitX!(i), bitY!(i))-STEP(2, 1), 0, BF
      IF t = 1 AND i = 1 THEN LINE (PLANEX - 14, planeY! - 1)-STEP(PLANEW + 14, PLANEH), 0, BF
      bitX!(i) = bitX!(i) + bitDX!(i): bitY!(i) = bitY!(i) + bitDY!(i)
      IF bitX!(i) < 8 THEN bitX!(i) = 8
      column = bitX!(i) \ 8         ' Nothing flies into the rock
      IF bitY!(i) < roof(column) + 2 OR bitY!(i) > bed(column) - 3 THEN bitDY!(i) = 0: bitDX!(i) = 0
      IF bitY!(i) < roof(column) + 2 THEN bitY!(i) = roof(column) + 2
      IF bitY!(i) > bed(column) - 3 THEN bitY!(i) = bed(column) - 3
    NEXT
    IF t < 26 THEN
      FOR i = 1 TO 60: LINE (bitX!(i), bitY!(i))-STEP(2, 1), 12 + (i MOD 2) * 2, BF: NEXT
    END IF
    SOUND 40 + INT(RND * 130), .7
    PCOPY 1, 0
    Pace .04
  NEXT
END SUB

' Brings page 1 up to date: only the pieces of wall that have changed, then the gem and the plane.
SUB DrawCave
  FOR i = 0 TO 79
    redo = i >= LEFTCOLUMN AND i <= RIGHTCOLUMN     ' The plane may have covered these
    IF roof(i) <> oldRoof(i) OR redo THEN PUT (i * 8, roof(i) - ROCK), roofPic(0, (metres + i) AND 3), PSET
    IF bed(i) <> oldBed(i) OR redo THEN PUT (i * 8, bed(i) - AIR + 1), bedPic(0, (metres + i) AND 3), PSET
    oldRoof(i) = roof(i): oldBed(i) = bed(i)
  NEXT
  IF gemX THEN PUT (gemX, gemY), gemPic, PSET
  FOR i = 1 TO PUFFS
    IF puffY(i) THEN LINE (PLANEX - i * 8 - 2, puffY(i))-STEP(4 - i \ 2, 3 - i \ 3), 7 + (i > 3), BF
  NEXT
  IF safe MOD 4 < 2 THEN
    PUT (PLANEX, planeY!), planeMask, AND
    PUT (PLANEX, planeY!), planePic, OR
    IF rising THEN LINE (PLANEX - 1, planeY! + 6)-STEP(-4 - INT(RND * 9), 2), 14, BF
  END IF
END SUB

SUB DrawNumbers
  ShowMetres
  COLOR 7: Center 1, "   " + zoneName$ + "   "
  LOCATE 1, 68: PRINT "Best"; best; "m";
  LINE (96, 0)-(210, 13), 0, BF
  FOR i = 1 TO shields
    IF i < 7 THEN PUT (84 + i * 18, 1), gemPic, PSET
  NEXT
END SUB

' Takes everything that moves off page 1.
SUB EraseThings
  LINE (PLANEX - 14, planeY! - 1)-(PLANEX + PLANEW, planeY! + PLANEH), 0, BF
  FOR i = 1 TO PUFFS
    IF puffY(i) THEN LINE (PLANEX - i * 8 - 2, puffY(i))-STEP(4, 3), 0, BF
  NEXT
  IF gemX THEN LINE (gemX, gemY)-STEP(15, 11), 0, BF
END SUB

' Shows how the flight went, and waits for Enter or Esc.
SUB GameOver (won, answer)
  IF metres > best THEN best = metres: SaveBest: record = -1
  DrawNumbers
  LINE (180, 126)-(459, 237), 0, BF
  LINE (180, 126)-(459, 237), 6, B
  LINE (183, 128)-(456, 235), 3, B
  IF won THEN
    PLAY "MB T160 O3 L8 C E G > C < G > L4 C"
    COLOR 14: Center 11, "OUT INTO THE DAYLIGHT!"
    COLOR 15: Center 13, "You flew all" + STR$(GOAL) + " meters"
  ELSE
    PLAY "MB T120 O2 L8 E D C < L4 G"
    COLOR 12: Center 11, "THE CAVE HAS WON"
    COLOR 15: Center 13, "You flew" + STR$(metres) + " of" + STR$(GOAL) + " meters"
  END IF
  IF record AND NOT won THEN COLOR 14: Center 14, "Your longest flight yet"
  COLOR 11: Center 16, "Enter  again     Esc  leave"
  PCOPY 1, 0
  FOR i = 1 TO 12: Pace .05: NEXT
  DO WHILE ReadKey: LOOP            ' Forget the keys from before
  DO: answer = ReadKey: LOOP UNTIL answer = ENTER OR answer = ESC OR answer = TAP
  IF answer = TAP AND ABS(PEN(6) - 16) < 2 AND PEN(7) > 42 THEN answer = ESC           ' On "Esc  leave"
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "CAVE.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "CAVE.DAT" FOR INPUT AS #1
  IF NOT EOF(1) THEN INPUT #1, best
  CLOSE #1
END SUB

' Makes the sprites: four pieces of roof and of ground, the plane and the gem.
SUB MakePictures
  FOR n = 0 TO 3
    FOR y = 0 TO ROCK - 1
      FOR x = 0 TO 7                ' The nearer to the air, the lighter the rock
        shade = 1 + INT((y / ROCK) ^ 2 * 5 + RND * .9)
        IF y > ROCK - 3 THEN shade = 6
        IF y < 9 THEN shade = 1     ' So that nothing is left when the wall moves on
        PSET (x, y), shade
        PSET (x + 20, AIR + ROCK - 1 - y), shade
      NEXT
    NEXT
    GET (0, 0)-(7, ROCK + AIR - 1), roofPic(0, n)
    GET (20, 0)-(27, ROCK + AIR - 1), bedPic(0, n)
  NEXT
  CLS
  RESTORE Plane
  FOR y = 0 TO PLANEH - 1
    READ part$
    FOR x = 0 TO PLANEW - 1
      dot$ = MID$(part$, x + 1, 1)
      IF dot$ = "." THEN PSET (x + 40, y), 15 ELSE PSET (x, y), VAL("&H" + dot$)
    NEXT
  NEXT
  GET (0, 0)-(PLANEW - 1, PLANEH - 1), planePic
  GET (40, 0)-(39 + PLANEW, PLANEH - 1), planeMask
  LINE (107, 0)-(113, 5), 11: LINE -(107, 11), 11: LINE -(101, 5), 11: LINE -(107, 0), 11
  PAINT (107, 5), 9, 11
  LINE (104, 5)-(107, 2), 15
  GET (100, 0)-(115, 11), gemPic
  CLS
END SUB

' The cave comes one metre closer: every column moves to the left, and a new one is made at the right.
SUB MoveCave
  FOR i = 0 TO 78
    roof(i) = roof(i + 1): bed(i) = bed(i + 1)
  NEXT
  metres = metres + 1
  aim! = WIDEST - (WIDEST - NARROWEST) * (metres + 60&) / GOAL
  IF metres > GOAL - 110 THEN aim! = LOWEST - HIGHEST       ' The way out
  height! = height! + (aim! - height!) * .12
  wander! = wander! + (RND - .5) * 2.4
  limit! = 1.5 + 2.3 * metres / GOAL
  IF ABS(wander!) > limit! THEN wander! = limit! * SGN(wander!)
  middle! = middle! + wander!
  half! = height! / 2
  IF middle! - half! < HIGHEST THEN middle! = HIGHEST + half!: wander! = ABS(wander!) * .5
  IF middle! + half! > LOWEST THEN middle! = LOWEST - half!: wander! = -ABS(wander!) * .5
  roof(79) = middle! - half! + INT(RND * 7) - 3
  bed(79) = middle! + half! + INT(RND * 7) - 3
  IF roof(79) < HIGHEST THEN roof(79) = HIGHEST
  IF bed(79) > LOWEST THEN bed(79) = LOWEST

  gemX = gemX - 8
  IF gemX <= 0 THEN
    gemX = 0
    IF metres MOD 150 = 100 THEN gemX = 620: gemY = middle! - 6 + (RND - .5) * height! * .4
  END IF
END SUB

' Space makes the plane rise, and without it the plane sinks.
SUB MovePlane
  IF rising THEN planeDY! = planeDY! - LIFT ELSE planeDY! = planeDY! + WEIGHT
  IF planeDY! > 5 THEN planeDY! = 5
  IF planeDY! < -5 THEN planeDY! = -5
  FOR i = PUFFS TO 2 STEP -1: puffY(i) = puffY(i - 1): NEXT
  puffY(1) = 0: IF rising THEN puffY(1) = planeY! + 6
  planeY! = planeY! + planeDY!
  IF planeY! < HIGHEST - 20 THEN planeY! = HIGHEST - 20
  IF planeY! > LOWEST + 10 THEN planeY! = LOWEST + 10
END SUB

' Waits until this many seconds have gone by since the last time it was called.
SUB Pace (seconds!)
  STATIC last#
  DO: LOOP WHILE TIMER >= last# AND TIMER < last# + seconds!
  last# = TIMER
END SUB

SUB PlayGame (answer)
  answer = 0
  metres = 0: shields = FIRSTSHIELDS: safe = 0
  ClearCave WIDEST
  planeY! = 170: planeDY! = 0: rising = 0: kick = 0
  SetZone
  DrawCave: DrawNumbers
  COLOR 15: Center 8, "Hold Space to rise, let go to sink"
  COLOR 11: Center 10, "Press Space to start"
  PCOPY 1, 0
  DO WHILE ReadKey: LOOP
  DO: answer = ReadKey: LOOP UNTIL answer = SPACEBAR OR answer = ENTER OR answer = UPKEY OR answer = ESC OR answer = TAP
  LINE (160, 96)-(479, 146), 0, BF
  IF answer = ESC THEN EXIT SUB
  kick = 6
  DO
    ReadKeys pressed
    IF pressed = ESC THEN
      answer = ESC
      IF metres > best THEN best = metres: SaveBest
      EXIT SUB
    END IF
    IF pressed = 80 OR pressed = 112 THEN           ' The letter P
      PCOPY 1, 0                    ' Only on the page that you see, so that nothing is left of it
      SCREEN 9, , 0, 0
      COLOR 15: Center 13, " Paused "
      DO: LOOP UNTIL ReadKey
      SCREEN 9, , 1, 0
    END IF
    EraseThings
    MoveCave
    MovePlane
    IF metres MOD ZONE = 0 AND metres < GOAL THEN SetZone: DrawNumbers: PLAY "MB T220 O3 L16 C E G"

    hit = 0
    FOR i = PLANEX \ 8 TO (PLANEX + PLANEW - 6) \ 8
      IF planeY! + 2 < roof(i) OR planeY! + PLANEH - 2 > bed(i) THEN hit = -1
    NEXT
    IF safe THEN safe = safe - 1
    IF hit AND safe = 0 AND shields > 0 THEN        ' A shield breaks, and the plane goes on for a while
      shields = shields - 1: safe = 45
      DrawNumbers
      SOUND 200, 1: SOUND 120, 2
    ELSEIF hit AND safe = 0 THEN
      EXIT DO
    END IF
    IF hit THEN
      column = PLANEX \ 8 + 2
      planeY! = (roof(column) + bed(column)) / 2 - 6
      planeDY! = 0
    END IF
    IF gemX > 0 AND ABS(gemX - PLANEX - 6) < 21 AND ABS(gemY - planeY!) < 13 THEN
      gemX = 0
      shields = shields + 1
      DrawNumbers
      PLAY "MB T255 O5 L32 C E G > C"
    END IF
    DrawCave
    ShowMetres
    PCOPY 1, 0
    Pace .036 - .005 * metres / GOAL                ' It gets faster on the way
  LOOP UNTIL metres = GOAL
  IF metres = GOAL THEN
    PALETTE 0, 8: Pace .2           ' The black turns into a blue sky
    PALETTE 0, 1: Pace .2
    PALETTE 0, 25
    GameOver -1, answer
    PALETTE 0, 0
  ELSE
    Crash
    GameOver 0, answer
  END IF
END SUB

' The number of the key that was pressed: 0 for none, and 1000 more for arrows and the like. A finger or the
' mouse arrives as the touch of a light pen, and gives TAP.
FUNCTION ReadKey
  k$ = INKEY$
  IF LEN(k$) = 1 THEN ReadKey = ASC(k$)
  IF LEN(k$) = 2 THEN ReadKey = 1000 + ASC(RIGHT$(k$, 1))
  IF LEN(k$) = 0 THEN IF PEN(0) THEN ReadKey = TAP
END FUNCTION

' Finds out whether Space (or Up) is down. Port 96 of the keyboard gives the number of the last key that
' went down, 57 for Space and 72 for Up, and 128 more when it came up again. A button on a screen gives
' nothing there, so then each touch is a little kick upward. A finger on the picture works like Space.
SUB ReadKeys (pressed)
  pressed = 0
  DO
    k = ReadKey
    IF k = SPACEBAR OR k = UPKEY THEN
      IF INP(96) = 0 THEN kick = 7 ELSE IF kick < 2 THEN kick = 2
    ELSEIF k = TAP THEN
      IF kick < 2 THEN kick = 2     ' Even the shortest tap counts
    ELSEIF k THEN
      pressed = k
    END IF
  LOOP WHILE k
  rising = INP(96) = 57 OR INP(96) = 72 OR kick > 0 OR PEN(3)
  IF kick THEN kick = kick - 1
END SUB

SUB SaveBest
  OPEN "CAVE.DAT" FOR OUTPUT AS #1
  PRINT #1, best
  CLOSE #1
END SUB

' Puts on the colours of this part of the cave.
SUB SetZone
  RESTORE Zones
  FOR n = 0 TO metres \ ZONE
    READ zoneName$
    FOR i = 1 TO 6
      READ colour
      IF n = metres \ ZONE THEN PALETTE i, colour
    NEXT
  NEXT
END SUB

SUB ShowMetres
  COLOR 15: LOCATE 1, 2: PRINT metres; "m ";
END SUB

SUB TitleScreen (answer)
  metres = 0
  ClearCave 236
  SetZone
  BigText "CAVE", 192, 98
  COLOR 7: Center 14, "Hold Space to rise, let go to sink. The way out is" + STR$(GOAL) + " meters away."
  Center 16, "Each    is a shield that saves you once."
  PUT (200, 211), gemPic, PSET
  COLOR 11: Center 18, "Space or Enter starts.  Esc leaves."
  IF best > 0 THEN COLOR 14: Center 1, "Longest flight" + STR$(best) + " meters"
  planeY! = 268: planeDY! = 0: safe = 0
  DO WHILE ReadKey: LOOP
  DO
    EraseThings                     ' The plane flies by itself, below the text
    MoveCave
    metres = 0: middle! = 184: height! = 236: gemX = 0
    rising = planeY! > 270
    MovePlane
    DrawCave
    PCOPY 1, 0
    Pace .036
    answer = ReadKey
  LOOP UNTIL answer = ENTER OR answer = SPACEBAR OR answer = ESC OR answer = TAP
END SUB
