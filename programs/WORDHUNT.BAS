' Title: Word Hunt
' Kind: Puzzles
' About: Find the words that hide in a square of letters.
' Keys: Arrows move, Space marks the first and the last letter, Enter gives a hint. Esc gives up.
' Touch: Drag along a word, or tap its first and then its last letter. Enter gives a hint. Buttons: enter
DEFINT A-Z
CONST CELL = 28               ' The size of a letter's square in dots
CONST HINTCOST = 20           ' Seconds that a hint costs. Try 0 or 60

' The levels: name, columns (up to 14), rows (up to 12), words (up to 12), and in how
' many ways words can lie: 2 is right and down, 4 slanting too, 8 also backwards.
LevelData:
DATA "Easy", 10, 9, 8, 2
DATA "Normal", 12, 11, 10, 4
DATA "Hard", 14, 12, 12, 8

DIM SHARED shape(32 TO 126, 15), bit(8)       ' Letters for BigText
DIM SHARED theme$(20), themeFrom(20), themeTo(20), themes, theme
DIM SHARED pool$(400)                         ' The words of all themes
DIM SHARED level, columns, rows, words, ways
DIM SHARED grid$(13, 15), shade(13, 15)       ' The letters, and the colour under each
DIM SHARED hidden$(12), wordX(12), wordY(12), wordWay(12), found(12)
DIM SHARED gridX, gridY, atX, atY, seconds
DIM SHARED markX, markY                       ' The first letter that is marked, or 0
DIM SHARED tapX, tapY                         ' Where the screen was touched

SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
LoadFont
SetColours
ReadThemes
level = 1: theme = themes + 1
DO
  TitleScreen
  IF level = 0 THEN EXIT DO
  DO
    PlayGrid again
  LOOP WHILE again
LOOP
SCREEN 0
PRINT "Thanks for playing Word Hunt."
END

' The name of each theme, then at least 12 words of 4 to 9 letters, and * at the end.
' Change them, or add a theme of your own.
ThemeData:
DATA Animals, TIGER, MONKEY, PANDA, RABBIT, TURTLE, EAGLE, DONKEY, SPIDER, LIZARD, BEAVER
DATA JAGUAR, PIGEON, WHALE, HAMSTER, GOOSE, MOOSE, *
DATA Kitchen, SPOON, KETTLE, PLATE, OVEN, FRIDGE, TEAPOT, SIEVE, BOWL, KNIFE, RECIPE, APRON
DATA LADLE, GRATER, TOASTER, WHISK, SAUCER, *
DATA Space, PLANET, COMET, ORBIT, GALAXY, SATURN, VENUS, ROCKET, METEOR, ECLIPSE, JUPITER
DATA NEPTUNE, CRATER, MOON, STAR, GRAVITY, MARS, *
DATA The sea, CORAL, ANCHOR, WAVE, SHARK, ISLAND, LAGOON, SHELL, TIDE, BEACH, SQUID, HARBOR
DATA SAILOR, PEARL, REEF, DOLPHIN, OYSTER, *
DATA Music, VIOLIN, DRUM, FLUTE, GUITAR, OPERA, RHYTHM, TRUMPET, MELODY, CELLO, PIANO, CHORUS
DATA HARP, TEMPO, BANJO, ORGAN, SONATA, *
DATA Garden, TULIP, ROSE, SPADE, HEDGE, DAISY, LADYBUG, SOIL, LAWN, POND, RAKE, BULB, ORCHID
DATA VIOLET, FENCE, SEEDS, COMPOST, *
DATA Weather, STORM, CLOUD, BREEZE, SUNSHINE, FROST, RAINBOW, HAIL, THUNDER, DRIZZLE, BLIZZARD
DATA MIST, SNOW, WIND, SLEET, HUMID, FORECAST, *
DATA Sports, TENNIS, HOCKEY, ROWING, SKATING, CRICKET, BOXING, JUDO, RUGBY, ARCHERY, CYCLING
DATA FENCING, GOLF, SQUASH, KARATE, SAILING, DIVING, *
DATA Travel, TICKET, AIRPORT, SUITCASE, PASSPORT, TRAIN, HOTEL, ATLAS, CAMERA, BRIDGE, FERRY
DATA STATION, CUSTOMS, TOURIST, LUGGAGE, HIGHWAY, VOYAGE, *
DATA Clothes, JACKET, SCARF, GLOVES, TROUSERS, BUTTON, SANDAL, SWEATER, HELMET, ZIPPER, POCKET
DATA SHIRT, SOCKS, COLLAR, SLEEVE, BELT, PAJAMAS, *
DATA *

