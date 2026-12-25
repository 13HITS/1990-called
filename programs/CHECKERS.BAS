' Title: Checkers
' Kind: Board and cards
' About: American checkers: jump whenever you can, and crown your men.
' Keys: Arrows move, Enter or Space picks up and puts down. Esc goes back, and ends the game at the menu.
' Touch: Tap a piece, and then the square where it goes.
DEFINT A-Z
CLEAR , , 12000                 ' More room for a FUNCTION that calls itself

' Things to try: what a king is worth, how long the computer may think, MUSTJUMP = 0 for a game where jumping is a choice.
CONST MUSTJUMP = -1             ' -1: who can jump has to
CONST MANVALUE = 100, KINGVALUE = 160
CONST THINKTIME = 3             ' The most seconds that the computer thinks about a move
CONST QUIETMOVES = 80           ' After so many moves without a jump or a step by a man, it's a draw

CONST CELL = 52                 ' The size of a square, in pixels
CONST BOARDX = 24, BOARDY = 32  ' Where the board starts
CONST RADIUS = 19               ' The size of a piece

' On the board, a man of yours is 1 and a king 2. The computer has -1 and -2.
CONST YOU = 1, COMPUTER = -1, NOBODY = 0, EDGE = 9
CONST WIN = 20000
CONST TRUE = -1, FALSE = 0

' The colours. Colour 8 is a light square, 0 a dark one, and 9 to 15 look the same as 1 to 7: a piece that PUT mixes with
' the square under it by XOR has the right colours on both.
CONST RED = 1, REDSHADE = 2, IVORY = 3, IVORYSHADE = 4, GOLD = 5, WOOD = 6, GREY = 7, LIGHT = 8

DIM SHARED board(0 TO 99)               ' Square 11 is at the top left and 88 at the bottom right, with an edge around them
DIM SHARED ahead(1 TO 4)                ' The four diagonal steps: two up, two down
DIM SHARED dark(1 TO 32)                ' The squares that are used
DIM SHARED from(0 TO 40, 1 TO 50)       ' The moves that were found, for each depth of the computer's thinking
DIM SHARED dest(0 TO 40, 1 TO 50)
DIM SHARED stopAt#, timeUp, looked
DIM SHARED wins(-1 TO 1)
DIM SHARED tapX, tapY                                   ' Where the screen was touched
DIM SHARED font(32 TO 126, 0 TO 15)
DIM SHARED picture(600, 0 TO 4)         ' The pictures of the pieces: the piece + 2

ahead(1) = -11: ahead(2) = -9: ahead(3) = 9: ahead(4) = 11
FOR i = 1 TO 32
  row = (i - 1) \ 4 + 1
  column = ((i - 1) MOD 4) * 2 + 1 + row MOD 2
  dark(i) = row * 10 + column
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
  starts = YOU
  DO
    PlayRound level, starts, k$
    starts = -starts                    ' The other one starts the next round
  LOOP UNTIL k$ = CHR$(27)
LOOP
SCREEN 0: WIDTH 80
PRINT "Thanks for playing."
END

FUNCTION LooksAhead (level)
  SELECT CASE level
    CASE 1: LooksAhead = 1
    CASE 2: LooksAhead = 3
    CASE 3: LooksAhead = 12             ' As far as the time allows
  END SELECT
END FUNCTION

