' Title: Hedges
' Kind: Arcade
' About: Two gardeners plant hedges and fence each other in. Mind the goat.
' Keys: Arrows steer Rose. With two players, W A S D steer Basil. Esc goes back.
' Touch: You walk on by yourself. Tap above, below, left or right of you to turn that way.
DEFINT A-Z

' Things to try: change these numbers, or the seasons in the DATA lines below.
CONST WINS = 3            ' Rounds that win the match
CONST PACE = 4            ' Pictures for a step from square to square. 3 is fast, 6 is slow
CONST GOATMEAL = 3        ' Steps that the goat needs for a piece of hedge. 1 is a hungry goat
CONST SHEARSTIME = 45     ' Steps between two pairs of shears. 10 gives you plenty
CONST SENSE = 70          ' How many free squares the computer looks for: try 10 or 200
CONST FRAME = .034        ' Seconds for each picture

CONST COLS = 32, ROWS = 22, CELLW = 20, CELLH = 14, TOPY = 18
CONST MAXSTEPS = 1500

' What is on a square of the garden
CONST LAWN = 0, ROSEBED = 1, DAISYBED = 2, FIXED = 3                 ' ... planted by Rose or by Basil, or always there
CONST SEEDLING = 1, BUSH = 2, HEDGE = 3                              ' How far it has grown. Only a hedge stops you

' Pictures. Each looks to the right, and the one after it to the left. Basil's are 10 further than Rose's.
CONST FRONTP = 0, BACKP = 2, SIDEP = 4, STRIDEP = 6
CONST GOATP = 20, CHEWP = 22, SHEARSP = 24, SEEDP = 26, BUSHP = 28, HEDGEP = 30, FLOWERP = 34

TYPE GardenerType
  col AS INTEGER
  row AS INTEGER
  way AS INTEGER          ' 0 up, 1 right, 2 down, 3 left
  turn1 AS INTEGER        ' The next turn that was asked for, or -1
  turn2 AS INTEGER        ' ... and the one after that
  score AS INTEGER
  shears AS INTEGER
  stuck AS INTEGER
END TYPE

DIM SHARED who(1 TO 2) AS GardenerType, called$(2)
DIM SHARED dx(3), dy(3)
DIM SHARED owner(COLS + 1, ROWS + 1), grown(COLS + 1, ROWS + 1)      ' The garden, with a fence of FIXED around it
DIM SHARED plantC(MAXSTEPS, 2), plantR(MAXSTEPS, 2), stepNo          ' What was planted in each step
DIM SHARED mark&(COLS + 1, ROWS + 1), stamp&, listC(SENSE + 4), listR(SENSE + 4)     ' For the computer's look around
DIM SHARED goatC, goatR, goatWay, goatLeft, chewing, goatFromC, goatFromR
DIM SHARED shearsC, shearsR
DIM SHARED season$, growTime, witherTime, players, demo, choice, quit
DIM SHARED art(180, 37), mask(180, 37), wide(37), high(37)
DIM SHARED behind(180, 6), slotX(6), slotY(6), slots                 ' What is behind the pictures that move

FOR i = 0 TO 3: READ dx(i), dy(i): NEXT
DATA 0,-1, 1,0, 0,1, -1,0

RANDOMIZE TIMER
SCREEN 9, , 1, 0          ' Draw on page 1, and copy it to page 0 when the picture is ready
PEN ON
PALETTE 5, 56: PALETTE 6, 20: PALETTE 7, 7: PALETTE 8, 0: PALETTE 9, 25: PALETTE 11, 59: PALETTE 12, 36: PALETTE 13, 46: PALETTE 14, 54
ReadPictures
choice = 1

DO
  Menu
  IF players = 0 THEN EXIT DO
  DO: PlayMatch: LOOP UNTIL quit
LOOP
SCREEN 0: WIDTH 80, 25: CLS
PRINT "The gardeners go in for tea, and the goat stays. Bye."
END

' The seasons: the name, the steps that a seedling needs to become a hedge, the steps after which a hedge withers (0 is
' never), and four colours from 0 to 63: the stripes of the lawn, and the dark and the light of the leaves.
' Then what stands in the garden: column, row, width, height, and 1 for a pond, 2 for paving with a bench. -1 ends it.
Seasons:
DATA "Spring", 7, 0, 34, 42, 16, 2, -1,0,0,0,0
DATA "Summer: all grows faster", 4, 0, 6, 34, 16, 2, 13,9,8,6,1, -1,0,0,0,0
DATA "Autumn: old hedges wither", 7, 55, 6, 14, 20, 38, 8,5,3,3,2, 23,5,3,3,2, 8,16,3,3,2, 23,16,3,3,2, -1,0,0,0,0
DATA "Winter: all grows slowly", 12, 0, 63, 31, 24, 16, 6,11,7,2,1, 21,11,7,2,1, 15,4,4,3,2, 15,17,4,3,2, -1,0,0,0,0
DATA "Spring again", 7, 0, 34, 42, 16, 2, 8,3,2,7,2, 8,14,2,7,2, 24,3,2,7,2, 24,14,2,7,2, 14,10,6,4,1, -1,0,0,0,0

