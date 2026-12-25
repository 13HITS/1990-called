' Title: Math Race
' Kind: Learning
' About: Do sums to fly your rocket to the Moon before the saucer.
' Keys: Type the answer and press Enter, or choose digits with the arrows. Esc ends the race.
' Touch: Tap the digits, and then the sum. At the start, taps change the level and the saucer, and the rocket starts.
DEFINT A-Z
CONST RIGHTS = 10             ' Right answers that take you to the Moon. Try 5 or 20.
CONST LEVELS = 8              ' One race for each level
CONST STARTX = 66, TRACK = 446    ' Where the race starts, and how long it is in dots
CONST HIDDEN = 1              ' A colour that looks like the background
CONST PLUS = 1, MINUS = 2, TIMES = 3, SHARE = 4

DIM SHARED ship(700), blaze(700), saucer(700), levelName$(LEVELS), opName$(4)
DIM SHARED done(4), good(4)   ' Sums of each kind that were asked, and that were right
DIM SHARED secs!              ' The saucer's time for one sum
DIM SHARED a, b, op, answer   ' The sum
DIM SHARED me!, goal!, rival!, last#      ' Where the two are, from 0 to 1
DIM SHARED meSeen!, rivalSeen!            ' ... and where they were drawn last
DIM SHARED pick, streak, best, won

FOR i = 1 TO LEVELS: READ levelName$(i): NEXT
DATA Adding up to 10, Taking away up to 20, Plus and minus up to 100
DATA "Tables of 2, 3, 4, 5 and 10", All the tables, Sharing, Big plus and minus, A bit of everything
FOR i = 1 TO 4: READ opName$(i): NEXT
DATA Plus, Minus, Times, Share

RANDOMIZE TIMER
SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
LoadBest
Colours
DrawShips
level = 1
pace = 2
DO
  ChooseRace level, pace
  IF level = 0 THEN EXIT DO
  secs! = 17 - 4 * pace      ' 13, 9 or 5 seconds for a sum
  FOR i = 1 TO 4: done(i) = 0: good(i) = 0: NEXT
  won = 0
  DO
    how = Race(level)
    IF how = -1 THEN EXIT DO                      ' Esc
    IF how = 1 THEN
      won = won + 1
      IF level = LEVELS THEN EXIT DO
      level = level + 1
    END IF
    IF NOT GoOn(how, level) THEN EXIT DO
  LOOP
  ShowResult (how = 1)
LOOP
SCREEN 0: WIDTH 80: CLS
LOCATE 12, 26: PRINT "See you at the Moon, pilot!"
END

FUNCTION Ask (t$)
  ' Waits for the keys that every page knows: Enter or Space for yes, Esc for no.
  Middle 456, t$, 1, 11
  DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
  DO
    k$ = INKEY$
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27) OR PEN(0)
  Ask = (k$ <> CHR$(27))
END FUNCTION

SUB ChooseRace (level, pace)
  CLS
  Stars 0, 479, 90
  Disc 600, 20, 84, 7
  Disc 560, 24, 14, 8: Disc 606, 66, 18, 8: Disc 570, 62, 8, 8: Disc 600, 20, 7, 8
  Middle 70, "MATH RACE", 4, 14
  PUT (190, 155), blaze, PSET
  PUT (370, 158), saucer, PSET
  Middle 205, "Fly to the Moon before the saucer does.", 1, 15
  Middle 225, "Every right answer fires your rocket.", 1, 15
  Middle 270, "LEVEL", 1, 11
  Middle 340, "SAUCER", 1, 11
  Middle 420, "Up and Down choose the level, Left and Right the saucer's speed.", 1, 7
  IF level < 1 THEN level = 1
  Middle 456, "Enter starts, Esc ends", 1, 11
  DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
  DO
    LINE (100, 288)-(540, 322), 0, BF
    Middle 290, LTRIM$(STR$(level)) + " " + levelName$(level), 2, 14
    LINE (100, 358)-(540, 392), 0, BF
    Middle 360, RTRIM$(MID$("Slow  NormalFast  ", pace * 6 - 5, 6)), 2, 14
    DO
      k$ = INKEY$
      IF PEN(0) THEN                         ' A tap changes the level or the speed, and elsewhere it starts
        by = 1 + 2 * (PEN(1) < 213)          ' At the left it goes back
        IF PEN(2) < 260 OR PEN(2) > 405 THEN
          k$ = CHR$(13)
        ELSEIF PEN(2) < 332 THEN
          level = (level + by + LEVELS - 1) MOD LEVELS + 1: k$ = "TAP"
        ELSE
          pace = (pace + by + 2) MOD 3 + 1: k$ = "TAP"
        END IF
      END IF
    LOOP WHILE k$ = ""
    SELECT CASE k$
      CASE CHR$(0) + "H": IF level < LEVELS THEN level = level + 1
      CASE CHR$(0) + "P": IF level > 1 THEN level = level - 1
      CASE CHR$(0) + "M": IF pace < 3 THEN pace = pace + 1
      CASE CHR$(0) + "K": IF pace > 1 THEN pace = pace - 1
      CASE "1" TO "8": IF LEN(k$) = 1 THEN level = VAL(k$)
      CASE CHR$(27): level = 0
    END SELECT
  LOOP UNTIL level = 0 OR k$ = CHR$(13) OR k$ = " "
