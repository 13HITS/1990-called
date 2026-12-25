' Title: Reversi
' Kind: Board and cards
' About: Shut in the moons and turn them into suns, or the other way around.
' Keys: Arrows move, Enter or Space plays. Esc goes back, and ends the game at the menu.
' Touch: Tap a dot to play your coin there.
DEFINT A-Z
CLEAR , , 12000                 ' More room for a FUNCTION that calls itself

' Things to try: the worth of the squares in the DATA below. Give the corners 0 and see how weak the computer gets.
CONST THINKTIME = 3             ' The most seconds that the computer thinks about a move
CONST CELL = 52                 ' The size of a square, in pixels
CONST BOARDX = 24, BOARDY = 32  ' Where the board starts
CONST RADIUS = 18               ' The size of a coin

CONST SUN = 1, MOON = -1, NOBODY = 0, EDGE = 9          ' What can be on a square: a coin with one of its sides up
CONST WIN = 20000
CONST TRUE = -1, FALSE = 0

' The colours. Their looks are set in SetColours.
CONST CLOTH = 1, SEAM = 2, COPPER = 3, SUNLIGHT = 4, NIGHT = 5, MOONLIGHT = 6, GOLD = 7, GREY = 8, HINT = 9, PANEL = 10
CONST WHITE = 11

DIM SHARED board(0 TO 99)               ' Square 11 is at the top left and 88 at the bottom right, with an edge around them
DIM SHARED ways(1 TO 8)                 ' The eight directions
DIM SHARED worth(0 TO 99)               ' How good it is to own each square
DIM SHARED order(1 TO 64)               ' The squares, the best ones first
DIM SHARED turned(0 TO 70, 0 TO 24)     ' The coins that each move turned over; 0 is how many
DIM SHARED position                     ' What all coins together are worth to the sun
DIM SHARED balance                      ' Suns minus moons
DIM SHARED stopAt#, timeUp, looked
DIM SHARED you                          ' Your side of the coins: SUN or MOON
DIM SHARED wins(-1 TO 1)
DIM SHARED tapX, tapY                                   ' Where the screen was touched
DIM SHARED font(32 TO 126, 0 TO 15)
DIM SHARED picture(710, 0 TO 7)         ' 0 is an empty square, 1 a sun, 7 a moon, 2 to 6 are in between

FOR i = 1 TO 8: READ ways(i): NEXT
DATA -11, -10, -9, -1, 1, 9, 10, 11
FOR row = 1 TO 8                        ' The four quarters of the board are the same, so there's one here
  IF row = 5 THEN RESTORE Quarter
  FOR column = 1 TO 4
    IF row > 4 THEN r = 13 - row ELSE r = row
    READ value
    worth(r * 10 + column) = value
    worth(r * 10 + 9 - column) = value
  NEXT
NEXT
Quarter:
DATA 100, -20, 12, 6
DATA -20, -40, -3, -3
DATA  12,  -3,  4, 2
DATA   6,  -3,  2, 1
n = 0
FOR value = 100 TO -40 STEP -1
  FOR row = 1 TO 8
    FOR column = 1 TO 8
      IF worth(row * 10 + column) = value THEN n = n + 1: order(n) = row * 10 + column
    NEXT
  NEXT
NEXT

SCREEN 12
PEN ON
LoadFont
MakePictures
SetColours
level = 1
DO
  ChooseLevel level
  IF level = 0 THEN EXIT DO
  ERASE wins
  you = SUN                           ' The sun always starts
  DO
    PlayRound level, k$
    you = -you
  LOOP UNTIL k$ = CHR$(27)
LOOP
SCREEN 0: WIDTH 80
PRINT "Thanks for playing."
END

FUNCTION LooksAhead (level)
  SELECT CASE level
    CASE 1: LooksAhead = 0
    CASE 2: LooksAhead = 2
    CASE 3: LooksAhead = 60             ' As far as the time allows
  END SELECT
END FUNCTION

