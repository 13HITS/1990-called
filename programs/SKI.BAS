' Title: Ski
' Kind: Arcade
' About: Three hills, forty gates each. Mind the trees!
' Keys: Left and Right turn the skis, Down goes straight. Esc goes back.
' Touch: Tap or hold the place in the snow where you want to ski.
DEFINT A-Z

' Things to try: change these numbers.
CONST GATES = 40          ' Gates on each hill
CONST HEARTS = 3          ' Crashes before it's over
CONST STARTSPEED = 5      ' Pixels in each picture, at the top of the first hill
CONST FASTER = 9          ' How much faster it gets, in hundredths for each gate
CONST GATEWIDE = 52       ' Half the width of a gate on the first hill
CONST GAP = 170           ' Pixels from gate to gate

CONST HILLS = 3, THINGS = 40
CONST SKIERY = 84         ' The skier stays at this height
CONST FRAME = .04         ' Seconds for each picture
CONST TREE = 1, ROCK = 2, RAMP = 3, GATE = 4, FINISH = 5

TYPE ThingType
  kind AS INTEGER         ' One of the above, or 0
  x AS INTEGER
  y AS SINGLE             ' Where it stands, on the screen
  wide AS INTEGER         ' For a gate: half its width
  c AS INTEGER            ' ... and its colour
END TYPE

DIM SHARED thing(1 TO THINGS) AS ThingType
DIM SHARED art(400, 11), mask(400, 11), wide(11), high(11)
DIM SHARED trackX!(24), trackY!(24)
DIM SHARED x!, turn, speed!, air, down, hill, score, streak, best, passed, seen, planted, life, toNext!, lastX
DIM SHARED note$, noteTime, ended, hillName$(HILLS), hillColour(HILLS)

RANDOMIZE TIMER
SCREEN 9, , 1, 0          ' Draw on page 1 and show page 0
PEN ON
PALETTE 0, 63             ' Colour 0 is the snow, and also what is behind the letters
PALETTE 1, 1: PALETTE 2, 16: PALETTE 3, 31: PALETTE 4, 36: PALETTE 5, 2: PALETTE 6, 20: PALETTE 7, 15
PALETTE 8, 0: PALETTE 9, 25: PALETTE 11, 59: PALETTE 12, 36: PALETTE 13, 46: PALETTE 14, 38
CLS
MakeSprites
hillName$(1) = "Blue hill": hillName$(2) = "Red hill": hillName$(3) = "Black hill"
hillColour(1) = 9: hillColour(2) = 12: hillColour(3) = 8

DO WHILE Title
  DO
    again = 0
    IF Race THEN again = AskAgain
  LOOP WHILE again
LOOP
SCREEN 0: WIDTH 80, 25: CLS
PRINT "You shake the snow from your boots. Bye."
END

' The pictures. A digit or letter is a colour from 0 to F, and a dot is a hole.
StraightArt:
DATA 12, 13
DATA "....CCCC....", "....DDDD....", "...EEEEEE...", "..EEEEEEEE..", ".8.EEEEEE.8.", ".8.EEEEEE.8.", ".8..9999..8."
DATA ".8..9..9..8.", "....9..9....", "....8..8....", "....8..8....", "....8..8....", "....8..8...."
LeftArt:
DATA 12, 13
DATA "...CCCC.....", "...DDDD.....", "..EEEEEE....", ".EEEEEEEE8..", "8.EEEEEE..8.", "8.EEEEEE...8", "...9999....."
DATA "...9..99....", "...9...9....", "..8...8.....", "..8..8......", ".8..8.......", "8...8......."
HardArt:
DATA 12, 13
DATA "..CCCC......", "..DDDD......", ".EEEEEE.....", "EEEEEEEE88..", "8.EEEEEE..88", "...99999....", "....99999..."
DATA "....99..99..", ".....9...9..", "8888888888..", ".88888888888", "............", "............"
FallArt:
DATA 12, 13
DATA "............", "8....8......", ".8...8..CC..", "..8.8..DDC..", "...8EEEDDD..", "..EEEEEE.88.", ".EEEEEE....8"
DATA "9999EE......", "99..99......", "8....99.....", ".88888888...", "...8888888..", "............"
TreeArt:
DATA 14, 19
DATA "......22......", ".....F222.....", ".....2252.....", "....FF2222....", "...FF225222...", "..2222222522..", "....222222...."
DATA "...FF252222...", "..FF22222222..", ".F225222225222", "...22222222...", "..FF22252222..", ".FF2252222222."
DATA "FF222222225222", "22252222222222", ".....6666.....", "......66......", "....336633....", "...33333333..."
RockArt:
DATA 13, 8
DATA ".....FFFF....", "...FF8888F...", "..F88777888..", ".F8887778888.", ".88877888888.", "8887788888888", "8888888888888"
DATA ".33333333333."
RampArt:
DATA 18, 8
DATA "..777777777777777.", ".33333333333333333", ".33333333333333333", ".77777777777777777", ".33333333333333333"
DATA "777777777777777777", "999999999999999999", "111111111111111111"
FlagArt:
DATA 7, 12
DATA "8CCCC..", "8CCCCCC", "8CCCCCC", "8CCCC..", "8CC....", "8......", "8......", "8......", "8......", "8......", "8......", "833...."