END SUB

SUB Colours
  Ink 0, 2, 2, 14: Ink HIDDEN, 2, 2, 14      ' Night
  Ink 8, 26, 26, 32: Ink 7, 46, 46, 50       ' The Moon
  Ink 2, 12, 42, 18: Ink 3, 10, 26, 54       ' The Earth
  Ink 5, 40, 18, 52: Ink 6, 63, 34, 6
END SUB

SUB Disc (x, y, r, c)
  FOR i = -r TO r
    w = SQR(CLNG(r) * r - CLNG(i) * i)
    LINE (x - w, y + i)-(x + w, y + i), c
  NEXT
END SUB

SUB DrawDigits
  ' The row of digits, for those who have only the arrow keys.
  FOR d = 0 TO 9
    x = 164 + d * 32
    LINE (x - 7, 352)-(x + 23, 388), 0, BF
    IF d = pick THEN LINE (x - 7, 352)-(x + 22, 388), 11, B
    TextAt x, 354, CHR$(48 + d), 2, 8 - 3 * (d = pick)
  NEXT
END SUB

SUB DrawShips
  ' Draws the rocket, with and without its fire, and the saucer, and keeps them as pictures.
  FOR fire = 0 TO 1
    CLS
    IF fire THEN
      LINE (4, 17)-(18, 11), 6: LINE -(18, 23), 6: LINE -(4, 17), 6: PAINT (15, 17), 6, 6
      LINE (10, 17)-(18, 15), 14: LINE -(18, 19), 14: LINE -(10, 17), 14: PAINT (16, 17), 14, 14
    END IF
    LINE (18, 11)-(44, 23), 15, BF
    LINE (44, 11)-(57, 17), 12: LINE -(44, 23), 12: LINE -(44, 11), 12: PAINT (47, 17), 12, 12
    LINE (18, 11)-(14, 3), 12: LINE -(20, 3), 12: LINE -(29, 10), 12: LINE -(18, 10), 12: PAINT (19, 7), 12, 12
    LINE (18, 23)-(14, 31), 12: LINE -(20, 31), 12: LINE -(29, 24), 12: LINE -(18, 24), 12: PAINT (19, 27), 12, 12
    Disc 36, 17, 4, 3: CIRCLE (36, 17), 4, 8
    IF fire THEN GET (0, 0)-(61, 34), blaze ELSE GET (0, 0)-(61, 34), ship
  NEXT
  CLS
  CIRCLE (30, 14), 11, 11, 0, 3.15: LINE (19, 14)-(41, 14), 11: PAINT (30, 10), 3, 11
  Disc 30, 10, 3, 10
  FOR i = -6 TO 6
    w = 26 * SQR(1 - (i / 6.5) ^ 2)
    LINE (30 - w, 20 + i)-(30 + w, 20 + i), 5
  NEXT
  FOR i = 12 TO 48 STEP 9: Disc i, 20, 2, 14: NEXT
  GET (0, 0)-(61, 34), saucer
END SUB

SUB Earn (part!)
  goal! = goal! + part!
  IF goal! > 1 THEN goal! = 1
END SUB