' Red, green and blue, from 0 to 63, for each of the sixteen colours.
' Numbers 4 to 11 are for the words that you have found.
ColourData:
DATA 6,15,22,  60,58,51,  52,50,43,  11,14,22,  63,42,40,  40,56,36,  40,52,62,  62,52,28
DATA 52,42,62,  63,44,56,  34,57,52,  57,55,20,  63,47,8,  32,45,52,  63,56,24,  63,63,63

SUB BigText (x, y, s$, scale, c)
  ' Draws text of any scale over whatever is there. PRINT can't do either.
  FOR i = 1 TO LEN(s$)
    char = ASC(MID$(s$, i, 1))
    charX = x + (i - 1) * 8 * scale
    FOR down = 0 TO 15
      bits = shape(char, down)
      IF bits > 0 THEN
        dots = 0
        FOR across = 0 TO 8
          IF bits AND bit(across) THEN
            dots = dots + 1
          ELSEIF dots > 0 THEN
            px = charX + (across - dots) * scale
            LINE (px, y + down * scale)-STEP(dots * scale - 1, scale - 1), c, BF
            dots = 0
          END IF
        NEXT
      END IF
    NEXT
  NEXT
END SUB

SUB Center (x, y, s$, scale, c)
  ' Text with its middle at x.
  BigText x - LEN(s$) * 4 * scale, y, s$, scale, c
END SUB

SUB ChooseWords
  ' Mixes the words of the theme and hides as many as the level wants.
  t = theme
  IF t > themes THEN t = INT(RND * themes) + 1
  theme$(0) = theme$(t)
  FOR i = themeFrom(t) TO themeTo(t)
    j = themeFrom(t) + INT(RND * (themeTo(t) - themeFrom(t) + 1))
    SWAP pool$(i), pool$(j)
  NEXT
  DO                                          ' In the rare case that too few fit, start again
    FOR y = 1 TO rows
      FOR x = 1 TO columns: grid$(y, x) = "": shade(y, x) = 0: NEXT
    NEXT
    count = 0
    FOR i = themeFrom(t) TO themeTo(t)
      IF count < words THEN HideWord pool$(i), count
    NEXT
  LOOP UNTIL count = words
  FOR y = 1 TO rows                           ' The other squares get letters of the same words
    FOR x = 1 TO columns
      IF grid$(y, x) = "" THEN
        w$ = hidden$(INT(RND * words) + 1)
        grid$(y, x) = MID$(w$, INT(RND * LEN(w$)) + 1, 1)
      END IF
    NEXT
  NEXT
END SUB

FUNCTION Clock$ (s)
  Clock$ = LTRIM$(STR$(s \ 60)) + ":" + RIGHT$("0" + LTRIM$(STR$(s MOD 60)), 2)
END FUNCTION

SUB DrawCell (x, y)
  ' A square with its letter. A marked one is orange.
  px = gridX + (x - 1) * CELL: py = gridY + (y - 1) * CELL
  c = shade(y, x): IF c = 0 THEN c = 1
  IF OnLine(x, y) THEN c = 12
  LINE (px, py)-STEP(CELL - 1, CELL - 1), 2, BF
  LINE (px + 1, py + 1)-STEP(CELL - 3, CELL - 3), c, BF
  BigText px + 6, py - 1, grid$(y, x), 2, 3
  IF x = atX AND y = atY THEN
    FOR i = 0 TO 2: LINE (px + i, py + i)-(px + CELL - 1 - i, py + CELL - 1 - i), 3, B: NEXT
  END IF
END SUB

SUB DrawGrid
  LINE (gridX - 8, gridY - 8)-(gridX + columns * CELL + 7, gridY + rows * CELL + 7), 13, BF
  LINE (gridX - 6, gridY - 6)-(gridX + columns * CELL + 5, gridY + rows * CELL + 5), 2, BF
  FOR y = 1 TO rows
    FOR x = 1 TO columns: DrawCell x, y: NEXT
  NEXT
END SUB