' Plays one round. Afterwards k$ is the key that was pressed: Esc for the menu, anything else for another round.
SUB PlayRound (level, k$)
  SetUp
  DrawTable level
  player = SUN
  cursor = 43
  DO
    IF CanMove(player) THEN
      IF player = you THEN
        Message "Your turn.", "", WHITE
        YourMove cursor, square
        IF square = 0 THEN k$ = CHR$(27): EXIT SUB
      ELSE
        Message "The computer", "is thinking.", GREY
        square = PickMove(player, LooksAhead(level))
      END IF
      n = PlayCoin(square, player, 0)
      ShowMove square, player
      DrawCounts
    ELSEIF CanMove(-player) THEN
      IF player = you THEN
        Message "You can't move.", "The computer goes on.", GOLD
      ELSE
        Message "The computer can't", "move. You go on.", GOLD
      END IF
      SOUND 200, 3
      Pause 1.6
    ELSE
      EXIT DO                           ' Nobody can move
    END IF
    player = -player
  LOOP

  result = SGN(balance) * you
  wins(result) = wins(result) + 1
  DrawCounts
  SELECT CASE result
    CASE 1
      Message "You win by" + STR$(ABS(balance)) + "!", "", GOLD
      PLAY "MB T180 L16 O3 G > C E G E L8 G"
    CASE -1
      Message "The computer wins", "by" + STR$(ABS(balance)) + ".", WHITE
      PLAY "MB T140 L8 O3 E C O2 L4 G"
    CASE 0
      Message "The same for both:", "it's a draw.", WHITE
      PLAY "MB T160 L16 O3 E C E C"
  END SELECT
  LOCATE 22, 59: COLOR GOLD: PRINT "Enter: next round";
  Pause .4
  DO WHILE INKEY$ <> "": LOOP           ' Forget the keys that were pressed too early
  n = PEN(0)                            ' And the taps
  DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(27) OR k$ = CHR$(13) OR k$ = " " OR k$ = "TAP"
END SUB

' You choose a square with the cursor. It gives square = 0 if you press Esc.
SUB YourMove (cursor, square)
  Hints TRUE
  x = PEN(0)                            ' Forget taps from before the computer's move
  DO
    x = SquareX(cursor): y = SquareY(cursor)
    LINE (x + 1, y + 1)-STEP(CELL - 3, CELL - 3), GOLD, B
    LINE (x + 2, y + 2)-STEP(CELL - 5, CELL - 5), GOLD, B
    k$ = KeyOrTap$
    DrawSquare cursor
    IF Turns(you, cursor) > 0 THEN Disc x + CELL \ 2, y + CELL \ 2, 4, HINT
    IF k$ = "TAP" AND tapX >= BOARDX AND tapY >= BOARDY THEN
      row = (tapY - BOARDY) \ CELL: column = (tapX - BOARDX) \ CELL
      IF row < 8 AND column < 8 THEN cursor = row * 10 + column + 11: k$ = CHR$(13)
    END IF
    row = cursor \ 10
    column = cursor MOD 10
    SELECT CASE k$
      CASE CHR$(0) + "H": row = (row + 6) MOD 8 + 1
      CASE CHR$(0) + "P": row = row MOD 8 + 1
      CASE CHR$(0) + "K": column = (column + 6) MOD 8 + 1
      CASE CHR$(0) + "M": column = column MOD 8 + 1
      CASE CHR$(27): square = 0: EXIT SUB
      CASE CHR$(13), " "
        IF Turns(you, cursor) > 0 THEN Hints FALSE: square = cursor: EXIT SUB
        Message "Play on a dot, where", "you turn coins over.", GOLD
        SOUND 110, 2
    END SELECT
    cursor = row * 10 + column
  LOOP
END SUB

' Shows, or hides, a dot on every square where you can play.
SUB Hints (show)
  FOR i = 1 TO 64
    IF Turns(you, order(i)) > 0 THEN
      IF show THEN c = HINT ELSE c = CLOTH
      Disc SquareX(order(i)) + CELL \ 2, SquareY(order(i)) + CELL \ 2, 4, c
    END IF
  NEXT
END SUB

' The computer looks at each move, then at each move and its answer, and so on until its time is over.
FUNCTION PickMove (player, most)
  t# = TIMER
  stopAt# = t# + THINKTIME
  timeUp = FALSE
  FOR i = 1 TO 64
    IF board(order(i)) = NOBODY THEN empty = empty + 1
  NEXT
  IF most > empty OR (most > 0 AND empty < 9) THEN most = empty         ' Near the end it looks at everything
  FOR depth = 0 TO most
    IF most > 2 THEN LOCATE 22, 59: PRINT "Moves ahead:"; depth + 1;
    best = -WIN * 1.5
    FOR i = 0 TO 64
      IF i = 0 THEN square = pick ELSE square = order(i)        ' Try the best move so far first
      IF square > 0 AND (i = 0 OR square <> pick OR depth = 0) THEN
        IF PlayCoin(square, player, 1) THEN
          value = -BestFor(-player, 2, depth, -WIN * 1.5, -best)
          ' On the easy level it guesses a bit.
          IF most = 0 THEN value = value + INT(RND * 60)
          TakeBack square, player, 1
          IF timeUp THEN EXIT FOR
          IF value > best THEN best = value: found = square
        END IF
      END IF
    NEXT
    IF timeUp THEN EXIT FOR
    pick = found
  NEXT
  DO: LOOP WHILE TIMER < t# + .8        ' It never moves faster than you can follow
  LOCATE 22, 59: PRINT SPACE$(18);
  PickMove = pick
