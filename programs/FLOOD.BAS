' Title: High Water
' Kind: Arcade
' About: Row through a flooded village and fetch people from their roofs.
' Keys: Arrows row, Space bails water out of the boat. Go slowly to a roof or to the hill. Esc goes back.
' Touch: Tap a roof, the hill or the water to row there. Space bails water out. Buttons: space
DEFINT A-Z

' Things to try: change these numbers, or draw your own village in the DATA lines below.
CONST BOATS = 3
CONST CARRIES = 4         ' What the boat can carry. 6 is a barge
CONST ROWING! = .27       ' How hard you row
CONST STREAM! = .12       ' How strong the current is. .2 is a torrent
CONST BAIL = 16           ' What a bucket holds, out of 100
CONST LEAK! = .012        ' The water that comes in, for each one aboard
CONST RAIN! = .055        ' ... and from the sky in the last village
CONST VILLAGES = 4
CONST FRAME = .035        ' Seconds for each picture

CONST COLS = 40, ROWS = 22, CELLW = 16, CELLH = 14, TOPY = 18     ' The map of a village
CONST MAXHOUSES = 12, MAXFOLK = 24, MAXLOGS = 4

' What a neighbour does
CONST WAITING = 0, ABOARD = 1, SAFE = 2, GONE = 3

' Pictures. The boat and the log come in four ways: right, left, down, up.
CONST BOATP = 0, LOGP = 4, CHILDP = 8, GRANNYP = 10, GOATP = 12, PIANOP = 14, HENSP = 16

DIM SHARED map$(ROWS)
DIM SHARED hx1(MAXHOUSES), hy1(MAXHOUSES), hx2(MAXHOUSES), hy2(MAXHOUSES), dry!(MAXHOUSES), dryAll(MAXHOUSES), houses
DIM SHARED folkKind(MAXFOLK), folkHouse(MAXFOLK), folkX(MAXFOLK), folkY(MAXFOLK), folkDoes(MAXFOLK), folk
DIM SHARED called$(4), weight(4), comes$(4)
DIM SHARED logX!(MAXLOGS), logY!(MAXLOGS), logVX!(MAXLOGS), logVY!(MAXLOGS), logWait(MAXLOGS), logs
DIM SHARED sourceX(MAXLOGS), sourceY(MAXLOGS), sources
DIM SHARED art(330, 17), mask(330, 17), wide(17), high(17)
DIM SHARED behind(640, 42), slotX(42), slotY(42), slots                  ' What is behind the pictures that move
DIM SHARED x!, y!, vx!, vy!, way, strokes, water!, bucket, load, boatsLeft
DIM SHARED startX, startY, hillX1, hillY1, hillX2, hillY2, steppedAt&
DIM SHARED level, village$, hint$, need, saved, lost, total, rainy, tick&, sayTime
DIM SHARED held(127), tapX, tapY, pressed$, bailNow
DIM SHARED ahead(COLS + 1, -1 TO ROWS), listC(900), listR(900), rowsTo, fingerC, fingerR       ' The way to the finger

FOR i = 0 TO 4: READ called$(i), weight(i), comes$(i): NEXT
DATA "the child", 1, "The child climbs in.", "granny", 2, "Granny steps in.", "the goat", 2, "The goat jumps in."
DATA "the piano", 3, "The piano is in, and so is the pianist.", "the hens", 1, "The hens flutter in."

RANDOMIZE TIMER
SCREEN 9, , 1, 0          ' Draw on page 1, and copy it to page 0 when the picture is ready
PEN ON
Colours 17, 43
PALETTE 2, 32: PALETTE 6, 20: PALETTE 7, 7: PALETTE 8, 56: PALETTE 9, 25: PALETTE 10, 2: PALETTE 11, 16
PALETTE 12, 36: PALETTE 13, 46: PALETTE 14, 54
ReadPictures

DO WHILE Title
  DO: LOOP WHILE PlayGame
LOOP
SCREEN 0: WIDTH 80, 25: CLS
PRINT "The water goes down, and there is mud everywhere. Bye."
END

