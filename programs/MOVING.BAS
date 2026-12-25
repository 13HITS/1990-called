' Title: Moving Day
' Kind: Arcade
' About: Pack a houseful of furniture into a moving van with a crane.
' Keys: Arrows pick a piece and move the crane, Up turns it around, Space takes and lets go. Esc leaves.
' Touch: Tap a piece, slide a finger over its place in the van, and lift it to let go. Tap the piece to turn it.
DEFINT A-Z

' Things to try: a bigger house, a faster crane, or furniture of your own (its squares are in the DATA lines
' below, and its picture is in DrawFurniture).
CONST HOUSEFUL = 50                 ' So many pieces must go into the van
CONST CRANESPEED = 1.1              ' How far the crane lowers in 1/40 of a second, in dots
CONST FASTER = .035                 ' It gets so much faster with each piece
CONST KINDS = 10

CONST ACROSS = 12, DEEP = 14        ' The inside of the van, in squares
CONST SQUARE = 26                   ' The size of a square, in dots
CONST LEFTWALL = 164, RIM = 90      ' Where the inside begins. Above the rim is room for the crane
CONST RIGHTWALL = LEFTWALL + ACROSS * SQUARE, BOTTOM = RIM + DEEP * SQUARE
CONST BOX = 101                     ' The picture of a packing box comes after those of the furniture
CONST LEFTKEY = 1075, RIGHTKEY = 1077, UPKEY = 1072, DOWNKEY = 1080, ENTER = 13, ESC = 27, SPACEBAR = 32, TAP = 2000

DIM SHARED van(ACROSS, DEEP)        ' Which picture is on each square, 0 for none
DIM SHARED owner(ACROSS, DEEP)      ' And which piece it belongs to
DIM SHARED pic(210, BOX)            ' A picture for each square of all furniture, as it is and mirrored
DIM SHARED title$(KINDS), squares(KINDS), wide(KINDS), high(KINDS), hook(KINDS, 1)
DIM SHARED partX(KINDS, 1, 5), partY(KINDS, 5)      ' Where the squares of each piece are
DIM SHARED waiting(2), chosen       ' The two pieces on the pavement
DIM SHARED kind, turned, atX, atY   ' What hangs on the crane: atX in squares, atY in dots below the rim
DIM SHARED inHouse, moved, rows, score&, best&, speed!
DIM SHARED drawnWide, drawnTurned   ' For Bar: the picture that is being drawn

RANDOMIZE TIMER
PLAY "MB"                           ' Let sounds play while the game goes on
SCREEN 12
PEN ON
LoadBest
SetColours
ReadFurniture
MakePictures
DO
  TitleScreen answer
  IF answer = ESC THEN EXIT DO
  DO
    PlayGame answer
  LOOP UNTIL answer = ESC
LOOP
SCREEN 0: WIDTH 80
PRINT "Thanks for playing Moving Day. Your best score was"; best&

' Each piece: its name, how many squares it is wide and high, and which of them it fills, row by row.
Furniture:
DATA "Floor lamp", 1, 3, "###"
DATA "Sofa", 3, 1, "###"
DATA "Wardrobe", 2, 2, "####"
DATA "Piano", 3, 2, "##.###"
DATA "Bed", 4, 2, "#...####"
DATA "Table", 3, 2, "###.#."
DATA "Armchair", 2, 2, "#.##"
DATA "Drawers", 1, 2, "##"
DATA "Carpet", 5, 1, "#####"
DATA "Suitcase", 2, 1, "##"
Colours:
' Red, green and blue, from 0 to 63: the dark inside of the van, three kinds of wood, two reds, two greens,
' grey, the sky, the pavement, the van in light and shade, cream, yellow and white
DATA 9,8,14, 28,15,7, 44,26,11, 56,41,22, 43,8,13, 60,25,25, 5,29,26, 19,48,38
DATA 27,27,33, 25,42,58, 43,43,46, 62,35,8, 45,22,3, 60,55,44, 63,58,22, 63,63,63

' A filled box in the picture of a piece. When the piece is turned round, it's mirrored.
SUB Bar (x1, y1, x2, y2, colour)
  IF drawnTurned THEN
    LINE (drawnWide - 1 - x2, y1)-(drawnWide - 1 - x1, y2), colour, BF
  ELSE
    LINE (x1, y1)-(x2, y2), colour, BF
  END IF
END SUB