' Plays one round. Afterwards k$ is the key that was pressed: Esc for the menu, anything else for another round.
SUB PlayRound (level, starts, k$)
  SetUp
  DrawTable level
  player = starts
  quiet = 0
  cursor = 22                           ' The number in dark() of the square under the cursor
  DO
    only = 0                            ' The piece that has to go on jumping
    DO
      FindMoves player, 0, only, n, jumps
      IF n = 0 THEN EXIT DO
      IF player = YOU THEN
        YourMove cursor, only, n, jumps, a, b
        IF a = 0 THEN k$ = CHR$(27): EXIT SUB
      ELSE
        Message "The computer", "is thinking.", "", GREY
        ComputerMove only, n, LooksAhead(level), a, b
      END IF
      man = ABS(board(a)) = 1
      Slide a, b
      MakeMove a, b, piece, taken, crowned
      IF taken THEN
        SOUND 200, 1: SOUND 120, 1
        DrawSquare (a + b) \ 2
        DrawCounts
      ELSE
        SOUND 300, .5
      END IF
      IF crowned THEN DrawSquare b: PLAY "MB T200 L16 O4 C E G"
      IF taken OR man THEN quiet = 0 ELSE quiet = quiet + 1
      only = 0
      IF taken AND NOT crowned THEN     ' The same piece jumps again if it can
        FindMoves player, 0, b, n, jumps
        IF jumps THEN only = b
      END IF
    LOOP WHILE only > 0
    IF n = 0 AND only = 0 THEN
      FindMoves player, 0, 0, n, jumps
      IF n = 0 THEN winner = -player: EXIT DO           ' Who can't move loses
    END IF
    player = -player
    FindMoves player, 0, 0, n, jumps
    IF n = 0 THEN winner = -player: EXIT DO
    IF quiet >= QUIETMOVES THEN winner = NOBODY: EXIT DO
  LOOP

  wins(winner) = wins(winner) + 1
  DrawCounts
  SELECT CASE winner
    CASE YOU
      Message "You win!", "Enter: next round", "Esc: menu", GOLD
      PLAY "MB T180 L16 O3 G > C E G E L8 G"
    CASE COMPUTER
      Message "The computer wins.", "Enter: next round", "Esc: menu", IVORY
      PLAY "MB T140 L8 O3 E C O2 L4 G"
    CASE NOBODY
      Message "It's a draw.", "Enter: next round", "Esc: menu", IVORY
      PLAY "MB T160 L16 O3 E C E C"
  END SELECT
  t# = TIMER: DO: LOOP WHILE TIMER < t# + .4
  DO WHILE INKEY$ <> "": LOOP           ' Forget the keys that were pressed too early
  i = PEN(0)                            ' And the taps
  DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(27) OR k$ = CHR$(13) OR k$ = " " OR k$ = "TAP"
END SUB

' Lets you choose one of the n moves that were found. It gives a = 0 if you press Esc.
SUB YourMove (cursor, only, n, jumps, a, b)
  a = only
  Mark n, a, TRUE
  DO
    IF only > 0 THEN
      Message "Jump again with", "the same piece.", "", GOLD
    ELSEIF a > 0 THEN
      Message "Where to?", "", "", GOLD
    ELSEIF jumps AND MUSTJUMP THEN
      Message "Your turn.", "You have to jump.", "", GOLD
    ELSE
      Message "Your turn.", "Pick up a piece.", "", IVORY
    END IF
    IF a > 0 THEN                       ' Start at the first place where this piece can go
      FOR i = n TO 1 STEP -1
        IF from(0, i) = a THEN cursor = NumberOf(dest(0, i))
      NEXT
    END IF
    DO
      Frame dark(cursor), 1, 3, GOLD
      k$ = KeyOrTap$
      Frame dark(cursor), 1, 3, 0
      SELECT CASE k$
        CASE CHR$(0) + "H": cursor = (cursor + 27) MOD 32 + 1
        CASE CHR$(0) + "P": cursor = (cursor + 3) MOD 32 + 1
        CASE CHR$(0) + "K": IF cursor MOD 4 = 1 THEN cursor = cursor + 3 ELSE cursor = cursor - 1
        CASE CHR$(0) + "M": IF cursor MOD 4 = 0 THEN cursor = cursor - 3 ELSE cursor = cursor + 1
        CASE "TAP"
          row = (tapY - BOARDY) \ CELL: column = (tapX - BOARDX) \ CELL
          i = 0
          IF tapX >= BOARDX AND tapY >= BOARDY AND column < 8 THEN i = NumberOf(row * 10 + column + 11)
          IF i > 0 THEN cursor = i: k$ = CHR$(13)
        CASE CHR$(27): a = 0: EXIT SUB
      END SELECT
    LOOP UNTIL k$ = CHR$(13) OR k$ = " "

    square = dark(cursor)
    movable = FALSE
    FOR i = 1 TO n
      IF from(0, i) = a AND dest(0, i) = square THEN
        Mark n, a, FALSE
        b = square
        EXIT SUB
      END IF
      IF from(0, i) = square THEN movable = TRUE
    NEXT
    Mark n, a, FALSE
    IF only = 0 THEN
      IF square = a THEN
        a = 0                           ' Put it down again
      ELSEIF movable THEN
        a = square
        SOUND 400, .5
      ELSE
        a = 0
        SOUND 110, 2
      END IF
    END IF
    Mark n, a, TRUE
  LOOP
