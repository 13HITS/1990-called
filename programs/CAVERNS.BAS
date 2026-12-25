' Title: The Gorm Below
' Kind: Adventures
' About: Hunt the Gorm through dark caves by smell and sound, with five arrows.
' Keys: Arrow keys walk. Space, then an arrow key, shoots that way. Esc leaves.
' Touch: Tap a cave beside you to walk there. To shoot, tap yourself, and then the cave.
DEFINT A-Z
CONST DEEPEST = 5             ' How many cave systems there are
CONST ARROWS = 5
CONST REACH = 3               ' Caves that an arrow flies through. Try 1 or 5.
CONST COLS = 6, ROWS = 4, CAVES = 24
CONST NORTH = 1, EAST = 2, SOUTH = 3, WEST = 4

DIM SHARED tunnel(CAVES, 4)               ' Is there a tunnel this way?
DIM SHARED pit(CAVES), bats(CAVES), seen(CAVES), dist(CAVES)
DIM SHARED smell(CAVES), draught(CAVES), rustle(CAVES)      ' What you noted there
DIM SHARED caveX(CAVES), caveY(CAVES), stepTo(4)
DIM SHARED gorm, here, level, arrowsLeft, score, over, turns
DIM SHARED under(400), quiet$(6), old$(4), oldColor(4)
DIM SHARED tapX, tapY         ' Where the screen was touched. tapX is -1 after a key.

RANDOMIZE TIMER
stepTo(NORTH) = -COLS: stepTo(EAST) = 1: stepTo(SOUTH) = COLS: stepTo(WEST) = -1
FOR c = 1 TO CAVES
  caveX(c) = 58 + ((c - 1) MOD COLS) * 105
  caveY(c) = 42 + ((c - 1) \ COLS) * 62
NEXT
FOR i = 1 TO 6: READ quiet$(i): NEXT

SCREEN 9
PEN ON                        ' A tap or a click arrives as the touch of a light pen
DO
  TitleScreen
  score = 0: over = 0
  FOR level = 1 TO DEEPEST
    IF over = 0 THEN Hunt
  NEXT
LOOP WHILE EndScreen
SCREEN 0: WIDTH 80: CLS
END

DATA "Water drips. Nothing else."
DATA "Your own footsteps come back to you, a little late."
DATA "Long ago somebody scratched a heart into the wall, and two names."
DATA "It is so quiet that you can hear your candle."
DATA "A boot lies here. Only one, and it is well chewed."
DATA "The walls are smooth, as if something large often squeezes by."

SUB Center (row, text$)
  LOCATE row, 41 - LEN(text$) \ 2: PRINT text$;
END SUB

' ---- One cave system ----

' Makes the caves again and again until the hunt is fair.
SUB MakeCaves
  DO
    FOR c = 1 TO CAVES
      FOR d = 1 TO 4: tunnel(c, d) = 0: NEXT
      pit(c) = 0: bats(c) = 0: seen(c) = 0: smell(c) = 0: draught(c) = 0: rustle(c) = 0: dist(c) = 0
    NEXT
    c = 1 + INT(RND * CAVES): dist(c) = 1: joined = 1
    DO WHILE joined < CAVES                      ' Every cave gets a way in
      c = 1 + INT(RND * CAVES): d = 1 + INT(RND * 4)
      n = Neighbour(c, d)
      IF n > 0 AND dist(c) = 1 THEN
        IF dist(n) = 0 THEN Join c, d: dist(n) = 1: joined = joined + 1
      END IF
    LOOP
    FOR i = 1 TO 9                               ' And some get another one, for loops
      c = 1 + INT(RND * CAVES): d = 1 + INT(RND * 4)
      IF Neighbour(c, d) > 0 THEN Join c, d
    NEXT
    here = 1 + INT(RND * CAVES)
    gorm = 1 + INT(RND * CAVES)
    FOR i = 1 TO 2 + level \ 2
      DO: c = 1 + INT(RND * CAVES): LOOP WHILE pit(c) OR c = gorm OR c = here
      pit(c) = -1
    NEXT
    FOR i = 1 TO 1 + level \ 2
      DO: c = 1 + INT(RND * CAVES): LOOP WHILE pit(c) OR bats(c) OR c = gorm OR c = here
      bats(c) = -1
    NEXT
    Measure here, -1
    fair = dist(gorm) >= 4                       ' You can get to it without a pit, and it starts far away
    FOR d = 1 TO 4
      IF tunnel(here, d) THEN IF pit(here + stepTo(d)) THEN fair = 0
    NEXT
  LOOP UNTIL fair