HeartArt:
DATA 7, 6
DATA ".CC.CC.", "CCCCCCC", "CCCCCCC", ".CCCCC.", "..CCC..", "...C..."

FUNCTION AskAgain
  DO WHILE KeyOrTap$ <> "": LOOP
  DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
  AskAgain = (k$ <> CHR$(27))
END FUNCTION

' Writes text in big letters: prints it small first, reads the dots there and draws each as a block.
SUB BigText (text$, y, size, c)
  w = LEN(text$) * 8
  DIM dot(w, 13)
  LINE (240, 112)-STEP(w, 13), 0, BF
  COLOR 8: LOCATE 9, 31: PRINT text$;
  FOR j = 0 TO 13: FOR i = 0 TO w - 1: dot(i, j) = POINT(240 + i, 112 + j): NEXT i, j
  LINE (240, 112)-STEP(w, 13), 0, BF
  x = 320 - LEN(text$) * 4 * size
  FOR j = 0 TO 13: FOR i = 0 TO w - 1
    IF dot(i, j) > 0 THEN LINE (x + i * size, y + j * size)-STEP(size - 1, size - 1), c, BF
  NEXT i, j
END SUB

SUB Center (row, text$, c)
  COLOR c
  LOCATE row, 41 - LEN(text$) \ 2: PRINT text$;
END SUB

SUB DrawHill
  CLS
  ' The tracks in the snow
  FOR i = 1 TO 23
    IF trackX!(i) > 0 AND trackX!(i - 1) > 0 AND trackY!(i) > -20 THEN
      LINE (trackX!(i) - 4, trackY!(i))-(trackX!(i - 1) - 4, trackY!(i - 1)), 7
      LINE (trackX!(i) + 4, trackY!(i))-(trackX!(i - 1) + 4, trackY!(i - 1)), 7
    END IF
  NEXT
  foot! = SKIERY + 24
  FOR pass = 1 TO 2                               ' First what is behind the skier, then what is in front
    FOR i = 1 TO THINGS
      y = thing(i).y
      IF thing(i).kind > 0 AND y > 0 AND y < 390 AND ((y > foot!) = (pass = 2)) THEN
        SELECT CASE thing(i).kind
          CASE TREE: PutSprite 7, thing(i).x - 14, y - 35
          CASE ROCK: PutSprite 8, thing(i).x - 13, y - 13
          CASE RAMP: PutSprite 9, thing(i).x - 18, y - 13
          CASE GATE
            PutSprite thing(i).c, thing(i).x - ABS(thing(i).wide), y - 23
            PutSprite thing(i).c, thing(i).x + ABS(thing(i).wide) - 2, y - 23
          CASE FINISH
            LINE (120, y - 40)-(126, y), 6, BF: LINE (514, y - 40)-(520, y), 6, BF
            LINE (120, y - 58)-(520, y - 40), 12, BF
            FOR j = 0 TO 49
              LINE (120 + j * 8, y - 4 + 4 * (j AND 1))-STEP(7, 3), 8, BF
            NEXT
            IF y > 70 THEN COLOR 12: LOCATE (y - 48) \ 14 + 1, 34: PRINT " F I N I S H "
        END SELECT
      END IF
    NEXT
    IF pass = 1 THEN DrawSkier
  NEXT

  ' The line at the top
  LINE (0, 0)-(639, 17), 0, BF
  LINE (0, 18)-(639, 19), hillColour(hill), BF
  COLOR hillColour(hill): LOCATE 1, 2: PRINT hillName$(hill);
  COLOR 8: LOCATE 1, 17: PRINT "Gate"; seen; "of"; GATES;
  LOCATE 1, 38: PRINT "Score"; score;
  IF streak > 1 THEN COLOR 9: LOCATE 1, 53: PRINT "In a row"; streak;
  FOR i = 1 TO life: PutSprite 6, 640 - i * 20, 3: NEXT
  IF noteTime > 0 THEN noteTime = noteTime - 1: Center 4, note$, 9