' The villages: a name, a hint, how many neighbours you have to save, the colours of the water and of its streaks, 1 for
' rain, and a map. Every letter is 16 dots wide and 14 high.
'   H roof   T tree   S the hill, where all are safe   P the boat   < > ^ v the current   L where floating trees come from
'   On the roofs: c a child, g a granny, o a goat, p a pianist who won't leave the piano, h a basket of hens
' Under the map: the seconds until each roof is under water, in the order in which you read them.
Village1:
DATA "Lower Green", "Row to a roof and stop beside it. Then bring them to the hill.", 7, 17, 43, 0
DATA "                                        "
DATA "                                        "
DATA "     HHHHH            HHHHHH            "
DATA "     HHcHH            HHgHcH     HHHHH  "
DATA "     HHHHH     T      HHHHHH     HcHHH  "
DATA "                                 HHHHH  "
DATA "                                        "
DATA "                 HHHHH                  "
DATA "   T             HHhHH         T        "
DATA "                 HHHHH                  "
DATA "                              HHHHHH    "
DATA "                              HHcHgH    "
DATA "      HHHHHH                  HHHHHH    "
DATA "      HgHHoH        T                   "
DATA "      HHHHHH                            "
DATA "                       HHHHH            "
DATA "                       HhHcH            "
DATA "SSSSSSSSS  P           HHHHH       T    "
DATA "SSSSSSSSS                               "
DATA "SSSSSSSSS                               "
DATA "SSSSSSSSS                               "
DATA "SSSSSSSSS                               "
DATA 85, 125, 150, 110, 170, 65, 100
Village2:
DATA "Mill Lane", "The mill stream is strong. Row around it, and let it carry you home.", 9, 17, 59, 0
DATA "                                        "
DATA "      HHHHHH       HHHHH      HHHHHH    "
DATA "      HcHHgH       HhHHH      HoHHcH    "
DATA "      HHHHHH       HHHHH      HHHHHH    "
DATA "                                        "
DATA "  T                              T      "
DATA "                                        "
DATA "SSSSSS   <<<<<<<<<<<<<<<<<<<<<<<<<<<<<< "
DATA "SSSSSS   <<<<<<<<<<<<<<<<<<<<<<<<<<<<<< "
DATA "SSSSSS   <<<<<<<HHHHHH<<<<<<<<HHHHH<<<< "
DATA "SSSSSS P <<<<<<<HgHHcH<<<<<<<<HpHHH<<<< "
DATA "SSSSSS   <<<<<<<HHHHHH<<<<<<<<HHHHH<<<< "
DATA "SSSSSS   <<<<<<<<<<<<<<<<<<<<<<<<<<<<<< "
DATA "SSSSSS   <<<<<<<<<<<<<<<<<<<<<<<<<<<<<< "
DATA "                                        "
DATA "                                        "
DATA "  T    HHHHHH                    T      "
DATA "       HcHHhH      HHHHHH      HHHHHH   "
DATA "       HHHHHH      HgHHcH      HHoHcH   "
DATA "                   HHHHHH      HHHHHH   "
DATA "                                        "
DATA "                                        "
DATA 75, 120, 150, 95, 175, 70, 125, 160
Village3:
DATA "Timber Yard", "Tree trunks drift through the village. Keep out of their way!", 8, 24, 27, 0
DATA "L>>>>>>>>>>>>>>>vv                      "
DATA ">>>>>>>>>>>>>>>>vv       HHHHHH         "
DATA "                vv       HcHHgH         "
DATA "   HHHHHH       vv       HHHHHH    T    "
DATA "   HgHHcH       vv                      "
DATA "   HHHHHH       vv                HHHHH "
DATA "                vv    HHHHH       HcHhH "
DATA "                vv    HHoHH       HHHHH "
DATA "        T       vv    HHHHH             "
DATA "                vv                      "
DATA "                >>>>>>>>>>>>>>>>>vv     "
DATA "   HHHHH        >>>>>>>>>>>>>>>>>vv     "
DATA "   HHhHH                         vv     "
DATA "   HHHHH     T                   vv     "
DATA "                    HHHHHH       vv     "
DATA "                    HpHHcH       vv     "
DATA "                    HHHHHH       vv  T  "
DATA "SSSSSSSS  P                      vv     "
DATA "SSSSSSSS          HHHHH          vv HHH "
DATA "SSSSSSSS          HcHgH          vv HoH "
DATA "SSSSSSSS          HHHHH          vv HHH "
DATA "SSSSSSSS                         vv     "
DATA 140, 75, 165, 120, 60, 95, 80, 150
Village4:
DATA "The Long Night", "It rains into the boat. Press Space to bail, again and again.", 9, 1, 25, 1
DATA "                                        "
DATA "   HHHHHH        HHHHH        HHHHHH    "
DATA "   HgHHcH        HpHHH        HcHHoH    "
DATA "   HHHHHH        HHHHH        HHHHHH    "
DATA "                                        "
DATA "                                        "
DATA "           >>>>>>>>L>>>>>>>>v           "
DATA "           ^>>>>>>>>>>>>>>>vv           "
DATA "           ^^              vv           "
DATA "  HHHHH    ^^   SSSSSSSS   vv    HHHHH  "
DATA "  HcHhH    ^^   SSSSSSSS   vv    HgHcH  "
DATA "  HHHHH    ^^   SSSSSSSS   vv    HHHHH  "
DATA "           ^^   SSSSSSSS   vv           "
DATA "           ^^      P       vv           "
DATA "           ^^<<<<<<<<<<<<<<<v           "
DATA "           ^<<<<<<<<<L<<<<<<<           "
DATA "                                        "
DATA "                                        "
DATA "   HHHHHH        HHHHH        HHHHHH    "
DATA "   HoHHcH        HcHhH        HpHHgH    "
DATA "   HHHHHH        HHHHH        HHHHHH    "
DATA "                                        "
DATA 90, 150, 110, 130, 75, 120, 100, 160

' The pictures: the number, the width, the height, and the rows. A digit or letter is a colour from 0 to F, a dot is a hole.
Pictures:
DATA 0, 18, 10
DATA "....66666666666...", "..66EEEEEEEEEEE66.", ".6EE6EEEE6EEEEEEE6", "6EEE6EECCE6EEEEEE6", "6EEE6ECFFC6EEEEEE6", "6EEE6ECFFC6EEEEEE6"
DATA "6EEE6EECCE6EEEEEE6", ".6EE6EEEE6EEEEEEE6", "..66EEEEEEEEEEE66.", "....66666666666..."
DATA 4, 20, 8
DATA "......AA............", "..6666AAA6666666BB..", ".66666666662666BBBB.", "6D66266666666666BABB", "6D6666666266666BBBAB", ".6666AA66666666.BBB."
DATA "..66AAAA666666..BB..", ".....AA............."
DATA 8, 8, 10
DATA "..EEEE..", ".EEEEEE.", ".EDDDDE.", "D.D88D.D", "D.DDDD.D", "CCCCCCCC", "..CCCC..", "..CCCC..", "..9..9..", "..9..9.."
DATA 10, 9, 12
DATA "...777...", "..77777..", ".7777777.", ".7DDDDD7.", "..D8D8D..", "..DDDDD..", "...DDD...", "FBBBBBBBF", ".BBBBBBB.", ".BBFFFBB.", ".BBFFFBB."
DATA ".BBBBBBB."
DATA 12, 15, 10
DATA "..........8.8..", "F.........FFFF.", "FFFFFFFFFFF8FFF", ".FFFFFFFFFFFFF7", ".FFFFFFFFFFF7..", ".FFFFFFFFFF.7..", ".F7FFFFF7FF....", ".F7.....F7....."
DATA ".F7.....F7.....", ".88.....88....."
DATA 14, 17, 12
DATA ".88888888888.....", ".80000000008.....", ".80000000008.66..", ".80E00000E086666.", ".8000000000.DDDD.", ".80000000008D8D..", ".FF0F0FF0F0FDDD..", ".FFFFFFFFFFCCCC.."
DATA ".8000000000DCCC..", ".80000000008.99..", ".80000000008.999.", ".88.......88.8.8."
DATA 16, 12, 8
DATA "...C....C...", "..FF...FFC..", "..FFE..F8F..", "FFFFF.FFFFE.", ".FFFFFFFFF..", "666666666666", ".6E6E6E6E66.", ".6666666666."
DATA -1, 0, 0

