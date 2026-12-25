' Title: Fishing
' Kind: Arcade
' About: Lower the hook, catch enough before evening, and leave the boots.
' Keys: Left and Right row, Down lowers the hook, Up or Space pulls it in. Esc goes back.
' Touch: Tap the water: the boat rows there, and the hook goes down to your finger and up again.
DEFINT A-Z

' Things to try: change these numbers, and those in the DATA lines below.
CONST DAYLENGTH = 75      ' Seconds in a day
CONST SWIMMERS = 10       ' Fish and junk in the lake
CONST DROPSPEED = 5       ' How fast the hook goes down
CONST ROWSPEED = 5
CONST DAYS = 3

CONST SURFACE = 92, BOTTOM = 334
CONST FRAME = .04         ' Seconds for each picture
CONST KINDS = 7, BOOT = 5, TINCAN = 6, JELLY = 7
CONST BOAT = 16           ' The number of its picture

TYPE FishType
  kind AS INTEGER
  x AS SINGLE
  y AS SINGLE
  speed AS SINGLE         ' Below 0 it swims to the left
END TYPE

DIM SHARED fish(1 TO SWIMMERS) AS FishType
DIM SHARED kind$(KINDS), worth(KINDS), quick!(KINDS), top(KINDS), deep(KINDS), pull(KINDS), often(KINDS), goal(DAYS)
DIM SHARED art(460, 16), mask(460, 16), wide(16), high(16)
DIM SHARED boatX!, hookY!, hookWay, onHook, catch, day, tick&, total, big$, timeLeft!
DIM SHARED held(127), tap, pressed$, note$, noteTime
DIM SHARED goalX, goalY, casting                  ' Where the finger wants the hook: 0 is nowhere

' Name, points, speed, highest and lowest place, how fast it can be pulled up, how often it comes
RESTORE KindData
FOR i = 1 TO KINDS
  READ kind$(i), worth(i), quick!(i), top(i), deep(i), pull(i), often(i)
NEXT
KindData:
DATA "minnow", 5, 2.4, 120, 190, 8, 28
DATA "perch", 10, 1.8, 150, 240, 7, 25
DATA "carp", 20, 2.6, 200, 290, 6, 17
DATA "big pike", 50, 4.2, 260, 312, 4, 7
DATA "boot", -10, .8, 150, 300, 4, 9
DATA "tin can", -10, 1, 130, 310, 6, 7
DATA "jellyfish", 0, .6, 150, 260, 8, 7
' The catch that is needed each day
DATA 80, 130, 180
FOR i = 1 TO DAYS: READ goal(i): NEXT

RANDOMIZE TIMER
SCREEN 9, , 1, 0          ' Draw on page 1 and show page 0
PEN ON
MakeSprites
PALETTE 1, 17: PALETTE 9, 1: PALETTE 5, 8         ' The water, from light to dark
PALETTE 2, 16: PALETTE 3, 46: PALETTE 4, 38: PALETTE 6, 20: PALETTE 8, 0
PALETTE 10, 18: PALETTE 11, 56: PALETTE 12, 36: PALETTE 13, 61: PALETTE 14, 54

DO WHILE Title
  DO
    again = 0
    IF PlayGame THEN again = AskAgain
  LOOP WHILE again
LOOP
SCREEN 0: WIDTH 80, 25: CLS
PRINT "You pull the boat onto the shore. Bye."
END

