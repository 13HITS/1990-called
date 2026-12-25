' Title: Sea Monsters
' Kind: Board and cards
' About: Hide five sea monsters on your chart and find your rival's first.
' Keys: Arrows and Enter look at a square. While you hide monsters, Space turns them. Esc goes back, and ends.
' Touch: Tap a square, and tap it again to look there. To turn or hide a monster, tap the last line.
DEFINT A-Z

' Things to try: other monsters (in Monster), SEA = 8 for a quick game, or CLEVER = 1 for a rival that never guesses.
CONST SEA = 10                  ' The sides of the sea, in squares
CONST MONSTERS = 5
CONST CLEVER = 0
CONST CELL = 26                 ' The size of a square, in pixels
CONST LEFTX = 40, RIGHTX = 340, SEAY = 88               ' Where the two seas are

CONST YOURS = 0, RIVALS = 1     ' The two charts
CONST UNKNOWN = 0, WATERONLY = 1, SEEN = 2, FOUND = 3   ' What somebody has found out about a square
CONST TRUE = -1, FALSE = 0

' The colours. Their looks are set in SetColours, and Shimmer moves the waves by changing 1, 2 and 3.
CONST WAVE = 1, WATER = 4, SEAM = 5, INK = 6, TEAL = 7, PALE = 8, REDINK = 9, GOLD = 10, SEPIA = 11, GHOST = 12
CONST LEATHER = 13, PAPER = 0

DIM SHARED chart(0 TO 1, 1 TO SEA, 1 TO SEA)            ' Which monster is on each square, or 0
DIM SHARED known(0 TO 1, 1 TO SEA, 1 TO SEA)             ' What was found out about each square
DIM SHARED beast$(1 TO MONSTERS), size(1 TO MONSTERS)
DIM SHARED beastX(0 TO 1, 1 TO MONSTERS), beastY(0 TO 1, 1 TO MONSTERS), across(0 TO 1, 1 TO MONSTERS)
DIM SHARED hidden(0 TO 1, 1 TO MONSTERS)                   ' How many squares of a monster weren't seen
DIM SHARED chance(1 TO SEA, 1 TO SEA)                   ' For the computer: where your monsters could be
DIM SHARED wins(0 TO 1), phase
DIM SHARED tapX, tapY                                   ' Where the screen was touched
DIM SHARED font(32 TO 126, 0 TO 15)

FOR i = 1 TO MONSTERS
  READ beast$(i), size(i)
NEXT
DATA serpent, 5, whale, 4, octopus, 3, turtle, 2, crab, 2

SCREEN 12
PEN ON
LoadFont
SetColours
choice = 1
DO
  TitleScreen choice, leaving
  IF leaving THEN EXIT DO
  DO
    PlayGame choice, leaving
  LOOP UNTIL leaving
LOOP
SCREEN 0: WIDTH 80
PRINT "Thanks for playing."
END

SUB PlayGame (choice, leaving)
  ERASE chart, known
  DrawTable
  FOR n = 1 TO MONSTERS: hidden(YOURS, n) = 0: NEXT
  FOR n = 1 TO MONSTERS
    IF choice = 1 THEN PlaceYourself n, choice, leaving ELSE PlaceAnywhere YOURS, n
    IF leaving THEN choice = 1: EXIT SUB
    DrawMonster YOURS, n, TEAL
  NEXT
  IF choice = 3 THEN choice = 1         ' R was pressed: the rest was placed by the computer
  FOR n = 1 TO MONSTERS
    PlaceAnywhere RIVALS, n
  NEXT
  DrawNames
  Keys "Arrows move    Enter looks there    Esc: menu"

  x = 5: y = 5
  DO
    Message "Your turn. Where do you look?", INK
    ChooseSquare x, y, leaving
    IF leaving THEN EXIT SUB
    LookAt RIVALS, x, y, t$
    Message t$, REDINK
    Rest .9
    IF AllFound(RIVALS) THEN winner = YOURS: EXIT DO
    Message "Your rival looks at your chart.", SEPIA
    Rest .5
    RivalChooses ex, ey
    LookAt YOURS, ex, ey, t$
    Message t$, INK
    Rest .9
    IF AllFound(YOURS) THEN winner = RIVALS: EXIT DO
  LOOP

  wins(winner) = wins(winner) + 1
  FOR n = 1 TO MONSTERS                    ' Show the monsters that weren't found
    IF hidden(RIVALS, n) > 0 THEN DrawMonster RIVALS, n, GHOST: DrawMarks RIVALS
  NEXT
  Keys "Games won: you" + STR$(wins(YOURS)) + ", your rival" + STR$(wins(RIVALS)) + "     Enter: again    Esc: menu"
  IF winner = YOURS THEN
    Message "You have found all of your rival's monsters first!", REDINK
    PLAY "MB T160 L8 O3 G > C E G L4 E L8 G L2 > C"
  ELSE
    Message "Your rival has found all of your monsters.", INK
    PLAY "MB T100 L4 O2 C C L8 C L4 D# D L8 D L4 C"
  END IF
  Rest .5
  DO WHILE INKEY$ <> "": LOOP           ' Forget the keys that were pressed too early
  n = PEN(0)                            ' And the taps
  DO: WaitForKey k$: LOOP UNTIL k$ = CHR$(27) OR k$ = CHR$(13) OR k$ = " " OR k$ = "TAP"
  leaving = k$ = CHR$(27)
