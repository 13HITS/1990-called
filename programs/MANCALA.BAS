' Title: Mancala
' Kind: Board and cards
' About: Sow the seeds around the board and gather more than the computer.
' Keys: Left and Right choose a pit, Enter or Space sows. Esc goes back, and ends the game at the menu.
' Touch: Tap one of your pits, in the lower row, to sow its seeds.
DEFINT A-Z
CLEAR , , 12000                 ' More room for a FUNCTION that calls itself

' Things to try: 3, 5 or 6 seeds in every pit, a slower hand, or a computer that thinks longer.
CONST SEEDS = 4                 ' How many seeds are in every pit at the start
CONST SLOW = .24                ' The seconds between two seeds
CONST THINKTIME = 2             ' The most seconds that the computer thinks

' The pits are numbered the way the seeds go around. Yours are 0 to 5, from left to right, and 6 is your store on the
' right. The computer's are 7 to 12, from right to left, and 13 is its store on the left.
CONST YOU = 0, COMPUTER = 1, DRAWN = 2
CONST YOURSTORE = 6, ITSSTORE = 13
CONST WIN = 1000
CONST TRUE = -1, FALSE = 0

' The board, in pixels
CONST PITX = 140, STEPX = 72, TOPY = 192, LOWY = 288    ' The middle of the first pit, and the two rows
CONST PITSIZE = 32
CONST STOREY = 246, STOREHIGH = 68, STOREWIDE = 32

' The colours. Their looks are set in SetColours. 9 to 13 are the seeds.
CONST WOOD = 1, GRAIN = 2, HOLE = 3, HOLESHADE = 4, IVORY = 5, GOLD = 6, GREY = 7, PANEL = 8, FIRSTSEED = 9

DIM SHARED pit$(0 TO 13)                ' The seeds in each pit: one character for each, that says its colour
DIM SHARED amount(0 TO 30, 0 TO 13)     ' Only how many: 0 is the board now, 1 and up are for the computer's thinking
DIM SHARED stopAt#, timeUp, looked
DIM SHARED wins(0 TO 2)
DIM SHARED tapX, tapY                                   ' Where the screen was touched
DIM SHARED font(32 TO 126, 0 TO 15)

SCREEN 12
PEN ON
LoadFont
SetColours
level = 1
DO
  ChooseLevel level
  IF level = 0 THEN EXIT DO
  ERASE wins
  starts = YOU
  DO
    PlayRound level, starts, k$
    starts = 1 - starts                 ' The other one starts the next round
  LOOP UNTIL k$ = CHR$(27)
LOOP
SCREEN 0: WIDTH 80
PRINT "Thanks for playing."
END

FUNCTION LooksAhead (level)
  SELECT CASE level
    CASE 1: LooksAhead = 1
    CASE 2: LooksAhead = 3
    CASE 3: LooksAhead = 20             ' As far as the time allows
  END SELECT
END FUNCTION

' Plays one round. Afterwards k$ is the key that was pressed: Esc for the menu, anything else for another round.
SUB PlayRound (level, starts, k$)
  FOR i = 0 TO 13
    pit$(i) = ""
    IF i <> YOURSTORE AND i <> ITSSTORE THEN
      FOR j = 1 TO SEEDS
        pit$(i) = pit$(i) + CHR$(FIRSTSEED + INT(RND * 5))
      NEXT
    END IF
  NEXT
  DrawTable level
  player = starts
  chosen = 2
  DO
    CountSeeds
    IF player = YOU THEN
      ChoosePit chosen
      IF chosen < 0 THEN k$ = CHR$(27): EXIT SUB
      pick = chosen
    ELSE
      Message "The computer is thinking.", GREY
      pick = PickPit(LooksAhead(level))
    END IF
    SowSeeds player, pick, again
    CountSeeds
    IF Finished(0) THEN EXIT DO
    IF again THEN
      t$ = "Its last seed is in its store: the computer goes again."
      IF player = YOU THEN t$ = "Your last seed is in your store: go again!"
      Message t$, GOLD
      SOUND 900, 1: SOUND 1200, 1
      Pause 1
    ELSE
      player = 1 - player
    END IF
  LOOP

  Message "One side is empty. The seeds on the other side go to its store.", GOLD
  Pause 1.5
  FOR i = 0 TO 12
    IF i <> YOURSTORE THEN
      IF i < YOURSTORE THEN store = YOURSTORE ELSE store = ITSSTORE
      MoveAll i, store
    END IF
  NEXT
  yours = LEN(pit$(YOURSTORE)): its = LEN(pit$(ITSSTORE))
  score$ = STR$(yours) + " to" + STR$(its) + ".   Enter: next round   Esc: menu"
  IF yours > its THEN
    winner = YOU
    Message "You win," + score$, GOLD
    PLAY "MB T180 L16 O3 G > C E G E L8 G"
  ELSEIF yours < its THEN
    winner = COMPUTER
    Message "The computer wins," + score$, IVORY
    PLAY "MB T140 L8 O3 E C O2 L4 G"
  ELSE
    winner = DRAWN
    Message "It's a draw," + score$, IVORY
    PLAY "MB T160 L16 O3 E C E C"
  END IF
  wins(winner) = wins(winner) + 1
  DrawWins level
  Pause .4
  DO WHILE INKEY$ <> "": LOOP           ' Forget the keys that were pressed too early
  i = PEN(0)                            ' And the taps
  DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(27) OR k$ = CHR$(13) OR k$ = " " OR k$ = "TAP"