END SUB

' Shows, or hides, which pieces can move, or where the piece that was picked up can go.
SUB Mark (n, a, show)
  FOR i = 1 TO n
    IF a = 0 THEN
      IF show THEN c = IVORY ELSE c = 0
      Frame from(0, i), 0, 1, c
    ELSEIF from(0, i) = a THEN
      IF show THEN c = GOLD ELSE c = 0
      Frame a, 0, 1, c
      Disc SquareX(dest(0, i)), SquareY(dest(0, i)), 6, c
    END IF
  NEXT
END SUB

FUNCTION NumberOf (square)
  FOR i = 1 TO 32
    IF dark(i) = square THEN NumberOf = i
  NEXT
END FUNCTION

' The computer looks one move ahead, then two, then three, and so on until its time is over.
SUB ComputerMove (only, n, most, a, b)
  t# = TIMER
  stopAt# = t# + THINKTIME
  timeUp = FALSE
  FOR i = 1 TO n                        ' Mix the moves, so that it doesn't always play the same game
    j = INT(RND * n) + 1
    SWAP from(0, i), from(0, j): SWAP dest(0, i), dest(0, j)
  NEXT
  a = from(0, 1): b = dest(0, 1)
  IF n > 1 THEN
    FOR depth = 1 TO most
      Message "The computer", "is thinking.", "Moves ahead:" + STR$(depth), GREY
      best = -WIN * 1.5
      FOR i = 1 TO n
        value = TryMove(COMPUTER, 0, depth, i, best, WIN * 1.5)
        IF timeUp THEN EXIT FOR
        IF value > best THEN best = value: pick = i
      NEXT
      IF NOT timeUp THEN
        SWAP from(0, 1), from(0, pick): SWAP dest(0, 1), dest(0, pick)  ' Try the best one first next time
        a = from(0, 1): b = dest(0, 1)
      END IF
      IF timeUp OR ABS(best) > WIN - 100 THEN EXIT FOR
    NEXT
  END IF
  DO: LOOP WHILE TIMER < t# + .6        ' It never moves faster than you can follow
END SUB

' What a move is worth to this player: it makes the move, looks at the answers, and takes it back.
FUNCTION TryMove (player, ply, depth, i, least, enough)
  a = from(ply, i)
  b = dest(ply, i)
  MakeMove a, b, piece, taken, crowned
  again = FALSE
  IF taken AND NOT crowned THEN FindMoves player, ply + 1, b, n, again
  IF again THEN                         ' The same player goes on
    TryMove = BestFor(player, ply + 1, depth, b, least, enough)
  ELSE
    TryMove = -BestFor(-player, ply + 1, depth - 1, 0, -enough, -least)
  END IF
  board(b) = 0
  board(a) = piece
  IF taken THEN board((a + b) \ 2) = taken
END FUNCTION

