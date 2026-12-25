' Title: Towers of Hanoi
' Kind: Puzzles
' About: Move the tower to the last peg, one disc at a time.
' Keys: Left and Right choose a peg. Space lifts and drops. S shows how. Esc goes back.
' Touch: Tap a peg to lift its top disc, and then the peg where it goes. S shows how it's done. Buttons: S
DEFINT A-Z
CONST MOST = 8                ' The most discs. The shades below are for eight
CONST THICK = 28              ' How high a disc is
CONST GROUND = 396            ' Where the lowest disc stands
CONST HANG = 104              ' Where a lifted disc hangs
CONST LIFTSTEP = 14           ' Dots per picture. Try 4 for slow and 28 for quick

DIM SHARED shape(32 TO 126, 15), bit(8)         ' Letters for BigText
DIM SHARED discs                                ' How many discs there are
DIM SHARED peg(1 TO 8)                          ' The peg that each disc is on
DIM SHARED chosen, held, heldFrom               ' The player's peg, and the disc in the air
DIM SHARED moves, delay!, stopped
DIM SHARED picture(1300)                        ' The disc that moves
DIM SHARED tapX, tapY                           ' Where the screen was touched

SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
LoadFont
SetColours
discs = 4
delay! = .25
DO
  ChooseDiscs mode$
  IF mode$ = "esc" THEN EXIT DO
  DO
    PlayRound mode$, again
  LOOP WHILE again
LOOP
SCREEN 0
PRINT "Thanks for playing Towers of Hanoi."
END

' Red, green and blue, from 0 to 63, for each of the sixteen colours.
' Numbers 1 to 8 are the discs, from the smallest to the largest.
ColourData:
DATA 7,5,13,  63,24,28,  63,40,16,  60,54,14,  28,54,20,  14,52,42,  18,40,62,  34,28,62
DATA 58,28,56,  54,36,18,  40,24,10,  24,13,5,  3,2,6,  44,42,54,  63,54,22,  63,63,63

SUB BigText (x, y, s$, scale, c)
  ' Draws text of any scale over whatever is there. PRINT can't do either.
  FOR i = 1 TO LEN(s$)
    char = ASC(MID$(s$, i, 1))
    charX = x + (i - 1) * 8 * scale
    FOR down = 0 TO 15
      bits = shape(char, down)
      IF bits > 0 THEN
        dots = 0
        FOR across = 0 TO 8
          IF bits AND bit(across) THEN
            dots = dots + 1
          ELSEIF dots > 0 THEN
            px = charX + (across - dots) * scale
            LINE (px, y + down * scale)-STEP(dots * scale - 1, scale - 1), c, BF
            dots = 0
          END IF
        NEXT
      END IF
    NEXT
  NEXT
END SUB

SUB Center (x, y, s$, scale, c)
  ' Text with its middle at x.
  BigText x - LEN(s$) * 4 * scale, y, s$, scale, c
END SUB

SUB ChooseDiscs (mode$)
  ' The title screen. It leaves "play", "show" or "esc" in mode$.
  CLS
  Center 324, 40, "TOWERS OF HANOI", 4, 12
  Center 320, 36, "TOWERS OF HANOI", 4, 14
  Center 320, 118, "Bring the tower to the last peg. Take one disc at a time,", 1, 13
  Center 320, 138, "and never put a disc on one that is smaller.", 1, 13
  Center 320, 412, "Left and Right change the tower", 1, 13
  Center 320, 440, "Enter  play      Space  see how it is done      Esc  stop", 1, 15
  DO
    LINE (180, 162)-(460, 404), 0, BF
    LINE (316, 172)-(323, 351), 10, BF
    LINE (200, 352)-(439, 363), 9, BF
    LINE (200, 361)-(439, 363), 11, BF
    FOR i = 1 TO discs
      DrawDisc i, 320, 352 - (discs - i + 1) * 20, 20
    NEXT
    Center 320, 374, Num$(discs) + " discs:" + STR$(Fewest) + " moves at least", 1, 14
    k$ = WaitKey$
    IF k$ = "tap" THEN                        ' On the tower, beside it, or on the line at the bottom
      IF tapY >= 428 THEN
        IF tapX >= 200 AND tapX < 430 THEN k$ = "space"
        IF tapX < 200 THEN k$ = "enter"
      ELSEIF tapX < 180 THEN
        k$ = "left"
      ELSEIF tapX > 460 THEN
        k$ = "right"
      ELSE
        k$ = "enter"
      END IF
    END IF
    SELECT CASE k$
      CASE "left", "down": IF discs > 3 THEN discs = discs - 1: SOUND 400, .5
      CASE "right", "up": IF discs < MOST THEN discs = discs + 1: SOUND 600, .5
      CASE "3" TO "8": IF LEN(k$) = 1 THEN discs = VAL(k$)
      CASE "enter": mode$ = "play": EXIT SUB
      CASE "space", "s": mode$ = "show": EXIT SUB
      CASE "esc": mode$ = "esc": EXIT SUB
    END SELECT
  LOOP