END SUB

' --- The monsters -----------------------------------------------------------------------------------------------------

' You choose a place for a monster. With R, choice becomes 3 and the computer places the rest.
SUB PlaceYourself (n, choice, leaving)
  Keys "Arrows move   Space turns   Enter hides it   R hides the rest   Esc: menu"
  x = 4: y = 5: lies = TRUE
  DO
    IF lies THEN
      IF x > SEA + 1 - size(n) THEN x = SEA + 1 - size(n)
    ELSE
      IF y > SEA + 1 - size(n) THEN y = SEA + 1 - size(n)
    END IF
    good = Room(YOURS, n, x, y, lies)
    IF good THEN
      c = GHOST
      Message "Hide your " + beast$(n) + ".", INK
    ELSE
      c = REDINK
      Message "There's a monster there already.", REDINK
    END IF
    beastX(YOURS, n) = x: beastY(YOURS, n) = y: across(YOURS, n) = lies
    DrawMonster YOURS, n, c
    WaitForKey k$
    FOR i = 0 TO size(n) - 1            ' Take it away again
      IF lies THEN DrawSquare YOURS, x + i, y ELSE DrawSquare YOURS, x, y + i
    NEXT
    IF NOT good THEN                    ' It lay on another one, which has to be drawn again
      FOR i = 1 TO n - 1
        DrawMonster YOURS, i, TEAL
      NEXT
    END IF
    IF k$ = "TAP" THEN
      IF tapY > 420 THEN                ' The words in the last line
        IF tapX > 136 THEN k$ = " "
        IF tapX > 243 THEN k$ = CHR$(13)
        IF tapX > 379 THEN k$ = "R"
        IF tapX > 531 THEN k$ = "TAP"
      ELSEIF tapX < SquareX(YOURS, SEA + 2) AND tapY > SEAY - CELL AND tapY < SquareY(SEA + 2) THEN
        x = (tapX - LEFTX) \ CELL + 1: y = (tapY - SEAY) \ CELL + 1
        IF lies THEN x = x - size(n) \ 2 ELSE y = y - size(n) \ 2           ' Its middle goes there
        IF x < 1 THEN x = 1
        IF y < 1 THEN y = 1
        IF x > SEA THEN x = SEA
        IF y > SEA THEN y = SEA
      END IF
    END IF
    SELECT CASE UCASE$(k$)
      CASE CHR$(0) + "H": IF y > 1 THEN y = y - 1
      CASE CHR$(0) + "P": IF y < SEA THEN y = y + 1
      CASE CHR$(0) + "K": IF x > 1 THEN x = x - 1
      CASE CHR$(0) + "M": IF x < SEA THEN x = x + 1
      CASE " ": lies = NOT lies: SOUND 500, .5
      CASE "R": choice = 3: PlaceAnywhere YOURS, n: EXIT SUB
      CASE CHR$(27): leaving = TRUE: EXIT SUB
      CASE CHR$(13)
        IF good THEN PutMonster YOURS, n, x, y, lies: SOUND 200, 1: EXIT SUB
        SOUND 110, 2
    END SELECT
  LOOP