' The pictures. A digit or letter is a colour from 0 to F, and a dot is a hole. They all look to the right.
FishArt:
DATA 12, 5, "7...777777..", "77.7FFFFF87.", "7777FFFFFFF7", "77.7777777..", "7...77777..."
DATA 16, 8, "......AAA.......", "2...AAAAAAAA....", "22.A2AA2AA2AAA..", "2222A2AA2AAA8AA.", "22.AA2AA2AAAAAAA"
DATA "2...A2AA2AAAAA..", "......EEEEEE....", ".......E..E....."
DATA 18, 9, ".......CCCC.......", "C.....4444444.....", "CC..44444444444...", "CCC444C44C444844..", ".CC44444444444444."
DATA "CCC44C44C4444444..", "CC..4444444444....", "C.....FFFFFF......", ".......C..C......."
DATA 28, 10, "............EEEE............", "6.......EEEEEEEEEEE.........", "66....EEEEEEEEEEEEEEEE......"
DATA "666.EEE6EEE6EEE6EEEEEEEE....", ".666EEEE6EEE6EEE6EEEEE8EEE..", ".666EEEEEEEEEEEEEEEEEEEEEEEE"
DATA "666.EEE6EEE6EEE6EEEEEEE777..", "66....EEEEEEEEEEEEEEEEEE....", "6.......FFFFFFFFFFF.........", "...........E...E............"
DATA 10, 9, "66666.....", "66666.....", "68666.....", "66666.....", "68666.....", "66666666..", "6666666666", "6666666666", "8888888888"
DATA 7, 8, ".77777.", "7888887", "7777777", "CCCCCCC", "CFFFFFC", "CCCCCCC", "7777777", ".77777."
DATA 11, 9, "...DDDDD...", ".DDFDDDDDD.", "DDFDDDDDDDD", "DDDDDDDDDDD", "D.DD.DD.DD.", "D..D.D..D..", ".D.D..D.D..", ".D..D.D..D."
DATA "D...D..D..."
BoatArt:
DATA 32, 14
DATA "..........222...................", ".........22222.............6....", "..........333............66.....", "..........333..........66......."
DATA ".........CCCCC.......66.........", ".........CCCCCC....66...........", ".........CCCCCC3366.............", ".........CCCCC.................."
DATA "66.......99999................66", "66666666666666666666666666666666", ".6EEEEEEEEEEEEEEEEEEEEEEEEEEEE6.", "..6666666666666666666666666666.."
DATA "...66666666666666666666666666...", "....666666666666666666666666...."

FUNCTION AskAgain
  DO WHILE KeyOrTap$ <> "": LOOP
  DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
  AskAgain = (k$ <> CHR$(27))
END FUNCTION

' Writes text in big letters: prints it small first, reads the dots there and draws each as a block.
SUB BigText (text$, y, size, c)
  w = LEN(text$) * 8
  DIM dot(w, 13)
  LINE (240, 126)-STEP(w, 13), 0, BF
  COLOR 8: LOCATE 10, 31: PRINT text$;
  FOR j = 0 TO 13: FOR i = 0 TO w - 1: dot(i, j) = POINT(240 + i, 126 + j): NEXT i, j
  LINE (240, 126)-STEP(w, 13), 0, BF
  x = 320 - LEN(text$) * 4 * size
  FOR j = 0 TO 13: FOR i = 0 TO w - 1
    IF dot(i, j) > 0 THEN LINE (x + i * size, y + j * size)-STEP(size - 1, size - 1), c, BF
  NEXT i, j
END SUB

SUB Center (row, text$, c)
  COLOR c
  LOCATE row, 41 - LEN(text$) \ 2: PRINT text$;
END SUB

SUB DrawLake
  CLS
  ' The sun goes down while the day passes.
  CIRCLE (520, 40 + (1 - timeLeft! / DAYLENGTH) * 40), 18, 14
  PAINT STEP(0, 0), 14
  FOR i = 0 TO 2                                  ' Clouds
    x = (i * 260 + tick& \ 4) MOD 800 - 120
    LINE (x, 34 + i * 9)-STEP(90, 7), 15, BF
    LINE (x + 18, 28 + i * 9)-STEP(48, 6), 15, BF
  NEXT
  LINE (0, SURFACE)-(639, 180), 1, BF
  LINE (0, 181)-(639, 262), 9, BF
  LINE (0, 263)-(639, 349), 5, BF
  FOR i = 0 TO 8                                  ' Little waves
    x = (i * 73 + tick&) MOD 680 - 30
    LINE (x, SURFACE + 2 + (i MOD 3) * 3)-STEP(24, 0), 15
  NEXT
  LINE (0, BOTTOM)-(639, 349), 3, BF
  FOR i = 0 TO 5                                  ' Weeds that wave
    x = 90 + i * 91
    sway = SIN(tick& / 14 + i) * 7
    LINE (x, BOTTOM)-(x + sway, BOTTOM - 22 - (i MOD 3) * 9), 10
    LINE (x + 1, BOTTOM)-(x + 1 + sway, BOTTOM - 22 - (i MOD 3) * 9), 10
    LINE (x + 8, BOTTOM)-(x + 8 + sway, BOTTOM - 14 - (i MOD 2) * 9), 2
    LINE (x + 9, BOTTOM)-(x + 9 + sway, BOTTOM - 14 - (i MOD 2) * 9), 2
  NEXT
  FOR i = 1 TO SWIMMERS
    IF i <> onHook THEN
      n = fish(i).kind * 2: IF fish(i).speed < 0 THEN n = n + 1
      PutSprite n, INT(fish(i).x) - wide(n) \ 2, INT(fish(i).y) - high(n) \ 2
    END IF
  NEXT

  ' The boat, its line and the hook
  bob = SIN(tick& / 10) * 2
  PutSprite BOAT, INT(boatX!) - 32, SURFACE - 22 + bob
  x = boatX! + 23
  LINE (x, SURFACE - 19 + bob)-(x, hookY!), 15
  IF onHook THEN
    n = fish(onHook).kind * 2
    PutSprite n, x - wide(n) \ 2 + (tick& AND 2), INT(hookY!)
  ELSE
    LINE (x - 1, hookY!)-STEP(2, 7), 7, BF
    LINE (x - 7, hookY! + 6)-STEP(7, 2), 7, BF
    LINE (x - 7, hookY! + 3)-STEP(1, 3), 7, BF
  END IF

  ' The shores hide the fish that come and go.
  FOR i = 0 TO 1
    FOR j = 0 TO 7
      w = 46 + (j * 29 + i * 13) MOD 17
      LINE (i * (639 - w), SURFACE - 6 + j * 33)-STEP(w, 32), 11, BF
      LINE (i * (639 - w) + (1 - i) * (w - 5), SURFACE - 4 + j * 33)-STEP(5, 28), 7, BF
    NEXT
    LINE (i * 575, SURFACE - 16)-STEP(64, 11), 10, BF
    LINE (i * 575 + 8, SURFACE - 12)-STEP(46, 3), 2, BF
    LINE (i * 575 + 27, 50)-STEP(8, 25), 6, BF    ' A tree on each side
    LINE (i * 575 + 8, 34)-STEP(46, 18), 2, BF
    LINE (i * 575 + 16, 22)-STEP(30, 12), 2, BF
  NEXT