SUB FollowFinger (k$, touching)
  ' Moves the cursor to the finger, and changes k$ to the key that does the rest.
  ' touching is 1 if this touch has marked the first letter, 2 if that was there already, and 0 without a touch.
  IF k$ = "tap" THEN
    x = (tapX - gridX + CELL) \ CELL: y = (tapY - gridY + CELL) \ CELL
    touching = 0
    IF x < 1 OR x > columns OR y < 1 OR y > rows THEN EXIT SUB
    touching = 2
    IF markX = 0 THEN touching = 1: atX = x: atY = y: k$ = "space": EXIT SUB
  END IF
  k$ = ""
  x = (PEN(4) - gridX + CELL) \ CELL: y = (PEN(5) - gridY + CELL) \ CELL
  a = x - markX: b = y - markY                ' The nearest of the eight ways from the first letter
  IF ABS(b) * 5 < ABS(a) * 2 THEN b = 0
  IF ABS(a) * 5 < ABS(b) * 2 THEN a = 0
  length = ABS(a): IF ABS(b) > length THEN length = ABS(b)
  DO
    x = markX + SGN(a) * length: y = markY + SGN(b) * length
    length = length - 1
  LOOP UNTIL x >= 1 AND x <= columns AND y >= 1 AND y <= rows
  IF x <> atX OR y <> atY THEN
    atX = x: atY = y
  ELSEIF PEN(3) = 0 THEN                      ' The finger is gone
    IF x <> markX OR y <> markY THEN
      k$ = "space"
    ELSEIF touching = 2 THEN
      k$ = "esc"                              ' The same letter again takes the mark away
    END IF
    touching = 0
  END IF
END SUB

SUB GiveHint
  ' The first letter of a word that is still hidden blinks.
  DO
    i = INT(RND * words) + 1
  LOOP WHILE found(i)
  oldX = atX: oldY = atY
  atX = 0
  DrawCell oldX, oldY
  FOR j = 1 TO 6
    keep = shade(wordY(i), wordX(i))
    IF j MOD 2 = 1 THEN shade(wordY(i), wordX(i)) = 14
    DrawCell wordX(i), wordY(i)
    shade(wordY(i), wordX(i)) = keep
    SOUND 700, .5
    Pause .16
  NEXT
  atX = wordX(i): atY = wordY(i)
  DrawCell atX, atY
  seconds = seconds + HINTCOST
  Say "A word with" + STR$(LEN(hidden$(i))) + " letters begins here."
END SUB

SUB HideWord (w$, count)
  ' Tries places by chance until the word fits. count goes up if it does.
  FOR try = 1 TO 120
    way = INT(RND * ways)
    dx = WayX(way): dy = WayY(way)
    x = INT(RND * columns) + 1: y = INT(RND * rows) + 1
    endX = x + dx * (LEN(w$) - 1): endY = y + dy * (LEN(w$) - 1)
    IF endX >= 1 AND endX <= columns AND endY >= 1 AND endY <= rows THEN
      fits = -1
      FOR i = 1 TO LEN(w$)
        c$ = grid$(y + dy * (i - 1), x + dx * (i - 1))
        IF c$ <> "" AND c$ <> MID$(w$, i, 1) THEN fits = 0
      NEXT
      IF fits THEN
        FOR i = 1 TO LEN(w$)
          grid$(y + dy * (i - 1), x + dx * (i - 1)) = MID$(w$, i, 1)
        NEXT
        count = count + 1
        hidden$(count) = w$: found(count) = 0
        wordX(count) = x: wordY(count) = y: wordWay(count) = way
        EXIT SUB
      END IF
    END IF
  NEXT
END SUB

SUB ListWord (i)
  ' A word in the list on the right, with its colour and a line through it when found.
  y = 96 + i * 21
  LINE (446, y)-(620, y + 18), 0, BF
  IF found(i) THEN
    c = 4 + (i - 1) MOD 8
    LINE (448, y + 3)-STEP(10, 10), c, BF
    BigText 468, y, hidden$(i), 1, c
    LINE (466, y + 8)-STEP(LEN(hidden$(i)) * 8 + 2, 0), c
  ELSE
    LINE (448, y + 3)-STEP(10, 10), 13, B
    BigText 468, y, hidden$(i), 1, 15
  END IF
END SUB