SUB EditNumber (k$, typed$)
  ' What one key does to the answer.
  SELECT CASE k$
    CASE CHR$(0) + "K": pick = (pick + 9) MOD 10: DrawDigits: EXIT SUB
    CASE CHR$(0) + "M": pick = (pick + 1) MOD 10: DrawDigits: EXIT SUB
    CASE CHR$(0) + "H", " ": d$ = CHR$(48 + pick)
    CASE CHR$(0) + "P", CHR$(8)
      IF LEN(typed$) > 0 THEN typed$ = LEFT$(typed$, LEN(typed$) - 1)
    CASE "0" TO "9": IF LEN(k$) = 1 THEN d$ = k$
  END SELECT
  IF LEN(typed$) < 4 THEN typed$ = typed$ + d$
END SUB

SUB Fly (seen!, part!, y, picture())
  ' Moves a picture from where it was seen last to its new place on the way.
  xs = STARTX + INT(part! * TRACK)
  IF part! > seen! THEN LINE (STARTX + INT(seen! * TRACK), y)-(xs, y + 34), 0, BF
  PUT (xs, y), picture, PSET
  seen! = part!
END SUB

FUNCTION GoOn (how, level)
  ' Between two races. False if the player has had enough.
  LINE (0, 205)-(639, 479), 0, BF
  IF how = 1 THEN
    PLAY "MB T180 O3 L8 C E G > C L4 E L8 C L2 G"
    Middle 225, "YOU LANDED FIRST!", 3, 14
    Middle 300, "Next: level" + STR$(level), 2, 15
    Middle 345, levelName$(level), 2, 11
    GoOn = Ask("Enter flies on, Esc shows your result")
  ELSE
    PLAY "MB T140 O2 L8 G E C L4 < G"
    Middle 225, "THE SAUCER WAS FIRST", 3, 12
    Middle 300, "It happens to every pilot. Try it again:", 1, 15
    Middle 330, levelName$(level), 2, 11
    GoOn = Ask("Enter flies again, Esc shows your result")
  END IF
END FUNCTION

SUB Ink (n, r, g, b)
  ' Makes colour n of red, green and blue, each from 0 to 63.
  PALETTE n, 65536 * b + 256& * g + r
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "MATH.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "MATH.DAT" FOR INPUT AS #1
  IF NOT EOF(1) THEN INPUT #1, best
  CLOSE #1
END SUB

SUB Middle (y, t$, size, c)
  TextAt 320 - LEN(t$) * 4 * size, y, t$, size, c
END SUB

SUB MoveShips
  ' Moves both on by the time that has gone by since the last call.
  now# = TIMER
  gone! = now# - last#
  last# = now#
  IF gone! < 0 OR gone! > 1 THEN gone! = 0
  rival! = rival! + gone! / (secs! * RIGHTS)
  IF rival! > 1 THEN rival! = 1
  Fly rivalSeen!, rival!, 142, saucer()
  IF me! < goal! THEN
    me! = me! + gone! * .12
    IF me! > goal! THEN me! = goal!
    Fly meSeen!, me!, 62, blaze()
  ELSE
    Fly meSeen!, me!, 62, ship()
  END IF
END SUB

SUB NewSum (level)
  ' Makes a sum for a level. To make your own level, add a CASE, a name in DATA and one to LEVELS.
  olda = a: oldb = b
  DO
    kind = level
    IF kind = 8 THEN kind = Pick1(3, 9)
    SELECT CASE kind
      CASE 1: op = PLUS: a = Pick1(1, 9): b = Pick1(1, 10 - a)
      CASE 2: op = MINUS: a = Pick1(3, 20): b = Pick1(1, a - 1): IF b > 10 THEN b = b - 9
      CASE 3
        op = Pick1(PLUS, MINUS)
        IF op = PLUS THEN a = Pick1(11, 89): b = Pick1(2, 11) ELSE a = Pick1(21, 99): b = Pick1(2, 11)
      CASE 4: op = TIMES: a = VAL(MID$("02030405 10", Pick1(0, 3) * 2 + 1, 2)): b = Pick1(2, 10): IF RND < .2 THEN a = 10
      CASE 5: op = TIMES: a = Pick1(3, 9): b = Pick1(3, 9)
      CASE 6: op = SHARE: b = Pick1(2, 9): a = b * Pick1(2, 10)
      CASE 7
        op = Pick1(PLUS, MINUS)
        a = Pick1(35, 99): b = Pick1(12, 89): IF op = MINUS AND b > a THEN SWAP a, b
      CASE 8: op = TIMES: a = Pick1(12, 25): b = Pick1(3, 9)
      CASE 9: op = SHARE: b = Pick1(3, 12): a = b * Pick1(6, 15)
    END SELECT
  LOOP WHILE a = olda AND b = oldb