END SUB

' You choose one of your pits. It gives -1 if you press Esc.
SUB ChoosePit (chosen)
  t$ = "Your turn. The ring shows where the last seed lands."
  i = PEN(0)                            ' Forget taps from before the computer's move
  DO
    Message t$, IVORY
    t$ = "Your turn. The ring shows where the last seed lands."
    ' Where the last seed lands: once around the board is 13 pits, because your seeds skip the computer's store.
    last = -1
    IF amount(0, chosen) > 0 THEN last = (chosen + amount(0, chosen)) MOD 13
    IF last >= 0 THEN Ring last, IVORY
    Ring chosen, GOLD
    k$ = KeyOrTap$
    IF last >= 0 THEN Ring last, WOOD
    Ring chosen, WOOD
    IF k$ = "TAP" AND tapY > STOREY - 6 AND tapY < 384 THEN
      i = (tapX - PITX + STEPX \ 2) \ STEPX
      IF tapX > 100 AND i < 6 THEN chosen = i: k$ = CHR$(13)
    END IF
    SELECT CASE k$
      CASE CHR$(0) + "K": chosen = (chosen + 5) MOD 6
      CASE CHR$(0) + "M": chosen = (chosen + 1) MOD 6
      CASE "1" TO "6"
        chosen = VAL(k$) - 1
        IF amount(0, chosen) > 0 THEN EXIT SUB
      CASE CHR$(27): chosen = -1: EXIT SUB
      CASE CHR$(13), " "
        IF amount(0, chosen) > 0 THEN EXIT SUB
        t$ = "That pit is empty."
        SOUND 110, 2
    END SELECT
  LOOP
END SUB

' Takes the seeds out of a pit and sows them one by one. again is TRUE if the last one lands in the player's own store.
SUB SowSeeds (player, pick, again)
  own = player * 7 + 6                  ' The player's store
  other = 19 - own                      ' And the one that is skipped
  Ring pick, GOLD
  hand$ = pit$(pick)
  pit$(pick) = ""
  DrawPit pick
  SOUND 200, 1
  at = pick
  DO WHILE hand$ <> ""
    Message "In the hand:" + STR$(LEN(hand$)), IVORY
    Pause SLOW
    IF at <> pick THEN Ring at, WOOD
    at = (at + 1) MOD 14
    IF at = other THEN at = (at + 1) MOD 14
    pit$(at) = pit$(at) + LEFT$(hand$, 1)
    hand$ = MID$(hand$, 2)
    DrawSeed at, LEN(pit$(at))
    DrawAmount at
    IF at <> pick THEN Ring at, IVORY
    SOUND 400 + 30 * ((at + 7) MOD 14), .6
  LOOP
  Pause SLOW
  Ring at, WOOD
  Ring pick, WOOD
  again = (at = own)

  ' The last seed fell into an empty pit of the player: it takes the seeds of the pit across.
  IF at >= player * 7 AND at < own THEN
    IF LEN(pit$(at)) = 1 AND pit$(12 - at) <> "" THEN
      t$ = "Its last seed lands in an empty pit: the computer takes"
      IF player = YOU THEN t$ = "Your last seed lands in an empty pit: you take"
      Message t$ + STR$(LEN(pit$(12 - at)) + 1) + ".", GOLD
      Ring at, GOLD
      Ring 12 - at, GOLD
      Pause 1
      MoveAll 12 - at, own
      MoveAll at, own
      Ring at, WOOD
      Ring 12 - at, WOOD
    END IF
  END IF
END SUB

