' Title: Secret Code
' Kind: Puzzles
' About: Find the hidden row of colors. Every try gives you a hint.
' Keys: Up and Down change a color, Left and Right go to the next place, Enter checks. Esc goes back.
' Touch: Tap a color to add it, or a place to change it. Enter checks the row. Buttons: enter, space
DEFINT A-Z
CONST TRIES = 10              ' Try 7 for a hard game. There is room for 10
CONST ROWHIGH = 34            ' Dots from one row to the next
CONST FIRSTROW = 122          ' The middle of the first row

' The levels: name, places, colours (up to 8), and 1 if a colour can come twice
LevelData:
DATA "Easy", 4, 6, 0, "four different colors of six"
DATA "Normal", 4, 6, 1, "colors can repeat"
DATA "Hard", 5, 8, 1, "five places and eight colors"

DIM SHARED shape(32 TO 126, 15), bit(8)       ' Letters for BigText
DIM SHARED level, level$(3), about$(3), best(3)
DIM SHARED places, colours, twice             ' The level that is played
DIM SHARED tapX, tapY                         ' Where the screen was touched
DIM SHARED code(1 TO 5), guess(TRIES, 1 TO 5)
DIM SHARED fits(4095), remaining&                  ' Which codes agree with all hints

SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
LoadBest
LoadFont
SetColours
level = 1
DO
  TitleScreen
  IF level = 0 THEN EXIT DO
  DO
    PlayGame again
  LOOP WHILE again
LOOP
SCREEN 0
PRINT "Thanks for playing Secret Code."
END

' Red, green and blue, from 0 to 63, for each of the sixteen colours.
' Numbers 1 to 8 are the pegs.
ColourData:
DATA 7,7,14,  58,11,12,  62,34,6,  62,57,14,  14,46,18,  12,50,55,  17,27,62,  42,17,54
DATA 62,38,52,  31,19,11,  17,9,5,  42,28,17,  3,3,7,  42,45,56,  63,54,18,  63,63,63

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

SUB CheckGuess (try, exact, near)
  ' exact: pegs in the right place. near: right colours in another place.
  DIM inCode(8), inGuess(8)
  exact = 0: near = 0
  FOR i = 1 TO places
    IF guess(try, i) = code(i) THEN
      exact = exact + 1
    ELSE
      inCode(code(i)) = inCode(code(i)) + 1
      inGuess(guess(try, i)) = inGuess(guess(try, i)) + 1
    END IF
  NEXT
  FOR c = 1 TO colours
    IF inCode(c) < inGuess(c) THEN near = near + inCode(c) ELSE near = near + inGuess(c)
  NEXT
END SUB

SUB CountCodes (try, exact, near)
  ' Goes through all codes and drops those that would have given another hint.
  ' With try = 0 it only finds out which codes there are. The hard level has too many.
  IF places > 4 THEN EXIT SUB
  DIM real(5)
  FOR i = 1 TO places: real(i) = code(i): NEXT
  remaining& = 0
  FOR n = 0 TO colours ^ places - 1
    rest = n
    IF try = 0 THEN fits(n) = -1
    IF fits(n) THEN
      FOR i = 1 TO places
        code(i) = rest MOD colours + 1
        rest = rest \ colours
        IF try = 0 AND twice = 0 THEN
          FOR j = 1 TO i - 1
            IF code(i) = code(j) THEN fits(n) = 0
          NEXT
        END IF
      NEXT
      IF try > 0 THEN
        CheckGuess try, r, w
        IF r <> exact OR w <> near THEN fits(n) = 0
      END IF
      remaining& = remaining& - fits(n)
    END IF
  NEXT
  FOR i = 1 TO places: code(i) = real(i): NEXT
END SUB

