' Title: Four in a Row
' Kind: Board and cards
' About: Grow roses up a garden trellis and be the first to line up four.
' Keys: Left and Right choose a pot, Enter or Space plants. Esc goes back, and ends the game at the menu.
' Touch: Tap a pot, or anywhere above it, to plant a flower there.
DEFINT A-Z

' Things to try: how far each level looks ahead (in LooksAhead), what a line is worth (in the DATA below), or flowers
' with other petals (in DrawFlower).
CONST STEPX = 54, STEPY = 49    ' How far the slats of the trellis are apart, in pixels
CONST FIRSTX = 158, FIRSTY = 334                        ' Where the first and the lowest slat cross
CONST BENCHY = 378              ' The top of the bench that the pots stand on
CONST THINKTIME = 3             ' The most seconds that the computer thinks

CONST NOBODY = 0, YOU = 1, COMPUTER = 2, DRAWN = 3      ' You grow roses, and the computer daisies
CONST WIN = 10000               ' More than any position can be worth
CONST TRUE = -1, FALSE = 0

' The colours. Their looks are set in SetColours. SHINE is for the petals of the four flowers that win.
CONST PAPER = 0, ROSE = 1, ROSELIGHT = 2, PETAL = 3, GOLD = 4, INK = 5, HEDGE = 6, LEAFLIGHT = 7, LEAFDARK = 8
CONST WOOD = 9, WOODDARK = 10, STEM = 11, POT = 12, POTDARK = 13, GREY = 14, SHINE = 15

DIM SHARED owner(1 TO 42)               ' Whose flower is on each crossing, 1 to 7 at the bottom
DIM SHARED height(1 TO 7)               ' How many flowers are in each column
DIM SHARED lines(1 TO 69, 1 TO 4)       ' The 69 ways to have four in a row: their crossings
DIM SHARED through(1 TO 42, 0 TO 13)    ' The lines through each crossing; 0 is how many there are
DIM SHARED count(1 TO 2, 1 TO 69)       ' How many flowers each player has in each line
DIM SHARED worth(0 TO 4, 0 TO 4)        ' What a line is worth to the computer
DIM SHARED position                     ' What all lines together are worth
DIM SHARED tryFirst(1 TO 7)             ' The columns, the best ones first
DIM SHARED stopAt#, timeUp              ' For the computer's thinking time
DIM SHARED wins(1 TO 3)
DIM SHARED tapX, tapY                                   ' Where the screen was touched
DIM SHARED font(32 TO 126, 0 TO 15)
DIM SHARED potPicture(470, 0 TO 2)      ' A plain pot, and one with a rose and one with a daisy painted on it

FOR i = 1 TO 4                  ' A line with 1, 2, 3 or 4 flowers of one player and none of the other
  READ value
  worth(0, i) = value
  worth(i, 0) = -value
NEXT
DATA 1, 6, 30, 200
FOR i = 1 TO 7: READ tryFirst(i): NEXT
DATA 4, 3, 5, 2, 6, 1, 7

SCREEN 12
PEN ON
LoadFont
FindLines
MakePictures
SetColours
level = 1
DO
  ChooseLevel level
  IF level = 0 THEN EXIT DO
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

FUNCTION LooksAhead (level)
  SELECT CASE level
    CASE 1: LooksAhead = 0
    CASE 2: LooksAhead = 2
    CASE 3: LooksAhead = 7
  END SELECT
END FUNCTION

