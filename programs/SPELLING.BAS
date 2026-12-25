' Title: Spelling Bee
' Kind: Learning
' About: See a word for a moment, then spell it, and fill the honeycomb.
' Keys: Type the word and press Enter. Space shows it once more. Esc goes back.
' Touch: Tap a level, look at the word, and type it. Space shows it once more. Buttons: keyboard
DEFINT A-Z
CONST ROUND = 10              ' Words in one round
CONST PASS = 14               ' Points that win a round. Every word gives 2, or 1 with help.
CONST LOOKTIME! = 1            ' How long you see a word, and a little more for every letter. Try .5
CONST LEVELS = 3, WORDS = 48  ' Words in each level
CONST HIDDEN = 1              ' A colour that looks like the background
CONST BEEY = 50

DIM SHARED word$(LEVELS, WORDS), levelName$(LEVELS)
DIM SHARED bee1(800), bee2(800), beeX         ' The bee with its wings up and down, and where it is
DIM SHARED cell(ROUND)                        ' What each cell holds: 0 to 2 points, -1 before its word

FOR i = 1 TO LEVELS
  READ levelName$(i)
  FOR j = 1 TO WORDS: READ word$(i, j): NEXT
NEXT
RANDOMIZE TIMER
SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
Colours
DrawBee
level = 1
DO
  level = Choose(level)
  IF level = 0 THEN EXIT DO
  DO
    points = PlayRound(level)
    IF points < 0 THEN EXIT DO
    again = Ending(level, points)
    IF again AND points >= PASS AND level < LEVELS THEN level = level + 1
  LOOP WHILE again
LOOP
SCREEN 0: WIDTH 80: CLS
LOCATE 12, 33: PRINT "Buzz, goodbye!"
END

' Change the words as you like, in small letters. There must be WORDS of them in every level.
DATA Easy
DATA apple, bird, boat, book, bread, cake, chair, clock, cloud, door, dream, fish
DATA flower, frog, green, happy, horse, house, jump, king, lamp, light, milk, moon
DATA mouse, night, plant, queen, rain, river, ship, sleep, smile, snow, spoon, star
DATA stone, storm, sugar, table, tiger, train, tree, water, white, wind, world, young
DATA Medium
DATA animal, autumn, balloon, because, blanket, breakfast, bridge, butterfly, calendar, castle, circle, country
DATA daughter, dolphin, elephant, enough, finger, friend, garden, giraffe, hospital, island, kitchen, knife
DATA laughter, library, minute, mountain, muscle, orange, people, picture, pyramid, rabbit, science, scissors
DATA squirrel, station, straight, surprise, thought, thunder, tomorrow, vegetable, village, weather, whistle, window
DATA Hard
DATA accommodation, achievement, acquaintance, anonymous, beautiful, broccoli, business, catastrophe
DATA chimney, committee, conscience, definitely, desperate, dictionary, embarrass, environment
DATA exaggerate, existence, experience, foreign, government, guarantee, handkerchief, hygiene
DATA immediately, independent, knowledge, laboratory, lightning, miniature, mischievous, mosquito
DATA necessary, occasion, parallel, parliament, privilege, pronunciation, questionnaire, queue
DATA receive, recommend, restaurant, rhythm, separate, temperature, twelfth, vacuum

SUB Bee (x)
  ' Moves the bee to x. Its wings go up and down with the clock.
  IF x <> beeX THEN LINE (beeX - 28, BEEY - 25)-(beeX + 28, BEEY + 22), 0, BF
  beeX = x
  IF INT(TIMER * 12) MOD 2 = 0 THEN
    PUT (x - 28, BEEY - 25), bee1, PSET
  ELSE
    PUT (x - 28, BEEY - 25), bee2, PSET
  END IF
END SUB

SUB BigWord (y, t$, c)
  LINE (0, y)-(639, y + 79), 0, BF
  Middle y, t$, 5, c
END SUB