END FUNCTION

' What the position is worth to this player, who is to move, if both choose the best moves from here.
' A move that is worth at least enough needs no better one: the other player will avoid this position anyway.
FUNCTION BestFor (player, ply, depth, least, enough)
  looked = looked + 1
  IF looked >= 20 THEN
    looked = 0
    IF TIMER > stopAt# THEN timeUp = TRUE
  END IF
  IF timeUp THEN EXIT FUNCTION
  IF depth = 0 THEN BestFor = player * position: EXIT FUNCTION
  best = -WIN * 1.5
  floor = least
  FOR i = 1 TO 64
    square = order(i)
    IF board(square) = NOBODY THEN
      IF PlayCoin(square, player, ply) THEN
        value = -BestFor(-player, ply + 1, depth - 1, -enough, -floor)
        TakeBack square, player, ply
        IF value > best THEN best = value
        IF best > floor THEN floor = best
        IF floor >= enough THEN EXIT FOR
      END IF
    END IF
  NEXT
  IF best = -WIN * 1.5 THEN             ' This player can't move
    IF CanMove(-player) THEN
      best = -BestFor(-player, ply + 1, depth - 1, -enough, -floor)
    ELSE                                ' The end: only the number of coins counts now
      best = player * (SGN(balance) * 10000 + balance * 100)
    END IF
  END IF
  BestFor = best
END FUNCTION

' Puts a coin on a square and turns over what it shuts in. If that's nothing it leaves the board alone and gives 0.
FUNCTION PlayCoin (square, player, ply)
  n = 0
  IF board(square) = NOBODY THEN
    FOR way = 1 TO 8
      at = square + ways(way)
      IF board(at) = -player THEN
        first = n
        DO                              ' Go on over the coins of the other side
          n = n + 1
          turned(ply, n) = at
          at = at + ways(way)
        LOOP WHILE board(at) = -player
        IF board(at) <> player THEN n = first           ' There's none of ours at the end
      END IF
    NEXT
  END IF
  turned(ply, 0) = n
  PlayCoin = n
  IF n > 0 THEN
    board(square) = player
    position = position + player * worth(square)
    FOR i = 1 TO n
      board(turned(ply, i)) = player
      position = position + 2 * player * worth(turned(ply, i))
    NEXT
    balance = balance + player * (2 * n + 1)
  END IF
END FUNCTION

SUB TakeBack (square, player, ply)
  n = turned(ply, 0)
  board(square) = NOBODY
  position = position - player * worth(square)
  FOR i = 1 TO n
    board(turned(ply, i)) = -player
    position = position - 2 * player * worth(turned(ply, i))
  NEXT
  balance = balance - player * (2 * n + 1)
END SUB

' How many coins a move would turn over.
FUNCTION Turns (player, square)
  Turns = 0
  IF PlayCoin(square, player, 70) THEN Turns = turned(70, 0): TakeBack square, player, 70
END FUNCTION

FUNCTION CanMove (player)
  CanMove = FALSE
  FOR i = 1 TO 64
    IF Turns(player, order(i)) > 0 THEN CanMove = TRUE: EXIT FUNCTION
  NEXT
END FUNCTION

SUB SetUp
  FOR i = 0 TO 99
    board(i) = EDGE
  NEXT
  FOR i = 1 TO 64
    board(order(i)) = NOBODY
  NEXT
  board(44) = MOON: board(45) = SUN
  board(54) = SUN: board(55) = MOON
  position = 0
  balance = 0
END SUB

' The pictures.

FUNCTION SquareX (square)
  SquareX = BOARDX + (square MOD 10 - 1) * CELL
END FUNCTION

FUNCTION SquareY (square)
  SquareY = BOARDY + (square \ 10 - 1) * CELL
END FUNCTION

SUB DrawSquare (square)
  which = 0
  IF board(square) = SUN THEN which = 1
  IF board(square) = MOON THEN which = 7
  PUT (SquareX(square) + 1, SquareY(square) + 1), picture(0, which), PSET