END SUB

SUB DrawStatus
  COLOR 8
  LOCATE 1, 2: PRINT "Day"; day;
  LOCATE 1, 12: PRINT "Catch"; catch; "of"; goal(day);
  LOCATE 1, 46: PRINT "Time";
  LINE (400, 3)-(628, 11), 8, B
  c = 10: IF timeLeft! < 15 THEN c = 12
  IF timeLeft! > 0 THEN LINE (401, 4)-(401 + timeLeft! * 226 / DAYLENGTH, 10), c, BF
  IF noteTime > 0 THEN noteTime = noteTime - 1: Center 3, note$, 8
END SUB

SUB MakeSprites
  RESTORE FishArt
  FOR i = 1 TO KINDS: ReadSprite i * 2: NEXT
  RESTORE BoatArt: ReadSprite BOAT
END SUB

SUB MoveFish
  FOR i = 1 TO SWIMMERS
    IF i <> onHook THEN
      fish(i).x = fish(i).x + fish(i).speed
      IF fish(i).kind = JELLY THEN fish(i).y = fish(i).y + SIN(tick& / 16 + i) * 1.2
      IF fish(i).x < 28 OR fish(i).x > 611 THEN NewFish i
    END IF
  NEXT
END SUB

' Down it goes until something bites, or until the keys or the bottom turn it.
SUB MoveHook
  x = boatX! + 23
  IF hookWay > 0 THEN
    hookY! = hookY! + DROPSPEED
    IF hookY! > BOTTOM - 10 OR (goalX > 0 AND hookY! >= goalY) THEN hookWay = -1
  ELSEIF hookWay < 0 THEN
    IF onHook THEN up = pull(fish(onHook).kind) ELSE up = 9
    hookY! = hookY! - up
    IF hookY! <= SURFACE + 6 THEN
      hookY! = SURFACE + 6: hookWay = 0
      IF onHook THEN Land
    END IF
  END IF
  IF onHook = 0 AND hookWay <> 0 THEN
    FOR i = 1 TO SWIMMERS
      n = fish(i).kind * 2
      IF ABS(fish(i).x - x) < wide(n) \ 2 AND ABS(fish(i).y - hookY! - 4) < high(n) \ 2 + 3 AND onHook = 0 THEN
        IF fish(i).kind = JELLY THEN
          Tell "Ow! The jellyfish costs you 5 seconds.", 45
          timeLeft! = timeLeft! - 5: SOUND 140, 4
          hookWay = -1: NewFish i
        ELSE
          onHook = i: hookWay = -1
          SOUND 600, 1
        END IF
      END IF
    NEXT
  END IF
END SUB

' A key, or Enter for a tap anywhere. A tap or a click arrives as the touch of a light pen.
FUNCTION KeyOrTap$
  KeyOrTap$ = INKEY$
  IF PEN(0) THEN KeyOrTap$ = CHR$(13)
END FUNCTION