' Writes in big letters, made of the small ones: it prints them and looks which dots are lit.
SUB BigText (text$, x, y, size)
  LOCATE 1, 1: COLOR 15: PRINT text$;
  FOR layer = 0 TO 1                ' First the shadow, then the letters
    FOR row = 2 TO 13
      colour = 12: IF layer THEN colour = 14: IF row > 7 THEN colour = 11
      FOR column = 0 TO LEN(text$) * 8 - 1
        IF POINT(column, row) = 15 THEN
          LINE (x + column * size + 3 - layer * 3, y + row * size + 3 - layer * 3)-STEP(size - 1, size - 1), colour, BF
        END IF
      NEXT
    NEXT
  NEXT
  LINE (0, 0)-(LEN(text$) * 8, 15), 0, BF
END SUB

' Prints a text with its middle at this column.
SUB Center (row, text$, column)
  LOCATE row, column - LEN(text$) \ 2
  PRINT text$;
END SUB

' Waits until a piece on the pavement is picked, and hangs it on the crane.
SUB ChoosePiece (answer)
  answer = 0
  IF waiting(chosen) = 0 THEN chosen = 3 - chosen
  ShowWaiting -1
  DO WHILE ReadKey: LOOP
  DO
    pressed = ReadKey
    SELECT CASE pressed
      CASE UPKEY, DOWNKEY, LEFTKEY, RIGHTKEY
        IF waiting(3 - chosen) THEN
          chosen = 3 - chosen
          ShowWaiting -1
          SOUND 600, .5
        END IF
      CASE TAP                      ' On a piece it takes that one
        n = 1: IF PEN(2) > 226 THEN n = 2
        IF PEN(1) > 490 AND PEN(2) > 40 AND PEN(2) < 368 AND waiting(n) > 0 THEN chosen = n: pressed = SPACEBAR
      CASE ESC: answer = ESC: EXIT SUB
    END SELECT
  LOOP UNTIL pressed = SPACEBAR OR pressed = ENTER
  kind = waiting(chosen): turned = 0
  waiting(chosen) = 0
  FillPavement
  ShowWaiting 0
  atX = (ACROSS - wide(kind)) \ 2 + 1
  atY = -high(kind) * SQUARE
  SOUND 300, 1: SOUND 450, 1
END SUB

' Full rows are strapped down and driven off, and the rest comes down.
SUB DriveOff
  together = 0
  FOR row = 1 TO DEEP
    gap = 0
    FOR x = 1 TO ACROSS
      IF van(x, row) = 0 THEN gap = -1
    NEXT
    IF gap = 0 THEN
      together = together + 1
      y = RIM + (row - 1) * SQUARE
      FOR x = 1 TO ACROSS           ' Two straps, from left to right
        DrawStraps x, y
        SOUND 200 + x * 40, .4
        Pace .02
      NEXT
      FOR i = 1 TO 5: Pace .05: NEXT
      FOR x = 1 TO ACROSS           ' What is left of a piece that is cut in two goes on in packing boxes
        FOR otherRow = 1 TO DEEP
          FOR otherX = 1 TO ACROSS
            IF otherRow <> row AND van(otherX, otherRow) > 0 AND owner(otherX, otherRow) = owner(x, row) THEN
              van(otherX, otherRow) = BOX
            END IF
          NEXT
        NEXT
      NEXT
      FOR gone = 1 TO ACROSS        ' Out it goes, through the side
        FOR x = ACROSS TO 1 STEP -1
          IF x > gone THEN
            PUT (LEFTWALL + (x - 1) * SQUARE, y), pic(0, van(x - gone, row)), PSET
            DrawStraps x, y
          ELSE
            LINE (LEFTWALL + (x - 1) * SQUARE, y)-STEP(SQUARE - 1, SQUARE - 1), 0, BF
          END IF
        NEXT
        SOUND 60 + gone * 4, .7
        Pace .035
      NEXT
      FOR up = row TO 2 STEP -1
        FOR x = 1 TO ACROSS
          van(x, up) = van(x, up - 1): owner(x, up) = owner(x, up - 1)
        NEXT
      NEXT
      FOR x = 1 TO ACROSS: van(x, 1) = 0: NEXT
      DrawLoad
      SOUND 90, 1.5
    END IF
  NEXT
  rows = rows + together
  score& = score& + 100& * together * together
END SUB