SUB LoadFont
  ' Reads the shapes of the letters from the screen, for BigText.
  FOR across = 0 TO 7: bit(across) = 2 ^ (7 - across): NEXT
  PALETTE 8, 0                    ' Nobody sees this: black on black
  COLOR 8
  FOR char = 32 TO 126
    LOCATE 1, 1: PRINT CHR$(char);
    FOR down = 0 TO 15
      FOR across = 0 TO 7
        IF POINT(across, down) > 0 THEN shape(char, down) = shape(char, down) + bit(across)
      NEXT
    NEXT
  NEXT
  LOCATE 1, 1: PRINT " ";
END SUB

SUB MarkWord (i)
  ' Colours the squares of a word that is found.
  found(i) = -1
  FOR j = 0 TO LEN(hidden$(i)) - 1
    x = wordX(i) + WayX(wordWay(i)) * j: y = wordY(i) + WayY(wordWay(i)) * j
    shade(y, x) = 4 + (i - 1) MOD 8
    DrawCell x, y
    SOUND 400 + j * 60, .5
    Pause .04
  NEXT
  ListWord i
END SUB

FUNCTION Num$ (amount)
  ' A number as text without the space in front.
  Num$ = LTRIM$(STR$(amount))
END FUNCTION

FUNCTION OnLine (x, y)
  ' Is this square on the line from the marked letter to the cursor?
  OnLine = 0
  IF markX = 0 THEN EXIT FUNCTION
  IF x = markX AND y = markY THEN OnLine = -1: EXIT FUNCTION
  a = atX - markX: b = atY - markY
  IF a <> 0 AND b <> 0 AND ABS(a) <> ABS(b) THEN EXIT FUNCTION
  length = ABS(a): IF ABS(b) > length THEN length = ABS(b)
  far = ABS(x - markX): IF ABS(y - markY) > far THEN far = ABS(y - markY)
  IF far <= length AND x = markX + SGN(a) * far AND y = markY + SGN(b) * far THEN OnLine = -1
END FUNCTION

