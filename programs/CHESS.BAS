' Title: Chess
' Kind: Board and cards
' About: The whole game of chess, against an opponent that thinks ahead.
' Keys: Arrows move, Enter or Space picks up and puts down. Esc goes back, and ends the game at the menu.
' Touch: Tap a piece, and then the square where it goes.
DEFINT A-Z
CLEAR , , 16000                 ' More room for a FUNCTION that calls itself

' Things to try: the shapes of the pieces (at Shapes), what they are worth (in Judge), and the levels (in SetLevel).
CONST CELL = 52                 ' The size of a square, in pixels
CONST BOARDX = 32, BOARDY = 18  ' Where the board starts

' White pieces are more than 0 on the board, black ones less. The pieces of both sides move by the same rules, so most
' SUBs multiply by the side, which is 1 for white and -1 for black.
CONST PAWN = 1, KNIGHT = 2, BISHOP = 3, ROOK = 4, QUEEN = 5, KING = 6, OFFBOARD = 99
CONST WHITE = 1, BLACK = -1
' The kinds of move. A pawn that becomes another piece has PROMOTE plus that piece.
CONST SIMPLE = 0, TWOSTEPS = 1, ENPASSANT = 2, CASTLE = 3, PROMOTE = 10

CONST MATE = 20000, INFINITE = 30000
CONST TRUE = -1, FALSE = 0

' The colours. 4, 8 and 12 are squares, and each comes with three more that look the same everywhere: 1, 2 and 3 are the
' pieces. So a piece that PUT mixes with a square by XOR has the right colours on all of them.
CONST INK = 1, IVORY = 2, MIDDLE = 3, DARK = 4, LIGHT = 8, GOLD = 12

DIM SHARED board(0 TO 119)              ' 21 is a8, 28 is h8, 91 is a1 and 98 is h1. Around them is an edge
DIM SHARED kings(-1 TO 1)               ' Where the kings are
DIM SHARED rights                       ' Who may still castle: 1 and 2 for white (short, long), 4 and 8 for black
DIM SHARED passed                       ' The square that a pawn has just jumped over, for taking en passant
DIM SHARED position                     ' What all pieces together are worth; more than 0 is good for white
DIM SHARED worth(-6 TO 6, 0 TO 119)     ' What each piece is worth on each square
DIM SHARED keeps(0 TO 119)              ' The rights that remain when something moves from or to a square
DIM SHARED steps(1 TO 8), hops(1 TO 8)  ' How bishops (1 to 4), rooks (5 to 8) and knights go

' The moves that were found. Every depth of the computer's thinking (called ply) has its own part of the list.
DIM SHARED from(0 TO 2000), dest(0 TO 2000), kind(0 TO 2000), rank(0 TO 2000)
DIM SHARED first(0 TO 41)
DIM SHARED allKinds                     ' FALSE: a pawn only becomes a queen
' To take a move back
DIM SHARED taken(0 TO 40), oldRights(0 TO 40), oldPassed(0 TO 40), oldPosition(0 TO 40)

DIM SHARED stopAt#, timeUp, mayStop, looked             ' For the time that the computer thinks
DIM SHARED seconds, most, luck                          ' The level: see SetLevel
DIM SHARED seen$(0 TO 110), seenCount                   ' The positions since the last capture or pawn move
DIM SHARED lines$(1 TO 6)                               ' The last moves, as text
DIM SHARED lastFrom, lastDest                           ' The squares that are lit
DIM SHARED you                                          ' Your colour
DIM SHARED tapX, tapY                                   ' Where the screen was touched
DIM SHARED wins(-1 TO 1)
DIM SHARED font(32 TO 126, 0 TO 15)
DIM SHARED shape(1 TO 6, 0 TO 41, 1 TO 2)               ' How far each piece goes to the left and right, line by line
DIM SHARED picture(560, -6 TO 6)

FOR i = 1 TO 8: READ steps(i), hops(i): NEXT
DATA -11, -21, -9, -19, 9, -12, 11, -8, -10, 8, -1, 12, 1, 19, 10, 21
FOR i = 0 TO 119: keeps(i) = 15: NEXT
keeps(95) = 12: keeps(98) = 14: keeps(91) = 13          ' White's king and rooks
keeps(25) = 3: keeps(28) = 11: keeps(21) = 7            ' Black's

SCREEN 12
PEN ON
LoadFont
ReadShapes
MakePictures
SetColours
level = 1
DO
  ChooseLevel level
  IF level = 0 THEN EXIT DO
  SetLevel level
  ERASE wins
  you = WHITE                           ' White always starts
  DO
    PlayRound level, k$
    you = -you
  LOOP UNTIL k$ = CHR$(27)
LOOP
SCREEN 0: WIDTH 80
PRINT "Thanks for playing."
END

SUB SetLevel (level)
  SELECT CASE level                     ' Two moves ahead is its own move and your answer
    CASE 1: most = 2: seconds = 3: luck = 200           ' luck is how much worse a move may be that it picks
    CASE 2: most = 3: seconds = 5: luck = 15
    CASE 3: most = 20: seconds = 8: luck = 6
  END SELECT
END SUB