' Draws one of the pieces at the top left of the screen, all of boxes.
SUB DrawFurniture (n)
  LINE (0, 0)-(129, 77), 0, BF
  SELECT CASE n
    CASE 1                          ' Floor lamp
      FOR y = 2 TO 24
        Bar 9 - y \ 4, y, 16 + y \ 4, y, 14
      NEXT
      Bar 4, 23, 21, 24, 11
      Bar 12, 25, 13, 73, 10
      Bar 7, 72, 18, 74, 10: Bar 4, 75, 21, 77, 8
    CASE 2                          ' Sofa
      Bar 5, 2, 72, 17, 4: Bar 5, 2, 72, 3, 5
      Bar 10, 11, 37, 19, 5: Bar 40, 11, 67, 19, 5
      Bar 0, 7, 9, 22, 4: Bar 0, 7, 9, 8, 5: Bar 68, 7, 77, 22, 4: Bar 68, 7, 77, 8, 5
      Bar 10, 20, 67, 22, 4: Bar 3, 23, 7, 25, 2: Bar 70, 23, 74, 25, 2
    CASE 3                          ' Wardrobe
      Bar 1, 3, 50, 48, 2: Bar 0, 0, 51, 4, 3
      Bar 4, 8, 24, 45, 1: Bar 6, 10, 22, 43, 2: Bar 8, 12, 20, 24, 3: Bar 8, 28, 20, 41, 3
      Bar 27, 8, 47, 45, 1: Bar 29, 10, 45, 43, 9: Bar 32, 13, 33, 30, 15: Bar 36, 13, 36, 22, 15
      Bar 23, 26, 24, 29, 14: Bar 27, 26, 28, 29, 14
      Bar 3, 49, 9, 51, 1: Bar 42, 49, 48, 51, 1
    CASE 4                          ' Piano
      Bar 1, 3, 49, 48, 1: Bar 0, 0, 51, 3, 2: Bar 4, 7, 46, 23, 2
      Bar 14, 8, 36, 22, 13
      FOR y = 11 TO 19 STEP 4: Bar 16, y, 34, y, 8: NEXT
      Bar 40, 32, 77, 36, 2: Bar 50, 27, 77, 31, 15
      FOR x = 53 TO 75 STEP 5: Bar x, 27, x + 1, 29, 0: NEXT
      Bar 72, 37, 75, 51, 1: Bar 52, 47, 58, 48, 14: Bar 3, 49, 9, 51, 2: Bar 40, 49, 46, 51, 2
    CASE 5                          ' Bed
      Bar 0, 4, 6, 51, 2: Bar 0, 0, 6, 4, 14: Bar 97, 32, 103, 51, 2: Bar 97, 28, 103, 32, 14
      Bar 7, 8, 24, 31, 15: Bar 9, 26, 24, 29, 10
      Bar 7, 32, 96, 42, 13: Bar 34, 29, 96, 42, 9: Bar 34, 29, 40, 42, 15
      FOR x = 50 TO 90 STEP 12: Bar x, 33, x + 3, 36, 14: NEXT
      Bar 7, 43, 96, 47, 2
    CASE 6                          ' Table with a cloth
      Bar 0, 2, 77, 6, 3: Bar 2, 5, 75, 20, 13
      FOR x = 2 TO 68 STEP 8
        Bar x, 5, x + 3, 8, 5: Bar x + 4, 9, x + 7, 12, 5: Bar x, 13, x + 3, 16, 5: Bar x + 4, 17, x + 7, 20, 5
      NEXT
      Bar 34, 21, 43, 43, 2: Bar 34, 21, 36, 43, 3: Bar 30, 44, 47, 47, 2: Bar 27, 48, 50, 51, 1
    CASE 7                          ' Armchair
      Bar 2, 2, 19, 47, 6: Bar 5, 5, 16, 34, 7: Bar 2, 0, 19, 2, 7
      Bar 17, 33, 50, 40, 7: Bar 4, 40, 50, 47, 6: Bar 22, 27, 50, 31, 6: Bar 46, 27, 50, 45, 6
      Bar 5, 48, 9, 51, 2: Bar 43, 48, 47, 51, 2
    CASE 8                          ' Chest of drawers
      Bar 1, 2, 24, 48, 2: Bar 0, 0, 25, 3, 3
      FOR y = 6 TO 39 STEP 11
        Bar 3, y, 22, y + 8, 3: Bar 11, y + 4, 14, y + 5, 14
      NEXT
      Bar 2, 49, 6, 51, 1: Bar 19, 49, 23, 51, 1
    CASE 9                          ' Rolled carpet
      Bar 4, 4, 125, 22, 4: Bar 4, 4, 125, 5, 5
      FOR x = 18 TO 114 STEP 12: Bar x, 4, x + 2, 22, 14: Bar x + 5, 11, x + 8, 15, 7: NEXT
      Bar 40, 3, 42, 23, 13: Bar 86, 3, 88, 23, 13
      Bar 0, 5, 3, 21, 5: Bar 126, 5, 129, 21, 5: Bar 1, 9, 2, 17, 1: Bar 127, 9, 128, 17, 1
    CASE 10                         ' Suitcase
      Bar 1, 7, 50, 24, 6: Bar 1, 7, 50, 8, 7: Bar 9, 7, 12, 24, 3: Bar 39, 7, 42, 24, 3
      Bar 18, 2, 33, 4, 3: Bar 18, 4, 20, 6, 3: Bar 31, 4, 33, 6, 3
      Bar 24, 9, 27, 12, 14: Bar 17, 15, 24, 21, 15: Bar 28, 14, 34, 19, 5
  END SELECT