' The pictures: the number, the width, the height, and the rows. A digit or letter is a colour from 0 to F, C is the
' gardener's own colour, and a dot is a hole.
Pictures:
DATA 0, 10, 14
DATA "...EEEE...", "..EEEEEE..", "EEEEEEEEEE", "..DDDDDD..", "..D8DD8D..", "..DDDDDD..", "...DDDD...", "..CCCCCC..", ".DCCCCCCD."
DATA ".DCCCCCCD.", "..999999..", "..99..99..", "..99..66..", "..66......"
DATA 2, 10, 14
DATA "...EEEE...", "..EEEEEE..", "EEEEEEEEEE", "..666666..", "..666666..", "..666666..", "...6666...", "..CCCCCC..", ".DCCCCCCD."
DATA ".DCCCCCCD.", "..999999..", "..99..99..", "..99..66..", "..66......"
DATA 4, 10, 14
DATA "..EEEE....", ".EEEEEE...", "EEEEEEEEE.", ".66DDDD...", ".66DD8D...", ".6DDDDDD..", "..DDDD....", "..CCCC....", "..CCCCC..."
DATA "..CCCDDD..", "..9999....", "..9999....", ".99..99...", ".66...66.."
DATA 6, 10, 14
DATA "..EEEE....", ".EEEEEE...", "EEEEEEEEE.", ".66DDDD...", ".66DD8D...", ".6DDDDDD..", "..DDDD....", "..CCCC....", "..CCCC...."
DATA "..CCDD....", "..9999....", "..9999....", "..9999....", "..6666...."
DATA 20, 15, 11
DATA "..........8.8..", "..........88...", "F........FFFFF.", "FFFFFFFFFFF8FFF", ".FFFFFFFFFFFFF7", ".FFFFFFFFFFF7..", ".FFFFFFFFFF.7.."
DATA ".F7FFFFF7FF....", ".F7.....F7.....", ".F7.....F7.....", ".88.....88....."
DATA 22, 15, 11
DATA "...............", "...............", "F..........8.8.", "FFFFFFFFFF.88..", ".FFFFFFFFFFFFF.", ".FFFFFFFFFFF8FF", ".FFFFFFFFFFFFF7"
DATA ".F7FFFFF7FFF7..", ".F7.....F7..7..", ".F7.....F7.....", ".88.....88....."
DATA 24, 10, 7
DATA "77......77", ".77....77.", "..77..77..", "...7777...", "..CC..CC..", ".C..CC..C.", ".CC....CC."
DATA 26, 10, 7
DATA "..........", "..........", "..A....A..", ".A2A..A2A.", "..2....2..", "..2....2..", ".........."
DATA 28, 10, 7
DATA "..........", "...AAAA...", "..A2AA2A..", ".AA2222AA.", ".22A22A22.", "..222222..", "...2222..."
DATA 30, 10, 7
DATA ".AAAAAAAA.", "AA2AA2AA2A", "2CCA22AA22", "2CC222A2A2", "22A22CC222", "2A222CC2A2", "8222222228"
DATA 34, 7, 7
DATA "..CCC..", ".CCECC.", ".CEEEC.", ".CCECC.", "..CCC..", "...2...", "..22..."
DATA -1, 0, 0

' Writes text in big letters: prints it small first, reads the dots there and draws each as a block.
SUB BigText (text$, y0, size, c, shade)
  w = LEN(text$) * 8
  DIM dot(w, 13)
  COLOR 15: LOCATE 11, 31: PRINT text$;
  FOR j = 0 TO 13: FOR i = 0 TO w - 1: dot(i, j) = POINT(240 + i, 140 + j): NEXT i, j
  LINE (240, 140)-STEP(w, 13), 0, BF
  FOR layer = 1 TO 0 STEP -1
    x0 = 320 - LEN(text$) * 4 * size + layer * 4
    ink = c: IF layer = 1 THEN ink = shade
    FOR j = 0 TO 13: FOR i = 0 TO w - 1
      IF dot(i, j) > 0 THEN LINE (x0 + i * size, y0 + j * size + layer * 3)-STEP(size - 1, size - 1), ink, BF
    NEXT i, j
  NEXT