' Writes text in big letters: prints it small first, reads the dots there and draws each as a block.
SUB BigText (text$, y0, size, c, shade)
  w = LEN(text$) * 8
  DIM dot(w, 13)
  COLOR 15: LOCATE 9, 31: PRINT text$;
  FOR j = 0 TO 13: FOR i = 0 TO w - 1: dot(i, j) = POINT(240 + i, 112 + j): NEXT i, j
  LINE (240, 112)-STEP(w, 13), 0, BF
  FOR layer = 1 TO 0 STEP -1
    x0 = 320 - LEN(text$) * 4 * size + layer * 3
    ink = c: IF layer = 1 THEN ink = shade
    FOR j = 0 TO 13: FOR i = 0 TO w - 1
      IF dot(i, j) > 0 THEN LINE (x0 + i * size, y0 + j * size + layer * 3)-STEP(size - 1, size - 1), ink, BF
    NEXT i, j
  NEXT
END SUB

' The letter of the map at a place on the screen
FUNCTION At$ (px, py)
  IF px < 0 OR py < TOPY THEN At$ = "T": EXIT FUNCTION
  At$ = MapAt$(px \ CELLW + 1, (py - TOPY) \ CELLH)
END FUNCTION

' True when the boat can't be there: a roof, a tree, the hill, or the edge of the picture.
FUNCTION Blocked (bx!, by!)
  halfW = 16: halfH = 7                           ' A little less than the picture, so that nothing gets caught
  IF way >= 2 THEN halfW = 8: halfH = 16
  Blocked = -1
  IF bx! < halfW + 2 OR bx! > 637 - halfW OR by! < TOPY + halfH OR by! > 324 - halfH THEN EXIT FUNCTION
  FOR i = -1 TO 1: FOR j = -1 TO 1
    a$ = At$(INT(bx!) + i * halfW, INT(by!) + j * halfH)
    IF INSTR("HTScgoph", a$) > 0 THEN EXIT FUNCTION
  NEXT j, i
  Blocked = 0
END FUNCTION

SUB Center (row, text$, c)
  COLOR c
  LOCATE row, 41 - LEN(text$) \ 2: PRINT text$;
END SUB

' Water and the light on it. The streaks of the current have colours 3, 4 and 5, and one of them shines at a time.
SUB Colours (deep, light)
  PALETTE 1, deep
  FOR i = 3 TO 5: PALETTE i, deep: NEXT
  PALETTE 3 + (tick& \ 5) MOD 3, light
END SUB

SUB DrawHill
  LINE (hillX1, hillY1)-(hillX2, hillY2), 10, BF
  LINE (hillX1, hillY1)-(hillX2, hillY2), 11, B
  LINE (hillX1 + 1, hillY1 + 1)-(hillX2 - 1, hillY2 - 1), 11, B
  FOR i = 0 TO 11
    LINE (hillX1 + 6 + (i * 37) MOD (hillX2 - hillX1 - 12), hillY1 + 6 + (i * 23) MOD (hillY2 - hillY1 - 12))-STEP(3, -4), 11
  NEXT
  ' A small chapel
  a = (hillX1 + hillX2) \ 2
  LINE (a - 12, hillY1 + 8)-STEP(24, 18), 15, BF: LINE (a - 14, hillY1 + 4)-STEP(28, 5), 6, BF
  LINE (a - 3, hillY1 + 15)-STEP(6, 11), 6, BF: LINE (a, hillY1 - 1)-STEP(0, 5), 15
END SUB

SUB DrawHouse (i)
  a = hx1(i): b = hy1(i): c = hx2(i): d = hy2(i)
  light = 6: dark = 2: IF i MOD 3 = 0 THEN light = 7: dark = 8
  IF dry!(i) <= 0 THEN                            ' Only a shape under the water, and the chimney
    LINE (a - 2, b - 2)-(c + 2, d + 2), 1, BF
    LINE (a + 2, b + 2)-(c - 2, d - 2), 9, B
    LINE (a + 6, b + 5)-(c - 6, d - 5), 9, B
    LINE (c - 22, b + 8)-STEP(9, 7), 8, BF
    EXIT SUB
  END IF
  LINE (a - 2, b - 2)-(c + 2, d + 2), 15, B       ' Foam
  LINE (a, b)-(c, (b + d) \ 2), light, BF
  LINE (a, (b + d) \ 2 + 1)-(c, d), dark, BF
  FOR j = b + 6 TO d - 2 STEP 7
    LINE (a, j)-(c, j), 0
    FOR k = a + 5 + (j MOD 2) * 5 TO c STEP 11: LINE (k, j)-(k, j + 3), 0: NEXT
  NEXT
  LINE (a, (b + d) \ 2 - 1)-(c, (b + d) \ 2 + 1), 13, BF
  LINE (c - 22, b + 8)-STEP(9, 7), 8, BF: LINE (c - 20, b + 10)-STEP(5, 3), 0, BF
END SUB

SUB DrawStatus
  LINE (0, 0)-(639, 13), 0, BF
  COLOR 14: LOCATE 1, 2: PRINT "Saved"; saved; "of"; need;
  Center 1, village$, 15
  COLOR 7: LOCATE 1, 21: PRINT "Load";
  FOR i = 1 TO CARRIES
    LINE (188 + i * 10, 3)-STEP(7, 7), 7, B
    IF i <= load THEN LINE (189 + i * 10, 4)-STEP(5, 5), 14, BF
  NEXT
  COLOR 7: LOCATE 1, 51: PRINT "Water";
  LINE (446, 2)-(548, 11), 7, B
  COLOR 7: LOCATE 1, 71: PRINT "Boats"; boatsLeft;
END SUB