END SUB

' Draws what is in the van.
SUB DrawLoad
  FOR row = 1 TO DEEP
    FOR x = 1 TO ACROSS
      px = LEFTWALL + (x - 1) * SQUARE: py = RIM + (row - 1) * SQUARE
      IF van(x, row) THEN
        PUT (px, py), pic(0, van(x, row)), PSET
      ELSE
        LINE (px, py)-STEP(SQUARE - 1, SQUARE - 1), 0, BF
      END IF
    NEXT
  NEXT
END SUB

' Draws or takes away what hangs on the crane, with its rope.
SUB DrawPiece (visible)
  FOR i = 1 TO squares(kind)
    px = LEFTWALL + (atX + partX(kind, turned, i) - 1) * SQUARE
    py = RIM + atY + partY(kind, i) * SQUARE
    IF visible THEN
      PUT (px, py), pic(0, PictureOf(i)), PSET
    ELSE
      LINE (px, py)-STEP(SQUARE - 1, SQUARE - 1), 0, BF
    END IF
  NEXT
  x = LEFTWALL + (atX - 1) * SQUARE + hook(kind, turned)
  IF visible THEN
    LINE (x, 12)-(x, RIM + atY - 1), 14
    LINE (x - 7, 7)-(x + 7, 11), 11, BF
  ELSE
    LINE (x - 7, 7)-(x + 7, RIM + atY - 1), 0, BF
  END IF
END SUB

SUB DrawStraps (x, y)
  px = LEFTWALL + (x - 1) * SQUARE
  LINE (px, y + 6)-(px + SQUARE - 1, y + 8), 11, BF
  LINE (px, y + 17)-(px + SQUARE - 1, y + 19), 11, BF
  IF x MOD 4 = 2 THEN LINE (px + 9, y + 4)-(px + 16, y + 10), 15, B: LINE (px + 9, y + 15)-(px + 16, y + 21), 15, B
END SUB