' What the position is worth to this player, who is to move, if both choose the best moves from here.
' A move that is worth at least enough needs no better one: the other player will avoid this position anyway.
FUNCTION BestFor (player, ply, depth, only, least, enough)
  looked = looked + 1
  IF looked = 50 THEN
    looked = 0
    IF TIMER > stopAt# THEN timeUp = TRUE
  END IF
  IF timeUp THEN EXIT FUNCTION
  FindMoves player, ply, only, n, jumps
  IF n = 0 THEN BestFor = ply - WIN: EXIT FUNCTION      ' It has lost
  ' It never stops in the middle of an exchange.
  IF (depth <= 0 AND NOT (jumps AND MUSTJUMP)) OR ply > 38 THEN BestFor = player * Material: EXIT FUNCTION
  best = -WIN * 1.5
  floor = least
  FOR i = 1 TO n
    value = TryMove(player, ply, depth, i, floor, enough)
    IF value > best THEN best = value
    IF best > floor THEN floor = best
    IF floor >= enough THEN EXIT FOR
  NEXT
  BestFor = best
END FUNCTION

' What the pieces are worth, from your side: men are better when they are near the other side, and at the back they guard it.
FUNCTION Material
  FOR i = 1 TO 32
    piece = board(dark(i))
    IF piece <> 0 THEN
      row = (i - 1) \ 4                 ' 0 at the top, 7 at the bottom
      column = (i - 1) MOD 4
      IF column = 0 OR column = 3 THEN middle = 0 ELSE middle = 4
      SELECT CASE piece
        CASE 1
          sum = sum + MANVALUE + (7 - row) * 3 + middle
          IF row = 7 THEN sum = sum + 12
        CASE -1
          sum = sum - MANVALUE - row * 3 - middle
          IF row = 0 THEN sum = sum - 12
        CASE 2: sum = sum + KINGVALUE + middle * 2
        CASE -2: sum = sum - KINGVALUE - middle * 2
      END SELECT
    END IF
  NEXT
  Material = sum
END FUNCTION

' Finds the moves of a player, or only those of one piece that goes on jumping.
SUB FindMoves (player, ply, only, n, jumps)
  n = 0
  jumps = FALSE
  FOR i = 1 TO 32
    square = dark(i)
    piece = board(square) * player
    IF piece > 0 AND (only = 0 OR only = square) THEN
      first = 1: last = 4               ' A king goes four ways, a man only forwards
      IF piece = 1 THEN
        IF player = YOU THEN last = 2 ELSE first = 3
      END IF
      FOR way = first TO last
        near = square + ahead(way)
        SELECT CASE board(near) * player
          CASE 0
            IF NOT (jumps AND MUSTJUMP) AND only = 0 THEN
              n = n + 1
              from(ply, n) = square: dest(ply, n) = near
            END IF
          CASE -1, -2
            IF board(near + ahead(way)) = 0 THEN
              IF NOT jumps AND MUSTJUMP THEN n = 0      ' Forget the simple moves
              jumps = TRUE
              n = n + 1
              from(ply, n) = square: dest(ply, n) = near + ahead(way)
            END IF
        END SELECT
      NEXT
    END IF
  NEXT
END SUB

' Makes a move. It tells which piece moved, which one was taken (or 0), and whether a man became a king.
SUB MakeMove (a, b, piece, taken, crowned)
  piece = board(a)
  board(a) = 0
  board(b) = piece
  taken = 0
  crowned = FALSE
  IF ABS(b - a) > 12 THEN taken = board((a + b) \ 2): board((a + b) \ 2) = 0
  IF (piece = 1 AND b < 20) OR (piece = -1 AND b > 80) THEN crowned = TRUE: board(b) = piece * 2
END SUB

SUB SetUp
  FOR i = 0 TO 99
    board(i) = EDGE
  NEXT
  FOR i = 1 TO 32
    board(dark(i)) = 0
    IF i <= 12 THEN board(dark(i)) = COMPUTER
    IF i >= 21 THEN board(dark(i)) = YOU
  NEXT
END SUB

' The pictures.

FUNCTION SquareX (square)
  SquareX = BOARDX + (square MOD 10 - 1) * CELL + CELL \ 2
END FUNCTION