END SUB

FUNCTION Pick1 (low, high)
  Pick1 = low + INT(RND * (high - low + 1))
END FUNCTION

FUNCTION Race (level)
  ' One race: 1 if you win, 0 if the saucer does, -1 if you press Esc.
  CLS
  Stars 34, 58, 30: Stars 104, 134, 30: Stars 184, 200, 15
  Disc 0, 120, 58, 3: Disc 12, 100, 18, 2: Disc 30, 140, 12, 2: Disc 4, 158, 10, 2
  Disc 640, 120, 62, 7: Disc 612, 96, 9, 8: Disc 626, 140, 12, 8: Disc 598, 124, 5, 8
  TextAt 8, 6, "Level" + STR$(level) + ": " + levelName$(level), 1, 14
  Middle 430, "Type the answer and press Enter. Or choose a digit with Left and Right:", 1, 7
  Middle 448, "Up takes it, Down rubs out, Enter answers.", 1, 7
  DrawDigits
  me! = 0: goal! = 0: rival! = 0: streak = 0
  meSeen! = 0: rivalSeen! = 0
  againIn = 0                               ' When a sum that went wrong comes back
  last# = TIMER
  DO
    againIn = againIn - 1
    IF againIn = 0 THEN
      a = wrongA: b = wrongB: op = wrongOp
    ELSE
      NewSum level
    END IF
    SELECT CASE op
      CASE PLUS: answer = a + b
      CASE MINUS: answer = a - b
      CASE TIMES: answer = a * b
      CASE SHARE: answer = a \ b
    END SELECT
    q$ = LTRIM$(STR$(a)) + " " + MID$("+-x" + CHR$(246), op, 1) + STR$(b) + " ="
    x = 320 - (LEN(q$) + 4) * 16
    LINE (0, 206)-(639, 344), 0, BF
    TextAt x, 226, q$, 4, 15
    x = x + LEN(q$) * 32 + 16
    typed$ = "": shown$ = "*": early = PEN(0)
    DO
      IF typed$ <> shown$ THEN
        LINE (x, 226)-(x + 159, 292), 0, BF
        TextAt x, 226, typed$ + "_", 4, 14
        shown$ = typed$
      END IF
      MoveShips
      k$ = INKEY$
      IF PEN(0) THEN                         ' On the sum: Enter. On the digits: one of them. On the line below: what it says.
        IF PEN(2) > 330 AND PEN(2) < 425 THEN sliding = 1
        IF PEN(2) > 200 AND PEN(2) <= 330 THEN k$ = CHR$(13)
        IF PEN(2) >= 425 THEN IF PEN(1) < 376 THEN k$ = CHR$(8) ELSE k$ = CHR$(13)
      END IF
      IF sliding THEN                        ' The frame follows the finger, and the digit counts when it goes up
        d = (PEN(4) - 157) \ 32
        IF d < 0 THEN d = 0
        IF d > 9 THEN d = 9
        IF d <> pick THEN pick = d: DrawDigits
        IF PEN(3) = 0 THEN sliding = 0: k$ = " "
      END IF
      IF k$ <> "" THEN EditNumber k$, typed$
    LOOP UNTIL (k$ = CHR$(13) AND typed$ <> "") OR k$ = CHR$(27) OR rival! = 1
    IF k$ = CHR$(27) THEN Race = -1: EXIT FUNCTION
    IF rival! = 1 THEN Race = 0: EXIT FUNCTION

    done(op) = done(op) + 1
    LINE (x, 226)-(639, 292), 0, BF
    IF VAL(typed$) = answer THEN
      good(op) = good(op) + 1
      streak = streak + 1
      IF streak > best THEN best = streak: SaveBest
      Earn 1 / RIGHTS
      TextAt x, 226, typed$, 4, 10
      IF streak MOD 3 = 0 THEN
        Earn .5 / RIGHTS
        Middle 310, STR$(streak) + " right in a row: extra fuel!", 2, 14
        PLAY "MB T220 O4 L16 C E G > C E"
      ELSE
        SOUND 660, 1: SOUND 990, 2
      END IF
      start# = TIMER
      DO: MoveShips: LOOP UNTIL TIMER > start# + .6 AND (goal! < 1 OR me! = 1) OR TIMER < start#
      IF me! = 1 THEN Race = 1: EXIT FUNCTION
    ELSE
      ' The saucer waits while you look at the right answer.
      SOUND 140, 5
      rival! = rival! + .3 / RIGHTS        ' So guessing doesn't pay
      streak = 0
      wrongA = a: wrongB = b: wrongOp = op: againIn = 3
      TextAt x, 226, LTRIM$(STR$(answer)), 4, 10
      Middle 304, "Not " + typed$ + ". Remember this one, it comes back.", 1, 12
      Middle 324, "Press Enter to fly on.", 1, 11
      DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
      DO: k$ = INKEY$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27) OR PEN(0)
      IF k$ = CHR$(27) THEN Race = -1: EXIT FUNCTION
      last# = TIMER
    END IF
  LOOP