' Draws the street with the house, the van and the pavement.
SUB DrawStreet
  CLS
  LINE (0, 0)-(639, 429), 9, BF
  LINE (0, 430)-(639, 461), 10, BF: LINE (0, 430)-(639, 432), 15, BF
  LINE (0, 462)-(639, 479), 8, BF
  LINE (100, 78)-(112, 112), 4, BF: LINE (98, 76)-(114, 79), 5, BF
  FOR y = 80 TO 126                 ' The house: roof, walls and door
    LINE (70 - (y - 78) * 1.4, y)-(70 + (y - 78) * 1.4, y), 4
  NEXT
  LINE (8, 127)-(132, 429), 13, BF: LINE (4, 125)-(136, 129), 3, BF
  LINE (54, 370)-(86, 429), 2, BF: LINE (58, 374)-(82, 429), 6, BF: LINE (77, 402)-(79, 405), 14, BF
  LINE (48, 424)-(92, 429), 10, BF

  LINE (140, 0)-(LEFTWALL - 1, BOTTOM + 8), 11, BF          ' The van from behind
  LINE (RIGHTWALL, 0)-(RIGHTWALL + 23, BOTTOM + 8), 11, BF
  LINE (140, 0)-(143, BOTTOM + 8), 12, BF: LINE (RIGHTWALL + 20, 0)-(RIGHTWALL + 23, BOTTOM + 8), 12, BF
  LINE (LEFTWALL - 3, 0)-(LEFTWALL - 1, BOTTOM), 12, BF: LINE (RIGHTWALL, 0)-(RIGHTWALL + 2, BOTTOM), 12, BF
  LINE (LEFTWALL, 0)-(RIGHTWALL - 1, BOTTOM - 1), 0, BF
  LINE (LEFTWALL, 2)-(RIGHTWALL - 1, 6), 14, BF
  LINE (140, BOTTOM)-(RIGHTWALL + 23, BOTTOM + 9), 12, BF
  LINE (146, BOTTOM - 24)-(158, BOTTOM - 6), 5, BF
  LINE (RIGHTWALL + 6, BOTTOM - 24)-(RIGHTWALL + 18, BOTTOM - 6), 5, BF
  LINE (158, BOTTOM + 10)-(190, 477), 0, BF: LINE (RIGHTWALL - 26, BOTTOM + 10)-(RIGHTWALL + 6, 477), 0, BF
  LINE (LEFTWALL - 14, RIM)-(LEFTWALL - 5, RIM + 2), 15, BF ' Up to here it may be filled
  LINE (RIGHTWALL + 5, RIM)-(RIGHTWALL + 14, RIM + 2), 15, BF
  COLOR 14: Center 30, " WE MOVE YOU ", 41

  FOR n = 1 TO 2                    ' Two boards for the pieces that wait, and one for the keys
    LINE (502, n * 144 - 46)-(637, n * 144 + 67), 0, BF
  NEXT
  LINE (6, 6)-(134, 68), 0, BF
  LINE (502, 374)-(637, 456), 0, BF
  COLOR 13
  LOCATE 25, 65: PRINT CHR$(27); " "; CHR$(26); "   crane"
  LOCATE 26, 65: PRINT CHR$(24); "     turn"
  LOCATE 27, 65: PRINT CHR$(25); "     lower"
  LOCATE 28, 65: PRINT "Space let go"
END SUB

' Brings furniture out of the house until two pieces wait, not twice the same.
SUB FillPavement
  FOR n = 1 TO 2
    IF waiting(n) = 0 AND inHouse > 0 THEN
      DO
        waiting(n) = INT(RND * KINDS) + 1
      LOOP WHILE waiting(n) = waiting(3 - n)
      inHouse = inHouse - 1
    END IF
  NEXT
END SUB

' Is there room for the piece on the crane at this place, turned this way? Y is in dots below the rim.
FUNCTION Fits (x, y, way)
  Fits = 0
  FOR i = 1 TO squares(kind)
    column = x + partX(kind, way, i)
    IF column < 1 OR column > ACROSS THEN EXIT FUNCTION
    top = y + partY(kind, i) * SQUARE
    FOR row = INT(top / SQUARE) + 1 TO INT((top + SQUARE - 1) / SQUARE) + 1
      IF row > DEEP THEN EXIT FUNCTION
      IF row > 0 THEN IF van(column, row) THEN EXIT FUNCTION
    NEXT
  NEXT
  Fits = -1
END FUNCTION

' Shows how the day went, and waits for Enter or Esc.
SUB GameOver (won, answer)
  IF score& > best& THEN best& = score&: SaveBest: record = -1
  ShowNumbers
  LINE (190, 160)-(449, 303), 0, BF
  LINE (190, 160)-(449, 303), 11, B: LINE (193, 163)-(446, 300), 14, B
  IF won THEN                       ' For he's a jolly good fellow
    PLAY "MB T170 O3 L8 C L4 E L8 E E D E L4 F. L8 E E D L4 D L8 D D C D L4 E. C"
    COLOR 14: Center 12, "THE HOUSE IS EMPTY!", 41
  ELSE
    PLAY "MB T120 O2 L8 G E- D L4 C"
    COLOR 5: Center 12, "THE VAN IS TOO FULL", 41
  END IF
  COLOR 13: Center 14, STR$(moved) + " of" + STR$(HOUSEFUL) + " pieces,", 41
  Center 15, STR$(rows) + " rows driven off", 41
  IF record THEN COLOR 7: Center 16, "Your best score yet", 41
  COLOR 15: Center 18, "Enter  again    Esc  leave", 41
  FOR i = 1 TO 12: Pace .05: NEXT
  DO WHILE ReadKey: LOOP            ' Forget the keys from before
  DO: answer = ReadKey: LOOP UNTIL answer = ENTER OR answer = ESC OR answer = TAP
  IF answer = TAP AND ABS(PEN(6) - 18) < 2 AND PEN(7) > 41 THEN answer = ESC           ' On "Esc  leave"