' Brings all seeds of a pit to a store.
SUB MoveAll (from, store)
  DO WHILE pit$(from) <> ""
    pit$(store) = pit$(store) + RIGHT$(pit$(from), 1)
    pit$(from) = LEFT$(pit$(from), LEN(pit$(from)) - 1)
    DrawPit from
    DrawSeed store, LEN(pit$(store))
    DrawAmount store
    SOUND 500 + 15 * LEN(pit$(store)), .5
    Pause .06
  LOOP
END SUB

' --- The computer's thinking ------------------------------------------------------------------------------------------

SUB CountSeeds
  FOR i = 0 TO 13
    amount(0, i) = LEN(pit$(i))
  NEXT
END SUB

' Whether one side has no seeds left. ply says which of the boards in amount() it is.
FUNCTION Finished (ply)
  yours = 0: its = 0
  FOR i = 0 TO 5
    yours = yours + amount(ply, i)
    its = its + amount(ply, i + 7)
  NEXT
  Finished = (yours = 0 OR its = 0)
END FUNCTION

' The computer looks one move ahead, then two, then three, and so on until its time is over.
FUNCTION PickPit (most)
  t# = TIMER
  stopAt# = t# + THINKTIME
  timeUp = FALSE
  FOR depth = 1 TO most
    best = -WIN
    FOR i = 7 TO 12
      IF amount(0, i) > 0 THEN
        value = TryPit(COMPUTER, 0, i, depth, -WIN, WIN)
        IF timeUp THEN EXIT FOR
        IF most = 1 THEN value = value + INT(RND * 4)     ' The easy level is a bit careless
        IF value > best THEN
          best = value: same = 1: found = i
        ELSEIF value = best THEN        ' Of pits that are equally good, each has the same chance
          same = same + 1
          IF RND < 1 / same THEN found = i
        END IF
      END IF
    NEXT
    IF timeUp THEN EXIT FOR
    pick = found
  NEXT
  DO: LOOP WHILE TIMER < t# + .8        ' It never moves faster than you can follow
  PickPit = pick
END FUNCTION

' What it is worth to the player to sow this pit. The board after it is the next one in amount().
FUNCTION TryPit (player, ply, pick, depth, least, enough)
  FOR i = 0 TO 13
    amount(ply + 1, i) = amount(ply, i)
  NEXT
  own = player * 7 + 6
  hand = amount(ply, pick)
  amount(ply + 1, pick) = 0
  at = pick
  DO WHILE hand > 0
    at = (at + 1) MOD 14
    IF at = 19 - own THEN at = (at + 1) MOD 14
    amount(ply + 1, at) = amount(ply + 1, at) + 1
    hand = hand - 1
  LOOP
  IF at >= player * 7 AND at < own THEN
    IF amount(ply + 1, at) = 1 AND amount(ply + 1, 12 - at) > 0 THEN
      amount(ply + 1, own) = amount(ply + 1, own) + 1 + amount(ply + 1, 12 - at)
      amount(ply + 1, at) = 0
      amount(ply + 1, 12 - at) = 0
    END IF
  END IF
  IF at = own THEN                      ' The same player goes on
    TryPit = BestFor(player, ply + 1, depth - 1, least, enough)
  ELSE
    TryPit = -BestFor(1 - player, ply + 1, depth - 1, -enough, -least)
  END IF
END FUNCTION

' How many seeds more than the other the player, who is to move, gets if both choose the best moves from here.
' A move that is worth at least enough needs no better one: the other player will avoid this position anyway.
FUNCTION BestFor (player, ply, depth, least, enough)
  looked = looked + 1
  IF looked > 50 THEN
    looked = 0
    IF TIMER > stopAt# THEN timeUp = TRUE
  END IF
  IF timeUp THEN EXIT FUNCTION
  over = Finished(ply)
  IF depth <= 0 OR over OR ply > 28 THEN
    sum = amount(ply, YOURSTORE) - amount(ply, ITSSTORE)
    IF over THEN                        ' The seeds that are left go to the store of their side
      FOR i = 0 TO 5
        sum = sum + amount(ply, i) - amount(ply, i + 7)
      NEXT
    END IF
    IF player = YOU THEN BestFor = sum ELSE BestFor = -sum
    EXIT FUNCTION
  END IF
  best = -WIN
  floor = least
  FOR i = player * 7 + 5 TO player * 7 STEP -1
    IF amount(ply, i) > 0 THEN
      value = TryPit(player, ply, i, depth, floor, enough)
      IF value > best THEN best = value
      IF best > floor THEN floor = best
      IF floor >= enough THEN EXIT FOR
    END IF
  NEXT
  BestFor = best
END FUNCTION

' --- The pictures -----------------------------------------------------------------------------------------------------