' Plays one round. Afterwards k$ is the key that was pressed: Esc for the menu, anything else for another round.
SUB PlayRound (level, k$)
  SetUp
  DrawTable level
  side = WHITE
  number = 1
  IF you = WHITE THEN cursor = 85 ELSE cursor = 35
  DO
    allKinds = (side = you)
    LegalMoves side, n
    check = Attacked(kings(side), -side)
    IF n = 0 THEN
      IF check THEN winner = -side: reason$ = "Checkmate!" ELSE winner = 0: reason$ = "Stalemate."
      EXIT DO
    END IF
    winner = 0
    reason$ = DrawReason$
    IF reason$ <> "" THEN EXIT DO

    IF side = you THEN
      YourMove n, check, cursor, move
      IF move < 0 THEN k$ = CHR$(27): EXIT SUB
    ELSE
      ComputerMove side, n, move
    END IF
    text$ = MoveText$(move)
    quiet = ABS(board(from(move))) > PAWN AND board(dest(move)) = 0
    ShowMove side, move
    IF Attacked(kings(-side), side) THEN text$ = text$ + "+": SOUND 700, 1
    AddText text$, side, number
    IF side = BLACK THEN number = number + 1
    IF NOT quiet THEN seenCount = 0
    seenCount = seenCount + 1
    seen$(seenCount) = PositionText$
    side = -side
  LOOP

  wins(winner * you) = wins(winner * you) + 1
  DrawScores
  SELECT CASE winner * you
    CASE 1
      Message reason$, "You win!", "Enter: next round", GOLD
      PLAY "MB T180 L16 O3 G > C E G E L8 G"
    CASE -1
      Message reason$, "The computer wins.", "Enter: next round", IVORY
      PLAY "MB T140 L8 O3 E C O2 L4 G"
    CASE 0
      Message reason$, "It's a draw.", "Enter: next round", IVORY
      PLAY "MB T160 L16 O3 E C E C"
  END SELECT
  Pause .4
  DO WHILE INKEY$ <> "": LOOP           ' Forget the keys and taps that came too early
  early = PEN(0)
  DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(27) OR k$ = CHR$(13) OR k$ = " " OR k$ = "TAP"
END SUB

' Why the game is a draw, or nothing.
FUNCTION DrawReason$
  FOR i = 1 TO seenCount
    IF seen$(i) = seen$(seenCount) THEN times = times + 1
  NEXT
  FOR row = 20 TO 90 STEP 10
    FOR square = row + 1 TO row + 8
      SELECT CASE ABS(board(square))
        CASE KNIGHT, BISHOP: small = small + 1
        CASE PAWN, ROOK, QUEEN: small = small + 9
      END SELECT
    NEXT
  NEXT
  IF times >= 3 THEN DrawReason$ = "Three times the same."
  IF seenCount > 100 THEN DrawReason$ = "50 quiet moves."
  IF small < 2 THEN DrawReason$ = "Too few pieces."
END FUNCTION

FUNCTION PositionText$
  FOR row = 20 TO 90 STEP 10
    FOR square = row + 1 TO row + 8
      t$ = t$ + CHR$(70 + board(square))
    NEXT
  NEXT
  PositionText$ = t$ + CHR$(65 + rights) + CHR$(passed)
END FUNCTION

' --- Your move -------------------------------------------------------------------------------------------------------

' You choose one of the n moves that were found. It gives move = -1 if you want to stop.
SUB YourMove (n, check, cursor, move)
  held = 0                              ' The square of the piece that you picked up
  DO
    IF held THEN
      Message "Where to?", "", "", GOLD
    ELSEIF check THEN
      Message "Check!", "Save your king.", "", GOLD
    ELSE
      Message "Your move.", "Pick up a piece.", "", IVORY
    END IF
    DO
      DrawCursor cursor, TRUE
      k$ = KeyOrTap$
      DrawCursor cursor, FALSE
      IF held THEN ShowTargets held, n, TRUE
      row = cursor \ 10 - 2
      column = cursor MOD 10 - 1
      SELECT CASE k$
        CASE CHR$(0) + "H": row = (row - you) AND 7     ' AND 7 goes round from one edge to the other
        CASE CHR$(0) + "P": row = (row + you) AND 7
        CASE CHR$(0) + "K": column = (column - you) AND 7
        CASE CHR$(0) + "M": column = (column + you) AND 7
        CASE "TAP"
          IF tapX >= BOARDX AND tapX < BOARDX + 8 * CELL AND tapY >= BOARDY AND tapY < BOARDY + 8 * CELL THEN
            column = (tapX - BOARDX) \ CELL: row = (tapY - BOARDY) \ CELL
            IF you = BLACK THEN column = 7 - column: row = 7 - row
            k$ = CHR$(13)
          END IF
        CASE CHR$(27)
          Message "Leave this game?", "Enter: yes", "Another key: no", GOLD
          answer$ = KeyOrTap$
          IF answer$ = CHR$(13) OR answer$ = CHR$(27) THEN move = -1: EXIT SUB
          EXIT DO
      END SELECT
      cursor = row * 10 + column + 21
    LOOP UNTIL k$ = CHR$(13) OR k$ = " "

    IF k$ <> CHR$(27) THEN
      movable = FALSE
      move = -1
      FOR i = 0 TO n - 1
        IF from(i) = held AND dest(i) = cursor AND move < 0 THEN move = i
        IF from(i) = cursor THEN movable = TRUE
      NEXT
      IF held THEN ShowTargets held, n, FALSE
      IF move >= 0 THEN
        IF kind(move) > PROMOTE THEN ChoosePiece move
        EXIT SUB
      END IF
      IF movable AND cursor <> held THEN
        held = cursor
        SOUND 400, .5
        ShowTargets held, n, TRUE
      ELSE
        IF cursor <> held THEN SOUND 110, 2
        held = 0
      END IF
    END IF
  LOOP