END SUB

SUB PlaceAnywhere (side, n)
  DO
    x = INT(RND * SEA) + 1: y = INT(RND * SEA) + 1
    lies = RND < .5
  LOOP UNTIL Room(side, n, x, y, lies)
  PutMonster side, n, x, y, lies
END SUB

' Whether a monster can lie here. lies is TRUE for one that lies from left to right.
FUNCTION Room (side, n, x, y, lies)
  Room = FALSE
  FOR i = 0 TO size(n) - 1
    IF lies THEN px = x + i: py = y ELSE px = x: py = y + i
    IF px > SEA OR py > SEA THEN EXIT FUNCTION
    IF chart(side, px, py) > 0 THEN EXIT FUNCTION
  NEXT
  Room = TRUE
END FUNCTION

SUB PutMonster (side, n, x, y, lies)
  beastX(side, n) = x: beastY(side, n) = y: across(side, n) = lies
  hidden(side, n) = size(n)
  FOR i = 0 TO size(n) - 1
    IF lies THEN chart(side, x + i, y) = n ELSE chart(side, x, y + i) = n
  NEXT
END SUB

FUNCTION AllFound (side)
  FOR n = 1 TO MONSTERS
    left1 = left1 + hidden(side, n)
  NEXT
  AllFound = left1 = 0
END FUNCTION

' --- Looking ----------------------------------------------------------------------------------------------------------

SUB ChooseSquare (x, y, leaving)
  DO
    DrawGlass x, y, TRUE
    WaitForKey k$
    DrawGlass x, y, FALSE
    IF k$ = "TAP" THEN
      dx = tapX - SquareX(RIVALS, x) - CELL \ 2: dy = tapY - SquareY(y) - CELL \ 2
      IF placed AND ABS(dx) < 20 AND ABS(dy) < 20 THEN      ' On the glass again: look through it
        k$ = CHR$(13)
      ELSEIF tapY > 420 THEN                                ' The words in the last line
        IF tapX > 250 AND tapX < 414 THEN k$ = CHR$(13)
      ELSEIF tapX > RIGHTX - CELL AND tapY > SEAY - CELL AND tapY < SquareY(SEA + 2) THEN
        x = (tapX - RIGHTX) \ CELL + 1: IF x > SEA THEN x = SEA
        y = (tapY - SEAY) \ CELL + 1: IF y > SEA THEN y = SEA
        placed = TRUE
      END IF
    END IF
    SELECT CASE k$
      CASE CHR$(0) + "H": y = (y + SEA - 2) MOD SEA + 1
      CASE CHR$(0) + "P": y = y MOD SEA + 1
      CASE CHR$(0) + "K": x = (x + SEA - 2) MOD SEA + 1
      CASE CHR$(0) + "M": x = x MOD SEA + 1
      CASE CHR$(27): leaving = TRUE: EXIT SUB
      CASE CHR$(13), " "
        IF known(RIVALS, x, y) = UNKNOWN THEN EXIT SUB
        Message "You have looked there already.", REDINK
        SOUND 110, 2
    END SELECT
  LOOP
END SUB

' Looks at a square of a chart, shows what is there, and says it in t$.
SUB LookAt (side, x, y, t$)
  n = chart(side, x, y)
  px = SquareX(side, x) + CELL \ 2 - 1
  py = SquareY(y) + CELL \ 2 - 1
  SOUND 800, .5
  FOR i = 11 TO 3 STEP -2               ' A ring closes in on the square
    CIRCLE (px, py), i, INK
    Pause .035
    CIRCLE (px, py), i, WATER
  NEXT
  DrawSquare side, x, y
  IF n = 0 THEN
    known(side, x, y) = WATERONLY
    DrawMark side, x, y
    SOUND 300, 1
    IF side = RIVALS THEN t$ = "Nothing but water." ELSE t$ = "Your rival sees nothing but water."
  ELSE
    known(side, x, y) = SEEN
    hidden(side, n) = hidden(side, n) - 1
    IF side = YOURS THEN DrawMonster side, n, TEAL
    IF side = RIVALS THEN t$ = "Something moves there!" ELSE t$ = "Your rival has seen a part of your " + beast$(n) + "!"
    IF hidden(side, n) = 0 THEN
      FOR i = 1 TO SEA
        FOR j = 1 TO SEA
          IF chart(side, i, j) = n THEN known(side, i, j) = FOUND
        NEXT
      NEXT
      DrawMonster side, n, SEPIA
      DrawNames
      IF side = YOURS THEN t$ = "Your rival has found your " + beast$(n) + "!" ELSE t$ = "You have found the " + beast$(n) + "!"
      SOUND 600, 1: SOUND 800, 1: SOUND 1000, 2
    ELSE
      SOUND 600, 1: SOUND 900, 1
    END IF
    DrawMarks side
  END IF
