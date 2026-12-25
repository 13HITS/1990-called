' Title: Pairs
' Kind: Learning
' About: Turn over two cards and remember where the pictures are.
' Keys: Arrows move, Space or Enter turns a card over. Esc goes back.
' Touch: Tap two cards to turn them over. At the start, tap the words to change them, and the title to begin.
DEFINT A-Z
CONST PICTURES = 15           ' How many different pictures there are
CONST LOOKTIME = 2            ' Seconds to look at two cards that don't match. Try 1.
CONST PITCH = 84, CARDW = 76, CARDH = 78      ' Cards and the way from one to the next
CONST HIDDEN = 1              ' A colour that looks like the table
CONST BACK = 9, FACE = 7      ' Colours of the cards

DIM SHARED card(5, 4)         ' Which picture a card has
DIM SHARED up(5, 4)           ' 0 face down, 1 face up, 2 found
DIM SHARED cols, rows, cx, cy ' The board, and the card that is chosen
DIM SHARED name$(PICTURES), found(2), turns, players
DIM SHARED again              ' Whether a tap that ended the look has still to turn a card over

FOR i = 1 TO PICTURES: READ name$(i): NEXT
DATA sun, moon, star, house, tree, fish, heart, flower, boat, apple, balloon, umbrella, mushroom, snowman, cat

RANDOMIZE TIMER
SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
Colours
players = 1: size = 1
DO
  IF NOT Choose(size) THEN EXIT DO
  DO
    how = Game(size)                         ' 1 won, 0 lost, -1 Esc
    IF how = -1 THEN EXIT DO
    again = Ending(how, size)
    IF again AND players = 1 AND how = 1 AND size < 3 THEN size = size + 1
  LOOP WHILE again
LOOP
SCREEN 0: WIDTH 80: CLS
LOCATE 12, 26: PRINT "Goodbye, and don't forget me!"
END

SUB Center (x, y, t$, size, c)
  TextAt x - LEN(t$) * 4 * size, y, t$, size, c
END SUB

FUNCTION Choose (size)
  ' The first page. False for Esc.
  CLS
  FOR i = 0 TO 6
    x = 14 + i * 88: y = 24 - (i MOD 2) * 10
    IF i = 5 THEN DrawBack x, y, CARDW ELSE DrawFace x, y, (INT(TIMER) + i * 4) MOD PICTURES + 1
  NEXT
  Center 320, 130, "PAIRS", 6, 14
  Center 320, 240, "Every picture is there twice. Turn over two cards at a time.", 1, 15
  Center 320, 420, "Up and Down: how many cards. Left and Right: how many players.", 1, 11
  Center 320, 444, "Enter starts, Esc ends", 1, 11
  DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
  DO
    LINE (140, 280)-(500, 400), 0, BF
    Center 320, 286, RTRIM$(MID$("12 cards20 cards30 cards", size * 8 - 7, 8)), 3, 14
    IF players = 1 THEN t$ = "One player" ELSE t$ = "Two players"
    Center 320, 346, t$, 3, 14
    DO
      k$ = INKEY$
      IF PEN(0) THEN                         ' A tap on one of the two lines changes it, and elsewhere it starts
        k$ = CHR$(13)
        IF PEN(2) > 270 AND PEN(2) < 340 THEN size = size MOD 3 + 1: k$ = "TAP"
        IF PEN(2) >= 340 AND PEN(2) < 405 THEN k$ = CHR$(0) + "M"
      END IF
    LOOP WHILE k$ = ""
    SELECT CASE k$
      CASE CHR$(0) + "H": IF size < 3 THEN size = size + 1
      CASE CHR$(0) + "P": IF size > 1 THEN size = size - 1
      CASE CHR$(0) + "K", CHR$(0) + "M": players = 3 - players
      CASE CHR$(27): Choose = 0: EXIT FUNCTION
    END SELECT
  LOOP UNTIL k$ = CHR$(13) OR k$ = " "
  Choose = -1
END FUNCTION

SUB Colours
  Ink 0, 4, 20, 15: Ink HIDDEN, 4, 20, 15    ' The table
  Ink BACK, 14, 20, 48: Ink 3, 24, 32, 60    ' The backs
  Ink FACE, 61, 59, 52: Ink 8, 14, 14, 18    ' The faces, and dark lines
  Ink 4, 54, 10, 12: Ink 12, 62, 32, 6: Ink 14, 63, 52, 8
  Ink 2, 10, 38, 14: Ink 6, 34, 20, 8: Ink 5, 38, 14, 46
  Ink 13, 62, 34, 48: Ink 11, 34, 54, 62: Ink 10, 28, 58, 28