' Plays one round. Afterwards k$ is the key that was pressed: Esc for the menu, anything else for another round.
SUB PlayRound (level, starts, k$)
  ERASE owner, height, count
  position = 0
  DrawGarden level
  turn = starts
  column = 4
  FOR planted = 1 TO 42
    IF turn = YOU THEN
      Message "Your turn. Which pot do you water?", INK
      ChooseColumn column
      IF column = 0 THEN k$ = CHR$(27): EXIT SUB
      pick = column
    ELSE
      Message "The computer is thinking", GREY
      pick = PickColumn(LooksAhead(level))
    END IF
    GrowFlower pick, turn
    PutDown pick, turn, won
    IF won THEN EXIT FOR
    turn = 3 - turn
  NEXT

  IF NOT won THEN turn = DRAWN
  wins(turn) = wins(turn) + 1
  DrawScores
  SELECT CASE turn
    CASE YOU
      Message "Four roses in a row, you win!   Enter: next round   Esc: menu", ROSE
      PLAY "MB T180 L16 O3 G > C E G E L8 G"
    CASE COMPUTER
      Message "The computer has four daisies in a row.   Enter: next round   Esc: menu", INK
      PLAY "MB T140 L8 O3 E C O2 L4 G"
    CASE DRAWN
      Message "The trellis is full, nobody wins.   Enter: next round   Esc: menu", INK
      PLAY "MB T160 L16 O3 E C E C"
  END SELECT
  IF won THEN ShowWinners turn
  Pause .4
  DO WHILE INKEY$ <> "": LOOP           ' Forget the keys that were pressed too early
  i = PEN(0)                            ' And the taps
  DO                                    ' The four flowers glow until a key is pressed
    glow! = .5 + .5 * SIN(TIMER * 6)
    IF turn = YOU THEN
      Shade SHINE, 59 + 4 * glow!, 24 + 30 * glow!, 38 - 20 * glow!
    ELSE
      Shade SHINE, 63, 63 - 10 * glow!, 61 - 45 * glow!
    END IF
    k$ = INKEY$
    IF PEN(0) THEN k$ = CHR$(13)        ' A tap goes on, too
  LOOP UNTIL k$ = CHR$(27) OR k$ = CHR$(13) OR k$ = " "
END SUB

' You choose a pot. It gives 0 if you press Esc.
SUB ChooseColumn (column)
  x = PEN(0)                            ' Forget taps from before the computer's move
  DO
    DrawPot column, YOU
    k$ = KeyOrTap$
    DrawPot column, NOBODY
    IF k$ = "TAP" AND tapX > 120 AND tapX < 518 AND tapY > 58 AND tapY < 424 THEN
      column = (tapX - FIRSTX + STEPX \ 2) \ STEPX + 1
      IF column > 7 THEN column = 7
      k$ = CHR$(13)
    END IF
    SELECT CASE k$
      CASE CHR$(0) + "K": column = (column + 5) MOD 7 + 1
      CASE CHR$(0) + "M": column = column MOD 7 + 1
      CASE CHR$(27): column = 0: EXIT SUB
      CASE CHR$(13), " ", CHR$(0) + "H"
        IF height(column) < 6 THEN EXIT SUB
        SOUND 110, 2                    ' That column is full
    END SELECT
  LOOP
END SUB

' The computer tries its flower in every column, with your best answer, its best answer to that, and so on. First it looks
' no moves ahead, then one, then two, up to the most that it may, or until its time is over.
FUNCTION PickColumn (most)
  stopAt# = TIMER + THINKTIME
  timeUp = FALSE
  FOR depth = 0 TO most
    best = -WIN * 2
    FOR i = 1 TO 7
      column = tryFirst(i)
      IF height(column) < 6 THEN
        t# = TIMER
        DrawPot column, COMPUTER
        PutDown column, COMPUTER, won
        IF won THEN
          value = WIN
        ELSEIF depth = 0 THEN
          value = position
        ELSE
          value = -BestFor(YOU, depth - 1, -WIN * 2, -best + 1)
        END IF
        TakeBack column, COMPUTER
        DO: LOOP WHILE TIMER < t# + .03 ' Let its pot be seen in each column
        DrawPot column, NOBODY
        IF timeUp THEN EXIT FUNCTION
        IF value > best THEN
          best = value: same = 1: pick = column
        ELSEIF value = best THEN        ' Of columns that are equally good, each has the same chance
          same = same + 1
          IF RND < 1 / same THEN pick = column
        END IF
      END IF
    NEXT
    PickColumn = pick                   ' The best column so far
    IF ABS(best) > WIN - 100 THEN EXIT FUNCTION         ' It knows how the game ends
  NEXT
END FUNCTION

' What the position is worth to this player, who is to move, if both choose the best moves from here.
' A move that is worth at least enough needs no better one: the other player will avoid this position anyway.
FUNCTION BestFor (player, depth, least, enough)
  IF depth > 1 THEN
    IF TIMER > stopAt# THEN timeUp = TRUE
  END IF
  IF timeUp THEN EXIT FUNCTION
  best = -WIN * 2
  floor = least
  FOR i = 1 TO 7
    column = tryFirst(i)
    IF height(column) < 6 THEN
      PutDown column, player, won
      IF won THEN
        value = WIN - 10 + depth        ' Win soon rather than late
      ELSEIF depth = 0 THEN
        IF player = COMPUTER THEN value = position ELSE value = -position
      ELSE
        value = -BestFor(3 - player, depth - 1, -enough, -floor)
      END IF
      TakeBack column, player
      IF value > best THEN best = value
      IF best > floor THEN floor = best
      IF floor >= enough THEN EXIT FOR
    END IF
  NEXT
  IF best = -WIN * 2 THEN best = 0      ' The trellis is full
  BestFor = best