END SUB

' The computer counts in how many ways your monsters could still lie on each square, and looks where there are the most.
' If it has seen a part of one, only the ways that go through that part count.
SUB RivalChooses (bestX, bestY)
  ERASE chance
  onto = FALSE
  FOR x = 1 TO SEA
    FOR y = 1 TO SEA
      IF known(YOURS, x, y) = SEEN THEN onto = TRUE
    NEXT
  NEXT
  FOR n = 1 TO MONSTERS
    IF hidden(YOURS, n) > 0 THEN
      FOR dx = 0 TO 1
        dy = 1 - dx
        FOR x = 1 TO SEA - dx * (size(n) - 1)
          FOR y = 1 TO SEA - dy * (size(n) - 1)
            parts = 0
            possible = TRUE
            FOR i = 0 TO size(n) - 1
              SELECT CASE known(YOURS, x + i * dx, y + i * dy)
                CASE SEEN: parts = parts + 1
                CASE WATERONLY, FOUND: possible = FALSE: EXIT FOR
              END SELECT
            NEXT
            IF possible AND (parts > 0 OR NOT onto) THEN
              FOR i = 0 TO size(n) - 1
                ' Two parts in a row say much more than one.
                chance(x + i * dx, y + i * dy) = chance(x + i * dx, y + i * dy) + 1 + parts * parts * 10
              NEXT
            END IF
          NEXT
        NEXT
      NEXT
    END IF
  NEXT

  best = 0
  FOR x = 1 TO SEA
    FOR y = 1 TO SEA
      IF known(YOURS, x, y) = UNKNOWN AND chance(x, y) > 0 THEN
        value = chance(x, y)
        ' When it knows nothing it guesses, but only on every second square: no monster fits in between.
        IF NOT onto AND CLEVER = 0 THEN value = 1 + 1000 * ((x + y) MOD 2)
        IF value > best THEN
          best = value: same = 1: bestX = x: bestY = y
        ELSEIF value = best THEN        ' Of squares that are equally good, each has the same chance
          same = same + 1
          IF RND < 1 / same THEN bestX = x: bestY = y
        END IF
      END IF
    NEXT
  NEXT
END SUB

' --- The pictures -----------------------------------------------------------------------------------------------------

FUNCTION SquareX (side, x)
  IF side = YOURS THEN SquareX = LEFTX + (x - 1) * CELL ELSE SquareX = RIGHTX + (x - 1) * CELL
END FUNCTION

FUNCTION SquareY (y)
  SquareY = SEAY + (y - 1) * CELL
END FUNCTION

' A square of water, with waves in three colours that Shimmer lights one after the other.
SUB DrawSquare (side, x, y)
  px = SquareX(side, x): py = SquareY(y)
  LINE (px, py)-STEP(CELL - 1, CELL - 1), SEAM, BF
  LINE (px, py)-STEP(CELL - 2, CELL - 2), WATER, BF
  FOR i = 0 TO 2
    wx = px + 3 + (x * 7 + y * 5 + i * 9) MOD 13
    wy = py + 5 + i * 7
    c = WAVE + (x + y * 2 + i) MOD 3
    LINE (wx, wy + 1)-(wx + 2, wy), c
    LINE -(wx + 6, wy), c
    LINE -(wx + 8, wy + 1), c
  NEXT
END SUB

SUB DrawMonster (side, n, c)
  PaintMonster SquareX(side, beastX(side, n)), SquareY(beastY(side, n)), n, across(side, n), c
END SUB