END SUB

SUB Deal (size)
  ' Lays out the cards in a new order.
  DIM deck(30), order(PICTURES)
  cols = 3 + size: rows = 2 + size
  n = cols * rows
  FOR i = 1 TO PICTURES: order(i) = i: NEXT
  FOR i = PICTURES TO 2 STEP -1: SWAP order(i), order(1 + INT(RND * i)): NEXT
  FOR i = 1 TO n: deck(i) = order((i + 1) \ 2): NEXT
  FOR i = n TO 2 STEP -1: SWAP deck(i), deck(1 + INT(RND * i)): NEXT
  FOR x = 0 TO cols - 1
    FOR y = 0 TO rows - 1
      card(x, y) = deck(1 + x + y * cols): up(x, y) = 0
      DrawBack PlaceX(x), PlaceY(y), CARDW
      start# = TIMER: DO: LOOP UNTIL TIMER > start# + .03 OR TIMER < start#
    NEXT
  NEXT
END SUB

SUB Disc (x, y, r, c)
  FOR i = -r TO r
    w = SQR(r * r - i * i + r)
    LINE (x - w, y + i)-(x + w, y + i), c
  NEXT
END SUB

SUB Dome (x, y, r, c)
  ' The upper half of a disc.
  FOR i = 0 TO r
    w = SQR(r * r - i * i + r)
    LINE (x - w, y - i)-(x + w, y - i), c
  NEXT
END SUB

SUB DrawBack (x, y, w)
  ' The back of a card that is w dots wide, which it isn't while it turns.
  d = (CARDW - w) \ 2
  LINE (x + d, y)-(x + d + w - 1, y + CARDH - 1), BACK, BF
  IF w < CARDW THEN EXIT SUB
  LINE (x + 4, y + 4)-(x + CARDW - 5, y + CARDH - 5), 3, B
  FOR i = 0 TO 2
    FOR j = 0 TO 2
      LINE (x + 20 + i * 18, y + 21 + j * 18 - 8)-(x + 26 + i * 18, y + 21 + j * 18), 3
      LINE -(x + 20 + i * 18, y + 29 + j * 18), 3: LINE -(x + 14 + i * 18, y + 21 + j * 18), 3
      LINE -(x + 20 + i * 18, y + 13 + j * 18), 3
    NEXT
  NEXT
END SUB

SUB DrawFace (x, y, n)
  LINE (x, y)-(x + CARDW - 1, y + CARDH - 1), FACE, BF
  Picture n, x + CARDW \ 2, y + CARDH \ 2
END SUB

FUNCTION Ending (how, size)
  ' Shows who won, beside the board. True to play on.
  LINE (512, 0)-(639, 440), 0, BF
  IF players = 2 THEN
    IF found(1) = found(2) THEN
      Center 576, 60, "EVEN!", 3, 14
    ELSE
      Center 576, 40, "Player", 2, 15
      Center 576, 76, STR$(2 + (found(1) > found(2))) + " ", 4, 14
      Center 576, 150, "WINS!", 3, 14
    END IF
    Center 576, 230, "Player 1:" + STR$(found(1)), 1, 11
    Center 576, 250, "Player 2:" + STR$(found(2)), 1, 13
    PLAY "MB T180 O3 L8 G > C E G L4 E L2 > C"
  ELSEIF how = 1 THEN
    Center 576, 40, "YOU", 3, 14
    Center 576, 90, "WIN!", 3, 14
    IF size = 3 THEN
      Center 576, 210, "What a memory!", 1, 15
    ELSE
      Center 576, 210, "Now with more", 1, 15
      Center 576, 230, "cards.", 1, 15
    END IF
    Center 576, 270, "Turns left:" + STR$(turns), 1, 11
    PLAY "MB T180 O3 L8 G > C E G L4 E L2 > C"
  ELSE
    Center 576, 40, "NO", 4, 12
    Center 576, 100, "TURNS", 3, 12
    Center 576, 150, "LEFT", 3, 12
    Center 576, 230, "Here is where", 1, 15
    Center 576, 250, "they were.", 1, 15
    PLAY "MB T140 O3 L8 G E L4 C"
    FOR y = 0 TO rows - 1
      FOR x = 0 TO cols - 1
        IF up(x, y) < 2 THEN DrawFace PlaceX(x), PlaceY(y), card(x, y)
      NEXT
    NEXT
  END IF
  LINE (0, 440)-(639, 463), 0, BF
  Center 320, 446, "Enter plays on, Esc goes back", 1, 14
  DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
  DO: k$ = INKEY$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27) OR PEN(0)
  Ending = (k$ <> CHR$(27))