FUNCTION PlaceX (i)
  SELECT CASE i
    CASE YOURSTORE: PlaceX = 576
    CASE ITSSTORE: PlaceX = 64
    CASE IS < YOURSTORE: PlaceX = PITX + i * STEPX
    CASE ELSE: PlaceX = PITX + (12 - i) * STEPX
  END SELECT
END FUNCTION

FUNCTION PlaceY (i)
  SELECT CASE i
    CASE YOURSTORE, ITSSTORE: PlaceY = STOREY
    CASE IS < YOURSTORE: PlaceY = LOWY
    CASE ELSE: PlaceY = TOPY
  END SELECT
END FUNCTION

SUB DrawPit (i)
  x = PlaceX(i): y = PlaceY(i)
  IF i = YOURSTORE OR i = ITSSTORE THEN
    RoundBox x - STOREWIDE, y - STOREHIGH, x + STOREWIDE, y + STOREHIGH, STOREWIDE, HOLESHADE
    RoundBox x - STOREWIDE + 3, y - STOREHIGH + 6, x + STOREWIDE, y + STOREHIGH, STOREWIDE - 2, HOLE
  ELSE
    Disc x, y, PITSIZE, HOLESHADE
    Disc x + 1, y + 3, PITSIZE - 3, HOLE
  END IF
  FOR k = 1 TO LEN(pit$(i))
    DrawSeed i, k
  NEXT
  DrawAmount i
END SUB

' Draws seed number k of a pit. In a pit the seeds lie in a spiral, in a store in rows from the bottom up.
SUB DrawSeed (i, k)
  IF i = YOURSTORE OR i = ITSSTORE THEN
    x = PlaceX(i) - 18 + ((k - 1) MOD 4) * 12 + ((k - 1) \ 4) MOD 2
    y = STOREY + STOREHIGH - 14 - ((k - 1) \ 4) * 11
    IF k < 5 THEN x = PlaceX(i) + (x - PlaceX(i)) * 2 \ 3: y = y + 2
    IF y < STOREY - STOREHIGH + 8 THEN y = STOREY
  ELSE
    n = (k - 1) MOD 18
    angle! = n * 2.4
    away! = 5.6 * SQR(n + .4)
    x = PlaceX(i) + away! * COS(angle!)
    y = PlaceY(i) + 1 + away! * SIN(angle!)
  END IF
  Disc x, y, 6, HOLESHADE
  Disc x, y, 5, ASC(MID$(pit$(i), k, 1))
  LINE (x - 2, y - 3)-(x - 1, y - 2), IVORY, BF         ' A bit of light on it
END SUB

' The number of seeds, beside the pit.
SUB DrawAmount (i)
  n$ = LTRIM$(STR$(LEN(pit$(i))))
  x = PlaceX(i)
  SELECT CASE i
    CASE YOURSTORE, ITSSTORE
      LINE (x - 20, 136)-(x + 20, 168), WOOD, BF
      DrawText x - LEN(n$) * 8, 137, n$, 2, GOLD
    CASE ELSE
      IF i < YOURSTORE THEN y = LOWY + PITSIZE + 4 ELSE y = TOPY - PITSIZE - 20
      LINE (x - 12, y)-(x + 12, y + 15), WOOD, BF
      DrawText x - LEN(n$) * 4, y, n$, 1, GOLD
  END SELECT
END SUB

' A ring around a pit. With the colour of the wood it goes away.
SUB Ring (i, c)
  x = PlaceX(i): y = PlaceY(i)
  IF i = YOURSTORE OR i = ITSSTORE THEN
    CIRCLE (x, y - STOREHIGH + STOREWIDE), STOREWIDE + 2, c, 0, 3.1416
    CIRCLE (x, y + STOREHIGH - STOREWIDE), STOREWIDE + 2, c, 3.1416, 0
    LINE (x - STOREWIDE - 2, y - STOREHIGH + STOREWIDE)-(x - STOREWIDE - 2, y + STOREHIGH - STOREWIDE), c
    LINE (x + STOREWIDE + 2, y - STOREHIGH + STOREWIDE)-(x + STOREWIDE + 2, y + STOREHIGH - STOREWIDE), c
  ELSE
    CIRCLE (x, y), PITSIZE + 2, c
    CIRCLE (x, y), PITSIZE + 3, c
  END IF
END SUB

SUB DrawTable (level)
  CLS
  DrawTitle 14, 3
  DrawBoard
  FOR i = 0 TO 13: DrawPit i: NEXT
  DrawText 288, 100, "COMPUTER", 1, GREY
  DrawText 308, 366, "YOU", 1, IVORY
  DrawText 30, 366, "Its store", 1, GREY
  DrawText 538, 366, "Your store", 1, IVORY
  DrawWins level
  Centre 30, "Left and Right choose a pit    Enter sows    Esc: menu", GREY