END SUB

FUNCTION Neighbour (c, d)
  col = (c - 1) MOD COLS: row = (c - 1) \ COLS
  Neighbour = 0
  IF d = NORTH AND row > 0 THEN Neighbour = c - COLS
  IF d = SOUTH AND row < ROWS - 1 THEN Neighbour = c + COLS
  IF d = WEST AND col > 0 THEN Neighbour = c - 1
  IF d = EAST AND col < COLS - 1 THEN Neighbour = c + 1
END FUNCTION

SUB Join (c, d)
  n = Neighbour(c, d)
  tunnel(c, d) = -1
  tunnel(n, (d + 1) MOD 4 + 1) = -1
END SUB

' Fills dist() with 1 for a cave, 2 for its neighbours, and so on. 0 means that there is no way.
SUB Measure (from, avoidPits)
  FOR c = 1 TO CAVES: dist(c) = 0: NEXT
  dist(from) = 1
  FOR far = 1 TO CAVES
    FOR c = 1 TO CAVES
      IF dist(c) = far THEN
        FOR d = 1 TO 4
          IF tunnel(c, d) THEN
            n = c + stepTo(d)
            IF dist(n) = 0 AND NOT (avoidPits AND pit(n)) THEN dist(n) = far + 1
          END IF
        NEXT
      END IF
    NEXT
  NEXT
END SUB

SUB Hunt
  CLS
  COLOR 7: Center 12, "The candle burns up ..."
  MakeCaves
  arrowsLeft = ARROWS: turns = 0: won = 0
  FOR i = 1 TO 4: old$(i) = "": NEXT
  CLS
  FOR i = 1 TO 500: PSET (RND * 639, RND * 250), 8: NEXT
  LINE (0, 250)-(639, 250), 8
  COLOR 8: LOCATE 25, 3: PRINT "Arrow keys: walk     Space and an arrow key: shoot     Esc: leave";
  SELECT CASE level
    CASE 1: Tell "The first caves. Somewhere in here sleeps a Gorm, large, hairy and hungry.", 7
    CASE 2: Tell "A ladder of bones, and new caves. This Gorm is a cousin of the last one.", 7
    CASE 3: Tell "Deeper. The Gorms down here have heard of you.", 7
    CASE 4: Tell "It is warm here. This Gorm walks in its sleep.", 7
    CASE 5: Tell "The last caves, and the oldest Gorm of all.", 7
  END SELECT
  Enter1
  DO
    DrawStatus
    k$ = HuntKey$
    d = Direction(k$)
    IF d > 0 THEN
      IF tunnel(here, d) THEN Walk d ELSE SOUND 90, 1: Tell "Rock. No tunnel goes that way.", 8
    ELSEIF k$ = " " THEN
      Shoot won
    ELSEIF k$ = "ESC" THEN
      Tell "Go home without a Gorm? Esc again: yes. Any other key: no.", 15
      IF WaitKey$ = "ESC" THEN over = 9 ELSE Tell "You hold up the candle again.", 7
    END IF
    IF level >= 4 AND turns > 0 AND turns MOD 5 = 0 AND NOT won AND over = 0 THEN
      turns = turns + 1
      MoveGorm
      IF over = 0 THEN Tell "Something heavy shuffles from one cave to another.", 13: NoteSmell
    END IF
  LOOP UNTIL won OR over
  IF over = 9 THEN EXIT SUB
  IF won THEN
    score = score + level * 100 + arrowsLeft * 25
    PLAY "MB T160 L8 O3 C E G O4 C4 O3 G O4 C4"
    IF level < DEEPEST THEN Tell "You have got it! Press Enter to climb down to the next caves.", 10 ELSE Tell "You have got the oldest of them all! Press Enter.", 10
  ELSE
    PLAY "MB T100 L8 O2 E- D D- C2"
    Tell "Press Enter.", 15
  END IF
  FOR c = 1 TO CAVES: seen(c) = -1: NEXT          ' Show what was where
  FOR c = 1 TO CAVES: DrawTunnels c: NEXT
  FOR c = 1 TO CAVES: DrawCave c, 0: ShowSecret c: NEXT
  DrawStatus
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = " " OR k$ = "TAP"
END SUB