' Something is in the boat.
SUB Land
  k = fish(onHook).kind
  catch = catch + worth(k): total = total + worth(k)
  IF worth(k) > 0 THEN
    Tell "A " + kind$(k) + ": +" + LTRIM$(STR$(worth(k))), 45
    PLAY "MB T240 L32 O4 C E G": IF worth(k) >= 50 THEN PLAY "MB > C E G > C"
  ELSE
    Tell "Oh no, a " + kind$(k) + ": " + STR$(worth(k)), 45
    PLAY "MB T200 L16 O2 E C"
  END IF
  IF catch < 0 THEN total = total - catch: catch = 0
  NewFish onHook
  onHook = 0
END SUB

SUB NewDay
  catch = 0: timeLeft! = DAYLENGTH
  boatX! = 300: hookY! = SURFACE + 6: hookWay = 0: onHook = 0: tap = 0
  goalX = 0: casting = 0
  FOR i = 1 TO SWIMMERS
    NewFish i
    fish(i).x = 90 + RND * 460
  NEXT
  SELECT CASE day                                 ' A sky for each day
    CASE 1: PALETTE 0, 43
    CASE 2: PALETTE 0, 46
    CASE ELSE: PALETTE 0, 7
  END SELECT
END SUB

SUB NewFish (i)
  pick = RND * 99
  k = 0
  DO
    k = k + 1: pick = pick - often(k)
  LOOP UNTIL pick < 0 OR k = KINDS
  fish(i).kind = k
  fish(i).y = top(k) + RND * (deep(k) - top(k))
  fish(i).speed = quick!(k) * (.7 + RND * .6) * (.9 + day * .1)
  fish(i).x = 30
  IF RND < .5 THEN fish(i).x = 609: fish(i).speed = -fish(i).speed
END SUB