END SUB

' The skier's pictures: 0 to 4 are from hard left to hard right, and 5 is a fall.
SUB DrawSkier
  y = SKIERY
  IF air > 0 THEN
    lift = 26 - ABS(air - 13) * 2
    LINE (x! - 10, y + 24)-STEP(20, 3), 7, BF
    y = y - lift
  END IF
  IF down > 0 OR life = 0 THEN n = 5 ELSE n = turn + 2
  PutSprite n, INT(x!) - 12, y
END SUB

' A key, or Enter for a tap anywhere. A tap or a click arrives as the touch of a light pen.
FUNCTION KeyOrTap$
  KeyOrTap$ = INKEY$
  IF PEN(0) THEN KeyOrTap$ = CHR$(13)
END FUNCTION

SUB MakeSprites
  RESTORE HardArt: ReadSprite 0, 0, 12
  RESTORE LeftArt: ReadSprite 1, 0, 12
  RESTORE StraightArt: ReadSprite 2, 0, 12
  RESTORE LeftArt: ReadSprite 3, -1, 12
  RESTORE HardArt: ReadSprite 4, -1, 12
  RESTORE FallArt: ReadSprite 5, 0, 12
  RESTORE HeartArt: ReadSprite 6, 0, 12
  RESTORE TreeArt: ReadSprite 7, 0, 0
  RESTORE RockArt: ReadSprite 8, 0, 0
  RESTORE RampArt: ReadSprite 9, 0, 0
  RESTORE FlagArt: ReadSprite 10, 0, 12
  RESTORE FlagArt: ReadSprite 11, 0, 9
END SUB

' The hill comes up by this much, and new things grow at the bottom.
SUB MoveHill (much!)
  FOR i = 23 TO 1 STEP -1
    trackX!(i) = trackX!(i - 1): trackY!(i) = trackY!(i - 1) - much!
  NEXT
  trackX!(0) = x!: trackY!(0) = SKIERY + 22
  IF air > 0 OR down > 0 THEN trackX!(0) = 0
  FOR i = 1 TO THINGS
    IF thing(i).kind > 0 THEN
      thing(i).y = thing(i).y - much!
      IF thing(i).y < -5 THEN thing(i).kind = 0
    END IF
  NEXT
  toNext! = toNext! - much!
  IF toNext! <= 0 THEN PlantPart: toNext! = toNext! + GAP
END SUB

' Puts a thing on the hill, in the first free place of the list.
SUB NewThing (kind, x, y!, wide, c)
  FOR i = 1 TO THINGS
    IF thing(i).kind = 0 THEN
      thing(i).kind = kind: thing(i).x = x: thing(i).y = y!
      thing(i).wide = wide: thing(i).c = c
      EXIT SUB
    END IF
  NEXT
END SUB