' A key, or what a tap means: the way to the cave beside you that was tapped, or a space to shoot, for
' yourself, your arrows and the words at the bottom.
FUNCTION HuntKey$
  k$ = WaitKey$
  IF k$ = "TAP" THEN
    k$ = ""
    col = (tapX - 5) \ 105 - (here - 1) MOD COLS: row = (tapY - 11) \ 62 - (here - 1) \ COLS
    IF tapY > 250 THEN
      IF tapX > 170 AND tapX < 440 AND (tapY < 268 OR tapY > 322) THEN k$ = " "
    ELSEIF row = 0 THEN
      IF col = 0 THEN k$ = " "
      IF col = 1 THEN k$ = "RIGHT"
      IF col = -1 THEN k$ = "LEFT"
    ELSEIF col = 0 THEN
      IF row = 1 THEN k$ = "DOWN"
      IF row = -1 THEN k$ = "UP"
    END IF
  END IF
  HuntKey$ = k$
END FUNCTION

FUNCTION Direction (k$)
  Direction = 0
  IF k$ = "UP" THEN Direction = NORTH
  IF k$ = "RIGHT" THEN Direction = EAST
  IF k$ = "DOWN" THEN Direction = SOUTH
  IF k$ = "LEFT" THEN Direction = WEST
END FUNCTION

' You come into a cave. See, smell and hear what there is.
SUB Enter1
  seen(here) = -1
  DrawTunnels here
  FOR d = 1 TO 4
    IF tunnel(here, d) THEN IF NOT seen(here + stepTo(d)) THEN DrawUnknown here + stepTo(d)
  NEXT
  IF here = gorm THEN
    over = 1
    DrawCave here, 0
    DrawGorm caveX(here), caveY(here), 1
    FOR f = 200 TO 60 STEP -20: SOUND f, 1: NEXT
    Tell "Two eyes, wide apart. Then teeth, wider apart. The Gorm was awake.", 12
    EXIT SUB
  END IF
  IF pit(here) THEN
    over = 2
    FOR i = 0 TO 10
      DrawCave here, 0
      LINE (caveX(here) - i, caveY(here) - i \ 2)-(caveX(here) + i, caveY(here) + i \ 2), 0, BF
      SOUND 900 - i * 70, 1: Pause .05
    NEXT
    Tell "The floor isn't there. You fall for long enough to think of a better way.", 12
    EXIT SUB
  END IF
  IF bats(here) THEN BatFlight: EXIT SUB

  draught(here) = 0: rustle(here) = 0
  FOR d = 1 TO 4
    IF tunnel(here, d) THEN
      IF pit(here + stepTo(d)) THEN draught(here) = -1
      IF bats(here + stepTo(d)) THEN rustle(here) = -1
    END IF
  NEXT
  NoteSmell
  IF smell(here) = 2 THEN Tell "It stinks of wet dog and cold candles! The Gorm is one tunnel away.", 12
  IF smell(here) = 1 THEN Tell "A whiff of wet dog. The Gorm is two tunnels away.", 13
  IF draught(here) THEN Tell "Cold air comes up from somewhere close by. A pit, one tunnel away.", 11
  IF rustle(here) THEN Tell "A rustling, like somebody folding letters. Bats, one tunnel away.", 14
  IF smell(here) = 0 AND NOT draught(here) AND NOT rustle(here) AND turns > 0 THEN Tell quiet$(1 + INT(RND * 6)), 7
END SUB

' Works out how strong the smell is here, and marks the cave with it.
SUB NoteSmell
  Measure here, 0
  smell(here) = 0
  IF dist(gorm) = 2 THEN smell(here) = 2
  IF dist(gorm) = 3 THEN smell(here) = 1
  DrawCave here, -1
END SUB

SUB Walk (d)
  target = here + stepTo(d)
  turns = turns + 1
  DrawCave here, 0
  Travel caveX(here), caveY(here), caveX(target), caveY(target), 10, 0
  here = target
  Enter1
  early = PEN(0)                                 ' Forget a second tap while you walked
END SUB