END SUB

' A plank with some grain in it.
SUB DrawBoard
  RoundBox 16, 126, 624, 356, 40, HOLESHADE
  RoundBox 16, 122, 624, 350, 40, GRAIN
  RoundBox 18, 125, 622, 350, 39, WOOD
END SUB

SUB DrawWins (level)
  t$ = "Won:" + STR$(wins(YOU)) + "   Lost:" + STR$(wins(COMPUTER)) + "   Drawn:" + STR$(wins(DRAWN))
  t$ = t$ + "   Level: " + LevelName$(level)
  Centre 28, "  " + t$ + "  ", GREY
END SUB

SUB DrawTitle (y, size)
  DrawText 320 - 28 * size + size, y + size, "MANCALA", size, WOOD
  DrawText 320 - 28 * size, y, "MANCALA", size, GOLD
END SUB

SUB RoundBox (x1, y1, x2, y2, radius, c)
  FOR y = y1 TO y2
    inset = 0
    far = 0
    IF y < y1 + radius THEN far = y1 + radius - y
    IF y > y2 - radius THEN far = y - y2 + radius
    IF far > 0 THEN inset = radius - SQR(radius * radius - far * far)
    LINE (x1 + inset, y)-(x2 - inset, y), c
  NEXT
END SUB

SUB Disc (x, y, size, c)
  FOR i = -size TO size
    half = SQR(size * size - i * i)
    LINE (x - half, y + i)-(x + half, y + i), c
  NEXT
END SUB

FUNCTION LevelName$ (level)
  LevelName$ = RTRIM$(MID$("Easy  MediumHard  ", level * 6 - 5, 6))
END FUNCTION

' The menu. Up and Down change the level; Esc makes it 0.
SUB ChooseLevel (level)
  CLS
  DrawTitle 30, 5
  FOR i = 0 TO 5                        ' A row of pits as an ornament
    pit$(i) = ""
    FOR j = 0 TO i
      pit$(i) = pit$(i) + CHR$(FIRSTSEED + (i + j) MOD 5)
    NEXT
  NEXT
  RoundBox 90, 116, 550, 200, 40, WOOD
  FOR i = 0 TO 5
    Disc 140 + i * 72, 158, PITSIZE, HOLESHADE
    Disc 141 + i * 72, 161, PITSIZE - 3, HOLE
    FOR j = 1 TO i + 1
      angle! = (j - 1) * 2.4
      away! = 5.6 * SQR(j - .6)
      Disc 140 + i * 72 + away! * COS(angle!), 159 + away! * SIN(angle!), 5, ASC(MID$(pit$(i), j, 1))
    NEXT
  NEXT
  Centre 14, "Empty one of your pits and sow its seeds around the board, one in each pit.", IVORY
  Centre 15, "End in your store and you go again. End in an empty pit of yours and you", IVORY
  Centre 16, "take what lies across. The most seeds in the store win.", IVORY
  Centre 29, "Up and Down choose, Enter starts, Esc ends", GREY
  IF level = 0 THEN level = 1
  DO
    FOR i = 1 TO 3
      DrawChoice 230 + i * 48, LevelName$(i), level = i
    NEXT
    k$ = KeyOrTap$
    SELECT CASE k$
      CASE "TAP"
        i = (tapY - 225) \ 48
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
  c = PANEL: letters = IVORY
  IF chosen THEN c = GOLD: letters = HOLESHADE
  LINE (200, y)-(440, y + 38), c, BF
  DrawText 320 - LEN(text$) * 8, y + 3, text$, 2, letters
END SUB

SUB Message (text$, c)
  Centre 26, SPACE$(37 - LEN(text$) \ 2) + text$ + SPACE$(37 - LEN(text$) \ 2), c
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
  Shade 0, 10, 18, 17
  Shade WOOD, 43, 26, 12
  Shade GRAIN, 54, 36, 19
  Shade HOLE, 27, 15, 7
  Shade HOLESHADE, 15, 8, 4
  Shade IVORY, 62, 60, 53
  Shade GOLD, 63, 52, 18
  Shade GREY, 37, 48, 45
  Shade PANEL, 18, 30, 28
  Shade FIRSTSEED, 60, 17, 14
  Shade FIRSTSEED + 1, 18, 38, 60
  Shade FIRSTSEED + 2, 24, 50, 20
  Shade FIRSTSEED + 3, 61, 45, 8
  Shade FIRSTSEED + 4, 52, 30, 56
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