' The next part of the hill: a gate, and trees and rocks that keep away from the line to it
SUB PlantPart
  y! = 400 + GAP
  planted = planted + 1
  IF planted > GATES + 1 THEN EXIT SUB
  IF planted = GATES + 1 THEN NewThing FINISH, 320, y! + 60, 0, 0: EXIT SUB
  reach = 100 + hill * 25
  nextX = lastX + (RND * 2 - 1) * reach
  IF nextX < 110 THEN nextX = 110 + RND * 60
  IF nextX > 530 THEN nextX = 530 - RND * 60
  NewThing GATE, nextX, y!, GATEWIDE - hill * 4 + 4, 10 + planted MOD 2
  FOR i = 1 TO 3 + hill * 2
    part! = RND
    way = lastX + (nextX - lastX) * part!
    px = 16 + RND * 606
    IF ABS(px - way) > 66 THEN
      kind = TREE: IF RND < .25 THEN kind = ROCK
      NewThing kind, px, y! - GAP + part! * GAP, 0, 0
    END IF
  NEXT
  IF planted MOD 5 = 3 THEN NewThing RAMP, (lastX + nextX) \ 2, y! - GAP / 2, 0, 0
  lastX = nextX
END SUB

' Draws a sprite: the mask cuts a hole in the picture, and the art fills it. PUT gives an error when a part of it is off
' the screen, so only the rows that are on it are drawn. The array starts with the width and the height, and then come
' the rows, so a "smaller" sprite can start at any row.
SUB PutSprite (n, x, y)
  skip = 0: rows = high(n)
  IF y < 0 THEN skip = -y
  IF y + rows > 350 THEN rows = 350 - y
  rows = rows - skip
  IF rows <= 0 OR x < 0 OR x + wide(n) > 640 THEN EXIT SUB
  s = skip * ((wide(n) + 7) \ 8) * 2
  a1 = mask(s, n): a2 = mask(s + 1, n): b1 = art(s, n): b2 = art(s + 1, n)
  mask(s, n) = wide(n): mask(s + 1, n) = rows
  art(s, n) = wide(n): art(s + 1, n) = rows
  PUT (x, y + skip), mask(s, n), AND
  PUT (x, y + skip), art(s, n), OR
  mask(s, n) = a1: mask(s + 1, n) = a2: art(s, n) = b1: art(s + 1, n) = b2
END SUB

' All three hills. False when Esc stops it.
FUNCTION Race
  hill = 1: score = 0: life = HEARTS: total = 0: best = 0
  DO
    StartHill
    goalX = 0                                     ' Where the finger wants to go: 0 is nowhere
    Tell hillName$(hill) + ": ski between the flags!", 60
    DO
      t# = TIMER
      DO
        k$ = INKEY$
        IF k$ = CHR$(27) THEN Race = 0: EXIT FUNCTION
        IF LEN(k$) = 2 THEN goalX = 0
        IF LEN(k$) = 2 AND air = 0 THEN
          SELECT CASE ASC(RIGHT$(k$, 1))
            CASE 75: IF turn > -2 THEN turn = turn - 1
            CASE 77: IF turn < 2 THEN turn = turn + 1
            CASE 80: turn = 0
          END SELECT
        END IF
      LOOP UNTIL k$ = ""
      IF PEN(0) THEN goalX = PEN(1) + 1
      IF PEN(3) AND goalX > 0 THEN goalX = PEN(4) + 1
      IF goalX > 0 AND air = 0 THEN               ' Turn to the finger, hard when it is far away, and straight below it.
        off! = goalX - x!
        lean = 0
        IF ABS(off!) > speed! * .4 + 3 THEN lean = SGN(off!)
        IF ABS(off!) > speed! * 2 + 30 THEN lean = lean * 2
        turn = turn + SGN(lean - turn)
        IF lean = 0 AND turn = 0 AND NOT PEN(3) THEN goalX = 0
      END IF
      top! = STARTSPEED + (hill - 1) * 1.2 + seen * FASTER / 100
      IF down > 0 THEN
        down = down - 1: speed! = 0: turn = 0
      ELSE
        ' Straight down is the fastest.
        want! = top! * (1 - ABS(turn) * .17)
        speed! = speed! + (want! - speed!) * .15
        x! = x! + turn * speed! * .55
        IF x! < 14 THEN x! = 14: turn = 0
        IF x! > 625 THEN x! = 625: turn = 0
      END IF
      IF air > 0 THEN air = air - 1
      MoveHill speed!
      TouchThings
      DrawHill
      PCOPY 1, 0
      DO: LOOP WHILE TIMER < t# + FRAME
    LOOP UNTIL ended OR (life = 0 AND down = 0)
    total = total + passed
    IF life = 0 THEN EXIT DO
    IF hill = HILLS THEN EXIT DO
    IF passed * 2 >= GATES THEN t$ = "WELL DONE" ELSE t$ = "MISSED MANY"
    Report t$, 9, passed, GATES
    DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
    IF k$ = CHR$(27) THEN Race = 0: EXIT FUNCTION
    hill = hill + 1
    IF life < HEARTS THEN life = life + 1
  LOOP
  ' The cup is for half of the gates or more.
  IF life = 0 THEN
    Report "TOO MANY FALLS", 12, total, hill * GATES
  ELSEIF total * 2 >= HILLS * GATES THEN
    Report "YOU WIN THE CUP", 9, total, HILLS * GATES
  ELSE
    Report "NO CUP TODAY", 12, total, HILLS * GATES
  END IF
  Race = -1