FUNCTION Choose (level)
  ' The first page: which level?
  CLS
  FOR i = 0 TO 9
    Hexagon 40 + i * 62, 424, 14 + 7 * (i MOD 3 = 1), 1
  NEXT
  Middle 80, "SPELLING BEE", 5, 6
  Middle 166, "Look at the word. When it's gone, spell it.", 1, 6
  Middle 186, "Every word that is right fills a cell with honey.", 1, 6
  Middle 368, "Up, Down and Enter choose, Esc ends", 1, 6
  now = level
  IF now = 0 THEN now = 1
  beeX = 28
  DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
  DO
    FOR i = 1 TO LEVELS
      y = 180 + i * 42
      LINE (210, y - 2)-(429, y + 35), 0, BF
      IF i = now THEN LINE (210, y - 2)-(429, y + 35), 14, BF
      Middle y, levelName$(i), 2, 6
    NEXT
    DO
      x! = x! + .174                         ' Over the page, and again from the left
      IF x! > 580 THEN x! = 0
      Bee 30 + x!
      k$ = INKEY$
      IF PEN(0) THEN                         ' A tap on a level chooses it
        i = (PEN(2) - 176) \ 42
        IF i >= 1 AND i <= LEVELS THEN now = i: k$ = CHR$(13)
      END IF
    LOOP WHILE k$ = ""
    SELECT CASE k$
      CASE CHR$(0) + "H": now = (now + LEVELS - 2) MOD LEVELS + 1
      CASE CHR$(0) + "P": now = now MOD LEVELS + 1
      CASE CHR$(27): now = 0
    END SELECT
  LOOP UNTIL now = 0 OR k$ = CHR$(13) OR k$ = " "
  Choose = now
END FUNCTION

SUB Colours
  Ink 0, 62, 59, 49: Ink HIDDEN, 62, 59, 49  ' Cream
  Ink 6, 27, 15, 5: Ink 8, 46, 38, 26        ' Brown letters, and lines
  Ink 14, 63, 47, 4: Ink 7, 62, 55, 33       ' Honey, and a little honey
  Ink 3, 9, 6, 3: Ink 11, 49, 58, 63         ' The bee's stripes and wings
  Ink 4, 50, 8, 8: Ink 2, 6, 36, 12          ' Wrong and right
END SUB

SUB DrawBee
  ' Draws the bee twice and keeps the pictures.
  FOR up = 0 TO 1
    CLS
    IF up THEN y = 13 ELSE y = 17
    CIRCLE (22, y), 12, 8, , , 1.3 - up * -.5: PAINT (22, y), 11, 8
    CIRCLE (34, y), 12, 8, , , 1.3 - up * -.5: PAINT (34, y), 11, 8
    FOR i = -17 TO 17
      h = 10.5 * SQR(1 - (i / 17.5) ^ 2)
      c = 14
      IF (i + 21) MOD 11 < 4 AND i < 10 THEN c = 3
      LINE (28 + i, 31 - h)-(28 + i, 31 + h), c
    NEXT
    CIRCLE (40, 28), 1, 3: PSET (40, 28), 3
    LINE (43, 24)-(48, 17), 3: LINE (45, 26)-(52, 20), 3
    IF up THEN GET (0, 0)-(56, 46), bee1 ELSE GET (0, 0)-(56, 46), bee2
  NEXT
  CLS
END SUB

SUB DrawComb (now)
  ' The row of cells: full, half full or missed.
  FOR i = 1 TO ROUND
    SELECT CASE cell(i)
      CASE 2: c = 14
      CASE 1: c = 7
      CASE 0: c = 8
      CASE ELSE: c = 0
    END SELECT
    Hexagon 40 + (i - 1) * 62, 112, c, 1 - (i = now)
  NEXT
END SUB

