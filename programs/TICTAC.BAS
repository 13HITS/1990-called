' Title: Tic-Tac-Toe
' Kind: Board and cards
' About: Three in a row, against an easy or an unbeatable opponent.
' Keys: Arrows move, Enter or Space plays. Esc goes back, and ends the game at the menu.
' Touch: Tap a square to put your cross there.
DEFINT A-Z

' Things to try: other colours in SetColours, a thicker BRUSH, a cleverer PickEasy.
CONST CELL = 108                ' The size of a square, in pixels
CONST BOARDX = 158, BOARDY = 88 ' Where the board starts
CONST REACH = 32                ' How far a mark goes from the middle of its square
CONST BRUSH = 6                 ' How thick the marks are

CONST NOBODY = 0, YOU = 1, COMPUTER = 2, DRAWN = 3
CONST EASY = 1, UNBEATABLE = 2, GIVEUP = 0

' The colours. Their looks are set in SetColours.
CONST HIDDEN = 1, PANEL = 2, GRID = 3, CROSS = 4, NOUGHT = 5, GREY = 7, SHINE = 9, GOLD = 14, WHITE = 15

DIM SHARED square(1 TO 9)               ' What is in each square: NOBODY, YOU or COMPUTER
DIM SHARED way(1 TO 8, 1 TO 3)          ' The eight ways to have three in a row
DIM SHARED font(32 TO 126, 0 TO 15)     ' The shapes of the letters
DIM SHARED wins(1 TO 3)                 ' Rounds won by you and the computer, and drawn
DIM SHARED tapX, tapY                                   ' Where the screen was touched

FOR i = 1 TO 8
  READ way(i, 1), way(i, 2), way(i, 3)
NEXT
DATA 1, 2, 3,  4, 5, 6,  7, 8, 9
DATA 1, 4, 7,  2, 5, 8,  3, 6, 9
DATA 1, 5, 9,  3, 5, 7

SCREEN 12
PEN ON
LoadFont
SetColours
level = EASY
DO
  ChooseLevel level
  IF level = GIVEUP THEN EXIT DO
  ERASE wins
  starts = YOU
  DO
    PlayRound level, starts, k$
    starts = 3 - starts                 ' The other one starts the next round
  LOOP UNTIL k$ = CHR$(27)
LOOP
SCREEN 0: WIDTH 80
PRINT "Thanks for playing."
END

' Plays one round. Afterwards k$ is the key that was pressed: Esc for the menu, anything else for another round.
SUB PlayRound (level, starts, k$)
  ERASE square
  DrawTable level
  turn = starts
  at = 5                                ' The square under the cursor
  FOR move = 1 TO 9
    IF turn = YOU THEN
      Message "Your move", GOLD
      PickYourself at
      IF at = GIVEUP THEN k$ = CHR$(27): EXIT SUB
      pick = at
    ELSE
      Message "The computer is thinking", GREY
      Pause .5
      IF level = EASY THEN pick = PickEasy ELSE pick = PickBest
    END IF
    square(pick) = turn
    SOUND 300 + turn * 150, 1
    DrawMark pick, turn, .012
    IF Winner <> NOBODY THEN EXIT FOR
    turn = 3 - turn
  NEXT

  result = Winner
  IF result = NOBODY THEN result = DRAWN
  wins(result) = wins(result) + 1
  DrawScores
  SELECT CASE result
    CASE YOU
      Message "You win!   Enter: next round   Esc: menu", GOLD
      PLAY "MB T180 L16 O4 C E G > L8 C"
    CASE COMPUTER
      Message "The computer wins.   Enter: next round   Esc: menu", WHITE
      PLAY "MB T140 L8 O3 G E L4 C"
    CASE DRAWN
      Message "Nobody wins.   Enter: next round   Esc: menu", WHITE
      PLAY "MB T160 L16 O3 E C E C"
  END SELECT
  IF result <> DRAWN THEN ShowLine
  Pause .4
  DO WHILE INKEY$ <> "": LOOP           ' Forget the keys that were pressed too early
  i = PEN(0)                            ' And the taps
  DO                                    ' Let the winning line glow until a key is pressed
    glow = 40 + 23 * SIN(TIMER * 6)
    PALETTE SHINE, 65536 * 14 + 256 * glow + 63
    k$ = INKEY$
    IF PEN(0) THEN k$ = CHR$(13)        ' A tap goes on, too
  LOOP UNTIL k$ = CHR$(27) OR k$ = CHR$(13) OR k$ = " "