END SUB

SUB Center (row, text$, c)
  COLOR c
  LOCATE row, 41 - LEN(text$) \ 2: PRINT text$;
END SUB

' The computer's choice: it wants room above all, then a free way ahead, and it likes to come closer.
FUNCTION ChooseWay (me)
  foe = 3 - me
  best& = -1
  ChooseWay = who(me).way
  gap = ABS(who(me).col - who(foe).col) + ABS(who(me).row - who(foe).row)
  FOR turn = -1 TO 1
    w = (who(me).way + turn + 4) MOD 4
    c = who(me).col + dx(w): r = who(me).row + dy(w)
    IF NOT Shut(c, r) THEN
      worth& = Room(c, r) * 100&
      IF owner(c, r) <> LAWN THEN worth& = worth& \ 2       ' Seedlings: it can walk there, but it has to hurry.
      ahead = 0
      DO WHILE owner(c + dx(w) * ahead, r + dy(w) * ahead) = LAWN AND ahead < 9
        ahead = ahead + 1
      LOOP
      worth& = worth& + ahead * 7 + INT(RND * 20)
      IF turn = 0 THEN worth& = worth& + 30
      IF ABS(c - who(foe).col) + ABS(r - who(foe).row) < gap THEN worth& = worth& + 14
      IF ABS(c - shearsC) + ABS(r - shearsR) < ABS(who(me).col - shearsC) + ABS(who(me).row - shearsR) THEN worth& = worth& + 12
      IF worth& > best& THEN best& = worth&: ChooseWay = w
    END IF
  NEXT
END FUNCTION