FUNCTION Ending (level, points)
  ' Shows the honey and the words to remember. True to go on.
  SHARED missed$
  CLS
  LINE (60, 150)-(219, 400), 8, B: LINE (59, 149)-(220, 401), 8, B      ' The jar
  LINE (74, 128)-(205, 148), 6, BF
  FOR i = 1 TO points
    LINE (62, 399 - i * 12)-(217, 410 - i * 12), 14, BF
    SOUND 300 + i * 40, 1
    start# = TIMER: DO: LOOP UNTIL TIMER > start# + .07 OR TIMER < start#
  NEXT
  y = 398 - PASS * 12
  LINE (222, y)-(232, y), 4
  IF points >= PASS THEN
    Middle 24, "SWEET! YOU DID IT!", 3, 6
    PLAY "MB T180 O3 L8 G > C E G L4 E L2 > C"
  ELSE
    Middle 24, "NOT YET ENOUGH HONEY", 3, 6
    PLAY "MB T140 O3 L8 G E L4 C"
  END IF
  Middle 80, STR$(points) + " of" + STR$(2 * ROUND) + " drops of honey", 2, 6
  IF missed$ = "" THEN
    TextAt 310, 170, "Not one mistake!", 2, 2
  ELSE
    TextAt 310, 156, "Words to remember:", 1, 6
    y = 180: rest$ = missed$
    DO WHILE rest$ <> ""
      n = INSTR(rest$, " ")
      IF y < 390 THEN TextAt 310, y, LEFT$(rest$, n - 1), 1, 4
      rest$ = MID$(rest$, n + 1)
      y = y + 21
    LOOP
  END IF
  TextAt 238, 390 - PASS * 12, "enough", 1, 4
  IF points >= PASS AND level < LEVELS THEN
    t$ = "Enter goes on to the next level, Esc goes back"
  ELSE
    t$ = "Enter plays again, Esc goes back"
  END IF
  Middle 440, t$, 1, 6
  Ending = NOT EscPressed
END FUNCTION

FUNCTION EscPressed
  ' Waits for Enter, Space or Esc.
  DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
  DO: k$ = INKEY$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27) OR PEN(0)
  EscPressed = (k$ = CHR$(27))
END FUNCTION

SUB Hexagon (x, y, c, edge)
  FOR i = -26 TO 26
    w = 24
    IF ABS(i) > 13 THEN w = 24 - (ABS(i) - 13) * 24 \ 13
    LINE (x - w, y + i)-(x + w, y + i), c
  NEXT
  FOR i = 0 TO edge * 2
    LINE (x, y - 28 + i)-(x + 26 - i, y - 14 + i \ 2), 6: LINE -(x + 26 - i, y + 14 - i \ 2), 6: LINE -(x, y + 28 - i), 6
    LINE -(x - 26 + i, y + 14 - i \ 2), 6: LINE -(x - 26 + i, y - 14 + i \ 2), 6: LINE -(x, y - 28 + i), 6
  NEXT
END SUB

SUB Ink (n, r, g, b)
  ' Makes colour n of red, green and blue, each from 0 to 63.
  PALETTE n, 65536 * b + 256& * g + r
END SUB

FUNCTION Look (w$, seconds!)
  ' Shows the word for so many seconds. True if Esc was pressed.
  BigWord 220, w$, 6
  start# = TIMER
  DO
    Bee beeX
    k$ = INKEY$
    IF k$ = CHR$(27) THEN Look = -1: EXIT FUNCTION
  LOOP UNTIL TIMER > start# + seconds! OR TIMER < start#
  BigWord 220, "", 6
END FUNCTION

SUB Middle (y, t$, size, c)
  s$ = LTRIM$(t$)
  TextAt 320 - LEN(s$) * 4 * size, y, s$, size, c
END SUB