END FUNCTION

SUB SaveBest
  OPEN "MATH.DAT" FOR OUTPUT AS #1
  PRINT #1, best
  CLOSE #1
END SUB

SUB ShowResult (champion)
  asked = done(1) + done(2) + done(3) + done(4)
  hits = good(1) + good(2) + good(3) + good(4)
  IF asked = 0 THEN EXIT SUB
  CLS
  Stars 0, 479, 60
  LINE (70, 24)-(569, 440), 0, BF
  LINE (70, 24)-(569, 440), 3, B: LINE (73, 27)-(566, 437), 3, B
  IF champion THEN
    PLAY "MB T160 O3 L8 G > C E G L4 > C L8 < G L2 > C"
    Middle 44, "MASTER OF THE MOON!", 3, 14
  ELSEIF won > 0 THEN
    Middle 44, "WELL FLOWN!", 3, 14
  ELSE
    Middle 44, "GOOD PRACTICE!", 3, 14
  END IF
  Middle 110, STR$(hits) + " of" + STR$(asked) + " sums right", 2, 15
  FOR i = 1 TO 4
    y = 130 + i * 40
    TextAt 110, y, opName$(i), 2, 11
    LINE (220, y + 6)-(420, y + 26), 8, B
    IF done(i) > 0 THEN
      LINE (222, y + 8)-(222 + 196& * good(i) \ done(i), y + 24), 10, BF
      IF good(i) = 0 THEN LINE (222, y + 8)-(222, y + 24), 0
      TextAt 440, y + 8, STR$(good(i)) + " of" + STR$(done(i)), 1, 15
    ELSE
      TextAt 440, y + 8, " not tried", 1, 8
    END IF
  NEXT
  Middle 350, "Races won:" + STR$(won) + "     Most right in a row:" + STR$(best), 1, 15
  worst = 0: low! = .9
  FOR i = 1 TO 4
    IF done(i) > 0 THEN IF good(i) / done(i) < low! THEN low! = good(i) / done(i): worst = i
  NEXT
  IF worst > 0 THEN tip$ = "Try some more of this next time: " + opName$(worst) ELSE tip$ = "Try a higher level or a faster saucer next time."
  Middle 390, tip$, 1, 14
  x = Ask("Press Enter")
END SUB

SUB Stars (top, bottom, n)
  FOR i = 1 TO n
    PSET (RND * 639, top + RND * (bottom - top)), Pick1(7, 8)
  NEXT
END SUB

SUB TextAt (x, y, t$, size, c)
  ' Writes at any place in any size: each letter is printed in the hidden colour in the corner, and its dots are copied.
  FOR i = 1 TO LEN(t$)
    COLOR HIDDEN: LOCATE 30, 1: PRINT MID$(t$, i, 1);
    xs = x + (i - 1) * 8 * size
    FOR dy = 0 TO 15
      from = -1
      FOR dx = 0 TO 8
        IF dx < 8 THEN dot = (POINT(dx, 464 + dy) = HIDDEN) ELSE dot = 0
        IF dot THEN
          IF from < 0 THEN from = dx
        ELSEIF from >= 0 THEN
          LINE (xs + from * size, y + dy * size)-(xs + dx * size - 1, y + dy * size + size - 1), c, BF
          from = -1
        END IF
      NEXT
    NEXT
  NEXT
END SUB