' Bats pick you up and drop you in a cave without a pit.
SUB BatFlight
  Tell "Bats, hundreds of them! They pick you up and carry you off.", 14
  DrawCave here, 0
  DO: target = 1 + INT(RND * CAVES): LOOP WHILE pit(target) OR bats(target) OR target = gorm OR target = here
  rustle(here) = 9                               ' You know now that they live here
  DrawCave here, 0
  Travel caveX(here), caveY(here), caveX(target), caveY(target), 30, -1
  here = target
  Tell "They let go of you somewhere else.", 14
  Enter1
END SUB

' Moves the hunter in a straight line over the picture, and puts back what was behind.
SUB Travel (x1, y1, x2, y2, steps, flying)
  FOR i = 0 TO steps
    t# = TIMER
    x = x1 + (x2 - x1) * CLNG(i) \ steps: y = y1 + (y2 - y1) * CLNG(i) \ steps
    IF flying THEN y = y - 12 * SIN(i * 3.14 / steps)
    IF y < 17 THEN y = 17
    GET (x - 16, y - 16)-(x + 16, y + 12), under
    DrawHunter x, y
    IF flying THEN
      FOR w = -8 TO 8 STEP 8
        LINE (x + w - 5, y - 14 + (i AND 1) * 3)-(x + w, y - 12), 13: LINE -(x + w + 5, y - 14 + (i AND 1) * 3), 13
      NEXT
      SOUND 1500 + RND * 1500, .4
    ELSEIF i MOD 4 = 0 THEN
      SOUND 100, .3
    END IF
    DO: LOOP WHILE TIMER < t# + .03 AND TIMER >= t#
    PUT (x - 16, y - 16), under, PSET
  NEXT
END SUB

SUB Shoot (won)
  IF tapX < 0 THEN Tell "Shoot which way? Press an arrow key.", 15 ELSE Tell "Shoot which way? Tap a cave beside you.", 15
  d = Direction(HuntKey$)
  IF d = 0 THEN Tell "You lower the bow.", 7: EXIT SUB
  IF NOT tunnel(here, d) THEN Tell "There is only rock that way. You keep your arrow.", 8: EXIT SUB
  arrowsLeft = arrowsLeft - 1
  turns = turns + 1
  DrawStatus
  c = here
  SOUND 1500, .5: SOUND 1100, .5
  FOR i = 1 TO REACH
    IF tunnel(c, d) THEN
      n = c + stepTo(d)
      x1 = caveX(c): y1 = caveY(c)
      dx = SGN(caveX(n) - x1): dy = SGN(caveY(n) - y1)
      size = ABS(caveX(n) - x1) + ABS(caveY(n) - y1)
      FOR j = 6 TO size STEP 9
        x = x1 + dx * j: y = y1 + dy * j
        GET (x - 9, y - 9)-(x + 9, y + 9), under
        LINE (x - dx * 8, y - dy * 8)-(x + dx * 8, y + dy * 8), 14
        LINE (x + dx * 8, y + dy * 8)-(x + dx * 4 + dy * 3, y + dy * 4 + dx * 3), 15
        LINE (x + dx * 8, y + dy * 8)-(x + dx * 4 - dy * 3, y + dy * 4 - dx * 3), 15
        Pause .02
        PUT (x - 9, y - 9), under, PSET
      NEXT
      c = n
      IF c = gorm THEN
        won = -1
        FOR f = 400 TO 80 STEP -40: SOUND f, 1: NEXT
        Tell "A roar shakes dust from the roof. Then a thud. Then nothing.", 10
        EXIT SUB
      END IF
    END IF
  NEXT
  SOUND 200, 1
  Tell "The arrow clatters away into the dark.", 7
  IF arrowsLeft = 0 THEN
    over = 3
    Tell "That was the last one. Behind you something breathes in, slowly.", 12
    EXIT SUB
  END IF
  IF RND < .75 THEN
    MoveGorm
    IF over = 0 THEN Tell "The Gorm has heard it and moved! Your old smells mean nothing now.", 13: NoteSmell
  END IF
  early = PEN(0)
END SUB