' Draws all that doesn't move.
SUB DrawVillage
  CLS
  slots = 0
  LINE (0, 14)-(639, 335), 1, BF
  FOR r = 0 TO ROWS - 1: FOR c = 1 TO COLS
    a$ = MapAt$(c, r): px = (c - 1) * CELLW: py = TOPY + r * CELLH
    SELECT CASE a$
      CASE ">": LINE (px + 1, py + 3 + (c MOD 2) * 6)-STEP(12, 1), 3 + c MOD 3, BF
      CASE "<": LINE (px + 1, py + 3 + (c MOD 2) * 6)-STEP(12, 1), 5 - c MOD 3, BF
      CASE "v": LINE (px + 3 + (r MOD 2) * 7, py + 1)-STEP(1, 11), 3 + r MOD 3, BF
      CASE "^": LINE (px + 3 + (r MOD 2) * 7, py + 1)-STEP(1, 11), 5 - r MOD 3, BF
      CASE "T"
        CIRCLE (px + 8, py + 7), 11, 11: PAINT (px + 8, py + 7), 11, 11
        CIRCLE (px + 7, py + 6), 7, 10: PAINT (px + 7, py + 6), 10, 10
      CASE " "
        IF (c * 7 + r * 11) MOD 9 = 0 THEN LINE (px, py + 6)-STEP(4 + c MOD 6, 0), 9
    END SELECT
  NEXT c, r
  FOR i = 1 TO houses: DrawHouse i: NEXT
  DrawHill
END SUB

' Neighbours step in when the boat lies still beside their roof, and out of it at the hill.
SUB Ferry
  IF tick& < steppedAt& OR ABS(vx!) + ABS(vy!) > 1.3 THEN EXIT SUB
  reachX = 34: reachY = 25                        ' How far they can step from the middle of the boat
  IF way >= 2 THEN reachX = 31: reachY = 34
  FOR i = 0 TO 11                                 ' Three places on each side of the boat
    along = ((i MOD 3) - 1) * 12
    SELECT CASE i \ 3
      CASE 0: px = x! - reachX: py = y! + along
      CASE 1: px = x! + reachX: py = y! + along
      CASE 2: px = x! + along: py = y! - reachY
      CASE 3: px = x! + along: py = y! + reachY
    END SELECT
    a$ = At$(px, py)
    IF a$ = "S" AND load > 0 THEN
      FOR j = 1 TO folk
        IF folkDoes(j) = ABOARD THEN
          folkDoes(j) = SAFE: saved = saved + 1: load = load - weight(folkKind(j))
          ' Where the next one stands on the hill
          folkX(j) = hillX1 + 14 + ((saved - 1) * 18) MOD (hillX2 - hillX1 - 26)
          folkY(j) = hillY1 + 44 + 14 * (((saved - 1) * 18) \ (hillX2 - hillX1 - 26))
          IF folkY(j) > hillY2 - 2 THEN folkY(j) = hillY2 - 2
          steppedAt& = tick& + 9
          SOUND 500 + saved * 40, 1
          DrawStatus
          EXIT SUB
        END IF
      NEXT
    ELSEIF INSTR("Hcgoph", a$) > 0 THEN
      FOR j = 1 TO folk
        h = folkHouse(j)
        IF folkDoes(j) = WAITING AND px > hx1(h) - 5 AND px < hx2(h) + 5 AND py > hy1(h) - 5 AND py < hy2(h) + 5 THEN
          IF load + weight(folkKind(j)) > CARRIES THEN
            IF sayTime < 1 THEN Say "No room for " + called$(folkKind(j)) + ". To the hill first!", 50
          ELSE
            folkDoes(j) = ABOARD: load = load + weight(folkKind(j))
            steppedAt& = tick& + 12
            Say comes$(folkKind(j)), 45
            SOUND 400, 1: SOUND 600, 1
            DrawStatus
            EXIT SUB
          END IF
        END IF
      NEXT
    END IF
  NEXT
END SUB

' Finds the way to the finger, around all that stands in the water: ahead() tells how many squares are left from each square.
' It is -1 where there is no way, and -2 where the boat would touch something.
SUB FindWay (px, py)
  fingerC = px \ CELLW + 1: fingerR = (py - TOPY) \ CELLH
  c1 = fingerC: r1 = fingerR: c2 = c1: r2 = r1
  FOR i = 0 TO houses                             ' A roof, or the hill, can be reached from any side.
    IF i = 0 THEN
      a = hillX1: b = hillY1: c = hillX2: d = hillY2
    ELSE
      a = hx1(i): b = hy1(i): c = hx2(i): d = hy2(i): IF dry!(i) <= 0 THEN a = 999
    END IF
    IF px > a - 8 AND px < c + 8 AND py > b - 8 AND py < d + 8 THEN
      c1 = a \ CELLW + 1: c2 = c \ CELLW + 1: r1 = (b - TOPY) \ CELLH: r2 = (d - TOPY) \ CELLH
    END IF
  NEXT
  FOR r = -1 TO ROWS: FOR c = 0 TO COLS + 1
    ahead(c, r) = -1: IF c < 2 OR c >= COLS OR r < 1 OR r > ROWS - 2 THEN ahead(c, r) = -2
  NEXT c, r
  FOR r = 0 TO ROWS - 1: FOR c = 1 TO COLS
    IF INSTR("HTScgoph", MapAt$(c, r)) > 0 THEN
      FOR i = -1 TO 1: FOR j = -1 TO 1: ahead(c + i, r + j) = -2: NEXT j, i
    END IF
  NEXT c, r
  near = 999                                      ' The way ends on the free squares that are nearest.
  FOR pass = 1 TO 2
    FOR r = 1 TO ROWS - 2: FOR c = 2 TO COLS - 1
      IF ahead(c, r) = -1 THEN
        d = 0
        IF c < c1 THEN d = c1 - c
        IF c > c2 THEN d = c - c2
        IF r < r1 THEN d = d + r1 - r
        IF r > r2 THEN d = d + r - r2
        IF pass = 1 THEN
          IF d < near THEN near = d
        ELSEIF d = near THEN
          found = found + 1: listC(found) = c: listR(found) = r: ahead(c, r) = 0
        END IF
      END IF
    NEXT c, r
  NEXT
  DO WHILE done < found                           ' From there it spreads over the water, square by square.
    done = done + 1
    FOR i = 0 TO 3
      c = listC(done) + (i = 0) - (i = 1): r = listR(done) + (i = 2) - (i = 3)
      IF ahead(c, r) = -1 THEN
        found = found + 1: listC(found) = c: listR(found) = r
        ahead(c, r) = ahead(listC(done), listR(done)) + 1
      END IF
    NEXT
  LOOP
END SUB

' Finds a little more room for a boat that turns beside a wall. False when there is none.
FUNCTION Fits
  Fits = -1
  FOR far = 0 TO 12 STEP 4: FOR i = -1 TO 1: FOR j = -1 TO 1
    IF NOT Blocked(x! + i * far, y! + j * far) THEN x! = x! + i * far: y! = y! + j * far: EXIT FUNCTION
  NEXT j, i, far
  Fits = 0