SUB DrawHints (try, exact, near)
  ' Gold for the right place, white for the right colour, a small hole for nothing.
  y = FIRSTROW + (try - 1) * ROWHIGH
  FOR i = 1 TO places
    x = 318 + ((i - 1) MOD 3) * 20
    hy = y - 8 + ((i - 1) \ 3) * 16
    c = 10
    IF i <= exact + near THEN c = 15
    IF i <= exact THEN c = 14
    r = 6: IF c = 10 THEN r = 3
    CIRCLE (x, hy), r, c: PAINT (x, hy), c, c
    IF c <> 10 THEN SOUND 500 + c * 20 + i * 40, 1: Pause .12
  NEXT
END SUB

SUB DrawPeg (x, y, c)
  ' A round peg with its number, or an empty hole for c = 0.
  LINE (x - 15, y - 15)-(x + 15, y + 15), 9, BF
  IF c = 0 THEN
    CIRCLE (x, y), 6, 10: PAINT (x, y), 10, 10
  ELSE
    CIRCLE (x + 1, y + 2), 13, 10: PAINT (x + 1, y + 2), 10, 10
    CIRCLE (x, y), 13, c: PAINT (x, y), c, c
    LINE (x - 7, y - 7)-(x - 4, y - 5), 15, BF
    BigText x - 3, y - 6, Num$(c), 1, 12
  END IF
END SUB

SUB DrawRow (try)
  y = FIRSTROW + (try - 1) * ROWHIGH
  FOR i = 1 TO places
    DrawPeg PlaceX(i), y, guess(try, i)
  NEXT
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "CODE.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "CODE.DAT" FOR INPUT AS #1
  FOR i = 1 TO 3
    IF NOT EOF(1) THEN INPUT #1, best(i)
  NEXT
  CLOSE #1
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

FUNCTION Num$ (amount)
  ' A number as text without the space in front.
  Num$ = LTRIM$(STR$(amount))
END FUNCTION