' A monster is made of round blobs. They are drawn twice: first a bit bigger, in ink, for the edge.
SUB PaintMonster (px, py, n, lies, c)
  Monster px, py, n, lies, 1, INK
  Monster px, py, n, lies, 0, c
  SELECT CASE n                         ' Eyes, and what else makes it nicer
    CASE 1: Eye px, py, lies, 11, 10
    CASE 2
      Eye px, py, lies, 14, 10
      FOR u! = 16 TO 46 STEP 5: Blob px, py, lies, u!, 18, .5, PALE: NEXT
    CASE 3: Eye px, py, lies, 14, 8: Eye px, py, lies, 14, 17
    CASE 4
      Eye px, py, lies, 9, 11
      Blob px, py, lies, 27, 12, 5, PALE: Blob px, py, lies, 27, 12, 2, c
    CASE 5: Eye px, py, lies, 21, 11: Eye px, py, lies, 31, 11
  END SELECT
END SUB

SUB Eye (px, py, lies, u!, v!)
  Blob px, py, lies, u!, v!, 2, PAPER
  Blob px, py, lies, u!, v!, 1, INK
END SUB

' The shapes. u goes along the monster, from its head to its tail, and v across it. A square is 26 by 26.
SUB Monster (px, py, n, lies, more!, c)
  SELECT CASE n
    CASE 1                              ' The serpent: a head, three humps above the water, and a tail
      FOR u! = 8 TO 14 STEP 3: Blob px, py, lies, u!, 11, 6 + more!, c: NEXT
      FOR hump = 0 TO 2
        FOR angle! = 0 TO 3.15 STEP .35
          Blob px, py, lies, 34 + hump * 27 - 11 * COS(angle!), 19 - 12 * SIN(angle!), 4 + more!, c
        NEXT
      NEXT
      FOR u! = 108 TO 122 STEP 3: Blob px, py, lies, u!, 20 - (u! - 108) * .9, 3.5 - (u! - 108) / 7 + more!, c: NEXT
    CASE 2                              ' The whale gets thinner to the back, and ends in a fluke
      FOR u! = 13 TO 88 STEP 3
        thick! = 9
        IF u! > 34 THEN thick! = 9 - (u! - 34) * .125
        Blob px, py, lies, u!, 13, thick! + more!, c
      NEXT
      FOR u! = 0 TO 8 STEP 2
        Blob px, py, lies, 88 + u!, 13 - u!, 2.5 + more!, c
        Blob px, py, lies, 88 + u!, 13 + u!, 2.5 + more!, c
      NEXT
    CASE 3                              ' The octopus: a round head and four waving arms
      FOR u! = 12 TO 20 STEP 4: Blob px, py, lies, u!, 12.5, 9 + more!, c: NEXT
      FOR arm = 0 TO 3
        FOR u! = 26 TO 72 STEP 2
          Blob px, py, lies, u!, 5 + arm * 5 + 2 * SIN(u! / 5 + arm * 2), 1.6 + more!, c
        NEXT
      NEXT
    CASE 4                              ' The turtle: a shell, a head and four flippers
      FOR u! = 22 TO 32 STEP 5: Blob px, py, lies, u!, 12, 9 + more!, c: NEXT
      Blob px, py, lies, 9, 12, 4 + more!, c
      FOR u! = 14 TO 40 STEP 26
        Blob px, py, lies, u!, 4, 3 + more!, c: Blob px, py, lies, u!, 20, 3 + more!, c
      NEXT
      Blob px, py, lies, 44, 12, 2 + more!, c
    CASE 5                              ' The crab: a wide body, two claws and its legs
      FOR u! = 20 TO 32 STEP 4: Blob px, py, lies, u!, 14, 6 + more!, c: NEXT
      FOR way = -1 TO 1 STEP 2
        Blob px, py, lies, 26 + way * 14, 11, 2 + more!, c
        Blob px, py, lies, 26 + way * 17, 6, 4 + more!, c
        FOR i = 0 TO 2
          Blob px, py, lies, 26 + way * (12 + i * 2), 16 + i * 2, 1 + more!, c
          Blob px, py, lies, 26 + way * (5 + i * 2), 19 + i, 1 + more!, c
        NEXT
      NEXT
  END SELECT
END SUB