END SUB

' Lowers the piece on the crane until it stands. tooHigh tells that it sticks out of the van. A finger in the
' van leads the piece, and lets go when it's lifted. But if it only taps the piece, that turns around.
SUB LowerPiece (tooHigh, answer)
  answer = 0: tooHigh = 0
  touching = PEN(3): grabX = wide(kind) * SQUARE \ 2         ' It may come straight from the pavement
  DrawPiece -1
  DO
    pressed = ReadKey
    newX = atX: newTurned = turned
    SELECT CASE pressed
      CASE LEFTKEY: newX = atX - 1: goal = 0
      CASE RIGHTKEY: newX = atX + 1: goal = 0
      CASE UPKEY: newTurned = 1 - turned
      CASE DOWNKEY: hurry = 6
      CASE SPACEBAR, ENTER: falling = -1
      CASE ESC: answer = ESC: EXIT SUB
      CASE 80, 112                  ' The letter P
        COLOR 14: Center 23, "Paused", 9
        DO: LOOP UNTIL ReadKey
        LINE (32, 352)-(110, 367), 13, BF
      CASE TAP
        touching = -1: leading = 0: lettingGo = 0
        grabX = PEN(1) - LEFTWALL - (atX - 1) * SQUARE: grabY = PEN(2) - RIM - atY
        onPiece = grabX > -12 AND grabX < wide(kind) * SQUARE + 12 AND grabY > -12 AND grabY < high(kind) * SQUARE + 12
        IF onPiece = 0 THEN grabX = wide(kind) * SQUARE \ 2
        IF PEN(1) > 500 AND PEN(2) > 374 THEN       ' On the board with the keys
          IF PEN(2) < 416 THEN newTurned = 1 - turned ELSE falling = -1
        END IF
    END SELECT
    IF falling THEN touching = 0: goal = 0
    IF touching THEN
      IF PEN(4) > 140 AND PEN(4) < 500 THEN leading = -1
      IF leading THEN
        goal = CINT((PEN(4) - grabX - LEFTWALL) / SQUARE) + 1
        IF goal < 1 THEN goal = 1
        IF goal > ACROSS - wide(kind) + 1 THEN goal = ACROSS - wide(kind) + 1
        IF goal <> atX THEN onPiece = 0
      END IF
      touching = PEN(3)
      IF leading <> 0 AND touching = 0 THEN IF onPiece THEN newTurned = 1 - turned ELSE lettingGo = -1
    END IF
    IF goal = atX THEN
      goal = 0: IF lettingGo THEN falling = -1
    ELSEIF goal THEN                ' One square after the other, unless something is in the way
      newX = atX + SGN(goal - atX)
      IF Fits(newX, atY, turned) = 0 THEN newX = atX: goal = 0: lettingGo = 0
    END IF
    IF newX <> atX OR newTurned <> turned THEN
      IF Fits(newX, atY, newTurned) THEN
        DrawPiece 0
        atX = newX: turned = newTurned
        DrawPiece -1
        standing = 0
        SOUND 180, .3
      END IF
    END IF

    distance! = distance! + speed!
    IF hurry THEN distance! = distance! + 5: hurry = hurry - 1
    IF falling THEN distance! = 20
    was = atY
    DO WHILE distance! >= 1
      distance! = distance! - 1
      IF Fits(atX, atY + 1, turned) = 0 THEN standing = standing + 1: distance! = 0: EXIT DO
      atY = atY + 1
    LOOP
    IF atY > was THEN               ' Clear what it has left behind, and draw it lower
      standing = 0
      FOR i = 1 TO squares(kind)
        above = 0
        FOR j = 1 TO squares(kind)
          IF partX(kind, 0, j) = partX(kind, 0, i) AND partY(kind, j) = partY(kind, i) - 1 THEN above = -1
        NEXT
        px = LEFTWALL + (atX + partX(kind, turned, i) - 1) * SQUARE
        py = RIM + partY(kind, i) * SQUARE
        IF above = 0 THEN LINE (px, py + was)-(px + SQUARE - 1, py + atY - 1), 0, BF
      NEXT
      DrawPiece -1
    END IF
    Pace .025
  LOOP UNTIL standing > 14 OR (falling AND standing > 0)

  moved = moved + 1
  FOR i = 1 TO squares(kind)
    row = atY \ SQUARE + partY(kind, i) + 1
    IF row < 1 THEN
      tooHigh = -1
    ELSE
      van(atX + partX(kind, turned, i), row) = PictureOf(i)
      owner(atX + partX(kind, turned, i), row) = moved
    END IF
  NEXT
  x = LEFTWALL + (atX - 1) * SQUARE + hook(kind, turned)
  LINE (x - 7, 7)-(x + 7, 11), 0, BF                        ' The rope goes up again
  LINE (x, 7)-(x, RIM + atY - 1), 0
  SOUND 110, 1: SOUND 70, 1
  score& = score& + 10
  speed! = speed! + FASTER