FUNCTION SquareY (square)
  SquareY = BOARDY + (square \ 10 - 1) * CELL + CELL \ 2
END FUNCTION

' Moves a piece from one square to another. Putting it with XOR twice at the same place takes it away.
SUB Slide (a, b)
  piece = board(a) + 2
  x1 = SquareX(a) - RADIUS: y1 = SquareY(a) - RADIUS - 2
  x2 = SquareX(b) - RADIUS: y2 = SquareY(b) - RADIUS - 2
  steps = ABS(x2 - x1) \ 4
  x = x1: y = y1
  FOR i = 1 TO steps
    t# = TIMER
    PUT (x, y), picture(0, piece), XOR
    x = x1 + (x2 - x1) * i \ steps
    y = y1 + (y2 - y1) * i \ steps
    PUT (x, y), picture(0, piece), XOR
    DO: LOOP WHILE TIMER < t# + .016
  NEXT
END SUB

SUB DrawSquare (square)
  x = SquareX(square): y = SquareY(square)
  LINE (x - CELL \ 2, y - CELL \ 2)-STEP(CELL - 1, CELL - 1), 0, BF
  IF board(square) <> 0 THEN PUT (x - RADIUS, y - RADIUS - 2), picture(0, board(square) + 2), XOR
END SUB

SUB Frame (square, inner, outer, c)
  x = SquareX(square) - CELL \ 2: y = SquareY(square) - CELL \ 2
  FOR i = inner TO outer - 1
    LINE (x + i, y + i)-(x + CELL - 1 - i, y + CELL - 1 - i), c, B
  NEXT
END SUB

SUB MakePictures
  FOR piece = -2 TO 2
    IF piece <> 0 THEN
      CLS
      DrawPiece RADIUS, RADIUS + 2, piece
      GET (0, 0)-(2 * RADIUS, 2 * RADIUS + 5), picture(0, piece + 2)
    END IF
  NEXT
  CLS
END SUB

SUB DrawPiece (x, y, piece)
  IF piece > 0 THEN c = RED: shadow = REDSHADE: crown = GOLD ELSE c = IVORY: shadow = IVORYSHADE: crown = REDSHADE
  FOR i = 3 TO -2 STEP -1
    IF i > -2 THEN Disc x, y + i, RADIUS, shadow ELSE Disc x, y + i, RADIUS, c
  NEXT
  IF ABS(piece) = 1 THEN
    Disc x, y - 2, RADIUS - 5, shadow
    Disc x, y - 2, RADIUS - 7, c
  ELSE
    FOR i = -12 TO 12                   ' The crown has three points
      LINE (x + i, y + 6)-(x + i, y - ABS(ABS(i) - 6) * 2), crown
    NEXT
    LINE (x - 12, y + 3)-(x + 12, y + 3), c
  END IF
END SUB

SUB Disc (x, y, size, c)
  FOR i = -size TO size
    half = SQR(size * size - i * i)
    LINE (x - half, y + i)-(x + half, y + i), c
  NEXT
END SUB

SUB DrawTable (level)
  CLS
  FOR i = 0 TO 11
    IF i < 3 OR i > 9 THEN c = IVORYSHADE ELSE c = WOOD
    LINE (BOARDX - 12 + i, BOARDY - 12 + i)-(BOARDX + 8 * CELL + 11 - i, BOARDY + 8 * CELL + 11 - i), c, B
  NEXT
  FOR row = 0 TO 7
    FOR column = 0 TO 7
      IF (row + column) MOD 2 = 0 THEN LINE (BOARDX + column * CELL, BOARDY + row * CELL)-STEP(CELL - 1, CELL - 1), LIGHT, BF
    NEXT
  NEXT
  FOR i = 1 TO 32
    IF board(dark(i)) <> 0 THEN DrawSquare dark(i)
  NEXT
  DrawText 482, 26, "CHECKERS", 2, REDSHADE
  DrawText 480, 24, "CHECKERS", 2, IVORY
  LINE (464, 70)-(624, 71), WOOD, BF
  DrawPiece 490, 110, COMPUTER
  DrawPiece 490, 170, YOU
  COLOR IVORY
  LOCATE 7, 67: PRINT "Computer";
  LOCATE 11, 67: PRINT "You";
  COLOR GREY
  LOCATE 14, 59: PRINT "Level: "; LevelName$(level);
  LINE (464, 270)-(624, 271), WOOD, BF
  LINE (464, 372)-(624, 373), WOOD, BF
  LOCATE 25, 59: PRINT "Arrows  move";
  LOCATE 26, 59: PRINT "Enter   pick up";
  LOCATE 27, 59: PRINT "        and put down";
  LOCATE 28, 59: PRINT "Esc     menu";
  DrawCounts