END SUB

' You choose an empty square with the cursor. It gives GIVEUP if you press Esc.
SUB PickYourself (at)
  x = PEN(0)                            ' Forget taps from before the computer's move
  DO
    DrawCursor at, GOLD
    k$ = KeyOrTap$
    DrawCursor at, 0
    IF k$ = "TAP" AND tapX >= BOARDX AND tapY >= BOARDY THEN
      row = (tapY - BOARDY) \ CELL: column = (tapX - BOARDX) \ CELL
      IF row < 3 AND column < 3 THEN at = row * 3 + column + 1: k$ = CHR$(13)
    END IF
    column = (at - 1) MOD 3
    row = (at - 1) \ 3
    SELECT CASE k$
      CASE CHR$(0) + "H": row = (row + 2) MOD 3
      CASE CHR$(0) + "P": row = (row + 1) MOD 3
      CASE CHR$(0) + "K": column = (column + 2) MOD 3
      CASE CHR$(0) + "M": column = (column + 1) MOD 3
      CASE CHR$(27): at = GIVEUP: EXIT SUB
      CASE CHR$(13), " "
        IF square(at) = NOBODY THEN EXIT SUB
        SOUND 110, 2                    ' That square is taken
    END SELECT
    at = row * 3 + column + 1
  LOOP
END SUB

' The easy opponent wins if it can, sometimes stops you, and otherwise plays anywhere.
FUNCTION PickEasy
  pick = Finish(COMPUTER)
  IF pick = 0 AND RND < .5 THEN pick = Finish(YOU)
  DO WHILE pick = 0
    try = INT(RND * 9) + 1
    IF square(try) = NOBODY THEN pick = try
  LOOP
  PickEasy = pick
END FUNCTION

' The square that gives this player three in a row, or 0.
FUNCTION Finish (player)
  found = 0
  FOR i = 1 TO 9
    IF square(i) = NOBODY THEN
      square(i) = player
      IF Winner = player THEN found = i
      square(i) = NOBODY
    END IF
  NEXT
  Finish = found
END FUNCTION

' The unbeatable opponent tries every move, every answer to it, every answer to that, up to the end of the game.
FUNCTION PickBest
  empty = 0
  FOR i = 1 TO 9
    IF square(i) = NOBODY THEN empty = empty + 1
  NEXT
  IF empty = 9 THEN PickBest = INT(RND * 5) * 2 + 1: EXIT FUNCTION  ' A corner or the middle

  best = -100
  FOR i = 1 TO 9
    IF square(i) = NOBODY THEN
      square(i) = COMPUTER
      worth = -Outcome(YOU, 1, -100, 100)
      square(i) = NOBODY
      IF worth > best THEN
        best = worth: same = 1: pick = i
      ELSEIF worth = best THEN          ' Of moves that are equally good, each has the same chance
        same = same + 1
        IF RND < 1 / same THEN pick = i
      END IF
    END IF
  NEXT
  PickBest = pick
END FUNCTION

' How the game ends for this player if both play as well as they can: more than 0 is a win, 0 a draw.
' It calls itself for every answer. Nothing better than most is needed, so it stops there.
FUNCTION Outcome (player, depth, least, most)
  IF Winner <> NOBODY THEN Outcome = depth - 20: EXIT FUNCTION     ' The other one has just won
  best = -100
  floor = least
  FOR i = 1 TO 9
    IF square(i) = NOBODY THEN
      square(i) = player
      worth = -Outcome(3 - player, depth + 1, -most, -floor)
      square(i) = NOBODY
      IF worth > best THEN best = worth
      IF best > floor THEN floor = best
      IF floor >= most THEN EXIT FOR
    END IF
  NEXT
  IF best = -100 THEN best = 0          ' The board is full
  Outcome = best
END FUNCTION

' Who has three in a row, if anybody.
FUNCTION Winner
  Winner = NOBODY
  FOR i = 1 TO 8
    who = square(way(i, 1))
    IF who <> NOBODY THEN
      IF who = square(way(i, 2)) AND who = square(way(i, 3)) THEN Winner = who: EXIT FUNCTION
    END IF
  NEXT