END SUB

' Shows the new coin, and then how the others turn over, the nearest ones first.
SUB ShowMove (square, player)
  DrawSquare square
  SOUND 500, 1
  Pause .12
  FOR phase = 1 TO 12
    t# = TIMER
    busy = FALSE
    FOR i = 1 TO turned(0, 0)
      other = turned(0, i)
      dx = ABS(other MOD 10 - square MOD 10)
      dy = ABS(other \ 10 - square \ 10)
      IF dx > dy THEN far = dx ELSE far = dy
      frame = phase - far + 1
      IF frame < 7 THEN busy = TRUE
      IF frame >= 1 AND frame <= 6 THEN
        IF player = MOON THEN which = 1 + frame ELSE which = 7 - frame
        PUT (SquareX(other) + 1, SquareY(other) + 1), picture(0, which), PSET
        IF frame = 6 THEN SOUND 350 + 50 * far, .3
      END IF
    NEXT
    DO: LOOP WHILE TIMER < t# + .045
    IF NOT busy THEN EXIT FOR
  NEXT
END SUB

' Draws an empty square, a coin with either side up, and five stages of a coin that turns over, and keeps their pictures.
SUB MakePictures
  FOR which = 0 TO 7
    LINE (0, 0)-(CELL - 3, CELL - 3), CLOTH, BF
    SELECT CASE which
      CASE 1, 7: tall! = 1
      CASE 2, 6: tall! = .8
      CASE 3, 5: tall! = .45
      CASE 4: tall! = .05
    END SELECT
    IF which > 0 THEN
      IF which < 4 THEN DrawCoin CELL \ 2 - 1, CELL \ 2 - 2, SUN, tall! ELSE DrawCoin CELL \ 2 - 1, CELL \ 2 - 2, MOON, tall!
    END IF
    GET (0, 0)-(CELL - 3, CELL - 3), picture(0, which)
  NEXT
  CLS
END SUB

' A coin has a sun on one side and a moon with some stars on the other. When it turns it looks less tall.
SUB DrawCoin (x, y, side, tall!)
  IF side = SUN THEN face = COPPER: light = SUNLIGHT: back = NIGHT ELSE face = NIGHT: light = MOONLIGHT: back = COPPER
  FOR i = 4 TO 1 STEP -1                ' The edge of the coin: under the face is a bit of the other side
    IF i > 2 THEN c = back ELSE c = light
    Oval x, y + i, RADIUS, RADIUS * tall!, c
  NEXT
  Oval x, y, RADIUS, RADIUS * tall!, light
  Oval x, y, RADIUS - 1, (RADIUS - 1) * tall!, face
  IF side = SUN THEN
    FOR angle! = 0 TO 6.2 STEP .5236    ' Twelve rays, each made of three lines
      FOR i = -1 TO 1
        LINE (x, y)-(x + 15 * SIN(angle! + i * .07), y - 15 * tall! * COS(angle! + i * .07)), light
      NEXT
    NEXT
    Oval x, y, 9, 9 * tall!, face
    Oval x, y, 7, 7 * tall!, light
  ELSE
    Oval x - 1, y, 13, 13 * tall!, light
    Oval x + 5, y - 3 * tall!, 12, 12 * tall!, face
    FOR i = 1 TO 3                      ' Three stars
      px = x + VAL(MID$("  5 10  7", i * 3 - 2, 3)): py = y + VAL(MID$(" -9 -1  6", i * 3 - 2, 3)) * tall!
      LINE (px - 1, py)-(px + 1, py), light
      LINE (px, py - tall!)-(px, py + tall!), light
    NEXT
  END IF
END SUB

SUB Oval (x, y, across, down, c)
  FOR i = -down TO down
    half = across
    IF down > 0 THEN half = across * SQR(1 - i * i / (down * down))
    LINE (x - half, y + i)-(x + half, y + i), c
  NEXT
END SUB

SUB Disc (x, y, size, c)
  Oval x, y, size, size, c
END SUB