' Day after day, as long as the catch is big enough. False when Esc stops it.
FUNCTION PlayGame
  day = 1: total = 0
  DO
    NewDay
    ERASE held
    Tell "Down lowers the hook. You need a catch of" + STR$(goal(day)) + ".", 90
    last# = TIMER
    DO
      t# = TIMER
      timeLeft! = timeLeft! - (t# - last#): last# = t#
      tick& = tick& + 1
      ReadKeys
      ReadFinger
      IF pressed$ = CHR$(27) THEN PlayGame = 0: EXIT FUNCTION
      way = held(75) - held(77)
      IF way <> 0 THEN goalX = 0
      IF goalX > 0 AND ABS(goalX - boatX!) >= ROWSPEED THEN way = SGN(goalX - boatX!)
      IF tap <> 0 THEN way = SGN(tap): tap = tap - way
      boatX! = boatX! + way * ROWSPEED
      IF boatX! < 100 THEN boatX! = 100
      IF boatX! > 536 THEN boatX! = 536
      MoveFish
      MoveHook
      DrawLake
      DrawStatus
      PCOPY 1, 0
      WaitUntil t# + FRAME
    LOOP UNTIL timeLeft! <= 0
    enough = (catch >= goal(day))
    Report enough
    IF NOT enough OR day = DAYS THEN PlayGame = -1: EXIT FUNCTION
    DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
    IF k$ = CHR$(27) THEN PlayGame = 0: EXIT FUNCTION
    day = day + 1
  LOOP
END FUNCTION

SUB PutSprite (n, x, y)
  ' The mask cuts a hole in the picture, and the art fills it.
  PUT (x, y), mask(0, n), AND
  PUT (x, y), art(0, n), OR
END SUB

' The boat rows until its line is above the finger, and then the hook goes down as deep as the finger is.
SUB ReadFinger
  IF PEN(0) THEN
    touched = -1
    casting = (PEN(2) > SURFACE + 10)
    IF hookWay > 0 AND PEN(2) < hookY! THEN       ' A tap above the hook pulls it in.
      hookWay = -1
      IF ABS(PEN(1) - 23 - boatX!) < 30 THEN casting = 0
    END IF
  END IF
  IF touched OR (PEN(3) AND goalX > 0) THEN
    goalX = PEN(4) - 23: goalY = PEN(5)
    IF goalX < 100 THEN goalX = 100
    IF goalX > 536 THEN goalX = 536
  END IF
  IF casting AND onHook = 0 AND hookY! < goalY AND ABS(goalX - boatX!) < ROWSPEED THEN hookWay = 1: casting = 0
END SUB

SUB ReadKeys
  pressed$ = ""
  DO
    k$ = INKEY$
    IF k$ <> "" THEN pressed$ = k$: goalX = 0: casting = 0
    IF k$ = " " THEN
      IF hookWay > 0 THEN hookWay = -1 ELSE IF onHook = 0 THEN hookWay = 1
    ELSEIF LEN(k$) = 2 THEN
      SELECT CASE ASC(RIGHT$(k$, 1))
        CASE 75: tap = -6                         ' A tap rows for 6 pictures
        CASE 77: tap = 6
        CASE 72: IF hookY! > SURFACE + 6 THEN hookWay = -1
        CASE 80: IF onHook = 0 THEN hookWay = 1
      END SELECT
    END IF
  LOOP UNTIL k$ = "" OR k$ = CHR$(27)
END SUB

' Reads a picture from DATA. Every dot gets 2 by 2 pixels. Number n looks to the right, and n + 1 is its mirror image.
SUB ReadSprite (n)
  READ w, h
  DIM row$(h)
  FOR j = 0 TO h - 1: READ row$(j): NEXT
  last = n + 1: IF n = BOAT THEN last = n
  FOR m = n TO last
    wide(m) = w * 2: high(m) = h * 2
    FOR layer = 0 TO 1
      LINE (0, 0)-(70, 40), 15 * (1 - layer), BF
      FOR j = 0 TO h - 1: FOR i = 0 TO w - 1
        d$ = MID$(row$(j), i + 1, 1)
        IF d$ <> "." THEN
          IF m > n THEN px = w - 1 - i ELSE px = i
          LINE (px * 2, j * 2)-STEP(1, 1), VAL("&H" + d$) * layer, BF
        END IF
      NEXT i, j
      IF layer = 0 THEN
        GET (0, 0)-(w * 2 - 1, h * 2 - 1), mask(0, m)
      ELSE
        GET (0, 0)-(w * 2 - 1, h * 2 - 1), art(0, m)
      END IF
    NEXT
  NEXT
END SUB

SUB Report (enough)
  LINE (120, 112)-(520, 262), 0, BF
  LINE (120, 112)-(520, 262), 8, B
  LINE (123, 114)-(517, 260), 8, B
  IF enough THEN
    IF day = DAYS THEN h$ = "GOLDEN HOOK" ELSE h$ = "GOOD CATCH"
    c = 12
    PLAY "MB T200 L16 O3 C E G > C E G L4 > C"
  ELSE
    h$ = "TOO LITTLE": c = 8
    PLAY "MB T140 L8 O3 E D C < A"
  END IF
  BigText h$, 122, 4, c
  Center 14, "Your catch today:" + STR$(catch) + ", and you needed" + STR$(goal(day)) + ".", 8
  IF enough AND day < DAYS THEN
    Center 15, "Tomorrow the fish are faster.", 8
    Center 18, "Enter: the next day    Esc: go home", 12
  ELSE
    IF enough THEN t$ = "You are the best angler of the lake!" ELSE t$ = "The cat goes to bed hungry."
    Center 15, t$, 8
    Center 16, "All days together:" + STR$(total), 8
    Center 18, "Enter: fish again    Esc: go home", 12
  END IF
  PCOPY 1, 0
  WaitUntil TIMER + .6
  DO WHILE KeyOrTap$ <> "": LOOP
END SUB

SUB Tell (text$, frames)
  note$ = text$: noteTime = frames
END SUB

' The first screen. False for Esc.
FUNCTION Title
  DIM big(8000)
  day = 1
  NewDay
  CLS
  BigText "FISHING", 4, 4, 15
  BigText "FISHING", 2, 4, 12
  GET (208, 0)-(432, 60), big
  DO
    t# = TIMER
    tick& = tick& + 1
    timeLeft! = DAYLENGTH
    boatX! = 296 + SIN(tick& / 60) * 120
    MoveFish
    DrawLake
    PUT (208, 3), big, PSET
    LINE (150, 186)-(490, 318), 0, BF
    LINE (150, 186)-(490, 318), 8, B
    Center 15, "Minnow 5     Perch 10", 8
    Center 16, "Carp  20     Pike  50", 8
    Center 18, "Boots and cans cost 10,", 8
    Center 19, "a jellyfish 5 seconds.", 8
    Center 21, "Enter starts, Esc stops", 12
    PCOPY 1, 0
    WaitUntil t# + FRAME
    k$ = KeyOrTap$
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
  Title = (k$ <> CHR$(27))
END FUNCTION

' Waits, and watches the keyboard's port at the same time: it gives a key's number when the key goes down, and 128 more
' when it comes up. That is how a held arrow works without a break.
SUB WaitUntil (t#)
  DO
    scan = INP(&H60)
    IF scan < 128 THEN held(scan) = -1 ELSE held(scan - 128) = 0
  LOOP WHILE TIMER < t#
END SUB