END SUB

' Draws all the furniture once, also mirrored, and keeps a picture of every square.
SUB MakePictures
  FOR kind = 1 TO KINDS
    FOR turned = 0 TO 1
      drawnWide = wide(kind) * SQUARE: drawnTurned = turned
      DrawFurniture kind
      FOR i = 1 TO squares(kind)
        x = partX(kind, turned, i) * SQUARE: y = partY(kind, i) * SQUARE
        GET (x, y)-(x + SQUARE - 1, y + SQUARE - 1), pic(0, PictureOf(i))
      NEXT
    NEXT
  NEXT
  LINE (0, 0)-(129, 77), 0, BF      ' A packing box
  LINE (1, 1)-(24, 24), 3, BF: LINE (1, 1)-(24, 24), 2, B
  LINE (11, 1)-(14, 24), 13, BF: LINE (4, 15)-(8, 20), 2, B
  GET (0, 0)-(SQUARE - 1, SQUARE - 1), pic(0, BOX)
END SUB

' Waits until this many seconds have gone by since the last time it was called.
SUB Pace (seconds!)
  STATIC last#
  DO: LOOP WHILE TIMER >= last# AND TIMER < last# + seconds!
  last# = TIMER
END SUB

' The number of the picture for a square of the piece on the crane.
FUNCTION PictureOf (part)
  PictureOf = (kind - 1) * 10 + turned * 5 + part
END FUNCTION

SUB PlayGame (answer)
  FOR row = 1 TO DEEP
    FOR x = 1 TO ACROSS: van(x, row) = 0: NEXT
  NEXT
  inHouse = HOUSEFUL: moved = 0: rows = 0: score& = 0
  speed! = CRANESPEED
  waiting(1) = 0: waiting(2) = 0: chosen = 1
  DrawStreet
  FillPavement
  DO
    ShowNumbers
    ChoosePiece answer
    IF answer <> ESC THEN
      ShowNumbers
      LowerPiece tooHigh, answer
    END IF
    IF answer = ESC THEN
      IF score& > best& THEN best& = score&: SaveBest
      EXIT SUB
    END IF
    IF tooHigh THEN GameOver 0, answer: EXIT SUB
    DriveOff
  LOOP UNTIL moved = HOUSEFUL
  score& = score& + 500
  GameOver -1, answer
END SUB

SUB ReadFurniture
  RESTORE Furniture
  FOR n = 1 TO KINDS
    READ title$(n), wide(n), high(n), filled$
    topLeft = wide(n)
    FOR i = 1 TO LEN(filled$)
      IF MID$(filled$, i, 1) = "#" THEN
        x = (i - 1) MOD wide(n): y = (i - 1) \ wide(n)
        squares(n) = squares(n) + 1
        partX(n, 0, squares(n)) = x
        partX(n, 1, squares(n)) = wide(n) - 1 - x           ' The same square when it's turned round
        partY(n, squares(n)) = y
        IF y = 0 AND x < topLeft THEN topLeft = x
        IF y = 0 THEN topRight = x
      END IF
    NEXT
    ' The rope is tied to the middle of the highest part
    hook(n, 0) = (topLeft + topRight + 1) * SQUARE \ 2
    hook(n, 1) = wide(n) * SQUARE - hook(n, 0) - 1
  NEXT
END SUB

' The number of the key that was pressed: 0 for none, and 1000 more for arrows and the like. A finger or the
' mouse arrives as the touch of a light pen, and gives TAP.
FUNCTION ReadKey
  k$ = INKEY$
  IF LEN(k$) = 1 THEN ReadKey = ASC(k$)
  IF LEN(k$) = 2 THEN ReadKey = 1000 + ASC(RIGHT$(k$, 1))
  IF LEN(k$) = 0 THEN IF PEN(0) THEN ReadKey = TAP