END SUB

' Shows, or hides, where a piece can go: a dot on an empty square and a frame around a piece that it can take.
SUB ShowTargets (held, n, show)
  IF show THEN Frame held, 0, 1, GOLD ELSE DrawSquare held
  FOR i = 0 TO n - 1
    IF from(i) = held THEN
      IF NOT show THEN
        DrawSquare dest(i)
      ELSEIF board(dest(i)) <> 0 THEN
        Frame dest(i), 0, 1, GOLD
      ELSE
        Disc SquareX(dest(i)) + CELL \ 2, SquareY(dest(i)) + CELL \ 2, 6, INK
        Disc SquareX(dest(i)) + CELL \ 2, SquareY(dest(i)) + CELL \ 2, 5, GOLD
      END IF
    END IF
  NEXT
END SUB

' A pawn has come to the other side. The four moves for a queen, rook, bishop and knight follow each other in the list.
SUB ChoosePiece (move)
  Message "What does it become?", "Left, Right, Enter", "", GOLD
  choice = 0
  DO
    FOR i = 0 TO 3
      IF i = choice THEN c = GOLD ELSE c = DARK
      LINE (464 + i * 40, 326)-STEP(38, 46), c, BF
      PUT (461 + i * 40, 327), picture(0, (QUEEN - i) * you), XOR
    NEXT
    k$ = KeyOrTap$
    IF k$ = "TAP" AND tapX >= 464 AND tapX < 624 AND tapY >= 326 AND tapY < 373 THEN choice = (tapX - 464) \ 40: k$ = CHR$(13)
    IF k$ = CHR$(0) + "K" THEN choice = (choice + 3) MOD 4
    IF k$ = CHR$(0) + "M" THEN choice = (choice + 1) MOD 4
  LOOP UNTIL k$ = CHR$(13) OR k$ = " "
  move = move + choice
  LINE (464, 326)-(639, 373), 0, BF
END SUB

' --- The computer's move ---------------------------------------------------------------------------------------------

' The computer looks one move ahead, then two, then three, and so on until its time is over. Two it always finishes.
SUB ComputerMove (side, n, move)
  t# = TIMER
  stopAt# = t# + seconds
  timeUp = FALSE
  Judge
  FOR i = 0 TO n - 1
    j = INT(RND * n)                    ' Mix the moves, so that it doesn't always play the same game
    SwapMoves i, j
  NEXT
  FOR i = 0 TO n - 1                    ' A bit of luck for every move makes it play worse
    rank(i) = INT(RND * luck)
  NEXT
  FOR depth = 1 TO most
    mayStop = depth > 2
    best = -INFINITE
    FOR i = 0 TO n - 1
      Message "The computer thinks.", "Moves ahead:" + STR$(depth), "Best: " + MoveText$(0), MIDDLE
      LINE (464, 364)-(464 + 160& * (i + 1) \ n, 367), GOLD, BF
      LINE -(624, 364), DARK, BF
      bonus = rank(i)
      MakeMove side, 0, i
      IF SeenBefore THEN
        value = 0                       ' Doing the same again leads to a draw
      ELSE
        value = bonus - BestFor(-side, 1, depth - 1, -INFINITE, bonus - best)
      END IF
      TakeBack side, 0, i
      IF timeUp THEN EXIT FOR
      IF value > best THEN
        best = value
        SwapMoves 0, i                  ' The best one goes first
        SWAP rank(0), rank(i)
      END IF
    NEXT
    IF timeUp OR ABS(best) > MATE - 100 OR n = 1 THEN EXIT FOR
  NEXT
  LINE (464, 364)-(624, 367), 0, BF
  DO: LOOP WHILE TIMER < t# + .5
  move = 0
END SUB

SUB SwapMoves (i, j)
  SWAP from(i), from(j)
  SWAP dest(i), dest(j)
  SWAP kind(i), kind(j)
END SUB

FUNCTION SeenBefore
  now$ = PositionText$
  FOR i = 1 TO seenCount
    IF seen$(i) = now$ THEN SeenBefore = TRUE
  NEXT
END FUNCTION