' A round blob of a monster that lies from left to right, or from top to bottom.
SUB Blob (px, py, lies, u!, v!, size!, c)
  IF lies THEN x! = px + u!: y = py + v! ELSE x! = px + v!: y = py + u!
  FOR i = -INT(size!) TO INT(size!)
    half! = SQR(size! * size! + size! - i * i)
    LINE (x! - half!, y + i)-(x! + half!, y + i), c
  NEXT
END SUB

SUB DrawMarks (side)
  FOR x = 1 TO SEA
    FOR y = 1 TO SEA
      IF known(side, x, y) >= SEEN THEN DrawMark side, x, y
    NEXT
  NEXT
END SUB

' Rings in the water where there was nothing, and a cross in red ink where something was seen.
SUB DrawMark (side, x, y)
  px = SquareX(side, x) + CELL \ 2 - 1
  py = SquareY(y) + CELL \ 2 - 1
  IF known(side, x, y) = WATERONLY THEN
    CIRCLE (px, py), 8, INK, , , .5
    CIRCLE (px, py), 4, INK, , , .5
  ELSE
    FOR i = -1 TO 1
      LINE (px - 7 + i, py - 7)-(px + 7 + i, py + 7), REDINK
      LINE (px + 7 + i, py - 7)-(px - 7 + i, py + 7), REDINK
    NEXT
  END IF
END SUB

' The magnifying glass that you look through.
SUB DrawGlass (x, y, show)
  px = SquareX(RIVALS, x): py = SquareY(y)
  IF show THEN
    LINE (px, py)-(px + CELL - 2, py + CELL - 2), REDINK, B
    FOR i = 8 TO 9: CIRCLE (px + 11, py + 11), i, INK: NEXT
    FOR i = 0 TO 2: LINE (px + 17 + i, py + 18)-(px + 22 + i, py + 23), INK: NEXT
  ELSE
    DrawSquare RIVALS, x, y
    IF known(RIVALS, x, y) = FOUND THEN DrawMonster RIVALS, chart(RIVALS, x, y), SEPIA: DrawMarks RIVALS
    IF known(RIVALS, x, y) <> UNKNOWN THEN DrawMark RIVALS, x, y
  END IF
END SUB

SUB DrawTable
  CLS
  DrawTitle 8, 3
  DrawText LEFTX, 66, "YOUR CHART", 1, INK
  DrawText RIGHTX, 66, "YOUR RIVAL'S CHART", 1, INK
  FOR side = YOURS TO RIVALS
    px = SquareX(side, 1)
    LINE (px - 5, SEAY - 5)-(px + SEA * CELL + 3, SEAY + SEA * CELL + 3), LEATHER, BF
    LINE (px - 3, SEAY - 3)-(px + SEA * CELL + 1, SEAY + SEA * CELL + 1), GOLD, B
    FOR x = 1 TO SEA
      FOR y = 1 TO SEA
        DrawSquare side, x, y
      NEXT
    NEXT
  NEXT
END SUB

' Under each chart, the names of the monsters, crossed out when they are found.
SUB DrawNames
  FOR side = YOURS TO RIVALS
    px = SquareX(side, 1)
    y = SEAY + SEA * CELL + 10
    FOR n = 1 TO MONSTERS
      wide = LEN(beast$(n)) * 8
      IF hidden(side, n) > 0 THEN
        DrawText px, y, beast$(n), 1, INK
      ELSE
        DrawText px, y, beast$(n), 1, REDINK
        LINE (px - 2, y + 8)-(px + wide, y + 9), REDINK, BF
      END IF
      px = px + wide + 7
    NEXT
  NEXT
END SUB

SUB DrawTitle (y, size)
  DrawText 320 - 48 * size + size, y + size, "SEA MONSTERS", size, SEAM
  DrawText 320 - 48 * size, y, "SEA MONSTERS", size, INK
END SUB

' Moves the light over the waves, about four times a second.
SUB Shimmer
  now! = TIMER
  k = INT(now! * 4 - INT(now! / 3) * 12) MOD 3
  IF k = phase THEN EXIT SUB
  phase = k
  FOR i = 0 TO 2
    IF i = k THEN Shade WAVE + i, 25, 40, 42 ELSE Shade WAVE + i, 40, 46, 39
  NEXT
END SUB