END FUNCTION

FUNCTION Game (size)
  ' One board: 1 if it was cleared, 0 if the turns ran out, -1 for Esc.
  CLS
  Deal size
  pairs = cols * rows \ 2
  turns = pairs * 5 \ 2 + 1                  ' Enough if you try to remember. More makes it easier.
  found(1) = 0: found(2) = 0
  player = 1
  cx = 0: cy = 0: again = 0
  Center 320, 446, "Arrows move, Space or Enter turns a card over, Esc goes back", 1, 11
  DO
    Panel player, ""
    FOR n = 1 TO 2
      IF NOT PickCard(player) THEN Game = -1: EXIT FUNCTION
      IF n = 1 THEN x1 = cx: y1 = cy ELSE x2 = cx: y2 = cy
      TurnCard cx, cy, 1
      Panel player, name$(card(cx, cy))
    NEXT
    turns = turns - 1
    IF card(x1, y1) = card(x2, y2) THEN
      up(x1, y1) = 2: up(x2, y2) = 2
      found(player) = found(player) + 1
      Frame x1, y1, 10: Frame x2, y2, 10
      PLAY "MB T220 O4 L16 C E G > C"
    ELSE
      SOUND 160, 2
      start# = TIMER
      DO                                     ' A tap on the next card ends the look, but not at once
        k$ = INKEY$
        again = (PEN(0) AND TIMER > start# + .5)
      LOOP UNTIL TIMER > start# + LOOKTIME OR TIMER < start# OR k$ <> "" OR again
      IF k$ = CHR$(27) THEN Game = -1: EXIT FUNCTION
      TurnCard x1, y1, 0
      TurnCard x2, y2, 0
      IF players = 2 THEN player = 3 - player     ' After a pair you go on
    END IF
    IF found(1) + found(2) = pairs THEN Game = 1: EXIT FUNCTION
  LOOP UNTIL players = 1 AND turns = 0
  Game = 0
END FUNCTION

SUB Frame (x, y, c)
  LINE (PlaceX(x) - 3, PlaceY(y) - 3)-(PlaceX(x) + CARDW + 2, PlaceY(y) + CARDH + 2), c, B
  LINE (PlaceX(x) - 2, PlaceY(y) - 2)-(PlaceX(x) + CARDW + 1, PlaceY(y) + CARDH + 1), c, B
END SUB

SUB Ink (n, r, g, b)
  ' Makes colour n of red, green and blue, each from 0 to 63.
  PALETTE n, 65536 * b + 256& * g + r
END SUB

SUB Panel (player, t$)
  ' What stands beside the board: the score, and the name of the last picture.
  LINE (512, 0)-(639, 440), 0, BF
  IF players = 2 THEN
    FOR i = 1 TO 2
      y = 20 + (i - 1) * 90
      IF i = player THEN c = 14: LINE (516, y - 8)-(636, y + 70), c, B ELSE c = 15
      Center 576, y, "Player" + STR$(i), 1, c
      Center 576, y + 20, LTRIM$(STR$(found(i))), 3, 13 + 2 * (i = 1)
    NEXT
  ELSE
    Center 576, 20, "Turns left", 1, 15
    IF turns <= 3 THEN c = 12 ELSE c = 14
    Center 576, 40, LTRIM$(STR$(turns)), 4, c
    Center 576, 120, "Pairs", 1, 15
    Center 576, 140, LTRIM$(STR$(found(1))) + " of" + STR$(cols * rows \ 2), 2, 11
  END IF
  IF t$ <> "" THEN Center 576, 240, t$, 2 + (LEN(t$) > 7), 15
END SUB

FUNCTION PickCard (player)
  ' Moves the frame until a card that is face down is chosen. False for Esc.
  DO
    Frame cx, cy, 14
    DO
      k$ = INKEY$
      tapped = (PEN(0) OR again): again = 0
    LOOP WHILE k$ = "" AND NOT tapped
    IF up(cx, cy) = 2 THEN Frame cx, cy, 10 ELSE Frame cx, cy, 0
    IF tapped THEN                           ' The card under the finger
      x = PEN(1) - PlaceX(0) + 4: y = PEN(2) - PlaceY(0) + 3
      IF x >= 0 AND x < cols * PITCH AND y >= 0 AND y < rows * PITCH THEN cx = x \ PITCH: cy = y \ PITCH: k$ = " "
    END IF
    SELECT CASE k$
      CASE CHR$(0) + "K": cx = (cx + cols - 1) MOD cols
      CASE CHR$(0) + "M": cx = (cx + 1) MOD cols
      CASE CHR$(0) + "H": cy = (cy + rows - 1) MOD rows
      CASE CHR$(0) + "P": cy = (cy + 1) MOD rows
      CASE CHR$(27): PickCard = 0: EXIT FUNCTION
      CASE " ", CHR$(13)
        IF up(cx, cy) = 0 THEN PickCard = -1: EXIT FUNCTION
        SOUND 110, 1
    END SELECT
  LOOP
END FUNCTION

SUB Picture (n, x, y)
  ' Draws picture n around x, y. It has 28 dots to every side. Change one, or add your own.
  SELECT CASE name$(n)
    CASE "sun"
      FOR i = 0 TO 11
        a! = i * .5236
        LINE (x + 19 * COS(a!), y + 19 * SIN(a!))-(x + 28 * COS(a!), y + 28 * SIN(a!)), 12
        LINE (x + 19 * COS(a! + .08), y + 19 * SIN(a! + .08))-(x + 28 * COS(a!), y + 28 * SIN(a!)), 12
      NEXT
      Disc x, y, 15, 14
    CASE "moon"
      Disc x - 2, y, 25, 14: Disc x + 9, y - 7, 21, FACE
    CASE "star"
      PSET (x, y - 27), 12
      FOR i = 1 TO 10
        IF i MOD 2 = 1 THEN r = 11 ELSE r = 27
        a! = i * .62832
        LINE -(x + r * SIN(a!), y - r * COS(a!)), 12
      NEXT
      PAINT (x, y), 14, 12
    CASE "house"
      LINE (x - 19, y - 2)-(x + 19, y + 25), 14, BF
      Tri x - 27, y - 2, x + 27, y - 2, x, y - 27, 4
      LINE (x - 12, y + 7)-(x - 2, y + 25), 6, BF
      LINE (x + 5, y + 5)-(x + 14, y + 14), 11, BF
    CASE "tree"
      LINE (x - 4, y + 4)-(x + 4, y + 27), 6, BF
      Disc x - 11, y - 2, 14, 2: Disc x + 11, y - 2, 14, 2: Disc x, y - 13, 14, 2
      Disc x - 12, y, 3, 4: Disc x + 8, y - 8, 3, 4: Disc x + 14, y + 4, 3, 4: Disc x - 4, y - 15, 3, 4
    CASE "fish"
      Tri x + 10, y, x + 27, y - 16, x + 27, y + 16, 12
      CIRCLE (x - 5, y), 22, 12, , , .62: PAINT (x - 5, y), 12, 12
      Disc x - 16, y - 4, 4, 15: Disc x - 17, y - 4, 1, 8
      LINE (x - 5, y - 9)-(x - 5, y + 9), 14: LINE (x + 1, y - 9)-(x + 1, y + 9), 14
    CASE "heart"
      Disc x - 12, y - 9, 13, 4: Disc x + 12, y - 9, 13, 4
      Tri x - 24, y - 3, x + 24, y - 3, x, y + 26, 4
    CASE "flower"
      LINE (x - 1, y)-(x + 1, y + 27), 2, BF
      Tri x, y + 24, x + 16, y + 8, x + 10, y + 22, 2
      Tri x, y + 24, x - 16, y + 8, x - 10, y + 22, 2
      FOR i = 0 TO 5
        Disc x + 12 * COS(i * 1.0472), y - 10 + 12 * SIN(i * 1.0472), 7, 13
      NEXT
      Disc x, y - 10, 7, 14
    CASE "boat"
      FOR i = 0 TO 11: LINE (x - 26 + i, y + 9 + i)-(x + 26 - i, y + 9 + i), 6: NEXT
      LINE (x - 1, y - 27)-(x + 1, y + 9), 8, BF
      Tri x + 4, y - 25, x + 4, y + 5, x + 24, y + 5, 4
      Tri x - 4, y - 17, x - 4, y + 5, x - 20, y + 5, 12
      LINE (x - 28, y + 20)-(x + 28, y + 26), 3, BF
    CASE "apple"
      Disc x - 8, y + 6, 16, 4: Disc x + 8, y + 6, 16, 4
      LINE (x - 1, y - 9)-(x + 4, y - 23), 6: LINE (x, y - 9)-(x + 5, y - 23), 6: LINE (x + 1, y - 9)-(x + 6, y - 23), 6
      CIRCLE (x + 14, y - 17), 9, 2, , , .5: PAINT (x + 14, y - 17), 2, 2
    CASE "balloon"
      Disc x, y - 8, 20, 5
      Tri x, y + 10, x - 5, y + 17, x + 5, y + 17, 5
      LINE (x, y + 17)-(x - 3, y + 22), 8: LINE -(x + 3, y + 28), 8
      Disc x - 7, y - 15, 4, 13
    CASE "umbrella"
      Dome x, y + 2, 27, 3
      Tri x - 9, y + 2, x + 9, y + 2, x, y - 25, 11
      LINE (x - 1, y + 2)-(x, y + 22), 8, BF
      CIRCLE (x + 5, y + 22), 5, 8, 3.14, 6.28: CIRCLE (x + 5, y + 22), 6, 8, 3.14, 6.28
    CASE "mushroom"
      LINE (x - 8, y)-(x + 8, y + 26), 15, BF: LINE (x - 8, y)-(x + 8, y + 26), 8, B
      Dome x, y + 3, 26, 4
      Disc x - 11, y - 6, 5, 15: Disc x + 9, y - 12, 4, 15: Disc x + 15, y - 1, 3, 15: Disc x - 2, y - 17, 2, 15
    CASE "snowman"
      Disc x, y + 12, 16, 8: Disc x, y + 12, 15, 15
      Disc x, y - 9, 11, 8: Disc x, y - 9, 10, 15
      LINE (x - 13, y - 18)-(x + 13, y - 16), 8, BF: LINE (x - 7, y - 28)-(x + 7, y - 18), 8, BF
      Disc x - 4, y - 11, 1, 8: Disc x + 4, y - 11, 1, 8
      Tri x, y - 8, x, y - 5, x + 9, y - 6, 12
      FOR i = 0 TO 2: Disc x, y + 6 + i * 7, 1, 8: NEXT
    CASE "cat"
      Tri x - 20, y - 2, x - 18, y - 26, x - 3, y - 12, 12
      Tri x + 20, y - 2, x + 18, y - 26, x + 3, y - 12, 12
      Disc x, y + 4, 21, 12
      Disc x - 8, y, 4, 10: Disc x + 8, y, 4, 10: LINE (x - 8, y - 3)-(x - 8, y + 3), 8: LINE (x + 8, y - 3)-(x + 8, y + 3), 8
      Tri x - 3, y + 8, x + 3, y + 8, x, y + 12, 4
      FOR i = -1 TO 1: LINE (x - 7, y + 11 + i)-(x - 27, y + 11 + i * 5), 8: LINE (x + 7, y + 11 + i)-(x + 27, y + 11 + i * 5), 8: NEXT
  END SELECT
END SUB

FUNCTION PlaceX (x)
  PlaceX = 254 - cols * PITCH \ 2 + x * PITCH + (PITCH - CARDW) \ 2
END FUNCTION

FUNCTION PlaceY (y)
  PlaceY = 222 - rows * PITCH \ 2 + y * PITCH + (PITCH - CARDH) \ 2
END FUNCTION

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

SUB Tri (x1, y1, x2, y2, x3, y3, c)
  LINE (x1, y1)-(x2, y2), c: LINE -(x3, y3), c: LINE -(x1, y1), c
  PAINT ((x1 + x2 + x3) \ 3, (y1 + y2 + y3) \ 3), c, c
END SUB

SUB TurnCard (x, y, faceUp)
  ' The card gets narrow, and then wide again with its other side.
  xs = PlaceX(x): ys = PlaceY(y)
  FOR i = 0 TO 11
    IF i < 6 THEN w = CARDW - 12 - i * 12 ELSE w = 4 + (i - 6) * 12
    IF i < 6 THEN
      IF faceUp THEN c = BACK ELSE c = FACE
    ELSE
      IF faceUp THEN c = FACE ELSE c = BACK
    END IF
    d = (CARDW - w) \ 2
    LINE (xs, ys)-(xs + d - 1, ys + CARDH - 1), 0, BF
    LINE (xs + d + w, ys)-(xs + CARDW - 1, ys + CARDH - 1), 0, BF
    LINE (xs + d, ys)-(xs + d + w - 1, ys + CARDH - 1), c, BF
    start# = TIMER: DO: LOOP UNTIL TIMER > start# + .015 OR TIMER < start#
  NEXT
  IF faceUp THEN DrawFace xs, ys, card(x, y) ELSE DrawBack xs, ys, CARDW
  up(x, y) = faceUp
  SOUND 400 + 300 * faceUp, .5
END SUB