END FUNCTION

' Waits for Enter or Space (true) or Esc (false). Keys that are still pressed from the game don't count at first.
FUNCTION GoesOn
  GoesOn = 0
  t# = TIMER
  DO
    IF KeyOrTap$ = CHR$(27) THEN EXIT FUNCTION
  LOOP WHILE TIMER < t# + .7
  DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
  GoesOn = (k$ <> CHR$(27))
END FUNCTION

' Keeps what is behind a picture, so that HideAll can put it back.
SUB Grab (px, py, w, h)
  slots = slots + 1
  slotX(slots) = px: slotY(slots) = py
  GET (px, py)-STEP(w - 1, h - 1), behind(0, slots)
END SUB

SUB HideAll
  FOR i = slots TO 1 STEP -1
    PUT (slotX(i), slotY(i)), behind(0, i), PSET
  NEXT
  slots = 0
END SUB

' A key, or Enter for a tap anywhere. A tap or a click arrives as the touch of a light pen.
FUNCTION KeyOrTap$
  KeyOrTap$ = INKEY$
  IF PEN(0) THEN KeyOrTap$ = CHR$(13)
END FUNCTION

' Reads a village's map, and makes lists out of the letters.
SUB LoadVillage
  SELECT CASE level
    CASE 1: RESTORE Village1
    CASE 2: RESTORE Village2
    CASE 3: RESTORE Village3
    CASE 4: RESTORE Village4
  END SELECT
  READ village$, hint$, need, deep, light, rainy
  FOR r = 0 TO ROWS - 1: READ map$(r): NEXT
  houses = 0: folk = 0: sources = 0: hillX1 = -1
  FOR r = 0 TO ROWS - 1: FOR c = 1 TO COLS
    a$ = MapAt$(c, r): px = (c - 1) * CELLW: py = TOPY + r * CELLH
    IF IsRoof(c, r) AND NOT IsRoof(c - 1, r) AND NOT IsRoof(c, r - 1) THEN
      i = c: DO WHILE IsRoof(i + 1, r): i = i + 1: LOOP
      j = r: DO WHILE IsRoof(c, j + 1): j = j + 1: LOOP
      houses = houses + 1
      hx1(houses) = px + 1: hy1(houses) = py + 1: hx2(houses) = i * CELLW - 2: hy2(houses) = TOPY + (j + 1) * CELLH - 2
    END IF
    k = INSTR("cgoph", a$)
    IF k > 0 AND a$ <> " " THEN
      folk = folk + 1
      folkKind(folk) = k - 1: folkX(folk) = px + 8: folkY(folk) = py + CELLH + 1: folkDoes(folk) = WAITING
      FOR h = 1 TO houses
        IF px >= hx1(h) AND px <= hx2(h) AND py >= hy1(h) AND py <= hy2(h) THEN folkHouse(folk) = h
      NEXT
    END IF
    IF a$ = "P" THEN startX = px + 8: startY = py + 7
    IF a$ = "L" THEN sources = sources + 1: sourceX(sources) = px + 8: sourceY(sources) = py + 7
    IF a$ = "S" THEN
      IF hillX1 < 0 THEN hillX1 = px: hillY1 = py
      hillX2 = px + CELLW - 1: hillY2 = py + CELLH - 1
    END IF
  NEXT c, r
  FOR i = 1 TO houses: READ dryAll(i): dry!(i) = dryAll(i): NEXT
  logs = 0: IF sources > 0 THEN logs = MAXLOGS
  FOR i = 1 TO logs: logWait(i) = i * 75 - 60: logX!(i) = -99: NEXT
  Colours deep, light
END SUB

FUNCTION IsRoof (c, r)
  a$ = MapAt$(c, r)
  IsRoof = (a$ <> " " AND INSTR("Hcgoph", a$) > 0)
END FUNCTION

FUNCTION MapAt$ (c, r)
  IF r < 0 OR r >= ROWS OR c < 1 OR c > COLS THEN MapAt$ = "." ELSE MapAt$ = MID$(map$(r), c, 1)
END FUNCTION

' Rowing: the keys push, the water slows down, and the current takes everything along.
SUB MoveBoat
  goX = held(75) - held(77)
  goY = held(72) - held(80)
  IF tapX <> 0 THEN goX = SGN(tapX): tapX = tapX - SGN(tapX)
  IF tapY <> 0 THEN goY = SGN(tapY): tapY = tapY - SGN(tapY)
  IF goX <> 0 OR goY <> 0 THEN rowsTo = 0
  IF rowsTo THEN RowOn goX, goY
  IF bucket > 0 THEN bucket = bucket - 1: goX = 0: goY = 0       ' Nobody rows with a bucket in hand.
  IF bailNow AND bucket = 0 THEN
    bucket = 6: water! = water! - BAIL: IF water! < 0 THEN water! = 0
    SOUND 700, .4: SOUND 500, .4
  END IF
  bailNow = 0
  force! = ROWING! - load * .028
  vx! = vx! * .92 + goX * force!: vy! = vy! * .92 + goY * force! * .85
  Current x!, y!, STREAM!, vx!, vy!
  IF goX <> 0 OR goY <> 0 THEN strokes = strokes + 1
  oldWay = way
  IF goX <> 0 AND goY = 0 THEN way = (goX < 0) * -1
  IF goY <> 0 AND goX = 0 THEN way = 2 + (goY < 0) * -1
  IF way <> oldWay THEN IF NOT Fits THEN way = oldWay
  IF Blocked(x! + vx!, y!) THEN Bump vx! ELSE x! = x! + vx!
  IF Blocked(x!, y! + vy!) THEN Bump vy! ELSE y! = y! + vy!

  water! = water! + load * LEAK!: IF rainy THEN water! = water! + RAIN!
END SUB

SUB Bump (speed!)
  IF ABS(speed!) > 1.6 THEN
    water! = water! + ABS(speed!) * 6
    SOUND 90, 1
    Say "Bump! Water comes in. Space bails it out.", 40
  END IF
  speed! = -speed! * .35
END SUB