' A tap or a click arrives as the touch of a light pen, and gives "TAP".
SUB WaitForKey (k$)
  DO
    Shimmer
    k$ = INKEY$
    IF PEN(0) THEN tapX = PEN(1): tapY = PEN(2): k$ = "TAP"
  LOOP WHILE k$ = ""
END SUB

' A pause while the sea goes on moving.
SUB Rest (seconds!)
  t# = TIMER
  DO
    Shimmer
  LOOP WHILE TIMER < t# + seconds!
END SUB

SUB Pause (seconds!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + seconds!
END SUB

' The menu: 1 is to hide the monsters yourself, 2 to let the computer do it.
SUB TitleScreen (choice, leaving)
  CLS
  DrawTitle 40, 5
  LINE (185, 139)-(454, 224), LEATHER, BF               ' A piece of a chart
  LINE (187, 141)-(452, 222), GOLD, B
  LINE (190, 144)-(449, 221), WATER, BF
  FOR y = 0 TO 2
    FOR x = 0 TO 9
      LINE (190 + x * CELL, 144 + y * CELL)-STEP(CELL - 1, CELL - 1), SEAM, B
      FOR i = 0 TO 2
        LINE (193 + x * CELL + (x * 7 + y * 5 + i * 9) MOD 13, 150 + y * CELL + i * 7)-STEP(7, 0), WAVE + (x + y * 2 + i) MOD 3
      NEXT
    NEXT
  NEXT
  PaintMonster 190, 144, 1, TRUE, TEAL
  PaintMonster 190 + 6 * CELL, 144, 2, TRUE, SEPIA
  PaintMonster 190 + 6 * CELL, 144 + CELL, 3, TRUE, REDINK
  PaintMonster 190 + CELL, 144 + 2 * CELL, 4, TRUE, TEAL
  PaintMonster 190 + 4 * CELL, 144 + 2 * CELL, 5, TRUE, SEPIA
  Centre 17, "Five monsters hide on each chart. Find all of your rival's first.", SEPIA
  Centre 28, "Up and Down choose, Enter starts, Esc ends", SEPIA
  leaving = FALSE
  DO
    DrawChoice 310, "Hide my monsters", choice = 1
    DrawChoice 364, "Hide them for me", choice = 2
    WaitForKey k$
    SELECT CASE k$
      CASE CHR$(0) + "H", CHR$(0) + "P": choice = 3 - choice: SOUND 500, .5
      CASE "TAP"
        i = (tapY - 251) \ 54
        IF i >= 1 AND i <= 2 AND tapX >= 170 AND tapX <= 470 THEN choice = i: k$ = CHR$(13)
      CASE CHR$(27): leaving = TRUE
    END SELECT
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR leaving
  RANDOMIZE TIMER
END SUB

SUB DrawChoice (y, text$, chosen)
  c = PAPER: letters = INK
  IF chosen THEN c = REDINK: letters = PAPER
  LINE (170, y)-(470, y + 44), c, BF
  LINE (170, y)-(470, y + 44), INK, B
  DrawText 320 - LEN(text$) * 8, y + 6, text$, 2, letters
END SUB

SUB Message (text$, c)
  Centre 26, SPACE$(39 - LEN(text$) \ 2) + text$ + SPACE$(39 - LEN(text$) \ 2), c
END SUB

SUB Keys (text$)
  Centre 29, SPACE$(39 - LEN(text$) \ 2) + text$ + SPACE$(39 - LEN(text$) \ 2), SEPIA
END SUB

SUB Centre (row, text$, c)
  COLOR c
  LOCATE row, 41 - LEN(text$) \ 2
  PRINT text$;
END SUB

' Red, green and blue go from 0 to 63. Colour 0 is the background, also behind printed text.
SUB SetColours
  Shade PAPER, 59, 52, 38
  FOR i = 0 TO 2: Shade WAVE + i, 40, 46, 39: NEXT
  Shade WATER, 50, 51, 40
  Shade SEAM, 41, 38, 27
  Shade INK, 15, 10, 8
  Shade TEAL, 13, 38, 37
  Shade PALE, 40, 53, 44
  Shade REDINK, 47, 10, 9
  Shade GOLD, 54, 40, 14
  Shade SEPIA, 34, 24, 15
  Shade GHOST, 32, 46, 42
  Shade LEATHER, 26, 14, 8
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