' The Gorm goes through one tunnel. That can end badly for you.
SUB MoveGorm
  DO: d = 1 + INT(RND * 4): LOOP UNTIL tunnel(gorm, d)
  gorm = gorm + stepTo(d)
  FOR c = 1 TO CAVES
    IF smell(c) > 0 THEN smell(c) = 0: DrawCave c, c = here
  NEXT
  IF gorm = here THEN
    over = 1
    DrawCave here, 0
    DrawGorm caveX(here), caveY(here), 1
    FOR f = 200 TO 60 STEP -20: SOUND f, 1: NEXT
    Tell "It comes out of the dark, straight at you, and it is hungry.", 12
  END IF
END SUB

' ---- Pictures ----

' A cave with rough walls. You are in it if you is -1.
SUB DrawCave (c, you)
  IF NOT seen(c) THEN DrawUnknown c: EXIT SUB
  x = caveX(c): y = caveY(c)
  FOR dy = -20 TO 20
    half = 31 * SQR(1 - (dy / 21) * (dy / 21)) + SIN(dy * .9 + c) * 2.4 + SIN(dy * .37 + c * 2) * 2
    IF half < 3 THEN half = 3
    LINE (x - half - 2, y + dy)-(x + half + 2, y + dy), 6
    IF ABS(dy) < 19 AND NOT you THEN
      LINE (x - half, y + dy)-(x + half, y + dy), 0
      IF dy AND 1 THEN pattern = &H1111 ELSE pattern = &H4444     ' Rock in the last of the light
      LINE (x - half, y + dy)-(x + half, y + dy), 6, , pattern
    END IF
  NEXT
  IF you THEN
    FOR dy = -13 TO 13                           ' The light of your candle
      half = 21 * SQR(1 - (dy / 14) * (dy / 14))
      IF dy AND 1 THEN pattern = &H5555 ELSE pattern = &HAAAA
      LINE (x - half, y + dy)-(x + half, y + dy), 14, , pattern
    NEXT
    DrawHunter x, y
  END IF
  IF smell(c) > 0 THEN Mark x - 14, y - 15, 12, smell(c)
  IF draught(c) THEN Mark x + 2, y - 15, 11, 1
  IF rustle(c) THEN Mark x + 14, y - 15, 14, 1
  IF rustle(c) = 9 THEN COLOR 14: LINE (x - 8, y)-(x, y + 4), 13: LINE -(x + 8, y), 13
END SUB

SUB Mark (x, y, c, many)
  FOR i = 1 TO many
    LINE (x + (i - 1) * 6 - 2, y)-(x + (i - 1) * 6 + 1, y + 3), c, BF
  NEXT
END SUB

SUB DrawUnknown (c)
  x = caveX(c): y = caveY(c)
  CIRCLE (x, y), 20, 7, , , .65
  LOCATE y \ 14 + 1, x \ 8 + 1: COLOR 7: PRINT "?";
END SUB

SUB DrawTunnels (c)
  FOR d = 1 TO 4
    IF tunnel(c, d) THEN
      n = c + stepTo(d)
      x1 = caveX(c): y1 = caveY(c): x2 = caveX(n): y2 = caveY(n)
      IF d = EAST OR d = WEST THEN
        x1 = x1 + SGN(x2 - x1) * 33: x2 = x2 - SGN(x2 - x1) * 20
        IF seen(n) THEN x2 = caveX(n) - SGN(x2 - x1) * 33
        FOR w = -4 TO 4: LINE (x1, y1 + w)-(x2, y2 + w), 8 + (ABS(w) < 3) * 8: NEXT
      ELSE
        y1 = y1 + SGN(y2 - y1) * 21: y2 = y2 - SGN(y2 - y1) * 13
        IF seen(n) THEN y2 = caveY(n) - SGN(y2 - y1) * 21
        FOR w = -6 TO 6: LINE (x1 + w, y1)-(x2 + w, y2), 8 + (ABS(w) < 5) * 8: NEXT
      END IF
    END IF
  NEXT
END SUB

SUB DrawHunter (x, y)
  LINE (x - 3, y - 9)-(x + 3, y - 4), 12, BF        ' Head
  LINE (x - 4, y - 11)-(x + 4, y - 9), 2, BF        ' Hat
  LINE (x - 4, y - 3)-(x + 4, y + 5), 2, BF         ' Coat
  LINE (x - 4, y + 6)-(x - 2, y + 11), 1, BF
  LINE (x + 2, y + 6)-(x + 4, y + 11), 1, BF
  CIRCLE (x + 6, y), 8, 15, 5, 1.3                  ' Bow
  LINE (x - 9, y - 4)-(x - 8, y + 2), 15, BF        ' Candle
  LINE (x - 9, y - 7)-(x - 8, y - 5), 14, BF