FUNCTION PlayRound (level)
  ' Asks ten words, and at the end once more those that went wrong. Gives the points, or -1 for Esc.
  SHARED missed$
  DIM asked(WORDS), ask$(2 * ROUND), place(2 * ROUND)
  missed$ = "": hurry! = 1: row = 0
  FOR i = 1 TO ROUND
    cell(i) = -1
    DO: w = 1 + INT(RND * WORDS): LOOP WHILE asked(w)
    asked(w) = 1
    ask$(i) = word$(level, w): place(i) = i
  NEXT
  last = ROUND
  CLS
  beeX = 40
  n = 1
  DO
    w$ = ask$(n)
    DrawComb place(n)
    LINE (0, 150)-(639, 479), 0, BF
    IF n > ROUND THEN t$ = "Once more" ELSE t$ = "Word" + STR$(n) + " of" + STR$(ROUND)
    Middle 160, t$, 1, 6
    Middle 440, "Type the word, then Enter. Space shows it once more. Esc goes back.", 1, 6
    goal = 40 + (place(n) - 1) * 62
    DO WHILE beeX <> goal                    ' The bee flies to its cell
      Bee beeX + SGN(goal - beeX) * 2
      start# = TIMER: DO: LOOP UNTIL TIMER > start# + .01 OR TIMER < start#
    LOOP
    seconds! = (LOOKTIME! + LEN(w$) * .15) * hurry!
    IF Look(w$, seconds!) THEN PlayRound = -1: EXIT FUNCTION
    helped = 0
    t$ = "": shown$ = "*"
    DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
    DO
      IF t$ <> shown$ THEN BigWord 220, t$ + "_", 6: shown$ = t$
      Bee beeX
      k$ = LCASE$(INKEY$)
      IF PEN(0) THEN                         ' The line at the bottom names Enter and Space, and a tap there is like them
        IF PEN(2) > 420 AND PEN(1) < 476 THEN IF PEN(1) < 268 THEN k$ = CHR$(13) ELSE k$ = " "
      END IF
      SELECT CASE k$
        CASE "a" TO "z": IF LEN(k$) = 1 AND LEN(t$) < 14 THEN t$ = t$ + k$
        CASE CHR$(8), CHR$(0) + "k": IF t$ <> "" THEN t$ = LEFT$(t$, LEN(t$) - 1)
        CASE " "
          IF helped = 0 THEN
            helped = 1
            IF Look(w$, seconds!) THEN PlayRound = -1: EXIT FUNCTION
            Middle 330, "Now you can't see it again.", 1, 8
            shown$ = "*"
          END IF
        CASE CHR$(27): PlayRound = -1: EXIT FUNCTION
      END SELECT
    LOOP UNTIL k$ = CHR$(13) AND t$ <> ""

    LINE (0, 320)-(639, 360), 0, BF
    IF t$ = w$ THEN
      IF helped OR n > ROUND THEN cell(place(n)) = 1 ELSE cell(place(n)) = 2
      DrawComb 0
      BigWord 220, w$, 2
      row = row + 1
      SOUND 660, 1: SOUND 880, 1: SOUND 1320, 2
      IF row MOD 3 = 0 THEN
        hurry! = hurry! * .8
        Middle 330, STR$(row) + " in a row! The next words go sooner.", 1, 2
      ELSE
        Middle 330, "Right!", 1, 2
      END IF
      start# = TIMER
      DO: Bee beeX: LOOP UNTIL TIMER > start# + 1.2 OR TIMER < start#
    ELSE
      SOUND 150, 4
      row = 0: hurry! = 1
      cell(place(n)) = 0
      DrawComb 0
      LINE (0, 220)-(639, 299), 0, BF
      ShowMissed w$, t$
      Middle 320, "You wrote: " + t$, 2, 8
      IF n <= ROUND THEN
        missed$ = missed$ + w$ + " "
        last = last + 1
        ask$(last) = w$: place(last) = place(n)
        Middle 370, "The red letters are what you missed. This word comes back at the end.", 1, 6
      END IF
      LINE (0, 440)-(639, 456), 0, BF
      Middle 440, "Press Enter", 1, 6
      IF EscPressed THEN PlayRound = -1: EXIT FUNCTION
    END IF
    n = n + 1
  LOOP UNTIL n > last
  FOR i = 1 TO ROUND: points = points + cell(i): NEXT
  PlayRound = points
END FUNCTION

SUB ShowMissed (w$, t$)
  ' Writes the right word w$, with the letters in red that t$ missed. For that it finds the longest row
  ' of letters that both have in the same order: same(i, j) is its length from letters i and j on.
  DIM same(16, 16)
  FOR i = LEN(w$) TO 1 STEP -1
    FOR j = LEN(t$) TO 1 STEP -1
      IF MID$(w$, i, 1) = MID$(t$, j, 1) THEN
        same(i, j) = same(i + 1, j + 1) + 1
      ELSEIF same(i + 1, j) > same(i, j + 1) THEN
        same(i, j) = same(i + 1, j)
      ELSE
        same(i, j) = same(i, j + 1)
      END IF
    NEXT
  NEXT
  j = 1
  FOR i = 1 TO LEN(w$)
    c = 4
    DO WHILE j <= LEN(t$)                    ' Skip the letters that are too many
      IF same(i, j) > same(i, j + 1) THEN EXIT DO
      j = j + 1
    LOOP
    IF j <= LEN(t$) THEN IF same(i, j) > same(i + 1, j) THEN c = 2: j = j + 1
    TextAt 320 - LEN(w$) * 20 + (i - 1) * 40, 220, MID$(w$, i, 1), 5, c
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