END FUNCTION

' The menu. Up and Down change the level.
SUB ChooseLevel (level)
  CLS
  DrawTitle 60
  FOR i = 0 TO 4                        ' A row of marks as an ornament
    IF i MOD 2 = 0 THEN BigCross 160 + i * 80, 190, CROSS, 0 ELSE BigNought 160 + i * 80, 190, NOUGHT, 0
  NEXT
  Centre 28, "Up and Down choose, Enter starts, Esc ends", GREY
  IF level = GIVEUP THEN level = EASY
  DO
    DrawChoice 270, "Easy opponent", level = EASY
    DrawChoice 330, "Unbeatable opponent", level = UNBEATABLE
    k$ = KeyOrTap$
    SELECT CASE k$
      CASE "TAP"
        i = (tapY - 205) \ 60
        IF i >= 1 AND i <= 2 AND tapX >= 150 AND tapX <= 490 THEN level = i: k$ = CHR$(13)
      CASE CHR$(0) + "H", CHR$(0) + "P": level = 3 - level: SOUND 500, .5
      CASE CHR$(27): level = GIVEUP
    END SELECT
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR level = GIVEUP
  RANDOMIZE TIMER
END SUB

' Waits for a key or a tap. A tap or a click arrives as the touch of a light pen, and gives "TAP".
FUNCTION KeyOrTap$
  DO
    k$ = INKEY$
    IF PEN(0) THEN tapX = PEN(1): tapY = PEN(2): k$ = "TAP"
  LOOP WHILE k$ = ""
  KeyOrTap$ = k$
END FUNCTION

SUB DrawChoice (y, text$, chosen)
  c = PANEL: ink = GREY
  IF chosen THEN c = GOLD: ink = HIDDEN
  LINE (150, y)-(490, y + 44), c, BF
  DrawText 320 - LEN(text$) * 8, y + 6, text$, 2, ink
END SUB

SUB DrawTable (level)
  CLS
  DrawTitle 20
  LINE (0, BOARDY)-(BOARDX - 20, BOARDY + CELL * 3), PANEL, BF
  LINE (BOARDX + CELL * 3 + 20, BOARDY)-(639, BOARDY + CELL * 3), PANEL, BF
  FOR i = 1 TO 2
    LINE (BOARDX + i * CELL - 2, BOARDY)-STEP(3, CELL * 3), GRID, BF
    LINE (BOARDX, BOARDY + i * CELL - 2)-STEP(CELL * 3, 3), GRID, BF
  NEXT
  DrawText 45, 110, "YOU", 2, CROSS
  BigCross 69, 190, CROSS, 0
  DrawText 507, 110, "COMPUTER", 2, NOUGHT
  BigNought 571, 190, NOUGHT, 0
  DrawText 45, 340, "DRAWN", 1, GREY
  IF level = EASY THEN t$ = "easy" ELSE t$ = "unbeatable"
  DrawText 571 - LEN(t$) * 4, 340, t$, 1, GREY
  DrawScores
  Centre 30, "Arrows move   Enter plays   Esc: menu", GREY
END SUB

SUB DrawScores
  LINE (20, 240)-(118, 320), PANEL, BF
  LINE (522, 240)-(620, 320), PANEL, BF
  LINE (95, 340)-(125, 356), PANEL, BF
  n$ = LTRIM$(STR$(wins(YOU))): DrawText 69 - LEN(n$) * 16, 248, n$, 4, WHITE
  n$ = LTRIM$(STR$(wins(COMPUTER))): DrawText 571 - LEN(n$) * 16, 248, n$, 4, WHITE
  DrawText 95, 340, LTRIM$(STR$(wins(DRAWN))), 1, WHITE
END SUB

SUB DrawTitle (y)
  DrawText 191, y + 3, "TIC-TAC-TOE", 3, GRID
  DrawText 188, y, "TIC", 3, CROSS
  DrawText 260, y, "-   -", 3, WHITE: DrawText 284, y, "TAC", 3, NOUGHT
  DrawText 380, y, "TOE", 3, CROSS
END SUB

SUB DrawCursor (at, c)
  x = BOARDX + ((at - 1) MOD 3) * CELL
  y = BOARDY + ((at - 1) \ 3) * CELL
  FOR i = 8 TO 10
    LINE (x + i, y + i)-(x + CELL - i, y + CELL - i), c, B
  NEXT