END SUB

SUB DrawDisc (disc, middle, y, high)
  half = 18 + disc * 9
  LINE (middle - half + 3, y)-(middle + half - 4, y + high - 1), disc, BF
  LINE (middle - half, y + 3)-(middle + half - 1, y + high - 4), disc, BF
  LINE (middle - half + 1, y + 1)-(middle + half - 2, y + high - 2), disc, BF
  LINE (middle - half + 7, y + 4)-(middle + half - 16, y + 5), 15, BF
  LINE (middle + half - 12, y + 4)-(middle + half - 9, y + 5), 15, BF
  LINE (middle - half + 3, y + high - 2)-(middle + half - 4, y + high - 1), 12, BF
END SUB

SUB DrawPegs
  ' The table with three empty pegs.
  LINE (16, GROUND)-(623, GROUND + 15), 9, BF
  LINE (16, GROUND + 12)-(623, GROUND + 15), 11, BF
  FOR p = 1 TO 3
    LINE (PegX(p) - 4, 150)-STEP(8, GROUND - 151), 10, BF
    LINE (PegX(p) - 4, 150)-STEP(1, GROUND - 151), 9, BF
    LINE (PegX(p) + 3, 150)-STEP(1, GROUND - 151), 11, BF
  NEXT
END SUB

SUB DrawSigns
  ' The number of each peg, and an arrow over the one that is chosen.
  FOR p = 1 TO 3
    c = 13
    IF p = chosen THEN c = 14
    LINE (PegX(p) - 40, 420)-STEP(79, 23), 0, BF
    LINE (PegX(p) - 40, 420)-STEP(79, 23), c, B
    s$ = Num$(p)
    IF p = 3 THEN s$ = "3 GOAL"
    Center PegX(p), 424, s$, 1, c
    IF held = 0 THEN
      LINE (PegX(p) - 100, HANG)-STEP(199, THICK), 0, BF
      IF p = chosen THEN
        FOR i = 0 TO 11: LINE (PegX(p) - i, HANG + 24 - i)-STEP(2 * i, 0), 14: NEXT
      END IF
    END IF
  NEXT
END SUB

SUB Drop (p)
  ' Lets the disc that is held go down on peg p.
  Glide held, PegX(p), HANG, PegX(p), TopOf(p)
  peg(held) = p
  IF p <> heldFrom AND moves < 32000 THEN moves = moves + 1
  held = 0
  SOUND 180, .7
  ShowMoves
END SUB

FUNCTION Fewest
  Fewest = 2 ^ discs - 1
END FUNCTION

SUB Glide (disc, x1, y1, x2, y2)
  ' Slides a disc straight up, down or sideways.
  half = 18 + disc * 9
  GET (x1 - half, y1)-(x1 + half - 1, y1 + THICK - 1), picture
  steps = (ABS(x2 - x1) + ABS(y2 - y1)) \ LIFTSTEP + 1
  oldX = x1: oldY = y1
  FOR i = 1 TO steps
    x = x1 + (x2 - x1) / steps * i
    y = y1 + (y2 - y1) / steps * i
    PUT (x - half, y), picture, PSET
    ' Repair what the disc has left: the dark room, and the peg in it.
    IF x > oldX THEN LINE (oldX - half, y)-(x - half - 1, y + THICK - 1), 0, BF
    IF x < oldX THEN LINE (x + half, y)-(oldX + half - 1, y + THICK - 1), 0, BF
    IF y > oldY THEN Repair x, half, oldY, y - 1
    IF y < oldY THEN Repair x, half, y + THICK, oldY + THICK - 1
    oldX = x: oldY = y
    Pause .015
  NEXT
END SUB

SUB GoToPeg (p)
  ' Goes to peg p, with the disc if one is held.
  old = chosen
  chosen = p
  IF held > 0 AND old <> p THEN Glide held, PegX(old), HANG, PegX(p), HANG
  DrawSigns
  SOUND 300, .3
END SUB