END FUNCTION

' Reads a picture from DATA. Every dot gets 2 by 2 pixels, and C is the colour that is asked for.
SUB ReadSprite (n, mirror, own)
  READ w, h
  DIM row$(h)
  FOR j = 0 TO h - 1: READ row$(j): NEXT
  wide(n) = w * 2: high(n) = h * 2
  FOR layer = 0 TO 1
    LINE (0, 0)-(60, 40), 15 * (1 - layer), BF
    FOR j = 0 TO h - 1: FOR i = 0 TO w - 1
      d$ = MID$(row$(j), i + 1, 1)
      IF d$ <> "." THEN
        IF mirror THEN px = w - 1 - i ELSE px = i
        c = VAL("&H" + d$): IF d$ = "C" THEN c = own
        LINE (px * 2, j * 2)-STEP(1, 1), c * layer, BF
      END IF
    NEXT i, j
    IF layer = 0 THEN
      GET (0, 0)-(w * 2 - 1, h * 2 - 1), mask(0, n)
    ELSE
      GET (0, 0)-(w * 2 - 1, h * 2 - 1), art(0, n)
    END IF
  NEXT
END SUB

SUB Report (head$, c, good, all)
  LINE (110, 100)-(530, 262), 0, BF
  LINE (110, 100)-(530, 262), c, B
  LINE (113, 102)-(527, 260), c, B
  BigText head$, 112, 3, c
  Center 13, STR$(good) + " of" + STR$(all) + " gates. Best row:" + STR$(best) + ". Score:" + STR$(score), 8
  part = 100& * good \ all
  t$ = "No medal: that takes half of the gates": m = 7
  IF part >= 50 THEN t$ = "A bronze medal!": m = 6
  IF part >= 70 THEN t$ = "A silver medal!": m = 11
  IF part >= 90 THEN t$ = "A gold medal!": m = 14
  IF life = 0 THEN t$ = "Down in the snow for the last time": m = 7
  IF life > 0 AND part >= 50 THEN CIRCLE (320, 195), 12, 8: PAINT (320, 195), m, 8
  Center 16, t$, 8
  IF life > 0 AND hill < HILLS THEN t$ = "Enter: the next hill    Esc: stop" ELSE t$ = "Enter: ski again    Esc: stop"
  Center 18, t$, 9
  PCOPY 1, 0
  IF life = 0 THEN PLAY "MB T140 L8 O3 E D C < G" ELSE PLAY "MB T200 L16 O3 C E G > C E L4 G"
  t# = TIMER: DO: LOOP WHILE TIMER < t# + .5
  DO WHILE KeyOrTap$ <> "": LOOP
END SUB