' What the position is worth to the side that is to move, if both choose the best moves from here.
' A move that is worth at least enough needs no better one: the other side will avoid this position anyway.
FUNCTION BestFor (side, ply, depth, least, enough)
  looked = looked + 1
  IF looked > 40 THEN
    looked = 0
    late# = TIMER - stopAt#
    IF (late# > 0 AND mayStop) OR late# > 5 THEN timeUp = TRUE
  END IF
  IF timeUp THEN EXIT FUNCTION

  best = -INFINITE
  floor = least
  IF depth <= 0 THEN                    ' From here it looks only at captures, until there are no good ones left
    best = side * position
    IF best >= enough OR ply > 38 THEN BestFor = best: EXIT FUNCTION
    IF best > floor THEN floor = best
  END IF
  FindMoves side, ply, depth <= 0
  FOR i = first(ply) TO first(ply + 1) - 1
    top = i                             ' Try the best captures first
    FOR j = i + 1 TO first(ply + 1) - 1
      IF rank(j) > rank(top) THEN top = j
    NEXT
    IF top > i THEN SwapMoves i, top: SWAP rank(i), rank(top)
    MakeMove side, ply, i
    IF NOT Attacked(kings(side), -side) THEN
      legal = legal + 1
      value = -BestFor(-side, ply + 1, depth - 1, -enough, -floor)
      IF value > best THEN best = value
      IF best > floor THEN floor = best
    END IF
    TakeBack side, ply, i
    IF timeUp THEN EXIT FUNCTION
    IF floor >= enough THEN EXIT FOR
  NEXT
  IF legal = 0 AND depth > 0 THEN       ' Mate, and the sooner the worse, or stalemate
    IF Attacked(kings(side), -side) THEN best = ply - MATE ELSE best = 0
  END IF
  BestFor = best
END FUNCTION

' Decides what every piece is worth on every square, and adds up the position.
SUB Judge
  FOR square = 21 TO 98
    heavy = heavy - (ABS(board(square)) = QUEEN) * 2 - (ABS(board(square)) = ROOK)
  NEXT
  position = 0
  FOR row = 0 TO 7                      ' 0 is the piece's own side of the board
    FOR column = 0 TO 7
      central = 14 - ABS(2 * column - 7) - ABS(2 * row - 7)              ' 0 in the corners, 12 in the centre
      FOR piece = PAWN TO KING
        SELECT CASE piece
          CASE PAWN                     ' Walk to the other side, in the centre first
            value = 100 + (row - 1) * (row - 1) * 2
            IF column = 3 OR column = 4 THEN IF row < 4 THEN value = value + row * 10 - 15
            IF column > 4 AND row < 4 THEN value = value - row * 5
          CASE KNIGHT: value = 295 + central * 4
          CASE BISHOP: value = 310 + central * 2
          CASE ROOK: value = 500: IF row = 6 THEN value = 520
          CASE QUEEN: value = 900 + central
          CASE KING
            IF heavy < 4 THEN           ' Near the end the king helps, before that it hides
              value = central * 5
            ELSE
              value = -20 * row
              IF row = 0 AND (column < 3 OR column = 6) THEN value = 30
            END IF
        END SELECT
        worth(piece, 91 + column - row * 10) = value
        worth(-piece, 21 + column + row * 10) = -value
      NEXT
    NEXT
  NEXT
  FOR row = 20 TO 90 STEP 10
    FOR square = row + 1 TO row + 8
      position = position + worth(board(square), square)
    NEXT
  NEXT
END SUB

' --- The rules -------------------------------------------------------------------------------------------------------

SUB SetUp
  FOR i = 0 TO 119: board(i) = OFFBOARD: NEXT
  FOR i = 1 TO 8
    piece = VAL(MID$("42356324", i, 1))
    board(20 + i) = -piece
    board(30 + i) = -PAWN
    FOR row = 40 TO 70 STEP 10: board(row + i) = 0: NEXT
    board(80 + i) = PAWN
    board(90 + i) = piece
    IF i < 7 THEN lines$(i) = ""
  NEXT
  kings(WHITE) = 95: kings(BLACK) = 25
  rights = 15
  passed = 0
  lastFrom = 0: lastDest = 0
  seenCount = 1
  seen$(1) = PositionText$
END SUB

' Finds the moves by the rules, and keeps the n of them that don't leave the king in danger. They are 0 to n - 1.
SUB LegalMoves (side, n)
  first(0) = 0
  FindMoves side, 0, FALSE
  n = 0
  FOR i = 0 TO first(1) - 1
    MakeMove side, 0, i
    good = NOT Attacked(kings(side), -side)
    TakeBack side, 0, i
    IF good THEN SwapMoves n, i: n = n + 1
  NEXT
END SUB

' Finds the moves of all pieces, without looking at what happens to the king.
SUB FindMoves (side, ply, captures)
  n = first(ply)
  FOR row = 20 TO 90 STEP 10
    FOR a = row + 1 TO row + 8
      SELECT CASE board(a) * side
        CASE PAWN
          ahead = a - 10 * side
          IF side = WHITE THEN last = 20: start = 80 ELSE last = 90: start = 30
          IF ahead - ahead MOD 10 = last THEN k = PROMOTE + QUEEN ELSE k = SIMPLE
          IF board(ahead) = 0 AND (k > SIMPLE OR NOT captures) THEN
            from(n) = a: dest(n) = ahead: kind(n) = k: rank(n) = k: n = n + 1
            IF k > SIMPLE AND allKinds THEN OtherPieces n
            IF row = start THEN
              IF board(ahead - 10 * side) = 0 THEN
                from(n) = a: dest(n) = ahead - 10 * side: kind(n) = TWOSTEPS: rank(n) = 0: n = n + 1
              END IF
            END IF
          END IF
          FOR b = ahead - 1 TO ahead + 1 STEP 2
            target = board(b) * side
            IF target < 0 AND target >= -KING THEN
              from(n) = a: dest(n) = b: kind(n) = k: rank(n) = 9 - 10 * target: n = n + 1
              IF k > SIMPLE AND allKinds THEN OtherPieces n
            ELSEIF b = passed THEN
              from(n) = a: dest(n) = b: kind(n) = ENPASSANT: rank(n) = 19: n = n + 1
            END IF
          NEXT

        CASE KNIGHT
          FOR way = 1 TO 8
            b = a + hops(way)
            target = board(b) * side
            IF target < 0 AND target >= -KING THEN
              from(n) = a: dest(n) = b: kind(n) = SIMPLE: rank(n) = 8 - 10 * target: n = n + 1
            ELSEIF target = 0 AND NOT captures THEN
              from(n) = a: dest(n) = b: kind(n) = SIMPLE: rank(n) = 0: n = n + 1
            END IF
          NEXT

        CASE BISHOP TO KING
          piece = board(a) * side
          IF piece = ROOK THEN way1 = 5 ELSE way1 = 1
          IF piece = BISHOP THEN way2 = 4 ELSE way2 = 8
          FOR way = way1 TO way2
            b = a + steps(way)
            DO WHILE board(b) = 0
              IF NOT captures THEN from(n) = a: dest(n) = b: kind(n) = SIMPLE: rank(n) = 0: n = n + 1
              IF piece = KING THEN EXIT DO
              b = b + steps(way)
            LOOP
            target = board(b) * side
            IF target < 0 AND target >= -KING THEN
              from(n) = a: dest(n) = b: kind(n) = SIMPLE: rank(n) = 10 - piece - 10 * target: n = n + 1
            END IF
          NEXT
          IF piece = KING AND rights > 0 AND NOT captures THEN FindCastling side, a, n
      END SELECT
    NEXT
  NEXT
  first(ply + 1) = n
END SUB

' A pawn can also become a rook, a bishop or a knight.
SUB OtherPieces (n)
  FOR piece = ROOK TO KNIGHT STEP -1
    from(n) = from(n - 1): dest(n) = dest(n - 1): kind(n) = PROMOTE + piece: rank(n) = 0
    n = n + 1
  NEXT
END SUB

' The king castles if it and the rook haven't moved, nothing is between them, and no square on its way is attacked.
SUB FindCastling (side, a, n)
  IF side = WHITE THEN mine = rights AND 3 ELSE mine = rights \ 4
  IF mine = 0 THEN EXIT SUB
  IF Attacked(a, -side) THEN EXIT SUB
  IF mine AND 1 THEN
    IF board(a + 1) = 0 AND board(a + 2) = 0 THEN
      IF NOT Attacked(a + 1, -side) THEN from(n) = a: dest(n) = a + 2: kind(n) = CASTLE: rank(n) = 5: n = n + 1
    END IF
  END IF
  IF mine AND 2 THEN
    IF board(a - 1) = 0 AND board(a - 2) = 0 AND board(a - 3) = 0 THEN
      IF NOT Attacked(a - 1, -side) THEN from(n) = a: dest(n) = a - 2: kind(n) = CASTLE: rank(n) = 4: n = n + 1
    END IF
  END IF
END SUB

' Whether this side attacks a square.
FUNCTION Attacked (square, side)
  Attacked = TRUE
  FOR way = 1 TO 8
    IF board(square + hops(way)) * side = KNIGHT THEN EXIT FUNCTION
  NEXT
  FOR way = 1 TO 8
    b = square + steps(way)
    near = TRUE
    DO WHILE board(b) = 0
      b = b + steps(way)
      near = FALSE
    LOOP
    SELECT CASE board(b) * side
      CASE QUEEN: EXIT FUNCTION
      CASE BISHOP: IF way < 5 THEN EXIT FUNCTION
      CASE ROOK: IF way > 4 THEN EXIT FUNCTION
      CASE KING: IF near THEN EXIT FUNCTION
      CASE PAWN: IF near AND way < 5 AND SGN(steps(way)) = side THEN EXIT FUNCTION
    END SELECT
  NEXT
  Attacked = FALSE
END FUNCTION

SUB MakeMove (side, ply, i)
  a = from(i): b = dest(i)
  piece = board(a)
  taken(ply) = board(b)
  oldRights(ply) = rights
  oldPassed(ply) = passed
  oldPosition(ply) = position
  position = position - worth(piece, a) + worth(piece, b) - worth(board(b), b)
  board(b) = piece
  board(a) = 0
  passed = 0
  rights = rights AND keeps(a) AND keeps(b)
  IF piece = KING * side THEN kings(side) = b
  SELECT CASE kind(i)
    CASE SIMPLE
    CASE TWOSTEPS: passed = (a + b) \ 2
    CASE ENPASSANT
      position = position - worth(-side, b + 10 * side)
      board(b + 10 * side) = 0
    CASE CASTLE
      IF b > a THEN r1 = b + 1: r2 = b - 1 ELSE r1 = b - 2: r2 = b + 1
      board(r1) = 0
      board(r2) = ROOK * side
      position = position - worth(ROOK * side, r1) + worth(ROOK * side, r2)
    CASE ELSE
      board(b) = (kind(i) - PROMOTE) * side
      position = position - worth(piece, b) + worth(board(b), b)
  END SELECT
END SUB

SUB TakeBack (side, ply, i)
  a = from(i): b = dest(i)
  board(a) = board(b)
  board(b) = taken(ply)
  rights = oldRights(ply)
  passed = oldPassed(ply)
  position = oldPosition(ply)
  IF board(a) = KING * side THEN kings(side) = a
  SELECT CASE kind(i)
    CASE SIMPLE, TWOSTEPS
    CASE ENPASSANT: board(b + 10 * side) = -side
    CASE CASTLE
      IF b > a THEN r1 = b + 1: r2 = b - 1 ELSE r1 = b - 2: r2 = b + 1
      board(r1) = ROOK * side
      board(r2) = 0
    CASE ELSE: board(a) = PAWN * side
  END SELECT
END SUB

' --- The pictures ----------------------------------------------------------------------------------------------------

' Black sits at the top, unless you play black.
FUNCTION SquareX (square)
  column = square MOD 10 - 1
  IF you = BLACK THEN column = 7 - column
  SquareX = BOARDX + column * CELL
END FUNCTION

FUNCTION SquareY (square)
  row = square \ 10 - 2
  IF you = BLACK THEN row = 7 - row
  SquareY = BOARDY + row * CELL
END FUNCTION

FUNCTION SquareColour (square)
  IF (square \ 10 + square MOD 10) MOD 2 THEN c = LIGHT ELSE c = DARK
  IF square = lastFrom OR square = lastDest THEN c = GOLD
  SquareColour = c
END FUNCTION

SUB DrawSquare (square)
  x = SquareX(square): y = SquareY(square)
  LINE (x, y)-STEP(CELL - 1, CELL - 1), SquareColour(square), BF
  IF board(square) <> 0 THEN PUT (x + 4, y + 3), picture(0, board(square)), XOR
END SUB

SUB Frame (square, inner, outer, c)
  x = SquareX(square): y = SquareY(square)
  FOR i = inner TO outer
    LINE (x + i, y + i)-(x + CELL - 1 - i, y + CELL - 1 - i), c, B
  NEXT
END SUB

SUB DrawCursor (square, show)
  IF show THEN
    Frame square, 0, 0, INK
    Frame square, 1, 2, IVORY
  ELSE
    Frame square, 0, 2, SquareColour(square)
  END IF
END SUB

' Makes a move on the board and shows it.
SUB ShowMove (side, i)
  a = from(i): b = dest(i)
  k = kind(i)
  old1 = lastFrom: old2 = lastDest
  lastFrom = 0: lastDest = 0
  IF old1 > 0 THEN DrawSquare old1: DrawSquare old2
  piece = board(a)
  board(a) = 0: DrawSquare a
  caught = board(b)
  board(b) = 0: DrawSquare b
  Slide piece, a, b
  board(a) = piece: board(b) = caught
  MakeMove side, 0, i
  lastFrom = a: lastDest = b
  DrawSquare a: DrawSquare b
  IF k = ENPASSANT THEN DrawSquare b + 10 * side
  IF k = CASTLE THEN
    IF b > a THEN r1 = b + 1: r2 = b - 1 ELSE r1 = b - 2: r2 = b + 1
    DrawSquare r1
    Slide ROOK * side, r1, r2
    DrawSquare r2
  END IF
  IF caught <> 0 OR k = ENPASSANT THEN SOUND 180, 1: SOUND 110, 1 ELSE SOUND 300, .5
END SUB

' Moves a piece from one square to another. Putting it with XOR twice at the same place takes it away.
SUB Slide (piece, a, b)
  x1 = SquareX(a) + 4: y1 = SquareY(a) + 3
  x2 = SquareX(b) + 4: y2 = SquareY(b) + 3
  far = ABS(x2 - x1)
  IF ABS(y2 - y1) > far THEN far = ABS(y2 - y1)
  count = 6 + far \ 14
  x = x1: y = y1
  PUT (x, y), picture(0, piece), XOR
  FOR i = 1 TO count
    t# = TIMER
    PUT (x, y), picture(0, piece), XOR
    x = x1 + (x2 - x1) * i \ count
    y = y1 + (y2 - y1) * i \ count
    PUT (x, y), picture(0, piece), XOR
    DO: LOOP WHILE TIMER < t# + .016
  NEXT
  PUT (x, y), picture(0, piece), XOR
END SUB

' The outlines of the pieces, pawn to king. In each line of three numbers: a height (0 is the top of the square), and how
' far the piece goes to the left and to the right of the middle there. The lines in between are filled in.
Shapes:
DATA 14,2,2, 15,5,5, 17,7,7, 21,7,7, 23,5,5, 24,4,4, 25,8,8, 27,8,8, 28,4,4, 33,5,5, 37,9,9, 39,12,12, 40,14,14, 45,14,14
DATA 9,1,5, 12,5,8, 15,8,11, 19,12,12, 22,15,13, 25,16,14, 28,14,14, 29,8,14, 31,3,14, 34,4,14, 37,8,13, 39,12,13, 40,15,15, 45,15,15
DATA 6,1,1, 8,3,3, 10,2,2, 12,4,4, 16,8,8, 20,9,9, 24,7,7, 27,5,5, 28,9,9, 30,9,9, 31,4,4, 36,5,5, 39,11,11, 40,14,14, 45,14,14
DATA 10,12,12, 17,12,12, 19,9,9, 20,8,8, 34,9,9, 36,12,12, 38,12,12, 39,15,15, 45,15,15
DATA 18,14,14, 22,13,13, 28,9,9, 29,11,11, 31,11,11, 32,6,6, 36,8,8, 39,12,12, 40,15,15, 45,15,15
DATA 14,7,7, 16,11,11, 19,12,12, 27,8,8, 28,11,11, 31,11,11, 32,7,7, 36,8,8, 39,12,12, 40,15,15, 45,15,15

SUB ReadShapes
  RESTORE Shapes
  FOR piece = PAWN TO KING
    READ y1, left1, right1
    DO
      READ y2, left2, right2
      FOR y = y1 TO y2
        shape(piece, y - 4, 1) = left1 + (left2 - left1) * (y - y1) \ (y2 - y1)
        shape(piece, y - 4, 2) = right1 + (right2 - right1) * (y - y1) \ (y2 - y1)
      NEXT
      y1 = y2: left1 = left2: right1 = right2
    LOOP UNTIL y2 = 45
  NEXT
END SUB

SUB MakePictures
  FOR piece = -KING TO KING
    IF piece <> 0 THEN
      CLS
      DrawPiece 22, 0, piece
      GET (0, 3)-(43, 47), picture(0, piece)
    END IF
  NEXT
  CLS
END SUB

SUB DrawPiece (x, y, piece)
  which = ABS(piece)
  IF piece > 0 THEN c = IVORY: detail = INK ELSE c = INK: detail = MIDDLE
  Silhouette x, y, which, 1, INK
  Silhouette x, y, which, 0, c
  FOR i = 0 TO 41                       ' A white piece has a shadow on the right, a black one some light on the left
    left1 = shape(which, i, 1): right1 = shape(which, i, 2)
    across = left1 + right1
    IF piece > 0 AND across > 4 THEN LINE (x + right1 - across \ 4, y + i + 4)-(x + right1, y + i + 4), MIDDLE
    IF piece = -KNIGHT THEN
      IF i > 6 THEN LINE (x + right1 - 4, y + i + 4)-STEP(1, 0), MIDDLE
    ELSEIF piece < 0 AND across > 4 THEN
      LINE (x - left1 + across \ 6, y + i + 4)-(x - left1 + across \ 4, y + i + 4), MIDDLE
    END IF
  NEXT
  SELECT CASE which
    CASE KNIGHT
      LINE (x - 5, y + 17)-STEP(1, 1), detail, BF       ' An eye and a nostril
      LINE (x - 13, y + 25)-STEP(1, 0), detail
    CASE BISHOP
      LINE (x + 1, y + 13)-(x + 5, y + 20), detail
      LINE (x + 2, y + 13)-(x + 6, y + 20), detail
    CASE ROOK
      LINE (x - 9, y + 19)-(x + 9, y + 19), detail
      LINE (x - 9, y + 35)-(x + 9, y + 35), detail
    CASE QUEEN, KING
      LINE (x - 9, y + 28)-(x + 9, y + 28), detail
  END SELECT
  IF which <> ROOK THEN LINE (x - 12, y + 40)-(x + 12, y + 40), detail
END SUB

' The filled shape of a piece, which can be a bit wider on all sides for its edge.
SUB Silhouette (x, y, which, more, c)
  FOR i = 0 TO 41
    left1 = shape(which, i, 1): right1 = shape(which, i, 2)
    IF left1 + right1 > 0 THEN LINE (x - left1 - more, y + i + 4 - more)-(x + right1 + more, y + i + 4 + more), c, BF
  NEXT
  SELECT CASE which
    CASE KNIGHT                         ' Two ears
      FOR i = 0 TO 5
        LINE (x + 1 - more, y + 5 + i - more)-(x + 1 + i \ 2 + more, y + 5 + i), c, BF
        LINE (x + 6 - more, y + 6 + i - more)-(x + 6 + i \ 2 + more, y + 6 + i), c, BF
      NEXT
    CASE ROOK                           ' The battlements
      FOR i = -12 TO 8 STEP 10
        LINE (x + i - more, y + 5 - more)-(x + i + 4 + more, y + 10 + more), c, BF
      NEXT
    CASE QUEEN                          ' Five points with a ball on each
      FOR i = -16 TO 16 STEP 8
        top = y + 5 + ABS(i) \ 4
        FOR j = -3 - more TO 3 + more
          LINE (x + i, top)-(x + i * 11 \ 16 + j, y + 19), c
        NEXT
        LINE (x + i - 1 - more, top - 1 - more)-(x + i + 1 + more, top + 1 + more), c, BF
      NEXT
    CASE KING                           ' The cross
      LINE (x - 1 - more, y + 4 - more)-(x + 1 + more, y + 14), c, BF
      LINE (x - 4 - more, y + 7 - more)-(x + 4 + more, y + 9 + more), c, BF
  END SELECT
END SUB

SUB Disc (x, y, size, c)
  FOR i = -size TO size
    half = SQR(size * size - i * i)
    LINE (x - half, y + i)-(x + half, y + i), c
  NEXT
END SUB

SUB DrawTable (level)
  CLS
  LINE (BOARDX - 3, BOARDY - 3)-(BOARDX + 8 * CELL + 2, BOARDY + 8 * CELL + 2), MIDDLE, B
  FOR i = 0 TO 7
    FOR j = 1 TO 8
      DrawSquare 20 + i * 10 + j
    NEXT
    DrawText 12, SquareY(20 + i * 10 + 1) + 18, CHR$(56 - i), 1, MIDDLE
    DrawText SquareX(21 + i) + 22, BOARDY + 8 * CELL + 6, CHR$(97 + i), 1, MIDDLE
  NEXT
  DrawText 506, 18, "CHESS", 2, DARK
  DrawText 504, 16, "CHESS", 2, IVORY
  LINE (464, 56)-(624, 57), DARK, BF
  COLOR IVORY
  LOCATE 5, 59: PRINT "You are ";
  IF you = WHITE THEN PRINT "white."; ELSE PRINT "black.";
  COLOR MIDDLE
  LOCATE 6, 59: PRINT "Level: "; LevelName$(level);
  DrawScores
  LINE (464, 120)-(624, 121), DARK, BF
  LINE (464, 248)-(624, 249), DARK, BF
  DrawKeys
END SUB

SUB DrawKeys
  LINE (464, 380)-(624, 381), DARK, BF
  COLOR MIDDLE
  LOCATE 25, 59: PRINT "Arrows  move";
  LOCATE 26, 59: PRINT "Enter   pick up";
  LOCATE 27, 59: PRINT "        and put down";
  LOCATE 28, 59: PRINT "Esc     menu";
END SUB

SUB DrawScores
  COLOR MIDDLE
  LOCATE 7, 59: PRINT "Won:"; wins(1); " Lost:"; wins(-1);
END SUB

' A move as text, such as e2-e4 or Ng1xf3.
FUNCTION MoveText$ (i)
  a = from(i): b = dest(i)
  t$ = LTRIM$(MID$(" NBRQK", ABS(board(a)), 1))
  t$ = t$ + SquareName$(a)
  IF board(b) <> 0 OR kind(i) = ENPASSANT THEN t$ = t$ + "x" ELSE t$ = t$ + "-"
  t$ = t$ + SquareName$(b)
  IF kind(i) > PROMOTE THEN t$ = t$ + "=" + MID$(" NBRQ", kind(i) - PROMOTE, 1)
  IF kind(i) = CASTLE THEN IF b > a THEN t$ = "O-O" ELSE t$ = "O-O-O"
  MoveText$ = t$
END FUNCTION

FUNCTION SquareName$ (square)
  SquareName$ = CHR$(96 + square MOD 10) + CHR$(58 - square \ 10)
END FUNCTION

' Adds a move to the list beside the board.
SUB AddText (text$, side, number)
  IF side = WHITE THEN
    IF lines$(6) <> "" THEN             ' The list is full: it goes up a line
      FOR i = 1 TO 5: lines$(i) = lines$(i + 1): NEXT
      lines$(6) = ""
    END IF
    i = 1
    DO WHILE lines$(i) <> "": i = i + 1: LOOP
    lines$(i) = LEFT$(RIGHT$("  " + STR$(number), 3) + " " + text$ + SPACE$(8), 13)
  ELSE
    i = 6
    DO WHILE lines$(i) = "": i = i - 1: LOOP
    lines$(i) = lines$(i) + text$
  END IF
  COLOR MIDDLE
  FOR i = 1 TO 6
    LOCATE 8 + i, 59: PRINT lines$(i); SPACE$(21 - LEN(lines$(i)));
  NEXT
END SUB

FUNCTION LevelName$ (level)
  LevelName$ = RTRIM$(MID$("Easy  MediumHard  ", level * 6 - 5, 6))
END FUNCTION

' The menu. Up and Down change the level; Esc makes it 0.
SUB ChooseLevel (level)
  CLS
  DrawText 224, 44, "CHESS", 5, DARK
  DrawText 220, 40, "CHESS", 5, IVORY
  FOR i = 0 TO 7                        ' A row of the board as an ornament
    IF i MOD 2 THEN c = LIGHT ELSE c = DARK
    LINE (112 + i * CELL, 130)-STEP(CELL - 1, CELL - 1), c, BF
    piece = VAL(MID$("42356324", i + 1, 1))
    IF i > 3 THEN piece = -piece
    PUT (116 + i * CELL, 133), picture(0, piece), XOR
  NEXT
  COLOR MIDDLE
  LOCATE 28, 20: PRINT "Up and Down choose, Enter starts, Esc ends";
  IF level = 0 THEN level = 1
  DO
    FOR i = 1 TO 3
      DrawChoice 160 + i * 56, LevelName$(i), level = i
    NEXT
    k$ = KeyOrTap$
    SELECT CASE k$
      CASE "TAP"
        i = (tapY - 160) \ 56
        IF i >= 1 AND i <= 3 AND tapX >= 200 AND tapX <= 440 THEN level = i: k$ = CHR$(13)
      CASE CHR$(0) + "H": level = (level + 1) MOD 3 + 1: SOUND 500, .5
      CASE CHR$(0) + "P": level = level MOD 3 + 1: SOUND 500, .5
      CASE CHR$(27): level = 0
    END SELECT
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR level = 0
  RANDOMIZE TIMER
END SUB

SUB DrawChoice (y, text$, chosen)
  c = DARK: letters = IVORY
  IF chosen THEN c = GOLD: letters = INK
  LINE (200, y)-(440, y + 44), c, BF
  DrawText 320 - LEN(text$) * 8, y + 6, text$, 2, letters
END SUB

' Waits for a key or a tap. A tap or a click arrives as the touch of a light pen, and gives "TAP".
FUNCTION KeyOrTap$
  DO
    k$ = INKEY$
    IF PEN(0) THEN tapX = PEN(1): tapY = PEN(2): k$ = "TAP"
  LOOP WHILE k$ = ""
  KeyOrTap$ = k$
END FUNCTION

' Three lines of text beside the board.
SUB Message (line1$, line2$, line3$, c)
  COLOR c
  LOCATE 18, 59: PRINT line1$; SPACE$(21 - LEN(line1$));
  LOCATE 19, 59: PRINT line2$; SPACE$(21 - LEN(line2$));
  LOCATE 21, 59: PRINT line3$; SPACE$(21 - LEN(line3$));
END SUB

SUB Pause (seconds!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + seconds!
END SUB

' Red, green and blue go from 0 to 63. Colour 0 is the background, also behind printed text.
SUB SetColours
  Shade 0, 11, 14, 19
  FOR i = 0 TO 12 STEP 4                ' The pieces look the same on every kind of square
    Shade INK + i, 8, 8, 11
    Shade IVORY + i, 63, 60, 53
    Shade MIDDLE + i, 42, 38, 34
  NEXT
  Shade DARK, 33, 23, 17
  Shade LIGHT, 55, 46, 34
  Shade GOLD, 56, 46, 14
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