SUB Pause (s!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + s! AND TIMER >= t#
END SUB

FUNCTION PlaceX (i)
  PlaceX = 88 + (i - 1) * 42 + (5 - places) * 21
END FUNCTION

SUB PlayGame (again)
  RESTORE LevelData
  FOR i = 1 TO level
    READ s$, places, colours, twice, s$
  NEXT
  FOR try = 1 TO TRIES
    FOR i = 1 TO 5: guess(try, i) = 0: NEXT
  NEXT
  FOR i = 1 TO places                         ' The secret
    DO
      code(i) = INT(RND * colours) + 1
      used = 0
      FOR j = 1 TO i - 1
        IF code(j) = code(i) THEN used = -1
      NEXT
    LOOP WHILE used AND twice = 0
  NEXT

  CLS
  BigText 27, 13, "SECRET CODE", 2, 12
  BigText 24, 10, "SECRET CODE", 2, 14
  LINE (24, 54)-(392, 456), 11, BF
  LINE (28, 58)-(388, 452), 9, BF
  LINE (28, 100)-(388, 102), 10, BF
  FOR try = 1 TO TRIES
    s$ = Num$(try)
    BigText 60 - LEN(s$) * 8, FIRSTROW + (try - 1) * ROWHIGH - 8, s$, 1, 11
    DrawRow try
    IF try > 1 THEN LINE (40, FIRSTROW + (try - 1) * ROWHIGH - 17)-STEP(336, 0), 10
  NEXT
  FOR i = 1 TO places                         ' The lid over the secret
    LINE (PlaceX(i) - 17, 63)-STEP(34, 32), 10, BF
    BigText PlaceX(i) - 7, 64, "?", 2, 14
  NEXT
  ShowPanel
  CountCodes 0, 0, 0
  ShowLeft

  try = 1: place = 1: won = 0
  DO
    y = FIRSTROW + (try - 1) * ROWHIGH
    LINE (PlaceX(place) - 16, y - 16)-STEP(32, 32), 15, B
    k$ = WaitKey$
    LINE (PlaceX(place) - 16, y - 16)-STEP(32, 32), 9, B
    IF k$ = "tap" THEN k$ = Tapped$(place)
    c = guess(try, place)
    SELECT CASE k$
      CASE "left": place = place - 1: IF place < 1 THEN place = places
      CASE "right": place = place + 1: IF place > places THEN place = 1
      CASE "up", "down"
        IF k$ = "up" THEN c = c MOD colours + 1 ELSE c = c - 1
        IF c < 1 THEN c = colours
        guess(try, place) = c
        DrawPeg PlaceX(place), y, c
        SOUND 300 + c * 40, .3
      CASE "1" TO "8"
        IF LEN(k$) = 1 AND VAL(k$) <= colours THEN
          guess(try, place) = VAL(k$)
          DrawRow try
          SOUND 300 + VAL(k$) * 40, .3
          IF place < places THEN place = place + 1
        END IF
      CASE "space"                            ' The last try again, to change a bit of it
        IF try > 1 THEN
          FOR i = 1 TO places: guess(try, i) = guess(try - 1, i): NEXT
          DrawRow try
          SOUND 400, .5
        END IF
      CASE "enter"
        empty = 0
        FOR i = places TO 1 STEP -1
          IF guess(try, i) = 0 THEN empty = i
        NEXT
        IF empty > 0 THEN
          place = empty
          SOUND 110, 2
        ELSE
          CheckGuess try, exact, near
          DrawHints try, exact, near
          CountCodes try, exact, near
          ShowLeft
          won = (exact = places)
          try = try + 1
          place = 1
        END IF
      CASE "esc": again = 0: EXIT SUB
    END SELECT
  LOOP UNTIL won OR try > TRIES
  ShowEnd won, try - 1, again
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

SUB SaveBest
  OPEN "CODE.DAT" FOR OUTPUT AS #1
  FOR i = 1 TO 3: PRINT #1, best(i): NEXT
  CLOSE #1
END SUB

SUB SetColours
  RESTORE ColourData
  FOR i = 0 TO 15
    READ r, g, b
    PALETTE i, 65536 * b + 256 * g + r
  NEXT
END SUB

SUB ShowEnd (won, used, again)
  FOR i = 1 TO places                         ' The lid opens
    LINE (PlaceX(i) - 17, 63)-STEP(34, 32), 9, BF
    DrawPeg PlaceX(i), 79, code(i)
    SOUND 300 + i * 80, 2
    Pause .3
  NEXT
  LINE (408, 300)-(639, 479), 0, BF
  LINE (408, 300)-(620, 456), 14, B
  IF won THEN
    PLAY "MB T180 L16 O3 C E G > C8 < G > L4 C"
    IF best(level) = 0 OR used < best(level) THEN best(level) = used: SaveBest
    Center 514, 314, "FOUND IT!", 2, 14
    s$ = "It took you" + STR$(used) + " tries."
    IF used = 1 THEN s$ = "At the first try!"
  ELSE
    PLAY "MB T120 L8 O2 G E C < L4 G"
    Center 514, 314, "NOT FOUND", 2, 1
    s$ = "Look at the code above."
  END IF
  Center 514, 358, s$, 1, 15
  BigText 446, 398, "Enter  play again", 1, 13
  BigText 446, 420, "Esc    go back", 1, 13
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0   ' Forget the keys and taps that came too early
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "enter" OR k$ = "esc" OR k$ = "tap"
  again = (k$ <> "esc")
END SUB

SUB ShowLeft
  IF places > 4 THEN EXIT SUB
  LINE (408, 254)-(639, 290), 0, BF
  s$ = LTRIM$(STR$(remaining&))
  BigText 408, 252, s$, 2, 15
  t$ = "codes still fit": IF remaining& = 1 THEN t$ = "code still fits"
  BigText 416 + LEN(s$) * 16, 260, t$, 1, 13
END SUB

SUB ShowPanel
  BigText 408, 54, "The colors", 1, 13
  LINE (408, 74)-(604, 110 + ((colours - 1) \ 4) * 34), 9, BF
  FOR i = 1 TO colours
    x = 432 + ((i - 1) MOD 4) * 49: y = 92 + ((i - 1) \ 4) * 34
    DrawPeg x, y, i
  NEXT
  CIRCLE (414, 174), 6, 14: PAINT (414, 174), 14, 14
  BigText 428, 166, "right place", 1, 15
  CIRCLE (414, 196), 6, 15: PAINT (414, 196), 15, 15
  BigText 428, 188, "right color,", 1, 15
  BigText 428, 204, "but another place", 1, 15
  BigText 408, 312, "Up Down     change", 1, 13
  BigText 408, 332, "Left Right  next place", 1, 13
  BigText 408, 352, "Enter       check", 1, 13
  BigText 408, 372, "Space       copy last try", 1, 13
  BigText 408, 392, "Esc         go back", 1, 13
  IF best(level) > 0 THEN BigText 408, 432, "Your best:" + STR$(best(level)) + " tries", 1, 14
END SUB

FUNCTION Tapped$ (place)
  ' A tap on a color is the same as its number. A tap on the board goes to the nearest place.
  IF tapX >= 400 THEN
    c = ((tapY - 75) \ 34) * 4 + (tapX - 408) \ 49 + 1
    IF tapY > 60 AND tapY < 144 AND tapX < 604 AND c <= colours THEN Tapped$ = Num$(c)
  ELSEIF tapY > 102 AND tapX < 300 THEN
    place = (tapX - PlaceX(1) + 63) \ 42
    IF place < 1 THEN place = 1
    IF place > places THEN place = places
  END IF
END FUNCTION

SUB TitleScreen
  ' Leaves the chosen level, or 0 to stop.
  CLS
  Center 325, 33, "SECRET CODE", 5, 12
  Center 320, 28, "SECRET CODE", 5, 14
  LINE (112, 124)-(528, 180), 11, BF
  LINE (116, 128)-(524, 176), 9, BF
  Center 320, 204, "A row of colors is hidden. Guess it, and small pegs tell you", 1, 13
  Center 320, 222, "how many colors are right and how many are in the right place.", 1, 13
  Center 320, 444, "Up and Down choose     Enter starts     Esc stops", 1, 13
  RESTORE LevelData
  FOR i = 1 TO 3: READ level$(i), a, b, c, about$(i): NEXT
  IF level = 0 THEN level = 1
  DO
    FOR i = 1 TO 3
      y = 262 + (i - 1) * 56
      c = 13: IF i = level THEN c = 14
      LINE (120, y)-(520, y + 44), 0, BF
      LINE (120, y)-(520, y + 44), c, B
      IF i = level THEN LINE (121, y + 1)-(519, y + 43), c, B
      BigText 138, y + 7, level$(i), 2, c
      BigText 254, y + 15, about$(i), 1, 15
    NEXT
    DO                                        ' The pegs change until a key comes
      n = n + 1
      DrawPeg 144 + (n * 3 MOD 8) * 50, 152, INT(RND * 8) + 1
      t# = TIMER
      DO: k$ = PressedKey$: LOOP WHILE k$ = "" AND TIMER < t# + .15 AND TIMER >= t#
    LOOP WHILE k$ = ""
    SELECT CASE k$
      CASE "up", "left": IF level > 1 THEN level = level - 1: SOUND 500, .4
      CASE "down", "right": IF level < 3 THEN level = level + 1: SOUND 600, .4
      CASE "1", "2", "3": level = VAL(k$)
      CASE "enter", "space": RANDOMIZE TIMER: EXIT SUB
      CASE "tap"
        i = (tapY - 200) \ 56                 ' The nearest of the three signs
        IF i >= 1 AND i <= 3 THEN level = i: RANDOMIZE TIMER: EXIT SUB
      CASE "esc": level = 0: EXIT SUB
    END SELECT
  LOOP
END SUB

FUNCTION WaitKey$
  DO: k$ = PressedKey$: LOOP WHILE k$ = ""
  WaitKey$ = k$
END FUNCTION