SUB StartHill
  FOR i = 1 TO THINGS: thing(i).kind = 0: NEXT
  FOR i = 0 TO 24: trackX!(i) = 0: NEXT
  x! = 320: lastX = 320: turn = 0: speed! = 2: air = 0: down = 0
  planted = 0: seen = 0: passed = 0: streak = 0: ended = 0: toNext! = 0
  ' Some trees at the start, out of the way
  FOR i = 1 TO 12
    px = 16 + RND * 200: IF i MOD 2 THEN px = 640 - px
    NewThing TREE, px, 60 + i * 28, 0, 0
  NEXT
END SUB

SUB Tell (text$, frames)
  note$ = text$: noteTime = frames
END SUB

' The first screen: a skier who finds the gates alone. False for Esc.
FUNCTION Title
  DIM big(5200)
  CLS
  BigText "SKI", 4, 7, 7
  BigText "SKI", 0, 7, 9
  GET (232, 0)-(408, 104), big
  hill = 1: life = HEARTS: score = 0: noteTime = 0
  StartHill
  DO
    t# = TIMER
    ' Turn to the nearest gate below
    near! = 1000: goal = 320
    FOR i = 1 TO THINGS
      IF thing(i).kind = GATE AND thing(i).y > SKIERY + 24 AND thing(i).y < near! THEN near! = thing(i).y: goal = thing(i).x
    NEXT
    turn = 0
    IF ABS(goal - x!) > 12 THEN turn = SGN(goal - x!)
    IF ABS(goal - x!) > (near! - 100) * .6 THEN turn = SGN(goal - x!) * 2
    speed! = 5: x! = x! + turn * 2.7
    IF planted > 30 THEN planted = 1
    MoveHill speed!
    air = 0: score = 0: seen = 0
    DrawHill
    LINE (0, 0)-(639, 19), 0, BF
    LINE (150, 150)-(490, 334), 0, BF
    LINE (150, 150)-(490, 334), 9, B
    PUT (232, 156), big, PSET
    Center 20, "Three hills, forty gates each.", 8
    Center 21, "Trees hurt, ramps help you over them.", 8
    Center 23, "Enter starts, Esc stops", 9
    PCOPY 1, 0
    DO: LOOP WHILE TIMER < t# + FRAME
    k$ = KeyOrTap$
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
  Title = (k$ <> CHR$(27))
END FUNCTION

' What the skier meets
SUB TouchThings
  foot! = SKIERY + 24
  FOR i = 1 TO THINGS
    dy! = thing(i).y - foot!
    SELECT CASE thing(i).kind
      CASE TREE, ROCK
        IF ABS(dy!) < 6 AND ABS(thing(i).x - x!) < 15 AND air = 0 AND down = 0 THEN
          down = 25: life = life - 1: streak = 0
          thing(i).kind = 0
          IF life > 0 THEN Tell "Ouch!", 25 ELSE Tell "That was the last heart.", 40
          SOUND 80, 4
        END IF
      CASE RAMP
        IF ABS(dy!) < 8 AND ABS(thing(i).x - x!) < 20 AND air = 0 AND down = 0 THEN
          air = 26: score = score + 5
          Tell "Jump! +5", 20
          PLAY "MB T255 L64 O3 C E G > C E"
        END IF
      CASE GATE
        IF dy! <= 0 AND thing(i).wide > 0 THEN
          seen = seen + 1
          IF ABS(thing(i).x - x!) < thing(i).wide THEN
            passed = passed + 1: streak = streak + 1
            IF streak > best THEN best = streak
            more = 10: IF streak > 4 THEN more = 20
            IF streak > 9 THEN more = 30
            score = score + more
            Tell "+" + LTRIM$(STR$(more)), 12
            SOUND 500 + streak * 20, 1
          ELSE
            streak = 0
            Tell "Missed!", 15
            SOUND 130, 2
          END IF
          thing(i).wide = -thing(i).wide          ' Done with this one
        END IF
      CASE FINISH
        IF dy! < -20 THEN ended = -1
    END SELECT
  NEXT
END SUB