END SUB

' How many pieces everybody has, and how many rounds were won.
SUB DrawCounts
  FOR i = 1 TO 32
    IF board(dark(i)) > 0 THEN yours = yours + 1
    IF board(dark(i)) < 0 THEN others = others + 1
  NEXT
  COLOR GREY
  LOCATE 8, 67: PRINT LTRIM$(STR$(others)); " left ";
  LOCATE 12, 67: PRINT LTRIM$(STR$(yours)); " left ";
  LOCATE 15, 59: PRINT "Won:"; wins(YOU); " Lost:"; wins(COMPUTER);
END SUB

SUB DrawTitle (y)
  DrawText 194, y + 4, "CHECKERS", 4, REDSHADE
  DrawText 192, y, "CHECKERS", 4, IVORY
END SUB

FUNCTION LevelName$ (level)
  LevelName$ = RTRIM$(MID$("Easy  MediumHard  ", level * 6 - 5, 6))
END FUNCTION

' The menu. Up and Down change the level; Esc makes it 0.
SUB ChooseLevel (level)
  CLS
  DrawTitle 40
  FOR i = 0 TO 7                        ' A strip of the board as an ornament
    IF i MOD 2 THEN c = LIGHT ELSE c = 0
    LINE (112 + i * CELL, 126)-STEP(CELL - 1, CELL - 1), c, BF
  NEXT
  LINE (110, 124)-(529, 179), WOOD, B
  DrawPiece 112 + 26, 152, YOU
  DrawPiece 112 + 26 + 2 * CELL, 152, YOU * 2
  DrawPiece 112 + 26 + 4 * CELL, 152, COMPUTER * 2
  DrawPiece 112 + 26 + 6 * CELL, 152, COMPUTER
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
  c = WOOD: ink = IVORY
  IF chosen THEN c = GOLD: ink = REDSHADE
  LINE (200, y)-(440, y + 44), c, BF
  DrawText 320 - LEN(text$) * 8, y + 6, text$, 2, ink
END SUB

' Three lines of text beside the board.
SUB Message (line1$, line2$, line3$, c)
  COLOR c
  LOCATE 19, 59: PRINT line1$; SPACE$(20 - LEN(line1$));
  LOCATE 20, 59: PRINT line2$; SPACE$(20 - LEN(line2$));
  LOCATE 22, 59: PRINT line3$; SPACE$(20 - LEN(line3$));
END SUB

SUB Centre (row, text$, c)
  COLOR c
  LOCATE row, 41 - LEN(text$) \ 2
  PRINT text$;
END SUB

' Red, green and blue go from 0 to 63. Colour 0 is the background, also behind printed text.
SUB SetColours
  FOR i = 0 TO 8 STEP 8                 ' Everything twice: on dark squares and on light ones
    Shade RED + i, 54, 11, 10
    Shade REDSHADE + i, 30, 4, 6
    Shade IVORY + i, 62, 58, 48
    Shade IVORYSHADE + i, 42, 35, 25
    Shade GOLD + i, 63, 49, 12
    Shade WOOD + i, 27, 16, 9
    Shade GREY + i, 41, 48, 42
  NEXT
  Shade 0, 6, 20, 14
  Shade LIGHT, 53, 48, 34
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