' Changes a speed by the current at a place.
SUB Current (px!, py!, much!, sx!, sy!)
  SELECT CASE At$(INT(px!), INT(py!))
    CASE ">": sx! = sx! + much!
    CASE "<": sx! = sx! - much!
    CASE "v": sy! = sy! + much!
    CASE "^": sy! = sy! - much!
  END SELECT
END SUB

' Floating trees follow the current, and come again when they are out of the picture.
SUB MoveLogs
  FOR i = 1 TO logs
    IF logWait(i) > 0 THEN
      logWait(i) = logWait(i) - 1
      IF logWait(i) = 0 THEN
        k = 1 + i MOD sources
        logX!(i) = sourceX(k): logY!(i) = sourceY(k): logVX!(i) = 0: logVY!(i) = 0
        FOR j = -1 TO 1 STEP 2                    ' It sets off the way that the current goes beside it.
          Current logX!(i) + j * CELLW, logY!(i), 1.6, logVX!(i), logVY!(i)
          Current logX!(i), logY!(i) + j * CELLH, 1.6, logVX!(i), logVY!(i)
        NEXT
      END IF
    ELSE
      IF INSTR("<>^v", At$(INT(logX!(i)), INT(logY!(i)))) > 0 THEN
        logVX!(i) = logVX!(i) * .86: logVY!(i) = logVY!(i) * .86
        Current logX!(i), logY!(i), STREAM! * 2.3, logVX!(i), logVY!(i)
      END IF
      logX!(i) = logX!(i) + logVX!(i): logY!(i) = logY!(i) + logVY!(i)
      IF INSTR("HTScgoph.", At$(INT(logX!(i)), INT(logY!(i)))) > 0 OR logX!(i) > 622 OR logY!(i) > 312 THEN
        logWait(i) = 40 + RND * 60: logX!(i) = -99
      ELSEIF ABS(logX!(i) - x!) < 30 AND ABS(logY!(i) - y!) < 17 THEN
        water! = water! + 22
        SOUND 70, 3
        Say "A tree trunk hits the boat!", 40
        vx! = SGN(x! - logX!(i)) * 3: vy! = SGN(y! - logY!(i)) * 2.5
        logWait(i) = 90: logX!(i) = -99
      END IF
    END IF
  NEXT
END SUB

' Village after village. True when the player wants another game.
FUNCTION PlayGame
  level = 1: total = 0: boatsLeft = BOATS
  DO
    LoadVillage
    DrawVillage
    saved = 0: lost = 0: steppedAt& = 0
    NewBoat
    DrawStatus
    Say hint$, 220
    last# = TIMER
    DO
      t# = TIMER
      tick& = tick& + 1
      ReadKeys
      IF pressed$ = CHR$(27) THEN PlayGame = 0: EXIT FUNCTION
      Rise t# - last#: last# = t#
      MoveBoat
      MoveLogs
      Ferry
      IF water! >= 100 THEN Sink
      HideAll
      ShowAll
      IF tick& MOD 3 = 0 THEN ShowWater
      IF tick& MOD 5 = 0 THEN Shimmer
      IF sayTime > 0 THEN sayTime = sayTime - 1: IF sayTime = 0 THEN Say "", 0
      PCOPY 1, 0
      WaitUntil t# + FRAME
    LOOP UNTIL saved + lost = folk OR boatsLeft = 0
    total = total + saved
    IF boatsLeft = 0 OR saved < need THEN EXIT DO
    IF level < VILLAGES THEN
      PLAY "MB T200 L16 O3 C E G > C E G"
      Report "DRY AND SAFE", 14, STR$(saved) + " of" + STR$(folk) + " neighbors of " + village$ + " are on the hill.", "The river rises in the next village, too.", "Enter: row on   Esc: stop"
      IF NOT GoesOn THEN PlayGame = 0: EXIT FUNCTION
    END IF
    level = level + 1
  LOOP UNTIL level > VILLAGES

  t$ = "In all:" + STR$(total) + "."
  IF level > VILLAGES THEN
    PLAY "MB T200 L16 O3 C E G > C E G L4 > C"
    Report "MORNING!", 14, "The rain is over. They drink tea on the hill, and", "somebody plays the piano. " + t$, "Enter: row again   Esc: stop"
  ELSE
    PLAY "MB T140 L8 O3 E D C < A"
    IF boatsLeft = 0 THEN
      Report "NO BOAT LEFT", 12, "The fire brigade has to fetch the others, and you.", t$, "Enter: row again   Esc: stop"
    ELSE
      Report "TOO SLOW", 12, "Saved:" + STR$(saved) + ". You needed" + STR$(need) + ".", "The others drift off on a door. " + t$, "Enter: row again   Esc: stop"
    END IF
  END IF
  PlayGame = GoesOn
END FUNCTION

SUB NewBoat
  x! = startX: y! = startY: vx! = 0: vy! = 0: way = 0: water! = 0: load = 0: bucket = 0
  tapX = 0: tapY = 0: bailNow = 0: rowsTo = 0
END SUB

SUB ReadKeys
  pressed$ = ""
  DO
    k$ = INKEY$
    IF k$ <> "" THEN pressed$ = k$
    IF k$ = " " OR k$ = CHR$(13) THEN bailNow = -1
    IF LEN(k$) = 2 THEN
      SELECT CASE ASC(RIGHT$(k$, 1))              ' A tap works for some pictures
        CASE 75: tapX = -9: tapY = 0
        CASE 77: tapX = 9: tapY = 0
        CASE 72: tapY = -9: tapX = 0
        CASE 80: tapY = 9: tapX = 0
      END SELECT
    END IF
  LOOP UNTIL k$ = "" OR k$ = CHR$(27)
  IF PEN(0) THEN rowsTo = -1: fingerC = -1
  IF rowsTo AND (PEN(3) OR fingerC < 0) THEN
    IF PEN(4) \ CELLW + 1 <> fingerC OR (PEN(5) - TOPY) \ CELLH <> fingerR THEN FindWay PEN(4), PEN(5)
  END IF
END SUB