END SUB

SUB DrawGorm (x, y, k)
  FOR dy = -15 * k TO 15 * k                     ' k makes it larger
    half = 25 * k * SQR(1 - (dy / (16 * k)) * (dy / (16 * k)))
    LINE (x - half, y + dy)-(x + half, y + dy), 4
  NEXT
  FOR i = 0 TO 1
    ex = x - 10 * k + i * 20 * k
    LINE (ex - 4 * k, y - 8 * k)-(ex + 4 * k, y - 2 * k), 14, BF
    LINE (ex - k, y - 7 * k)-(ex + k, y - 3 * k), 0, BF
    LINE (ex - 6 * k, y - 14 * k)-(ex, y - 21 * k), 7: LINE (ex, y - 21 * k)-(ex + 5 * k, y - 14 * k), 7
  NEXT
  LINE (x - 15 * k, y + 3 * k)-(x + 15 * k, y + 10 * k), 0, BF
  FOR i = 0 TO 6
    LINE (x + (i * 4 - 15) * k, y + 3 * k)-(x + (i * 4 - 13) * k, y + 7 * k), 15
    LINE -(x + (i * 4 - 11) * k, y + 3 * k), 15
  NEXT
END SUB

' After the hunt: what was in this cave?
SUB ShowSecret (c)
  x = caveX(c): y = caveY(c)
  IF pit(c) THEN
    FOR dy = -9 TO 9
      half = 19 * SQR(1 - (dy / 10) * (dy / 10))
      LINE (x - half, y + 3 + dy)-(x + half, y + 3 + dy), 1
    NEXT
  END IF
  IF bats(c) THEN
    FOR i = -1 TO 1: LINE (x + i * 14 - 6, y - 3)-(x + i * 14, y), 13: LINE -(x + i * 14 + 6, y - 3), 13: NEXT
  END IF
  IF c = gorm THEN DrawGorm x, y, 1 ELSE IF c = here THEN DrawHunter x, y
END SUB

SUB DrawStatus
  COLOR 14: LOCATE 19, 3: PRINT "Caves" + STR$(level) + " of" + STR$(DEEPEST);
  LOCATE 19, 19: PRINT "Score" + STR$(score); : LOCATE 19, 33: PRINT "Arrows";
  LINE (320, 256)-(430, 266), 0, BF
  FOR i = 1 TO arrowsLeft
    x = 312 + i * 20
    LINE (x, 259)-(x + 13, 259), 14: LINE (x + 13, 259)-(x + 9, 256), 15: LINE (x + 13, 259)-(x + 9, 262), 15
    LINE (x - 2, 257)-(x, 259), 7: LINE (x - 2, 261)-(x, 259), 7
  NEXT
  Mark 468, 258, 12, 2: COLOR 8: LOCATE 19, 62: PRINT "Gorm";
  Mark 538, 258, 11, 1: LOCATE 19, 69: PRINT "pit";
  Mark 588, 258, 14, 1: LOCATE 19, 76: PRINT "bats";
END SUB

' Shows the last four things that happened, the newest at the bottom.
SUB Tell (text$, c)
  FOR i = 1 TO 3: old$(i) = old$(i + 1): oldColor(i) = oldColor(i + 1): NEXT
  old$(4) = text$: oldColor(4) = c
  FOR i = 1 TO 4
    LOCATE 19 + i, 3: COLOR oldColor(i): PRINT LEFT$(old$(i) + SPACE$(77), 77);
  NEXT
END SUB