END FUNCTION

' Puts a flower in a column, only in the computer's memory. It keeps count of the lines instead of looking at all of them.
SUB PutDown (column, player, won)
  won = FALSE
  crossing = height(column) * 7 + column
  height(column) = height(column) + 1
  owner(crossing) = player
  FOR i = 1 TO through(crossing, 0)
    j = through(crossing, i)
    position = position - worth(count(YOU, j), count(COMPUTER, j))
    count(player, j) = count(player, j) + 1
    position = position + worth(count(YOU, j), count(COMPUTER, j))
    IF count(player, j) = 4 THEN won = TRUE
  NEXT
END SUB

SUB TakeBack (column, player)
  height(column) = height(column) - 1
  crossing = height(column) * 7 + column
  owner(crossing) = NOBODY
  FOR i = 1 TO through(crossing, 0)
    j = through(crossing, i)
    position = position - worth(count(YOU, j), count(COMPUTER, j))
    count(player, j) = count(player, j) - 1
    position = position + worth(count(YOU, j), count(COMPUTER, j))
  NEXT
END SUB

' Finds all lines of four crossings: to the right, up, and up along both diagonals.
SUB FindLines
  FOR row = 0 TO 5
    FOR column = 1 TO 7
      FOR direction = 1 TO 4
        dx = 1: dy = 1
        IF direction = 1 THEN dy = 0
        IF direction = 2 THEN dx = 0
        IF direction = 3 THEN dx = -1
        IF column + 3 * dx >= 1 AND column + 3 * dx <= 7 AND row + 3 * dy <= 5 THEN
          n = n + 1
          FOR i = 0 TO 3
            crossing = (row + i * dy) * 7 + column + i * dx
            lines(n, i + 1) = crossing
            through(crossing, 0) = through(crossing, 0) + 1
            through(crossing, through(crossing, 0)) = n
          NEXT
        END IF
      NEXT
    NEXT
  NEXT
END SUB

FUNCTION ColumnX (column)
  ColumnX = FIRSTX + (column - 1) * STEPX
END FUNCTION

FUNCTION RowY (row)
  RowY = FIRSTY - row * STEPY
END FUNCTION

' The stem climbs from the pot, or from the flower below, to the next free crossing, and the flower opens there.
SUB GrowFlower (column, player)
  x = ColumnX(column)
  y2 = RowY(height(column))
  IF height(column) = 0 THEN y1 = BENCHY - 1 ELSE y1 = RowY(height(column) - 1) - 17
  FOR y = y1 TO y2 STEP -1
    sway = 3 * SIN(y / 8)
    LINE (x + sway - 1, y)-(x + sway + 1, y), STEM
    IF y MOD 14 = 0 THEN
      IF y MOD 28 = 0 THEN side = 1 ELSE side = -1
      FOR i = 0 TO 8                    ' A leaf, by turns on the right and on the left
        thick = 3 - ABS(i - 4) * 3 \ 4
        LINE (x + sway + side * (2 + i), y - i \ 2 - thick)-STEP(0, 2 * thick), STEM
      NEXT
      SOUND 250 + (400 - y), .3
    END IF
    Pause .004
  NEXT
  FOR size! = .3 TO 1.05 STEP .35
    DrawFlower x, y2, player, size!, PetalColour(player)
    Pause .05
  NEXT
  SOUND 500 + 60 * height(column), 1
END SUB

FUNCTION PetalColour (player)
  IF player = YOU THEN PetalColour = ROSE ELSE PetalColour = PETAL
END FUNCTION