SUB Pause (s!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + s! AND TIMER >= t#
END SUB

SUB PlayGrid (again)
  RESTORE LevelData
  FOR i = 1 TO level: READ s$, columns, rows, words, ways: NEXT
  ChooseWords
  gridX = 228 - columns * CELL \ 2: gridY = 250 - rows * CELL \ 2
  atX = (columns + 1) \ 2: atY = (rows + 1) \ 2: markX = 0
  seconds = 0: shown = -1: count = 0
  CLS
  BigText 27, 15, "WORD HUNT", 3, 3
  BigText 24, 12, "WORD HUNT", 3, 14
  DrawGrid
  BigText 446, 76, theme$(0), 2, 14
  FOR i = 1 TO words: ListWord i: NEXT
  Center 320, 456, "Arrows  move     Space  first and last letter     Enter  hint     Esc  give up", 1, 13
  Say "Go to the first letter of a word and press Space."
  start# = TIMER
  early = PEN(0)                              ' Forget a second tap on the title

  DO
    k$ = PressedKey$
    oldX = atX: oldY = atY
    IF k$ = "tap" OR touching > 0 THEN FollowFinger k$, touching
    SELECT CASE k$
      CASE "left": IF atX > 1 THEN atX = atX - 1
      CASE "right": IF atX < columns THEN atX = atX + 1
      CASE "up": IF atY > 1 THEN atY = atY - 1
      CASE "down": IF atY < rows THEN atY = atY + 1
      CASE "space"
        IF markX = 0 THEN
          markX = atX: markY = atY
          DrawCell atX, atY
          SOUND 500, .5
          Say "Now go to its last letter and press Space."
        ELSE
          TakeWord count
        END IF
      CASE "enter", "h"
        IF markX > 0 THEN TakeWord count ELSE GiveHint
      CASE "esc"
        IF markX = 0 THEN EXIT DO
        Unmark
        Say "Never mind. Try another one."
    END SELECT
    IF atX <> oldX OR atY <> oldY THEN
      IF markX > 0 THEN                       ' The line has changed: draw the squares around it
        newX = atX: newY = atY
        FOR y = 1 TO rows
          FOR x = 1 TO columns
            atX = oldX: atY = oldY: was = OnLine(x, y)
            atX = newX: atY = newY
            IF was <> OnLine(x, y) THEN DrawCell x, y
          NEXT
        NEXT
      END IF
      DrawCell oldX, oldY
      DrawCell atX, atY
    END IF
    now# = TIMER
    IF now# < start# THEN start# = start# - 86400     ' Midnight
    IF now# - start# >= 1 AND seconds < 5999 THEN seconds = seconds + 1: start# = start# + 1
    IF seconds <> shown THEN
      shown = seconds
      LINE (500, 400)-(620, 432), 0, BF
      s$ = Clock$(seconds)
      BigText 616 - LEN(s$) * 16, 398, s$, 2, 15
    END IF
  LOOP UNTIL count = words

  atX = 0: DrawCell oldX, oldY
  IF count = words THEN
    PLAY "MB T180 L16 O3 C E G > C8 < G > L4 C"
    Say "Every word found in " + Clock$(seconds) + "!"
  ELSE
    SOUND 200, 2: SOUND 150, 3
    FOR i = 1 TO words
      IF found(i) = 0 THEN MarkWord i
    NEXT
    Say "You found" + STR$(count) + " of" + STR$(words) + ". Here are the others."
  END IF
  LINE (0, 452)-(639, 479), 0, BF
  Center 320, 456, "Enter  another one          Esc  go back", 1, 15
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0   ' Forget the keys and taps that came too early
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "enter" OR k$ = "esc" OR k$ = "tap"
  again = (k$ <> "esc")
END SUB

FUNCTION PressedKey$
  ' INKEY$ with names for the keys that have no letter, and "tap" for a tap or a click.
  k$ = INKEY$
  SELECT CASE k$
    CASE CHR$(0) + "H": k$ = "up"
    CASE CHR$(0) + "P": k$ = "down"
    CASE CHR$(0) + "K": k$ = "left"
    CASE CHR$(0) + "M": k$ = "right"
    CASE CHR$(13): k$ = "enter"
    CASE CHR$(27): k$ = "esc"
    CASE " ": k$ = "space"
    CASE ELSE: k$ = LCASE$(k$)
  END SELECT
  IF k$ = "" THEN IF PEN(0) THEN k$ = "tap": tapX = PEN(1): tapY = PEN(2)
  PressedKey$ = k$
END FUNCTION

SUB ReadThemes
  RESTORE ThemeData
  DO
    READ s$
    IF s$ = "*" THEN EXIT DO
    themes = themes + 1
    theme$(themes) = s$
    themeFrom(themes) = count + 1
    DO
      READ s$
      IF s$ = "*" THEN EXIT DO
      count = count + 1
      pool$(count) = UCASE$(s$)
    LOOP
    themeTo(themes) = count
  LOOP
END SUB

SUB Say (s$)
  LINE (0, 433)-(440, 451), 0, BF
  Center 228, 434, s$, 1, 14
END SUB

SUB SetColours
  RESTORE ColourData
  FOR i = 0 TO 15
    READ r, g, b
    PALETTE i, 65536 * b + 256 * g + r
  NEXT
END SUB

SUB TakeWord (count)
  ' The line from the marked letter to the cursor: is it one of the words?
  a = atX - markX: b = atY - markY
  length = ABS(a): IF ABS(b) > length THEN length = ABS(b)
  hit = 0
  IF a = 0 OR b = 0 OR ABS(a) = ABS(b) THEN
    s$ = "": back$ = ""
    FOR i = 0 TO length
      c$ = grid$(markY + SGN(b) * i, markX + SGN(a) * i)
      s$ = s$ + c$: back$ = c$ + back$
    NEXT
    FOR i = 1 TO words
      IF found(i) = 0 AND (hidden$(i) = s$ OR hidden$(i) = back$) THEN hit = i
    NEXT
  END IF
  startX = markX: startY = markY
  Unmark
  IF hit = 0 THEN
    SOUND 110, 3
    Say "That is not one of the words."
  ELSE
    ' It counts from either end, and also where the same letters stand by chance.
    IF hidden$(hit) = back$ THEN startX = atX: startY = atY: a = -a: b = -b
    wordX(hit) = startX: wordY(hit) = startY
    FOR i = 0 TO 7
      IF WayX(i) = SGN(a) AND WayY(i) = SGN(b) THEN wordWay(hit) = i
    NEXT
    MarkWord hit
    count = count + 1
    Say hidden$(hit) + "! " + Num$(words - count) + " to go."
  END IF
END SUB

SUB TitleScreen
  ' Leaves the chosen level, or 0 to stop.
  CLS
  columns = 14: rows = 4: gridX = 124: gridY = 34: atX = 0: markX = 0
  s$ = "KATHESLIMPONTAREWORDSUNEBIDOLNICOKITHUNTILOPSEVTYFOVEDUM"
  FOR y = 1 TO rows
    FOR x = 1 TO columns
      grid$(y, x) = MID$(s$, (y - 1) * columns + x, 1): shade(y, x) = 0
    NEXT
  NEXT
  DrawGrid
  Center 320, 172, "Words hide in the letters. Can you find them all?", 1, 15
  RESTORE LevelData
  FOR i = 1 TO 3
    READ level$, a, b, c, d
    s$ = LTRIM$(STR$(c)) + " words"
    IF d = 2 THEN s$ = s$ + ", across and down"
    IF d = 4 THEN s$ = s$ + ", slanting too"
    IF d = 8 THEN s$ = s$ + ", also backwards"
    BigText 290, 217 + i * 50, s$, 1, 15
    BigText 156, 209 + i * 50, level$, 2, 13
  NEXT
  Center 320, 444, "Up Down  level      Left Right  theme      Enter  start      Esc  stop", 1, 13
  IF level = 0 THEN level = 1
  FOR x = 3 TO 6: shade(2, x) = 5: DrawCell x, 2: SOUND 300 + x * 60, .5: Pause .06: NEXT
  FOR x = 9 TO 12: shade(3, x) = 7: DrawCell x, 3: SOUND 300 + x * 60, .5: Pause .06: NEXT
  DO
    FOR i = 1 TO 3
      c = 13: IF i = level THEN c = 14
      FOR j = 0 TO 1
        IF i = level THEN c2 = c ELSE c2 = 0
        IF j = 0 THEN c2 = c
        LINE (140 + j, 202 + i * 50 + j)-(500 - j, 244 + i * 50 - j), c2, B
      NEXT
    NEXT
    LINE (160, 206)-(480, 238), 0, BF
    s$ = "Any theme": IF theme <= themes THEN s$ = theme$(theme)
    Center 320, 206, "< " + s$ + " >", 2, 11
    k$ = WaitKey$
    SELECT CASE k$
      CASE "up": IF level > 1 THEN level = level - 1: SOUND 500, .4
      CASE "down": IF level < 3 THEN level = level + 1: SOUND 600, .4
      CASE "left": theme = theme - 1: IF theme < 1 THEN theme = themes + 1
      CASE "right": theme = theme MOD (themes + 1) + 1
      CASE "enter", "space": RANDOMIZE TIMER: EXIT SUB
      CASE "tap"                              ' On a level, or on one side of the theme
        i = (tapY - 198) \ 50
        IF i >= 1 AND i <= 3 AND tapX >= 130 AND tapX < 510 THEN level = i: RANDOMIZE TIMER: EXIT SUB
        IF i = 0 AND tapY >= 190 THEN
          IF tapX < 320 THEN theme = theme - 1 ELSE theme = theme + 1
          IF theme < 1 THEN theme = themes + 1
          IF theme > themes + 1 THEN theme = 1
        END IF
      CASE "esc": level = 0: EXIT SUB
    END SELECT
  LOOP
END SUB

SUB Unmark
  ' Takes the orange line away.
  x1 = markX: y1 = markY
  FOR y = 1 TO rows
    FOR x = 1 TO columns
      markX = x1: markY = y1
      IF OnLine(x, y) THEN markX = 0: DrawCell x, y
    NEXT
  NEXT
  markX = 0
END SUB

FUNCTION WaitKey$
  DO: k$ = PressedKey$: LOOP WHILE k$ = ""
  WaitKey$ = k$
END FUNCTION

FUNCTION WayX (way)
  ' The eight ways: right, down, slanting down and up, and the same backwards.
  WayX = VAL(MID$(" 1 0 1 1-1 0-1-1", way * 2 + 1, 2))
END FUNCTION

FUNCTION WayY (way)
  WayY = VAL(MID$(" 0 1 1-1 0-1-1 1", way * 2 + 1, 2))
END FUNCTION