SUB Pause (seconds!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + seconds! AND TIMER >= t#
END SUB

SUB TitleScreen
  CLS
  FOR y = 0 TO 222                               ' Rock
    IF y AND 1 THEN pattern = &H5555 ELSE pattern = &HAAAA
    LINE (0, y)-(639, y), 6, , pattern
  NEXT
  FOR i = 1 TO 260: x = RND * 630: y = RND * 220: LINE (x, y)-(x + 3 + RND * 20, y + RND * 4), 8: NEXT
  FOR dy = -98 TO 98                             ' The mouth of the cave
    half = 230 * SQR(1 - (dy / 100) * (dy / 100)) + SIN(dy * .3) * 6 + SIN(dy * .11) * 9
    LINE (320 - half - 16, 111 + dy)-(320 + half + 16, 111 + dy), 8
    LINE (320 - half, 111 + dy)-(320 + half, 111 + dy), 0
  NEXT
  COLOR 12: Center 17, "T H E   G O R M   B E L O W"
  COLOR 7
  Center 19, "It eats sheep, fences, and once a whole brass band. It can't stand light,"
  Center 20, "so you have a candle, and five arrows. You will smell it before you see it."
  COLOR 11: Center 23, "Press Enter to go down"
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO                                             ' Eyes in the dark
    x = 180 + RND * 280: y = 70 + RND * 90: size = 3 + INT(RND * 8)
    Eyes x, y, size, 14
    WaitOr 1.1, k$
    IF k$ = "" THEN Eyes x, y, size, 0: WaitOr .12, k$
    IF k$ = "" THEN Eyes x, y, size, 14: WaitOr .6, k$
    Eyes x, y, size, 0
    IF k$ = "" THEN WaitOr .5, k$
  LOOP WHILE k$ = ""
  IF k$ = CHR$(27) THEN SCREEN 0: WIDTH 80: CLS : END
END SUB

SUB Eyes (x, y, size, c)
  FOR i = -1 TO 1 STEP 2
    LINE (x + i * size * 2 - size, y - size \ 2)-(x + i * size * 2 + size, y + size \ 2), c, BF
    LINE (x + i * size * 2, y - size \ 2)-(x + i * size * 2, y + size \ 2), 0
  NEXT
END SUB

' Waits for a while, or until a key is pressed or the screen is tapped.
SUB WaitOr (seconds!, k$)
  t# = TIMER
  DO: k$ = INKEY$: IF PEN(0) THEN k$ = "TAP"
  LOOP WHILE k$ = "" AND TIMER < t# + seconds! AND TIMER >= t#
END SUB

' Gives -1 to play again.
FUNCTION EndScreen
  CLS
  IF over = 0 THEN
    FOR i = 1 TO 80: PSET (RND * 639, RND * 120), 15: NEXT
    LINE (0, 170)-(639, 190), 2, BF
    DrawGorm 180, 124, 3: DrawGorm 340, 140, 2: DrawGorm 440, 154, 1
    DrawHunter 510, 158
    COLOR 10: Center 16, "THE CAVES ARE QUIET"
    COLOR 7
    Center 18, "You come up into the evening. In the village they are already baking."
    Center 19, "For the first time in years the sheep sleep outside."
    PLAY "MB T140 L8 O3 G O4 C E G4 E G2"
  ELSE
    DrawGorm 320, 110, 4
    COLOR 12
    SELECT CASE over
      CASE 1: Center 16, "THE GORM HAS EATEN": t$ = "In the village they wait two days. Then somebody else buys a candle."
      CASE 2: Center 16, "YOU FELL INTO A PIT": t$ = "Far above you a small light goes out."
      CASE 3: Center 16, "NO MORE ARROWS": t$ = "A Gorm can count to five. Nobody had told you that."
      CASE ELSE: Center 16, "YOU GO HOME": t$ = "Behind you, in the dark, somebody laughs like a wet dog."
    END SELECT
    COLOR 7: Center 18, t$
  END IF
  COLOR 14: Center 21, "Score" + STR$(score)
  COLOR 11: Center 23, "Enter: hunt again      Esc: leave"
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = "TAP"
  EndScreen = k$ <> "ESC"
END FUNCTION

' Waits for a key or a tap, and gives it a name.
FUNCTION WaitKey$
  tapX = -1
  DO
    k$ = INKEY$
    IF PEN(0) THEN tapX = PEN(1): tapY = PEN(2): k$ = "TAP"
  LOOP WHILE k$ = ""
  SELECT CASE k$
    CASE CHR$(0) + "H": k$ = "UP"
    CASE CHR$(0) + "P": k$ = "DOWN"
    CASE CHR$(0) + "K": k$ = "LEFT"
    CASE CHR$(0) + "M": k$ = "RIGHT"
    CASE CHR$(13): k$ = "ENTER"
    CASE CHR$(27): k$ = "ESC"
  END SELECT
  WaitKey$ = k$
END FUNCTION