' A rose from the hedge has five round petals, a daisy has twelve narrow ones. size! is 1 for a flower that is open.
SUB DrawFlower (x, y, player, size!, c)
  FOR layer = 1 TO 2                    ' First a dark edge around everything, and then the petals
    IF layer = 1 THEN more = 1: tint = INK ELSE more = 0: tint = c
    IF player = YOU THEN
      FOR angle! = 0 TO 6 STEP 1.2566
        Disc x + 10 * size! * SIN(angle!), y - 10 * size! * COS(angle!), 9 * size! + more, tint
      NEXT
    ELSE
      FOR angle! = 0 TO 6.2 STEP .5236
        FOR away! = 9 TO 17 STEP 4
          Disc x + away! * size! * SIN(angle!), y - away! * size! * COS(angle!), 3 * size! + more, tint
        NEXT
      NEXT
    END IF
  NEXT
  IF player = YOU THEN
    FOR angle! = 0 TO 6 STEP 1.2566
      Disc x + 11 * size! * SIN(angle!), y - 11 * size! * COS(angle!), 4 * size!, ROSELIGHT
    NEXT
  END IF
  Disc x, y, 6 * size!, GOLD
END SUB

' Paints the four flowers that won in the colour that glows.
SUB ShowWinners (player)
  FOR i = 1 TO 69
    IF count(player, i) = 4 THEN
      FOR j = 1 TO 4
        DrawFlower ColumnX((lines(i, j) - 1) MOD 7 + 1), RowY((lines(i, j) - 1) \ 7), player, 1, SHINE
      NEXT
    END IF
  NEXT
END SUB

' Shows a pot. The one that somebody chooses is white, with a flower on it.
SUB DrawPot (column, player)
  PUT (ColumnX(column) - 20, BENCHY + 3), potPicture(0, player), PSET
END SUB

SUB MakePictures
  FOR player = 0 TO 2
    LINE (0, 0)-(40, 37), WOODDARK, BF
    IF player = NOBODY THEN c = POT: shadow = POTDARK ELSE c = PETAL: shadow = GREY
    FOR i = 0 TO 27
      half = 17 - i \ 5
      LINE (20 - half, 9 + i)-(20 + half, 9 + i), c
      LINE (20 + half \ 2, 9 + i)-(20 + half, 9 + i), shadow
    NEXT
    LINE (1, 2)-(39, 9), c, BF
    LINE (30, 2)-(39, 9), shadow, BF
    LINE (1, 10)-(39, 10), WOODDARK
    IF player > NOBODY THEN DrawFlower 20, 23, player, .55, PetalColour(player)
    GET (0, 0)-(40, 37), potPicture(0, player)
  NEXT
  CLS
END SUB

' A filled circle.
SUB Disc (x, y, size, c)
  FOR i = -size TO size
    half = SQR(size * size - i * i)
    LINE (x - half, y + i)-(x + half, y + i), c
  NEXT
END SUB

' A part of the hedge, with a lot of leaves.
SUB DrawHedge (x1, y1, x2, y2)
  LINE (x1, y1)-(x2, y2), HEDGE, BF
  FOR i = 1 TO CLNG(x2 - x1) * (y2 - y1) \ 150
    x = x1 + 2 + INT(RND * (x2 - x1 - 10))
    y = y1 + 4 + INT(RND * (y2 - y1 - 8))
    IF i MOD 2 THEN c = LEAFLIGHT ELSE c = LEAFDARK
    LINE (x, y)-STEP(5, -2), c
    LINE (x + 1, y + 1)-STEP(5, -2), c
  NEXT
END SUB

SUB Slat (x1, y1, x2, y2)
  LINE (x1, y1)-(x2, y2), WOOD, BF
  LINE (x1, y2)-(x2, y2), WOODDARK
  LINE (x2, y1)-(x2, y2), WOODDARK
END SUB

SUB DrawGarden (level)
  CLS
  DrawTitle 8
  LINE (121, 59)-(517, 423), INK, BF
  DrawHedge 123, 61, 515, BENCHY
  FOR column = 1 TO 7
    Slat ColumnX(column) - 4, 66, ColumnX(column) + 4, BENCHY - 1
  NEXT
  FOR row = 0 TO 5
    Slat 131, RowY(row) - 4, 507, RowY(row) + 4
    FOR column = 1 TO 7                 ' A nail in every crossing
      LINE (ColumnX(column) - 1, RowY(row) - 1)-STEP(1, 1), WOODDARK, BF
    NEXT
  NEXT
  LINE (123, BENCHY)-(515, 421), WOODDARK, BF
  LINE (123, BENCHY)-(515, BENCHY + 1), WOOD, BF
  FOR column = 1 TO 7
    DrawPot column, NOBODY
  NEXT
  DrawText 36, 110, "YOU", 2, ROSE
  DrawFlower 60, 172, YOU, 1, ROSE
  DrawText 546, 118, "COMPUTER", 1, INK
  DrawFlower 578, 172, COMPUTER, 1, PETAL
  DrawText 32, 300, "Drawn", 1, GREY
  t$ = LevelName$(level)
  DrawText 578 - LEN(t$) * 4, 300, t$, 1, GREY
  DrawScores
  Centre 30, "Left and Right choose a pot   Enter plants   Esc: menu", GREY