END SUB

SUB DrawMark (at, player, slow!)
  x = BOARDX + ((at - 1) MOD 3) * CELL + CELL \ 2
  y = BOARDY + ((at - 1) \ 3) * CELL + CELL \ 2
  IF player = YOU THEN BigCross x, y, CROSS, slow! ELSE BigNought x, y, NOUGHT, slow!
END SUB

' Draws the winning line in the colour that glows.
SUB ShowLine
  FOR i = 1 TO 8
    who = square(way(i, 1))
    IF who <> NOBODY AND who = square(way(i, 2)) AND who = square(way(i, 3)) THEN
      FOR j = 1 TO 3
        x = BOARDX + ((way(i, j) - 1) MOD 3) * CELL + CELL \ 2
        y = BOARDY + ((way(i, j) - 1) \ 3) * CELL + CELL \ 2
        IF who = YOU THEN BigCross x, y, SHINE, 0 ELSE BigNought x, y, SHINE, 0
      NEXT
    END IF
  NEXT
END SUB

' A cross and a nought, made of many discs, as with a brush. A wait after each step shows them being drawn.
SUB BigCross (x, y, c, slow!)
  FOR stroke = 1 TO -1 STEP -2
    FOR i = -REACH TO REACH STEP 4
      Disc x + i * stroke, y + i, BRUSH, c
      IF slow! > 0 THEN Pause slow!
    NEXT
  NEXT
END SUB

SUB BigNought (x, y, c, slow!)
  FOR angle! = 0 TO 6.28 STEP .13
    Disc x + REACH * SIN(angle!), y - REACH * COS(angle!), BRUSH, c
    IF slow! > 0 THEN Pause slow!
  NEXT
END SUB

SUB Disc (x, y, radius, c)
  FOR i = -radius TO radius
    half = SQR(radius * radius - i * i)
    LINE (x - half, y + i)-(x + half, y + i), c
  NEXT
END SUB

SUB Message (text$, c)
  Centre 28, SPACE$(30 - LEN(text$) \ 2) + text$ + SPACE$(30 - LEN(text$) \ 2), c
END SUB

SUB Centre (row, text$, c)
  COLOR c
  LOCATE row, 41 - LEN(text$) \ 2
  PRINT text$;
END SUB

SUB Pause (seconds!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + seconds!
END SUB

' Red, green and blue go from 0 to 63. Colour 0 is the background, also behind printed text.
SUB SetColours
  Shade 0, 5, 7, 17
  Shade HIDDEN, 5, 7, 17
  Shade PANEL, 9, 12, 26
  Shade GRID, 20, 27, 48
  Shade CROSS, 63, 24, 28
  Shade NOUGHT, 16, 52, 56
  Shade GREY, 38, 42, 52
  Shade SHINE, 63, 40, 14
  Shade GOLD, 63, 51, 14
  Shade WHITE, 62, 62, 60
END SUB

SUB Shade (c, r, g, b)
  PALETTE c, 65536 * b + 256 * g + r
END SUB

' Prints every letter once and remembers which dots it has. All colours are black until SetColours, so nobody sees it.
SUB LoadFont
  FOR i = 0 TO 15: PALETTE i, 0: NEXT
  COLOR 15
  FOR letter = 32 TO 126
    LOCATE 1, 1: PRINT CHR$(letter);
    FOR row = 0 TO 15
      bits = 0
      FOR column = 0 TO 7
        bits = bits * 2
        IF POINT(column, row) > 0 THEN bits = bits + 1
      NEXT
      font(letter, row) = bits
    NEXT
  NEXT
  CLS
END SUB

' Draws a text at any place and in any size. Unlike PRINT, it leaves what is behind it.
SUB DrawText (x, y, text$, size, c)
  FOR i = 1 TO LEN(text$)
    FOR row = 0 TO 15
      bits = font(ASC(MID$(text$, i, 1)), row)
      px = x + (i - 1) * 8 * size
      DO WHILE bits > 0
        IF bits AND 128 THEN LINE (px, y + row * size)-STEP(size - 1, size - 1), c, BF
        bits = (bits AND 127) * 2
        px = px + size
      LOOP
    NEXT
  NEXT
END SUB