SUB Lift (p)
  ' Takes the top disc of peg p, if there is one.
  FOR disc = discs TO 1 STEP -1
    IF peg(disc) = p THEN held = disc
  NEXT
  IF held = 0 THEN SOUND 90, 2: EXIT SUB
  heldFrom = p
  y = TopOf(p) + THICK
  peg(held) = 0
  SOUND 500, .5
  LINE (PegX(p) - 12, HANG)-STEP(24, THICK), 0, BF
  Glide held, PegX(p), y, PegX(p), HANG
END SUB

SUB LoadFont
  ' Reads the shapes of the letters from the screen, for BigText.
  FOR across = 0 TO 7: bit(across) = 2 ^ (7 - across): NEXT
  PALETTE 8, 0                    ' Nobody sees this: black on black
  COLOR 8
  FOR char = 32 TO 126
    LOCATE 1, 1: PRINT CHR$(char);
    FOR down = 0 TO 15
      FOR across = 0 TO 7
        IF POINT(across, down) > 0 THEN shape(char, down) = shape(char, down) + bit(across)
      NEXT
    NEXT
  NEXT
  LOCATE 1, 1: PRINT " ";
END SUB

SUB MoveTower (disc, target)
  ' The whole secret: to move a disc, first move all smaller ones out of its way.
  IF disc = 0 OR stopped THEN EXIT SUB
  from = peg(disc)
  IF from = target THEN
    MoveTower disc - 1, target
  ELSE
    MoveTower disc - 1, 6 - from - target       ' 1 + 2 + 3 = 6, so this is the third peg
    IF stopped THEN EXIT SUB
    chosen = target
    Lift from
    DrawSigns
    Glide disc, PegX(from), HANG, PegX(target), HANG
    Drop target
    WatchKeys
    MoveTower disc - 1, target
  END IF
END SUB

FUNCTION Num$ (amount)
  ' A number as text without the space in front.
  Num$ = LTRIM$(STR$(amount))
END FUNCTION