END FUNCTION

SUB SetColours
  RESTORE Colours
  FOR i = 0 TO 15
    READ red, green, blue
    PALETTE i, 65536 * blue + 256& * green + red
  NEXT
END SUB

' The board on the house, and lights in the windows for what is still inside.
SUB ShowNumbers
  COLOR 13
  LOCATE 2, 3: PRINT "In house";
  LOCATE 3, 3: PRINT "Score";
  LOCATE 4, 3: PRINT "Best";
  COLOR 14
  LOCATE 2, 11: PRINT USING "######"; inHouse;
  LOCATE 3, 9: PRINT USING "########"; score&;
  LOCATE 4, 9: PRINT USING "########"; best&;
  FOR n = 0 TO 11
    x = 18 + (n MOD 3) * 38: y = 144 + (n \ 3) * 54
    colour = 8: IF n < (inHouse * 12 + HOUSEFUL - 1) \ HOUSEFUL THEN colour = 14
    LINE (x, y)-(x + 27, y + 37), 2, BF
    LINE (x + 2, y + 2)-(x + 25, y + 35), colour, BF
    LINE (x + 13, y + 2)-(x + 14, y + 35), 2, BF: LINE (x + 2, y + 17)-(x + 25, y + 18), 2, BF
  NEXT
END SUB

' The two pieces on the pavement. The crane takes the one with the yellow frame.
SUB ShowWaiting (choosing)
  keepKind = kind: keepTurned = turned: turned = 0
  FOR n = 1 TO 2
    y = n * 144
    LINE (504, y - 44)-(635, y + 65), 0, BF
    frame = 8: IF choosing AND n = chosen THEN frame = 14
    LINE (502, y - 46)-(637, y + 67), frame, B: LINE (503, y - 45)-(636, y + 66), frame, B
    kind = waiting(n)
    IF kind THEN
      FOR i = 1 TO squares(kind)
        px = 570 - wide(kind) * SQUARE \ 2 + partX(kind, 0, i) * SQUARE
        PUT (px, y + 42 - (high(kind) - partY(kind, i)) * SQUARE), pic(0, PictureOf(i)), PSET
      NEXT
      IF frame = 14 THEN COLOR 14 ELSE COLOR 13
      Center n * 9 + 4, title$(kind), 72
    END IF
  NEXT
  kind = keepKind: turned = keepTurned
  LINE (502, 40)-(637, 80), 0, BF
  IF choosing THEN COLOR 14: Center 4, "Pick one", 72 ELSE COLOR 13: Center 4, "They wait", 72
END SUB

SUB TitleScreen (answer)
  CLS
  BigText "MOVING DAY", 120, 14, 5
  turned = 0
  FOR kind = 1 TO KINDS
    column = (kind - 1) MOD 5: down = (kind - 1) \ 5
    FOR i = 1 TO squares(kind)
      px = 80 + column * 120 - wide(kind) * SQUARE \ 2 + partX(kind, 0, i) * SQUARE
      py = 206 + down * 96 - (high(kind) - partY(kind, i)) * SQUARE
      PUT (px, py), pic(0, PictureOf(i)), PSET
    NEXT
    COLOR 13: Center 14 + down * 6, title$(kind), 11 + column * 15
    SOUND 200 + kind * 40, .5
    Pace .06
  NEXT
  COLOR 9
  Center 23, "Fill the van without gaps: a full row is strapped down and driven off.", 41
  Center 24, "Two pieces wait on the sidewalk. Which one does the crane take?", 41
  COLOR 15
  Center 26, CHR$(27) + " " + CHR$(26) + "  crane    " + CHR$(24) + "  turn around   " + CHR$(25) + "  lower    Space  take, let go", 41
  COLOR 14: Center 28, "Space or Enter starts.  Esc leaves.", 41
  IF best& > 0 THEN COLOR 7: Center 30, "Best score" + STR$(best&), 41
  DO WHILE ReadKey: LOOP
  DO: answer = ReadKey: LOOP UNTIL answer = ENTER OR answer = SPACEBAR OR answer = ESC OR answer = TAP
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "MOVING.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "MOVING.DAT" FOR INPUT AS #1
  IF NOT EOF(1) THEN INPUT #1, best&
  CLOSE #1
END SUB

SUB SaveBest
  OPEN "MOVING.DAT" FOR OUTPUT AS #1
  PRINT #1, best&
  CLOSE #1
END SUB