END SUB

SUB DrawScores
  LINE (0, 210)-(118, 276), PAPER, BF
  LINE (520, 210)-(639, 276), PAPER, BF
  LINE (80, 300)-(118, 316), PAPER, BF
  n$ = LTRIM$(STR$(wins(YOU))): DrawText 60 - LEN(n$) * 16, 210, n$, 4, INK
  n$ = LTRIM$(STR$(wins(COMPUTER))): DrawText 578 - LEN(n$) * 16, 210, n$, 4, INK
  DrawText 80, 300, LTRIM$(STR$(wins(DRAWN))), 1, INK
END SUB

SUB DrawTitle (y)
  DrawText 166, y + 2, "FOUR IN A ROW", 3, ROSELIGHT
  DrawText 164, y, "FOUR IN A ROW", 3, INK
END SUB

FUNCTION LevelName$ (level)
  LevelName$ = RTRIM$(MID$("Easy  MediumHard  ", level * 6 - 5, 6))
END FUNCTION

' The menu. Up and Down change the level; Esc makes it 0.
SUB ChooseLevel (level)
  CLS
  DrawTitle 40
  LINE (121, 109)-(517, 197), INK, BF
  DrawHedge 123, 111, 515, 195          ' A part of the trellis as an ornament
  FOR column = 1 TO 7
    Slat ColumnX(column) - 4, 111, ColumnX(column) + 4, 195
  NEXT
  Slat 123, 149, 515, 157
  FOR column = 1 TO 7
    IF column = 1 OR column = 7 THEN DrawFlower ColumnX(column), 153, COMPUTER, 1, PETAL
    IF column > 2 AND column < 7 THEN DrawFlower ColumnX(column), 153, YOU, 1, ROSE
  NEXT
  Centre 28, "Up and Down choose, Enter starts, Esc ends", GREY
  IF level = 0 THEN level = 1
  DO
    FOR i = 1 TO 3
      DrawChoice 170 + i * 56, LevelName$(i), level = i
    NEXT
    k$ = KeyOrTap$
    SELECT CASE k$
      CASE "TAP"
        i = (tapY - 164) \ 56
        IF i >= 1 AND i <= 3 AND tapX >= 200 AND tapX <= 440 THEN level = i: k$ = CHR$(13)
      CASE CHR$(0) + "H": level = (level + 1) MOD 3 + 1: SOUND 500, .5
      CASE CHR$(0) + "P": level = level MOD 3 + 1: SOUND 500, .5
      CASE CHR$(27): level = 0
    END SELECT
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR level = 0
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
  c = PAPER: letters = INK
  IF chosen THEN c = ROSE: letters = PAPER
  LINE (200, y)-(440, y + 44), c, BF
  LINE (200, y)-(440, y + 44), INK, B
  DrawText 320 - LEN(text$) * 8, y + 6, text$, 2, letters
END SUB

SUB Message (text$, c)
  Centre 28, SPACE$(38 - LEN(text$) \ 2) + text$ + SPACE$(38 - LEN(text$) \ 2), c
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
  Shade PAPER, 61, 59, 51
  Shade ROSE, 57, 18, 36
  Shade ROSELIGHT, 63, 42, 50
  Shade PETAL, 63, 63, 61
  Shade GOLD, 62, 48, 10
  Shade INK, 9, 22, 13
  Shade HEDGE, 17, 36, 19
  Shade LEAFLIGHT, 25, 46, 23
  Shade LEAFDARK, 11, 27, 15
  Shade WOOD, 48, 34, 20
  Shade WOODDARK, 29, 18, 10
  Shade STEM, 37, 55, 22
  Shade POT, 52, 28, 17
  Shade POTDARK, 39, 19, 11
  Shade GREY, 31, 38, 30
  Shade SHINE, 57, 18, 36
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