SUB DrawTable (level)
  CLS
  LINE (BOARDX - 10, BOARDY - 10)-(BOARDX + 8 * CELL + 9, BOARDY + 8 * CELL + 9), PANEL, BF
  LINE (BOARDX - 3, BOARDY - 3)-(BOARDX + 8 * CELL + 2, BOARDY + 8 * CELL + 2), SEAM, BF
  FOR i = 1 TO 64
    DrawSquare order(i)
  NEXT
  FOR i = 1 TO 7                        ' A stitch of gold on every corner
    FOR j = 1 TO 7
      LINE (BOARDX + i * CELL - 3, BOARDY + j * CELL)-STEP(6, 0), GOLD
      LINE (BOARDX + i * CELL, BOARDY + j * CELL - 3)-STEP(0, 6), GOLD
    NEXT
  NEXT
  DrawTitle 488, 24, 2
  LINE (464, 70)-(624, 71), PANEL, BF
  DrawCoin 488, 104, MOON, 1
  DrawCoin 488, 164, SUN, 1
  COLOR GREY
  IF you = SUN THEN LOCATE 11, 71 ELSE LOCATE 7, 71
  PRINT "You";
  IF you = SUN THEN LOCATE 7, 71 ELSE LOCATE 11, 71
  PRINT "Computer";
  LOCATE 14, 59: PRINT "Level: "; LevelName$(level);
  LINE (464, 270)-(624, 271), PANEL, BF
  LINE (464, 372)-(624, 373), PANEL, BF
  LOCATE 25, 59: PRINT "Arrows  move";
  LOCATE 26, 59: PRINT "Enter   play";
  LOCATE 27, 59: PRINT "Esc     menu";
  DrawCounts
END SUB

' How many coins both have, and how many rounds were won.
SUB DrawCounts
  FOR i = 1 TO 64
    IF board(order(i)) = SUN THEN suns = suns + 1
    IF board(order(i)) = MOON THEN moons = moons + 1
  NEXT
  LINE (512, 84)-(546, 124), 0, BF
  LINE (512, 144)-(546, 184), 0, BF
  DrawText 514, 88, LTRIM$(STR$(moons)), 2, WHITE
  DrawText 514, 148, LTRIM$(STR$(suns)), 2, WHITE
  LOCATE 15, 59: COLOR GREY: PRINT "Won:"; wins(1); " Lost:"; wins(-1);
END SUB

SUB DrawTitle (x, y, size)
  FOR i = 1 TO 7                        ' The letters are day and night in turn
    letter$ = MID$("REVERSI", i, 1)
    px = x + (i - 1) * 8 * size
    DrawText px + size \ 2, y + size, letter$, size, SEAM
    IF i MOD 2 THEN DrawText px, y, letter$, size, SUNLIGHT ELSE DrawText px, y, letter$, size, MOONLIGHT
  NEXT
END SUB

FUNCTION LevelName$ (level)
  LevelName$ = RTRIM$(MID$("Easy  MediumHard  ", level * 6 - 5, 6))
END FUNCTION

' The menu. Up and Down change the level; Esc makes it 0.
SUB ChooseLevel (level)
  CLS
  DrawTitle 208, 40, 4
  LINE (108, 122)-(531, 181), SEAM, BF
  FOR i = 0 TO 7                        ' A row of the board as an ornament
    IF i < 7 THEN which = i + 1 ELSE which = 0
    PUT (112 + i * CELL + 1, 126 + 1), picture(0, which), PSET
  NEXT
  Centre 28, "Up and Down choose, Enter starts, Esc ends", GREY
  IF level = 0 THEN level = 1
  DO
    FOR i = 1 TO 3
      DrawChoice 160 + i * 56, LevelName$(i), level = i
    NEXT
    k$ = KeyOrTap$
    SELECT CASE k$
      CASE "TAP"
        i = (tapY - 154) \ 56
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
  c = PANEL: letters = GREY
  IF chosen THEN c = GOLD: letters = NIGHT
  LINE (200, y)-(440, y + 44), c, BF
  DrawText 320 - LEN(text$) * 8, y + 6, text$, 2, letters
END SUB

' Two lines of text beside the board.
SUB Message (line1$, line2$, c)
  COLOR c
  LOCATE 19, 59: PRINT line1$; SPACE$(21 - LEN(line1$));
  LOCATE 20, 59: PRINT line2$; SPACE$(21 - LEN(line2$));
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
  Shade 0, 12, 8, 21
  Shade CLOTH, 29, 18, 42
  Shade SEAM, 19, 11, 29
  Shade COPPER, 54, 25, 8
  Shade SUNLIGHT, 63, 52, 16
  Shade NIGHT, 7, 13, 33
  Shade MOONLIGHT, 52, 58, 63
  Shade GOLD, 62, 48, 14
  Shade GREY, 44, 40, 54
  Shade HINT, 57, 47, 63
  Shade PANEL, 24, 16, 38
  Shade WHITE, 62, 61, 63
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