SUB Delay (seconds!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + seconds!
END SUB

' One square of the garden: the lawn, and what grows on it
SUB DrawCell (c, r)
  x = (c - 1) * CELLW: y = TOPY + (r - 1) * CELLH
  shade = 1: IF (c \ 2) MOD 2 THEN shade = 3
  LINE (x, y)-STEP(CELLW - 1, CELLH - 1), shade, BF
  IF (c * 7 + r * 5) MOD 11 = 0 THEN LINE (x + 6, y + 4)-STEP(1, 4), 4 - shade: LINE (x + 9, y + 3)-STEP(0, 5), 4 - shade
  IF owner(c, r) = ROSEBED OR owner(c, r) = DAISYBED THEN
    SELECT CASE grown(c, r)
      CASE SEEDLING: Stamp SEEDP + (c AND 1), x, y
      CASE BUSH: Stamp BUSHP + (r AND 1), x, y
      CASE HEDGE: Stamp HEDGEP + (owner(c, r) - 1) * 2 + ((c + r) AND 1), x, y
    END SELECT
  END IF
  IF c = shearsC AND r = shearsR THEN Stamp SHEARSP, x, y
END SUB

' The garden of a season
SUB DrawGarden (round)
  CLS
  RESTORE Seasons
  ERASE owner
  this = (round - 1) MOD 5 + 1
  FOR i = 1 TO this
    READ season$, growTime, witherTime, c1, c2, c3, c4
    DO
      READ c, r, w, h, what
      IF c < 0 THEN EXIT DO
      IF i = this THEN
        FOR a = c TO c + w - 1: FOR b = r TO r + h - 1: owner(a, b) = FIXED * 10 + what: NEXT b, a
      END IF
    LOOP
  NEXT
  shearsC = -9: slots = 0: stepNo = 0
  FOR r = 0 TO ROWS + 1: FOR c = 0 TO COLS + 1
    grown(c, r) = 0
    IF c = 0 OR r = 0 OR c > COLS OR r > ROWS THEN
      owner(c, r) = FIXED
    ELSE
      DrawCell c, r
    END IF
  NEXT c, r
  FOR r = 1 TO ROWS: FOR c = 1 TO COLS
    IF owner(c, r) > FIXED THEN DrawThing c, r, owner(c, r) - FIXED * 10
  NEXT c, r
  LINE (0, 14)-(639, 17), 6, BF: LINE (0, 326)-(639, 330), 6, BF     ' The fence
  ' The colors of the season come last, as the old picture is still there
  PALETTE 1, c1: PALETTE 3, c2: PALETTE 2, c3: PALETTE 10, c4
END SUB

SUB DrawStatus
  LINE (0, 0)-(639, 13), 0, BF
  FOR p = 1 TO 2
    c = 12: IF p = 2 THEN c = 15
    COLOR c
    IF p = 1 THEN LOCATE 1, 2 ELSE LOCATE 1, 80 - LEN(called$(2))
    PRINT called$(p);
    FOR i = 1 TO WINS
      IF p = 1 THEN x = 40 + i * 18 ELSE x = 580 - i * 18
      IF i <= who(p).score THEN Stamp FLOWERP + p - 1, x, 0 ELSE LINE (x + 5, 6)-STEP(3, 2), 5, BF
    NEXT
    IF who(p).shears THEN IF p = 1 THEN Stamp SHEARSP, 122, 0 ELSE Stamp SHEARSP, 494, 0
  NEXT
  Center 1, season$, 14
END SUB

' Ponds and paving, square by square: an edge only where the next square is something else
SUB DrawThing (c, r, what)
  x = (c - 1) * CELLW: y = TOPY + (r - 1) * CELLH
  inside = 9: IF what = 2 THEN inside = 7
  LINE (x, y)-STEP(CELLW - 1, CELLH - 1), inside, BF
  same = FIXED * 10 + what
  IF what = 1 THEN
    LINE (x + (c * 5) MOD 9, y + (r * 3) MOD 9 + 2)-STEP(7, 0), 11
    IF (c + r * 2) MOD 7 = 0 THEN LINE (x + 6, y + 6)-STEP(8, 4), 2, BF: LINE (x + 9, y + 5)-STEP(2, 2), 13, BF
  ELSE
    LINE (x, y)-STEP(CELLW - 1, CELLH - 1), 5, B
    IF (c * 3 + r) MOD 4 = 0 THEN LINE (x + 4, y + 3)-STEP(11, 7), 6, BF: LINE (x + 5, y + 4)-STEP(9, 3), 12, BF
  END IF
  IF owner(c, r - 1) <> same THEN LINE (x, y)-STEP(CELLW - 1, 2), 15, BF
  IF owner(c, r + 1) <> same THEN LINE (x, y + CELLH - 3)-STEP(CELLW - 1, 2), 5, BF
  IF owner(c - 1, r) <> same THEN LINE (x, y)-STEP(2, CELLH - 1), 15, BF
  IF owner(c + 1, r) <> same THEN LINE (x + CELLW - 3, y)-STEP(2, CELLH - 1), 5, BF
END SUB

' Takes the waiting keys. A quick second turn is kept for the next step, so that U-turns are easy.
SUB GetKeys
  IF PEN(0) THEN
    IF demo THEN                                  ' On one of the two lines a tap chooses, and anywhere it starts.
      IF PEN(2) > 187 AND PEN(2) < 252 THEN choice = 1 - (PEN(2) > 223)
      ShowChoice
      players = choice: quit = -1: EXIT SUB
    END IF
    TurnTo PEN(1), PEN(2)
  END IF
  DO
    k$ = UCASE$(INKEY$)
    IF k$ = "" THEN EXIT SUB
    IF demo THEN
      SELECT CASE k$
        CASE CHR$(0) + "H", "1": choice = 1
        CASE CHR$(0) + "P", "2": choice = 2
        CASE CHR$(27): players = 0: quit = -1
        CASE CHR$(13), " ": players = choice: quit = -1
      END SELECT
      IF k$ = "1" OR k$ = "2" THEN players = choice: quit = -1
      ShowChoice
      IF quit THEN EXIT SUB
    ELSE
      IF k$ = CHR$(27) THEN quit = -1: EXIT SUB
      p = 1
      w = WayOfKey(k$)
      IF w < 0 AND LEN(k$) = 1 THEN w = INSTR("WDSA", k$) - 1: IF players = 2 THEN p = 2
      IF w >= 0 THEN
        IF who(p).turn1 < 0 THEN who(p).turn1 = w ELSE who(p).turn2 = w
      END IF
    END IF
  LOOP
END SUB

' Keeps what is behind a picture and draws it. HideAll puts it back.
SUB Show (n, x, y)
  px = x: py = y
  IF px < 0 THEN px = 0
  IF px > 640 - wide(n) THEN px = 640 - wide(n)
  IF py > 350 - high(n) THEN py = 350 - high(n)
  slots = slots + 1
  slotX(slots) = px: slotY(slots) = py
  GET (px, py)-STEP(wide(n) - 1, high(n) - 1), behind(0, slots)
  Stamp n, px, py
END SUB

SUB HideAll
  FOR i = slots TO 1 STEP -1
    PUT (slotX(i), slotY(i)), behind(0, i), PSET
  NEXT
  slots = 0
END SUB

' The first screen: two gardeners at work around the title. They play like the computer does.
SUB Menu
  demo = -1: quit = 0: round = 1
  called$(1) = "Rose": called$(2) = "Basil"
  who(1).score = 0: who(2).score = 0
  DO
    DrawGarden round
    FOR c = 7 TO 26: FOR r = 5 TO 18: owner(c, r) = FIXED: NEXT r, c
    LINE (120, 74)-(519, 269), 0, BF
    LINE (123, 76)-(516, 267), 10, B
    BigText "HEDGES", 86, 5, 10, 2
    Center 12, "A hedge grows behind you wherever you walk.", 15
    Center 13, "Fence the other one in! Seedlings don't", 15
    Center 14, "stop you, hedges do. Shears cut one hedge.", 15
    ShowChoice
    Center 19, "Up and Down choose, Enter starts, Esc stops", 7
    winner = PlayRound
    IF quit = 0 THEN Delay 1
    round = round MOD 5 + 1
  LOOP UNTIL quit
  demo = 0
END SUB

SUB Message (line1$, line2$, c)
  LINE (150, 140)-(490, 210), 0, BF
  LINE (150, 140)-(490, 210), c, B
  LINE (153, 142)-(487, 208), c, B
  Center 12, line1$, 15
  Center 14, line2$, 7
  PCOPY 1, 0
END SUB

' The goat eats what stands next to it. Otherwise it strolls about.
SUB MoveGoat
  goatFromC = goatC: goatFromR = goatR
  c = goatC + dx(goatWay): r = goatR + dy(goatWay)
  IF chewing > 0 THEN
    chewing = chewing - 1
    IF chewing = 0 AND owner(c, r) <> FIXED THEN owner(c, r) = LAWN: grown(c, r) = 0: DrawCell c, r
    EXIT SUB
  END IF
  first = INT(RND * 4)
  FOR i = 0 TO 3
    w = (first + i) MOD 4
    c = goatC + dx(w): r = goatR + dy(w)
    IF grown(c, r) = HEDGE THEN
      goatWay = w: chewing = GOATMEAL
      IF dx(w) <> 0 THEN goatLeft = (dx(w) < 0)
      EXIT SUB
    END IF
  NEXT
  IF stepNo MOD 2 THEN EXIT SUB
  IF RND < .25 THEN goatWay = INT(RND * 4)
  c = goatC + dx(goatWay): r = goatR + dy(goatWay)
  IF owner(c, r) >= FIXED THEN
    goatWay = INT(RND * 4)
  ELSE
    goatC = c: goatR = r
    IF dx(goatWay) <> 0 THEN goatLeft = (dx(goatWay) < 0)
  END IF
END SUB

SUB PlayMatch
  called$(1) = "You": called$(2) = "Basil"
  IF players = 2 THEN called$(1) = "Rose"
  who(1).score = 0: who(2).score = 0
  quit = 0
  round = 1
  DO
    DrawGarden round
    winner = PlayRound
    IF quit THEN EXIT SUB
    IF winner > 0 THEN who(winner).score = who(winner).score + 1
    DrawStatus
    over = 0
    IF winner > 0 THEN over = (who(winner).score = WINS)
    IF NOT over THEN
      IF winner = 0 THEN
        Message "Both are stuck!", "Nobody gets the round. Enter goes on", 7
      ELSEIF winner = 1 AND players = 1 THEN
        Message "Basil is stuck. A rose for you!", "Enter goes on", 12
        PLAY "MB T180 L16 O3 C E G > C"
      ELSEIF winner = 1 THEN
        Message "Basil is stuck. A rose for Rose!", "Enter goes on", 12
        PLAY "MB T180 L16 O3 C E G > C"
      ELSE
        t$ = "You are": IF players = 2 THEN t$ = "Rose is"
        Message t$ + " stuck. A daisy for Basil!", "Enter goes on", 15
        PLAY "MB T180 L16 O3 G E C"
      END IF
      WaitEnter 4
    END IF
    round = round + 1
  LOOP UNTIL over OR quit
  IF quit THEN EXIT SUB

  c = 12: IF winner = 2 THEN c = 15
  LINE (90, 98)-(550, 250), 0, BF
  LINE (90, 98)-(550, 250), c, B
  LINE (93, 100)-(547, 248), 10, B
  t$ = UCASE$(called$(winner)) + " WINS"
  IF players = 1 AND winner = 1 THEN t$ = "YOU WIN"
  BigText t$, 110, 5, c, 2
  Center 14, "The match ends" + STR$(who(winner).score) + " to" + STR$(who(3 - winner).score) + ".", 15
  IF players = 1 AND winner = 2 THEN t$ = "Basil waters his daisies and hums." ELSE t$ = "The finest garden of the village!"
  Center 15, t$, 15
  Center 17, "Enter plays again, Esc goes to the menu", 7
  PCOPY 1, 0
  IF players = 1 AND winner = 2 THEN PLAY "MB T140 L8 O3 E D C < G" ELSE PLAY "MB T200 L16 O3 C E G > C P16 < G > L4 C"
  WaitEnter 0
END SUB

' One round. Gives the winner, or 0 when both are stuck in the same step.
FUNCTION PlayRound
  FOR p = 1 TO 2
    who(p).turn1 = -1: who(p).turn2 = -1: who(p).shears = 0: who(p).stuck = 0
    who(p).col = 4 + (p - 1) * 25: who(p).row = 12
  NEXT
  who(1).way = 1: who(2).way = 3
  goatC = 16: goatR = 3: goatWay = 1: chewing = 0
  goatFromC = goatC: goatFromR = goatR
  DrawStatus
  IF NOT demo THEN
    Center 25, "Seedlings don't stop you, hedges do. The goat eats holes into them.", 7
    FOR n = 3 TO 1 STEP -1
      HideAll
      ShowAll 0
      LOCATE 9, 40: COLOR 14: PRINT LTRIM$(STR$(n));
      PCOPY 1, 0
      SOUND 300 + (3 - n) * 100, 1
      Delay .5
      GetKeys
      IF quit THEN EXIT FUNCTION
    NEXT
    HideAll
    FOR r = 7 TO 9                                ' The garden again, where the number was
      DrawCell 16, r
      IF owner(16, r) > FIXED THEN DrawThing 16, r, owner(16, r) - FIXED * 10
    NEXT
  END IF

  DO
    GetKeys
    IF quit THEN EXIT FUNCTION
    IF demo THEN who(1).turn1 = ChooseWay(1)
    IF demo OR players = 1 THEN who(2).turn1 = ChooseWay(2)
    HideAll
    stepNo = stepNo + 1
    FOR p = 1 TO 2
      ' Straight back isn't a turn.
      w = who(p).turn1
      IF w >= 0 AND (w + who(p).way) MOD 2 = 1 THEN
        who(p).way = w
        IF NOT demo THEN IF p = 1 OR players = 2 THEN SOUND 250 + p * 80, .3
      END IF
      who(p).turn1 = who(p).turn2: who(p).turn2 = -1
    NEXT
    Walk
    Grow
    MoveGoat
    IF stepNo MOD SHEARSTIME = 20 MOD SHEARSTIME THEN PlaceShears
    IF who(1).stuck = 0 AND who(2).stuck = 0 THEN
      FOR f = 1 TO PACE
        t# = TIMER
        HideAll
        ShowAll f
        PCOPY 1, 0
        DO: LOOP WHILE TIMER < t# + FRAME
      NEXT
    END IF
  LOOP UNTIL who(1).stuck OR who(2).stuck

  FOR n = 1 TO 6                                  ' The one who is stuck looks around for a way out.
    HideAll
    FOR p = 1 TO 2
      IF who(p).stuck THEN pic = SIDEP + (n AND 1) ELSE pic = FRONTP + (n AND 1)
      Show pic + (p - 1) * 10, (who(p).col - 1) * CELLW, TOPY + who(p).row * CELLH - 28 + 3 * ((n AND 1) = 1 AND who(p).stuck = 0)
    NEXT
    Show GOATP - goatLeft, (goatC - 1) * CELLW - 5, TOPY + goatR * CELLH - 22
    PCOPY 1, 0
    IF NOT demo THEN SOUND 130 - n * 10, 1
    Delay .14
  NEXT
  HideAll
  IF who(1).stuck AND who(2).stuck THEN PlayRound = 0 ELSE IF who(1).stuck THEN PlayRound = 2 ELSE PlayRound = 1
END FUNCTION

' A step for both gardeners. Each leaves a seedling behind. Who can't go on is stuck.
SUB Walk
  FOR p = 1 TO 2
    c = who(p).col + dx(who(p).way): r = who(p).row + dy(who(p).way)
    IF grown(c, r) = HEDGE AND who(p).shears THEN
      who(p).shears = 0: owner(c, r) = LAWN: grown(c, r) = 0
      DrawCell c, r: DrawStatus
      SOUND 1500, .5: SOUND 1900, .5
    END IF
    IF Shut(c, r) THEN who(p).stuck = -1
  NEXT
  ' Nose to nose: both are stuck.
  c1 = who(1).col + dx(who(1).way): r1 = who(1).row + dy(who(1).way)
  c2 = who(2).col + dx(who(2).way): r2 = who(2).row + dy(who(2).way)
  IF c1 = c2 AND r1 = r2 THEN who(1).stuck = -1: who(2).stuck = -1
  IF c1 = who(2).col AND r1 = who(2).row AND c2 = who(1).col AND r2 = who(1).row THEN who(1).stuck = -1: who(2).stuck = -1
  IF who(1).stuck OR who(2).stuck THEN EXIT SUB
  FOR p = 1 TO 2
    c = who(p).col: r = who(p).row
    owner(c, r) = p: grown(c, r) = SEEDLING
    plantC(stepNo MOD MAXSTEPS, p) = c: plantR(stepNo MOD MAXSTEPS, p) = r
    DrawCell c, r
    c = c + dx(who(p).way): r = r + dy(who(p).way)
    who(p).col = c: who(p).row = r
    IF owner(c, r) <> LAWN THEN owner(c, r) = LAWN: grown(c, r) = 0: DrawCell c, r      ' Seedlings are trodden down.
    IF c = shearsC AND r = shearsR THEN
      who(p).shears = -1: shearsC = -9
      DrawCell c, r: DrawStatus
      IF NOT demo THEN PLAY "MB T255 L64 O4 C E G"
    END IF
  NEXT
END SUB

' What was planted some steps ago is a bush by now, or a hedge, or it withers.
SUB Grow
  Ripen stepNo - growTime \ 2, SEEDLING, BUSH
  Ripen stepNo - growTime, BUSH, HEDGE
  IF witherTime > 0 THEN Ripen stepNo - witherTime, HEDGE, LAWN
END SUB

SUB Ripen (n, before, after)
  IF n < 1 THEN EXIT SUB
  FOR p = 1 TO 2
    c = plantC(n MOD MAXSTEPS, p): r = plantR(n MOD MAXSTEPS, p)
    IF owner(c, r) = p AND grown(c, r) = before THEN
      IF NOT ((c = who(1).col AND r = who(1).row) OR (c = who(2).col AND r = who(2).row)) THEN
        grown(c, r) = after
        IF after = LAWN THEN owner(c, r) = LAWN
        DrawCell c, r
      END IF
    END IF
  NEXT
END SUB

' New shears lie on the lawn, as far as there is room.
SUB PlaceShears
  IF shearsC > 0 THEN EXIT SUB
  FOR i = 1 TO 40
    c = INT(RND * COLS) + 1: r = INT(RND * ROWS) + 1
    IF owner(c, r) = LAWN THEN shearsC = c: shearsR = r: DrawCell c, r: EXIT SUB
  NEXT
END SUB

' Makes the pictures out of the DATA lines. Every dot gets 2 by 2 pixels. The mask cuts a hole, and the art fills it.
SUB ReadPictures
  DIM row$(16)
  FOR person = 0 TO 1                             ' Rose first, in red, and then Basil, in white
    RESTORE Pictures
    READ n, w, h
    DO WHILE n >= 0
      FOR j = 0 TO h - 1: READ row$(j): NEXT
      own = 12 + person * 3
      p = n + person * 10
      IF n = HEDGEP THEN p = n + person * 2
      IF n = FLOWERP THEN p = n + person
      IF n >= GOATP AND n < HEDGEP THEN p = n: own = 12
      FOR mirror = 0 TO 1
        IF n <> FLOWERP OR mirror = 0 THEN
          q = p + mirror
          wide(q) = w * 2: high(q) = h * 2
          FOR layer = 0 TO 1
            LINE (0, 0)-(60, 40), 15 * (1 - layer), BF
            FOR j = 0 TO h - 1: FOR i = 0 TO w - 1
              d$ = MID$(row$(j), i + 1, 1)
              IF d$ <> "." THEN
                IF mirror THEN px = w - 1 - i ELSE px = i
                c = VAL("&H" + d$): IF d$ = "C" THEN c = own
                LINE (px * 2, j * 2)-STEP(1, 1), c * layer, BF
              END IF
            NEXT i, j
            IF layer = 0 THEN
              GET (0, 0)-(w * 2 - 1, h * 2 - 1), mask(0, q)
            ELSE
              GET (0, 0)-(w * 2 - 1, h * 2 - 1), art(0, q)
            END IF
          NEXT
        END IF
      NEXT
      READ n, w, h
    LOOP
  NEXT
END SUB

' Counts the free squares that can be reached from here, but stops at SENSE.
FUNCTION Room (c, r)
  stamp& = stamp& + 1
  listC(1) = c: listR(1) = r
  mark&(c, r) = stamp&
  found = 1: at = 1
  DO WHILE at <= found AND found < SENSE
    FOR w = 0 TO 3
      c2 = listC(at) + dx(w): r2 = listR(at) + dy(w)
      IF owner(c2, r2) = LAWN THEN
        IF mark&(c2, r2) <> stamp& THEN
          mark&(c2, r2) = stamp&
          found = found + 1
          listC(found) = c2: listR(found) = r2
        END IF
      END IF
    NEXT
    at = at + 1
  LOOP
  Room = found
END FUNCTION

' Both gardeners and the goat, on their way from the last square to the next one: f counts the pictures of the step.
SUB ShowAll (f)
  x = ((goatC - 1) * CELLW * f + (goatFromC - 1) * CELLW * (PACE - f)) \ PACE
  y = (goatR * CELLH * f + goatFromR * CELLH * (PACE - f)) \ PACE
  Show GoatPicture, x - 5, TOPY + y - 22
  first = 1: IF who(1).row > who(2).row THEN first = 2
  FOR i = 0 TO 1
    p = first: IF i = 1 THEN p = 3 - first
    back = 0: IF f > 0 THEN back = PACE - f
    x = (who(p).col - 1) * CELLW - dx(who(p).way) * CELLW * back \ PACE
    y = TOPY + who(p).row * CELLH - 28 - dy(who(p).way) * CELLH * back \ PACE
    beat = (stepNo + f \ 3) AND 1
    SELECT CASE who(p).way
      CASE 0: n = BACKP + beat
      CASE 1: n = SIDEP + beat * 2
      CASE 2: n = FRONTP + beat
      CASE 3: n = SIDEP + beat * 2 + 1
    END SELECT
    Show n + (p - 1) * 10, x, y
  NEXT
END SUB

FUNCTION GoatPicture
  n = GOATP: IF chewing > 0 AND (chewing AND 1) = 1 THEN n = CHEWP
  GoatPicture = n - goatLeft
END FUNCTION

SUB ShowChoice
  FOR i = 1 TO 2
    IF i = choice THEN c = 14: t$ = CHR$(16) + " " ELSE c = 7: t$ = "  "
    IF i = 1 THEN t$ = t$ + "One player against Basil " ELSE t$ = t$ + "Two players, one keyboard"
    COLOR c: LOCATE 15 + i, 27: PRINT t$;
  NEXT
END SUB

' True when nobody can walk there: a hedge, a pond, paving, or the fence
FUNCTION Shut (c, r)
  Shut = (owner(c, r) >= FIXED OR grown(c, r) = HEDGE)
END FUNCTION

SUB Stamp (n, x, y)
  PUT (x, y), mask(0, n), AND
  PUT (x, y), art(0, n), OR
END SUB

' A tap on one side of a gardener's way is a turn to that side. With two players it belongs to the nearest gardener.
SUB TurnTo (px, py)
  near = 9999
  FOR i = 1 TO players
    x = (who(i).col - 1) * CELLW + CELLW \ 2: y = TOPY + who(i).row * CELLH - 10
    IF ABS(px - x) + ABS(py - y) < near THEN near = ABS(px - x) + ABS(py - y): p = i: overX = px - x: overY = py - y
  NEXT
  w = who(p).way
  IF who(p).turn1 >= 0 THEN w = who(p).turn1
  IF w MOD 2 = 1 THEN
    w = 1 + SGN(overY): IF ABS(overY) < 8 THEN EXIT SUB
  ELSE
    w = 2 - SGN(overX): IF ABS(overX) < 8 THEN EXIT SUB
  END IF
  IF who(p).turn1 < 0 THEN who(p).turn1 = w ELSE who(p).turn2 = w
END SUB

' Waits for Enter or Space, or for some seconds if they aren't 0. Esc sets quit.
SUB WaitEnter (seconds)
  t# = TIMER
  DO                                              ' Keys that are still pressed from the game don't count at first.
    IF INKEY$ = CHR$(27) THEN quit = -1: EXIT SUB
    k = PEN(0)                                    ' The same goes for taps.
  LOOP WHILE TIMER < t# + .4
  DO
    k$ = INKEY$
    IF k$ = CHR$(27) THEN quit = -1
    IF seconds > 0 AND TIMER > t# + seconds THEN EXIT DO
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR quit OR PEN(0)
END SUB

FUNCTION WayOfKey (k$)
  WayOfKey = -1
  IF LEN(k$) = 2 THEN
    SELECT CASE ASC(RIGHT$(k$, 1))
      CASE 72: WayOfKey = 0
      CASE 77: WayOfKey = 1
      CASE 80: WayOfKey = 2
      CASE 75: WayOfKey = 3
    END SELECT
  END IF
END FUNCTION