' Makes the pictures out of the DATA lines. Every dot gets 2 by 2 pixels. The mask cuts a hole, and the art fills it.
' The boat and the log are also turned, so that they can go up and down.
SUB ReadPictures
  DIM row$(16)
  RESTORE Pictures
  READ n, w, h
  DO WHILE n >= 0
    FOR j = 0 TO h - 1: READ row$(j): NEXT
    ways = 2: IF n = BOATP OR n = LOGP THEN ways = 4
    FOR turned = 0 TO ways - 1
      p = n + turned
      wide(p) = w * 2: high(p) = h * 2
      IF turned >= 2 THEN wide(p) = h * 2: high(p) = w * 2
      FOR layer = 0 TO 1
        LINE (0, 0)-(60, 50), 15 * (1 - layer), BF
        FOR j = 0 TO h - 1: FOR i = 0 TO w - 1
          d$ = MID$(row$(j), i + 1, 1)
          IF d$ <> "." THEN
            SELECT CASE turned
              CASE 0: px = i: py = j
              CASE 1: px = w - 1 - i: py = j
              CASE 2: px = j: py = i
              CASE 3: px = j: py = w - 1 - i
            END SELECT
            LINE (px * 2, py * 2)-STEP(1, 1), VAL("&H" + d$) * layer, BF
          END IF
        NEXT i, j
        IF layer = 0 THEN
          GET (0, 0)-(wide(p) - 1, high(p) - 1), mask(0, p)
        ELSE
          GET (0, 0)-(wide(p) - 1, high(p) - 1), art(0, p)
        END IF
      NEXT
    NEXT
    READ n, w, h
  LOOP
END SUB

' The next stroke on the way to the finger. The boat glides on without the oars, so it stops rowing before the next turn.
SUB RowOn (goX, goY)
  c = INT(x!) \ CELLW + 1: r = (INT(y!) - TOPY) \ CELLH
  best = ahead(c, r): IF best < 0 THEN best = 9999
  FOR i = -1 TO 1: FOR j = -1 TO 1
    IF ahead(c + i, r + j) >= 0 AND ahead(c + i, r + j) < best THEN best = ahead(c + i, r + j): stepC = i: stepR = j
  NEXT j, i
  IF best = 9999 THEN EXIT SUB
  IF stepC <> 0 OR stepR <> 0 THEN
    DO                                            ' As far as it goes straight on
      c = c + stepC: r = r + stepR: togo = ahead(c, r)
    LOOP WHILE ahead(c + stepC, r + stepR) >= 0 AND ahead(c + stepC, r + stepR) < togo
  END IF
  offX! = (c - 1) * CELLW + 8 - x! - vx! * 11
  offY! = TOPY + r * CELLH + 7 - y! - vy! * 11
  IF ABS(offX!) > 5 THEN goX = SGN(offX!)
  IF ABS(offY!) > 5 THEN goY = SGN(offY!)
END SUB

SUB Report (head$, c, line1$, line2$, line3$)
  LINE (96, 98)-(544, 252), 0, BF
  LINE (96, 98)-(544, 252), 9, B
  LINE (99, 100)-(541, 250), 15, B
  BigText head$, 108, 4, c, 9
  Center 13, LTRIM$(line1$), 15
  Center 14, line2$, 15
  Center 17, line3$, 14
  PCOPY 1, 0
END SUB