SUB Pause (s!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + s! AND TIMER >= t#
END SUB

FUNCTION PegX (p)
  PegX = p * 200 - 80
END FUNCTION

SUB PlayerMoves (k$)
  ' What the keys do while you play.
  SELECT CASE k$
    CASE "left": IF chosen > 1 THEN GoToPeg chosen - 1
    CASE "right": IF chosen < 3 THEN GoToPeg chosen + 1
    CASE "space", "enter": PressPeg
    CASE "up": IF held = 0 THEN PressPeg
    CASE "down": IF held > 0 THEN PressPeg
    CASE "1", "2", "3": GoToPeg VAL(k$): PressPeg
    CASE "tap": GoToPeg 1 - (tapX >= 220) - (tapX >= 420): PressPeg
  END SELECT
END SUB

SUB PlayRound (mode$, again)
  CLS
  BigText 27, 19, "TOWERS OF HANOI", 2, 12
  BigText 24, 16, "TOWERS OF HANOI", 2, 14
  DrawPegs
  FOR i = 1 TO MOST: peg(i) = 0: NEXT
  FOR i = discs TO 1 STEP -1
    y = TopOf(1)
    peg(i) = 1
    DrawDisc i, PegX(1), y, THICK
    SOUND 200 + 50 * (discs - i), .5
    Pause .06
  NEXT
  chosen = 1: held = 0: moves = 0: stopped = 0
  ShowMoves
  DrawSigns
  showing = (mode$ = "show")
  helped = showing
  DO
    IF showing THEN
      ShowKeys "Up  faster     Down  slower     Space  wait     Esc  stop"
      stopped = 0
      MoveTower discs, 3
      showing = 0
      IF stopped THEN EXIT DO
    ELSE
      ShowKeys "Left Right  choose     Space  lift and drop     S  show me     Esc  back"
      k$ = WaitKey$
      IF k$ = "esc" THEN stopped = -1: EXIT DO
      IF k$ = "s" THEN
        IF held > 0 THEN GoToPeg heldFrom: Drop heldFrom
        DrawSigns
        showing = -1: helped = -1
      ELSE
        PlayerMoves k$
      END IF
    END IF
  LOOP UNTIL Ready
  again = 0
  IF stopped = 0 THEN ShowResult helped, again
  mode$ = "play"
END SUB

FUNCTION PressedKey$
  ' INKEY$ with names for the keys that have no letter, and "tap" for a tap or a click.
  k$ = INKEY$
  SELECT CASE k$
    CASE CHR$(0) + "H": k$ = "up"
    CASE CHR$(0) + "P": k$ = "down"
    CASE CHR$(0) + "K": k$ = "left"
    CASE CHR$(0) + "M": k$ = "right"
    CASE CHR$(13): k$ = "enter"
    CASE CHR$(27): k$ = "esc"
    CASE " ": k$ = "space"
    CASE ELSE: k$ = LCASE$(k$)
  END SELECT
  IF k$ = "" THEN IF PEN(0) THEN k$ = "tap": tapX = PEN(1): tapY = PEN(2)
  PressedKey$ = k$
END FUNCTION

SUB PressPeg
  IF held = 0 THEN
    Lift chosen
  ELSE
    FOR disc = held - 1 TO 1 STEP -1
      IF peg(disc) = chosen THEN              ' No disc may lie on a smaller one
        SOUND 110, 3
        ShowKeys "That disc is too big for this peg. Try another one."
        Pause 1
        EXIT SUB
      END IF
    NEXT
    Drop chosen
    DrawSigns
  END IF
END SUB

FUNCTION Ready
  Ready = 0
  FOR i = 1 TO discs
    IF peg(i) <> 3 THEN EXIT FUNCTION
  NEXT
  Ready = -1
END FUNCTION

SUB Repair (x, half, y1, y2)
  LINE (x - half, y1)-(x + half - 1, y2), 0, BF
  IF y1 < 150 THEN y1 = 150
  IF y2 < y1 THEN EXIT SUB
  LINE (x - 4, y1)-(x + 4, y2), 10, BF
  LINE (x - 4, y1)-(x - 3, y2), 9, BF
  LINE (x + 3, y1)-(x + 4, y2), 11, BF
END SUB

SUB SetColours
  RESTORE ColourData
  FOR i = 0 TO 15
    READ r, g, b
    PALETTE i, 65536 * b + 256 * g + r
  NEXT
END SUB

SUB ShowKeys (s$)
  STATIC last$
  IF s$ = last$ AND POINT(16, 470) = 12 THEN EXIT SUB
  last$ = s$
  LINE (0, 456)-(639, 479), 12, BF
  Center 320, 460, s$, 1, 15
END SUB

SUB ShowMoves
  LINE (536, 12)-(620, 43), 0, BF
  s$ = Num$(moves)
  BigText 616 - LEN(s$) * 16, 12, s$, 2, 15
  IF moves = 0 THEN
    s$ = Num$(Fewest) + " is the fewest"
    BigText 616 - LEN(s$) * 8, 46, s$, 1, 13
    BigText 496, 24, "Moves", 1, 13
  END IF
END SUB

SUB ShowResult (helped, again)
  PLAY "MB T180 L16 O3 G > C E G E G > L6 C"
  LINE (120, 176)-(519, 316), 12, BF
  LINE (122, 178)-(517, 314), 14, B
  IF helped THEN
    Center 320, 194, "THAT IS HOW", 3, 14
    s$ = "Now try it yourself."
  ELSEIF moves = Fewest THEN
    Center 320, 194, "PERFECT!", 3, 14
    s$ = Num$(moves) + " moves. Nobody can do it in fewer."
  ELSE
    Center 320, 194, "WELL DONE!", 3, 14
    s$ = "You used " + Num$(moves) + " moves, and " + Num$(Fewest) + " are enough."
  END IF
  Center 320, 254, s$, 1, 15
  Center 320, 284, "Enter plays again, Esc goes back", 1, 13
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0   ' Forget the keys and taps that came too early
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "enter" OR k$ = "esc" OR k$ = "tap"
  again = (k$ <> "esc")
END SUB

FUNCTION TopOf (p)
  ' Where the next disc on peg p would lie.
  y = GROUND - THICK
  FOR i = 1 TO discs
    IF peg(i) = p THEN y = y - THICK
  NEXT
  TopOf = y
END FUNCTION

FUNCTION WaitKey$
  DO: k$ = PressedKey$: LOOP WHILE k$ = ""
  WaitKey$ = k$
END FUNCTION

SUB WatchKeys
  ' Between two moves of the solution.
  t# = TIMER
  DO
    k$ = PressedKey$
    SELECT CASE k$
      CASE "up", "right": delay! = delay! / 2
      CASE "down", "left": delay! = delay! * 2 + .02: IF delay! > 2 THEN delay! = 2
      CASE "esc": stopped = -1
      CASE "space", "tap": k$ = WaitKey$: IF k$ = "esc" THEN stopped = -1
    END SELECT
  LOOP WHILE TIMER < t# + delay! AND TIMER >= t# AND stopped = 0
END SUB