' The water rises, and one roof after the other goes under.
SUB Rise (seconds#)
  FOR i = 1 TO houses
    IF dry!(i) > 0 THEN
      dry!(i) = dry!(i) - seconds#
      IF dry!(i) <= 0 THEN
        away = 0
        FOR j = 1 TO folk
          IF folkHouse(j) = i AND folkDoes(j) = WAITING THEN folkDoes(j) = GONE: lost = lost + 1: away = away + 1
        NEXT
        FOR r = 0 TO ROWS - 1                     ' From now on the boat can pass over it.
          y1 = TOPY + r * CELLH
          IF y1 > hy1(i) - 4 AND y1 < hy2(i) THEN MID$(map$(r), hx1(i) \ CELLW + 1) = SPACE$((hx2(i) - hx1(i)) \ CELLW + 1)
        NEXT
        HideAll
        DrawHouse i
        IF away > 0 THEN Say "A roof is under water." + STR$(away) + " float off on a door.", 70: SOUND 120, 4
      END IF
    END IF
  NEXT
END SUB

' The line at the bottom: a message for some pictures, or nothing
SUB Say (text$, pictures)
  LINE (0, 336)-(639, 349), 0, BF
  IF text$ <> "" THEN Center 25, text$, 14
  sayTime = pictures
END SUB

' One of the three colours of the streaks shines, and then the next one: that is how the current flows.
SUB Shimmer
  SELECT CASE level
    CASE 2: Colours 17, 59
    CASE 3: Colours 24, 27
    CASE 4: Colours 1, 25
    CASE ELSE: Colours 17, 43
  END SELECT
END SUB

' Shows a picture with its middle at a place, and never over the edge: PUT would give an error.
SUB Show (n, px, py)
  ix = px - wide(n) \ 2: iy = py - high(n) \ 2
  IF ix < 0 THEN ix = 0
  IF ix > 640 - wide(n) THEN ix = 640 - wide(n)
  IF iy < 14 THEN iy = 14
  IF iy > 336 - high(n) THEN iy = 336 - high(n)
  Grab ix, iy, wide(n), high(n)
  Stamp n, ix, iy
END SUB

SUB ShowAll
  FOR i = 1 TO folk
    IF folkDoes(i) = WAITING OR folkDoes(i) = SAFE THEN
      n = CHILDP + folkKind(i) * 2
      IF folkDoes(i) = WAITING THEN n = n + ((tick& \ 8 + i) AND 1)
      hop = 0: IF (tick& + i * 9) MOD 40 < 5 THEN hop = 3
      Show n, folkX(i), folkY(i) - high(n) \ 2 - hop
    END IF
  NEXT
  FOR i = 1 TO houses                             ' How long each roof stays dry
    waits = 0
    FOR j = 1 TO folk: IF folkHouse(j) = i AND folkDoes(j) = WAITING THEN waits = -1
    NEXT
    IF waits THEN
      part = 30 * dry!(i) / dryAll(i)
      Grab hx1(i) + 3, hy2(i) - 7, 33, 5
      LINE (hx1(i) + 3, hy2(i) - 7)-STEP(32, 4), 0, BF
      c = 10: IF dry!(i) < 25 THEN c = 14
      IF dry!(i) < 12 THEN c = 12 + 3 * ((tick& \ 4) AND 1)
      LINE (hx1(i) + 4, hy2(i) - 6)-STEP(part, 2), c, BF
    END IF
  NEXT
  ' The boat: oars first, then the water in it and the heads of those who are aboard
  bx = INT(x!): by = INT(y!)
  px = bx - 26: IF px < 0 THEN px = 0
  IF px > 587 THEN px = 587
  py = by - 22: IF py < 14 THEN py = 14
  IF py > 291 THEN py = 291
  Grab px, py, 53, 45
  swing = ((strokes \ 5) MOD 3 - 1) * 7
  IF way < 2 THEN
    upper = by - 19: IF upper < 14 THEN upper = 14
    LINE (bx - 2, by)-(bx - 2 + swing, upper), 13: LINE (bx - 2, by)-(bx - 2 + swing, by + 19), 13
  ELSE
    LINE (bx, by)-(bx - 24, by + swing), 13: LINE (bx, by)-(bx + 24, by + swing), 13
  END IF
  Stamp BOATP + way, bx - wide(BOATP + way) \ 2, by - high(BOATP + way) \ 2
  deep = water! * .24
  IF deep > 0 AND way < 2 THEN LINE (bx - 12, by + 6 - deep \ 3)-(bx - 12 + deep, by + 6), 9, BF
  IF deep > 0 AND way >= 2 THEN LINE (bx - 6, by + 12 - deep)-(bx - 6 + deep \ 3, by + 12), 9, BF
  k = 0
  FOR i = 1 TO folk
    IF folkDoes(i) = ABOARD THEN
      a = 6 + (k \ 2) * 6: b = (k AND 1) * 7 - 5: k = k + 1
      c = VAL(MID$("1407150015", folkKind(i) * 2 + 1, 2))
      SELECT CASE way
        CASE 0: px = bx + a: py = by + b
        CASE 1: px = bx - a - 4: py = by + b
        CASE 2: px = bx + b: py = by + a
        CASE 3: px = bx + b: py = by - a - 4
      END SELECT
      LINE (px, py)-STEP(4, 4), c, BF: LINE (px, py)-STEP(4, 4), 8, B
    END IF
  NEXT
  IF bucket > 2 THEN LINE (bx + 14, by - 18)-STEP(5, 3), 9, BF: LINE (bx + 18, by - 21)-STEP(2, 1), 15, BF
  FOR i = 1 TO logs
    IF logWait(i) = 0 THEN
      n = LOGP: IF ABS(logVY!(i)) > ABS(logVX!(i)) THEN n = LOGP + 2
      IF logVX!(i) + logVY!(i) < 0 THEN n = n + 1
      Show n, INT(logX!(i)), INT(logY!(i))
    END IF
  NEXT
  IF rainy THEN
    FOR i = 1 TO 8
      px = RND * 600: py = 20 + RND * 290
      Grab px, py, 12, 16
      LINE (px + 9, py)-STEP(-5, 14), 7
    NEXT
  END IF
END SUB

SUB ShowWater
  LINE (447, 3)-(547, 10), 0, BF
  c = 9: IF water! > 60 THEN c = 14
  IF water! > 80 THEN c = 12
  much = water!: IF much > 100 THEN much = 100
  IF much > 0 THEN LINE (447, 3)-(446 + much, 10), c, BF
END SUB

' The boat is full of water. Those who were in it swim back to their roofs, as long as these are dry.
SUB Sink
  Say "The boat sinks! All swim back to their roofs.", 80
  FOR i = 1 TO 10
    t# = TIMER
    HideAll
    ShowAll
    CIRCLE (x!, y!), i * 4, 15
    PCOPY 1, 0
    CIRCLE (x!, y!), i * 4, 1
    SOUND 200 - i * 14, 1
    WaitUntil t# + .09
  NEXT
  HideAll
  boatsLeft = boatsLeft - 1
  FOR i = 1 TO folk
    IF folkDoes(i) = ABOARD THEN
      IF dry!(folkHouse(i)) > 0 THEN folkDoes(i) = WAITING ELSE folkDoes(i) = GONE: lost = lost + 1
    END IF
  NEXT
  NewBoat
  DrawVillage
  DrawStatus
  Say "The boat sinks! All swim back to their roofs.", 60
END SUB

SUB Stamp (n, px, py)
  PUT (px, py), mask(0, n), AND
  PUT (px, py), art(0, n), OR
END SUB

' The first screen: the boat goes to and fro in front of the first village. False for Esc.
FUNCTION Title
  level = 1: saved = 0: lost = 0: boatsLeft = BOATS
  LoadVillage
  DrawVillage
  NewBoat
  DrawStatus
  Say "", 0
  FOR i = 1 TO folk                               ' Nobody stands on the title.
    IF folkX(i) > 80 AND folkX(i) < 560 AND folkY(i) > 60 THEN folkDoes(i) = GONE
  NEXT
  LINE (96, 70)-(544, 238), 0, BF
  LINE (96, 70)-(544, 238), 9, B
  LINE (99, 72)-(541, 236), 15, B
  BigText "HIGH WATER", 80, 5, 14, 9
  Center 12, "The river came in the night. Row!", 15
  Center 13, "The boat carries four: a child or the hens", 15
  Center 14, "count one, granny or the goat two, the piano three.", 15
  Center 16, "Arrows row, Space bails.   Enter starts, Esc stops", 14
  y! = 290
  DO
    t# = TIMER
    tick& = tick& + 1
    way = (COS(tick& / 60) < 0) * -1
    x! = 380 + SIN(tick& / 60) * 170: strokes = strokes + 1
    HideAll
    ShowAll
    IF tick& MOD 5 = 0 THEN Shimmer
    PCOPY 1, 0
    WaitUntil t# + FRAME
    k$ = KeyOrTap$
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
  Title = (k$ <> CHR$(27))
END FUNCTION

' Waits, and watches the keyboard's port at the same time: it gives a key's number when the key goes down, and 128 more
' when it comes up. That is how a held arrow works without a break.
SUB WaitUntil (t#)
  DO
    scan = INP(&H60)
    IF scan < 128 THEN held(scan) = -1 ELSE held(scan - 128) = 0
  LOOP WHILE TIMER < t#
END SUB
