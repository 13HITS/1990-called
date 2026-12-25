' Title: Aliens
' Kind: Arcade
' About: Fling turnips at the visitors who carry off your pumpkins.
' Keys: Left and Right drive, Down stops, Space flings a turnip, P pauses. Esc leaves.
' Touch: Tap or hold where the tractor should drive. Each tap flings a turnip.
DEFINT A-Z

' Things to try: more pumpkins, stronger flings, slower thieves, or a figure of your own in PlaceInFigure.
CONST WAVES = 6                     ' Guard the field so long to win
CONST PUMPKINS = 10
CONST MAXSHOTS = 3                  ' How many turnips can be in the air
CONST FLING = 7.6                   ' How hard they are flung,
CONST PULL = .17                    ' and how strongly they are pulled down again
CONST DRIVESPEED = 3
CONST FLOCK = 5                     ' So many fly together

CONST PI = 3.141593
CONST MAXVISITORS = 15, MAXDROPS = 6, MAXPUFFS = 8
CONST FIELDTOP = 146, TRACTORY = 173
CONST GONE = 0, FLYING = 1, DIVING = 2, LIFTING = 3 ' What a visitor is doing
CONST GROWING = 1, CARRIED = 2, FALLING = 3         ' And a pumpkin
CONST VISITORPIC = 1, PUMPKINPIC = 13, TRACTORPIC = 14, TURNIPPIC = 16, MASKS = 16
CONST LEFTKEY = 1075, RIGHTKEY = 1077, UPKEY = 1072, DOWNKEY = 1080, ENTER = 13, ESC = 27, SPACEBAR = 32, TAP = 2000

TYPE Visitor
  x AS SINGLE                       ' Its middle
  y AS SINGLE
  doing AS INTEGER
  place AS INTEGER                  ' Its place in the flock, from 0
  group AS INTEGER                  ' Which flock it belongs to
  prey AS INTEGER                   ' The pumpkin that it wants or has
END TYPE
TYPE Thing                          ' Pumpkins, turnips, and the slime that they drop
  x AS SINGLE
  y AS SINGLE
  dx AS SINGLE
  dy AS SINGLE
  state AS INTEGER
  home AS INTEGER                   ' How far down a pumpkin lies
END TYPE

DIM SHARED visitor(MAXVISITORS) AS Visitor, pumpkin(PUMPKINS) AS Thing, shot(MAXSHOTS) AS Thing, slime(MAXDROPS) AS Thing
DIM SHARED pic(100, 32), puffX(MAXPUFFS), puffY(MAXPUFFS), puffTime(MAXPUFFS), lastPuff
DIM SHARED angle!(3), entry(3), flocksLeft, flocksOut, visitorsLeft, pumpkinsLeft, diveWait
DIM SHARED tractorX!, driving, facing, stuck, frame
DIM SHARED touching, fingerX        ' Where a finger wants the tractor, or 0
DIM SHARED score&, best&, wave, figure$(WAVES)

RANDOMIZE TIMER
PLAY "MB"                           ' Let sounds play while the game goes on
FOR i = 1 TO WAVES: READ figure$(i): NEXT
' Page 2 keeps the farm. For each picture it is copied to page 1, everything that moves is put on top,
' and then page 1 is copied to page 0, which you see.
SCREEN 7, , 1, 0
PEN ON
LoadBest
ReadPictures
DO
  TitleScreen answer
  IF answer = ESC THEN EXIT DO
  DO
    PlayGame answer
  LOOP UNTIL answer = ESC
LOOP
SCREEN 0: WIDTH 80
PRINT "Thanks for playing Aliens. Your best score was"; best&

' What the figures are called that the visitors fly. How they go is in PlaceInFigure.
DATA "The ring", "The bow", "The clover", "The wave", "The snail", "The knot"

' 1 to f are the colours of COLOR 1 to 15, and x is the colour of the wave.
Pictures:
' A visitor with a propeller on its head, twice
DATA "7777777..7777777", ".......77.......", ".....xxxxxx.....", "....xxxxxxxx....", "...xff0xxff0x...", "...xff0xxff0x..."
DATA "...xxxxxxxxxx...", "...xxx0000xxx...", "....xxxxxxxx....", "..x..xxxxxx..x..", "..x..x....x..x..", "..xx.x....x.xx.."
DATA ".....xx..xx.....", "................", "................", "................"
DATA "......7777......", ".......77.......", ".....xxxxxx.....", "....xxxxxxxx....", "...x0ffxx0ffx...", "...x0ffxx0ffx..."
DATA "...xxxxxxxxxx...", "...xxxx00xxxx...", ".x..xxxxxxxx..x.", ".x...xxxxxx...x.", ".xx..x....x..xx.", ".....x....x....."
DATA "....xx....xx....", "................", "................", "................"
' A pumpkin
DATA ".......2........", "......22........", "...cc6cc6cc.....", "..cccc6cc6ccc...", ".cecc6ccc6cccc..", ".cec6cccc6cccc.."
DATA ".cec6cccc6cccc..", ".cec6cccc6cccc..", ".cccc6cc6ccccc..", "..ccc6cc6cccc...", "...cc6cc6cc.....", "................"
DATA "................", "................", "................", "................"
' A tractor, 24 dots wide, with a sling on its back
DATA "......................cc", "dd....................cc", "fdd......9999999......7.", ".ffd.....9.bbb.9......7."
DATA "...66....9.bbb.9......7.", ".....66..9.bbb.9......7.", ".......6999999999999999.", "..7777779991199999999999"
DATA ".700000079911999ee999ee9", "700000000791199999999999", "700777000799997777799999", "7007e70007111700000711.."
DATA "700777000711700777007...", "7000000007..70077e007...", ".70000007...700777007...", "..777777.....7777777...."
' A turnip
DATA "...aa.a.........", "...aaa..........", "..dddd..........", ".dddddd.........", ".dffddd.........", ".ffffff........."
DATA "..ffff..........", "...ff...........", "....f...........", "................", "................", "................"
DATA "................", "................", "................", "................"

SUB AddPuff (x!, y!)
  lastPuff = lastPuff MOD MAXPUFFS + 1
  puffX(lastPuff) = x!: puffY(lastPuff) = y!: puffTime(lastPuff) = 9
END SUB

' Writes in big letters, made of the small ones: it prints them and looks which dots are lit.
SUB BigText (text$, atX, atY, size)
  LOCATE 1, 1: COLOR 15: PRINT text$
  FOR row = 0 TO 7
    FOR column = 0 TO LEN(text$) * 8 - 1
      IF POINT(column, row) = 15 THEN
        px = atX + column * size: py = atY + row * size
        colour = 12: IF column MOD 4 = 3 THEN colour = 6            ' Striped like a pumpkin
        IF row = 0 THEN colour = 10
        LINE (px, py)-STEP(size - 1, size - 1), colour, BF
      END IF
    NEXT
  NEXT
  LINE (0, 0)-(LEN(text$) * 8, 7), 0, BF
END SUB

SUB Center (row, text$)
  LOCATE row, 21 - LEN(text$) \ 2
  PRINT text$;
END SUB

' Puts everybody on page 1.
SUB DrawAll
  PCOPY 2, 1
  FOR n = 1 TO PUMPKINS
    IF pumpkin(n).state THEN PutPicture INT(pumpkin(n).x) - 7, INT(pumpkin(n).y) - 6, PUMPKINPIC
  NEXT
  FOR n = 1 TO MAXVISITORS
    IF visitor(n).doing THEN
      colour = (wave - 1) MOD WAVES
      PutPicture INT(visitor(n).x) - 8, INT(visitor(n).y) - 6, VISITORPIC + colour * 2 + ((frame + n) \ 2) MOD 2
    END IF
  NEXT
  PUT (tractorX! - 12, TRACTORY), pic(0, TRACTORPIC + facing + MASKS), AND
  PUT (tractorX! - 12, TRACTORY), pic(0, TRACTORPIC + facing), OR
  IF stuck THEN
    LINE (tractorX! - 8, TRACTORY + 2)-STEP(16, 4), 10, BF
    FOR i = 0 TO 3: LINE (tractorX! - 7 + i * 4, TRACTORY + 6)-STEP(1, 2 + (i * 3 + stuck \ 4) MOD 5), 10, BF: NEXT
  END IF
  FOR n = 1 TO MAXSHOTS
    IF shot(n).state THEN PutPicture INT(shot(n).x) - 4, INT(shot(n).y) - 4, TURNIPPIC
  NEXT
  FOR n = 1 TO MAXDROPS
    IF slime(n).state THEN CIRCLE (slime(n).x, slime(n).y), 2, 10: PSET (slime(n).x, slime(n).y - 3), 10
  NEXT
  FOR n = 1 TO MAXPUFFS
    IF puffTime(n) THEN
      size = 11 - puffTime(n)
      FOR i = 0 TO 7
        way! = i * PI / 4 + puffTime(n) * .1
        LINE (puffX(n) + size * COS(way!), puffY(n) + size * .8 * SIN(way!))-STEP(1, 1), 14 + i MOD 2, BF
      NEXT
      puffTime(n) = puffTime(n) - 1
    END IF
  NEXT
END SUB

' Draws the farm at night on page 2.
SUB DrawFarm
  SCREEN 7, , 2, 0
  CLS
  FOR i = 1 TO 70
    PSET (INT(RND * 320), 10 + INT(RND * 110)), 7 + (i MOD 4 = 0) * -8
  NEXT
  CIRCLE (298, 32), 13, 14: PAINT (298, 32), 14     ' The moon
  CIRCLE (291, 28), 11, 0: PAINT (291, 28), 0
  FOR x = 0 TO 319                  ' Hills, and the field with its furrows
    LINE (x, 122 - 9 * SIN(x / 37) - 5 * SIN(x / 17))-(x, FIELDTOP), 1
  NEXT
  LINE (0, FIELDTOP - 4)-(319, 191), 6, BF
  FOR x = 0 TO 319 STEP 2           ' They run in gentle waves
    FOR i = 0 TO 4
      LINE (x, FIELDTOP + i * i + 1.6 * SIN(x / 13 + i))-STEP(1, i \ 2), 4
    NEXT
  NEXT
  FOR i = 1 TO 110
    LINE (INT(RND * 320), FIELDTOP + INT(RND * 24))-STEP(3, -1), 2
  NEXT
  LINE (0, TRACTORY + 9)-(319, 191), 8, BF          ' The lane for the tractor
  LINE (0, TRACTORY + 9)-(319, TRACTORY + 9), 7, , &H9249

  LINE (18, 112)-(58, 142), 4, BF: LINE (18, 112)-(58, 114), 12, BF             ' The barn
  FOR y = 0 TO 13: LINE (17 + y * 1.4, 111 - y)-(59 - y * 1.4, 111 - y), 8: NEXT
  LINE (30, 124)-(46, 142), 0, BF: LINE (30, 124)-(46, 142), 15, B
  LINE (30, 124)-(46, 142), 15: LINE (46, 124)-(30, 142), 15
  LINE (236, 120)-(262, 142), 7, BF                 ' The house, with a light on
  FOR y = 0 TO 9: LINE (233 + y * 1.5, 119 - y)-(265 - y * 1.5, 119 - y), 4: NEXT
  LINE (241, 126)-(247, 132), 14, BF: LINE (252, 128)-(258, 142), 6, BF
  LINE (254, 106)-(257, 114), 4, BF
  LINE (150, 116)-(151, 150), 6, BF: LINE (138, 124)-(163, 125), 6, BF          ' A scarecrow
  LINE (145, 122)-(156, 136), 9, BF: CIRCLE (150, 116), 4, 14: PAINT (150, 116), 14
  LINE (143, 112)-(158, 113), 8, BF: LINE (147, 107)-(154, 112), 8, BF
  SCREEN 7, , 1, 0
END SUB

' Shows how the game went, and waits for Enter or Esc.
SUB GameOver (won, answer)
  IF score& > best& THEN best& = score&: SaveBest: record = -1
  ShowNumbers
  DrawAll
  LINE (52, 40)-(267, 127), 0, BF
  LINE (52, 40)-(267, 127), 12, B: LINE (54, 42)-(265, 125), 6, B
  IF won THEN
    PLAY "MB T160 O3 L8 C E G > C < G > L4 C"
    COLOR 10: Center 7, "THE HARVEST IS SAVED!"
    COLOR 7: Center 9, LTRIM$(STR$(pumpkinsLeft)) + " of" + STR$(PUMPKINS) + " pumpkins"
  ELSE
    PLAY "MB T120 O2 L8 E D C < L4 G"
    COLOR 12: Center 7, "NOT ONE PUMPKIN LEFT"
    COLOR 7: Center 9, "They got" + STR$(PUMPKINS) + " of them"
  END IF
  COLOR 15: Center 11, "Score" + STR$(score&)
  IF record THEN COLOR 14: Center 12, "Your best yet"
  COLOR 11: Center 14, "Enter again   Esc leave"
  PCOPY 1, 0
  FOR i = 1 TO 12: Pace .05: NEXT
  DO WHILE ReadKey: LOOP            ' Forget the keys from before
  DO: answer = ReadKey: LOOP UNTIL answer = ENTER OR answer = ESC OR answer = TAP
  IF answer = TAP AND ABS(PEN(6) - 14) < 2 AND PEN(7) > 22 THEN answer = ESC           ' On "Esc leave"
END SUB

' Where a visitor is in the figure of this wave. The angle goes round and round.
SUB PlaceInFigure (turn!, x!, y!)
  SELECT CASE (wave - 1) MOD WAVES + 1
    CASE 1: x! = 125 * COS(turn!): y! = 34 * SIN(turn!)                         ' The ring
    CASE 2: x! = 130 * SIN(turn!): y! = 36 * SIN(2 * turn!)                     ' The bow
    CASE 3                                                                      ' The clover
      x! = 130 * COS(2 * turn!) * COS(turn!): y! = 46 * COS(2 * turn!) * SIN(turn!)
    CASE 4: x! = 135 * SIN(turn! * .5): y! = 34 * SIN(turn! * 2.5)              ' The wave
    CASE 5                                                                      ' The snail
      wide! = .25 + .75 * ABS(SIN(turn! / 5))
      x! = 130 * wide! * COS(turn!): y! = 42 * wide! * SIN(turn!)
    CASE 6: x! = 132 * SIN(turn!): y! = 40 * SIN(turn! * 1.5 + 1)               ' The knot
  END SELECT
  x! = x! + 160: y! = y! + 62
END SUB

' Turnips fly up and fall down again. They hit visitors on the way.
SUB MoveShots
  FOR n = 1 TO MAXSHOTS
    IF shot(n).state THEN
      shot(n).dy = shot(n).dy + PULL
      shot(n).x = shot(n).x + shot(n).dx: shot(n).y = shot(n).y + shot(n).dy
      IF shot(n).y > TRACTORY + 14 THEN shot(n).state = 0
      IF shot(n).x < 6 OR shot(n).x > 313 THEN shot(n).dx = -shot(n).dx
      FOR v = 1 TO MAXVISITORS
        IF visitor(v).doing > 0 AND shot(n).state > 0 THEN
          IF ABS(visitor(v).x - shot(n).x) < 10 AND ABS(visitor(v).y - shot(n).y) < 10 THEN
            shot(n).state = 0
            score& = score& + 20 * visitor(v).doing
            IF visitor(v).doing = LIFTING THEN pumpkin(visitor(v).prey).state = FALLING: pumpkin(visitor(v).prey).dy = 0
            visitor(v).doing = GONE: visitorsLeft = visitorsLeft - 1
            AddPuff visitor(v).x, visitor(v).y
            SOUND 900, .4: SOUND 600, .4: SOUND 300, .4
            ShowNumbers
          END IF
        END IF
      NEXT
    END IF
  NEXT
END SUB

' A pumpkin that was let go falls back to the field. Catch it for some extra points.
SUB MovePumpkins
  FOR n = 1 TO PUMPKINS
    IF pumpkin(n).state = FALLING THEN
      pumpkin(n).dy = pumpkin(n).dy + .09
      pumpkin(n).y = pumpkin(n).y + pumpkin(n).dy
      IF pumpkin(n).y > TRACTORY - 4 AND ABS(pumpkin(n).x - tractorX!) < 16 THEN
        score& = score& + 100
        pumpkin(n).state = GROWING: pumpkin(n).y = pumpkin(n).home
        PLAY "MB T255 O4 L32 C E G"
        ShowNumbers
      ELSEIF pumpkin(n).y >= TRACTORY + 6 THEN
        pumpkin(n).state = GROWING: pumpkin(n).y = pumpkin(n).home
        SOUND 90, 1
      END IF
    END IF
  NEXT
END SUB

SUB MoveSlime
  FOR n = 1 TO MAXDROPS
    IF slime(n).state THEN
      slime(n).y = slime(n).y + 1.8 + wave * .12
      IF slime(n).y > TRACTORY + 3 AND ABS(slime(n).x - tractorX!) < 13 THEN
        slime(n).state = 0: stuck = 40
        PLAY "MB T200 O1 L16 E D C"
      ELSEIF slime(n).y > TRACTORY + 14 THEN
        slime(n).state = 0
      END IF
    END IF
  NEXT
END SUB

SUB MoveTractor (pressed)
  IF stuck THEN
    stuck = stuck - 1
  ELSE
    IF fingerX THEN
      driving = SGN(fingerX - tractorX!)
      IF ABS(fingerX - tractorX!) < DRIVESPEED THEN driving = 0: fingerX = 0
    END IF
    tractorX! = tractorX! + driving * DRIVESPEED
    IF driving > 0 THEN facing = 0
    IF driving < 0 THEN facing = 1
    IF tractorX! < 13 THEN tractorX! = 13: driving = 0
    IF tractorX! > 306 THEN tractorX! = 306: driving = 0
    IF pressed = SPACEBAR OR pressed = UPKEY OR pressed = TAP THEN
      FOR n = 1 TO MAXSHOTS
        IF shot(n).state = 0 THEN
          shot(n).state = 1
          shot(n).x = tractorX!: shot(n).y = TRACTORY - 2
          shot(n).dx = driving * 1.3: shot(n).dy = -FLING           ' A driving tractor flings aslant
          SOUND 250, .4: SOUND 400, .4
          EXIT FOR
        END IF
      NEXT
    END IF
  END IF
END SUB

SUB MoveVisitors
  FOR g = 1 TO 3
    angle!(g) = angle!(g) + .03 + wave * .0025
    IF entry(g) > 0 THEN entry(g) = entry(g) - 2    ' A new flock comes down from above
  NEXT
  diveWait = diveWait - 1
  FOR n = 1 TO MAXVISITORS
    SELECT CASE visitor(n).doing
      CASE FLYING
        g = visitor(n).group
        PlaceInFigure angle!(g) - visitor(n).place * .4, x!, y!
        visitor(n).x = x!: visitor(n).y = y! - entry(g)
        IF diveWait <= 0 AND entry(g) = 0 AND RND < .1 THEN
          p = INT(RND * PUMPKINS) + 1
          IF IsFreePumpkin(p) THEN
            visitor(n).doing = DIVING: visitor(n).prey = p
            diveWait = 95 - wave * 9
            SOUND 500, .5: SOUND 700, .5: SOUND 900, .5
          END IF
        ELSEIF RND < .002 + wave * .0006 AND visitor(n).y > 20 THEN
          FOR i = 1 TO MAXDROPS
            IF slime(i).state = 0 THEN slime(i).state = 1: slime(i).x = visitor(n).x: slime(i).y = visitor(n).y + 8: EXIT FOR
          NEXT
        END IF
      CASE DIVING
        p = visitor(n).prey
        dx! = pumpkin(p).x - visitor(n).x: dy! = pumpkin(p).y - 12 - visitor(n).y
        away! = SQR(dx! * dx! + dy! * dy!)
        speed! = 1.5 + wave * .12
        IF away! < 2 THEN
          visitor(n).doing = LIFTING: pumpkin(p).state = CARRIED
          SOUND 300, 1: SOUND 400, 1
        ELSE
          visitor(n).x = visitor(n).x + dx! / away! * speed!: visitor(n).y = visitor(n).y + dy! / away! * speed!
        END IF
      CASE LIFTING
        p = visitor(n).prey
        visitor(n).y = visitor(n).y - .8 - wave * .06
        visitor(n).x = visitor(n).x + SIN(visitor(n).y / 9) * 1.1
        IF visitor(n).x < 9 THEN visitor(n).x = 9
        IF visitor(n).x > 310 THEN visitor(n).x = 310
        pumpkin(p).x = visitor(n).x: pumpkin(p).y = visitor(n).y + 12
        IF visitor(n).y < -4 THEN   ' Away with it
          visitor(n).doing = GONE: visitorsLeft = visitorsLeft - 1
          pumpkin(p).state = GONE: pumpkinsLeft = pumpkinsLeft - 1
          PLAY "MB T160 O3 L16 E C < A"
          ShowNumbers
        END IF
    END SELECT
  NEXT
END SUB

' Does this pumpkin still lie in the field, and is nobody after it?
FUNCTION IsFreePumpkin (p)
  IsFreePumpkin = pumpkin(p).state = GROWING
  FOR i = 1 TO MAXVISITORS
    IF visitor(i).doing >= DIVING AND visitor(i).prey = p THEN IsFreePumpkin = 0
  NEXT
END FUNCTION

' Another flock, if there is room for it.
SUB NewFlock
  g = flocksOut MOD 3 + 1
  FOR n = 1 TO MAXVISITORS
    IF visitor(n).doing = FLYING AND visitor(n).group = g THEN EXIT SUB
    IF visitor(n).doing = GONE THEN room = room + 1
  NEXT
  IF room < FLOCK THEN EXIT SUB
  FOR n = 1 TO MAXVISITORS
    IF visitor(n).doing = GONE AND place < FLOCK THEN
      visitor(n).doing = FLYING: visitor(n).group = g: visitor(n).place = place
      visitor(n).x = 160: visitor(n).y = -20
      place = place + 1
    END IF
  NEXT
  angle!(g) = RND * 6.28: entry(g) = 130
  flocksOut = flocksOut + 1: flocksLeft = flocksLeft - 1
END SUB

' Waits until this many seconds have gone by since the last time it was called.
SUB Pace (seconds!)
  STATIC last#
  DO: LOOP WHILE TIMER >= last# AND TIMER < last# + seconds!
  last# = TIMER
END SUB

SUB PlayGame (answer)
  score& = 0
  DrawFarm
  PlantPumpkins
  FOR wave = 1 TO WAVES
    PlayWave answer
    IF answer = ESC THEN
      IF score& > best& THEN best& = score&: SaveBest
      EXIT SUB
    END IF
    IF pumpkinsLeft = 0 THEN GameOver 0, answer: EXIT SUB
    WaveBonus
  NEXT
  wave = WAVES
  GameOver -1, answer
END SUB

SUB PlayWave (answer)
  answer = 0
  SetUpWave
  ShowNumbers
  DO
    frame = (frame + 1) MOD 8000
    ReadKeys pressed
    IF pressed = ESC THEN answer = ESC: EXIT SUB
    IF pressed = 80 OR pressed = 112 THEN           ' The letter P
      COLOR 14: Center 11, " Paused ": PCOPY 1, 0
      DO: LOOP UNTIL ReadKey
      driving = 0
    END IF
    flockWait = flockWait - 1
    ' When the sky is empty, the next flock doesn't wait
    IF visitorsLeft = flocksLeft * FLOCK AND flockWait > 20 THEN flockWait = 20
    IF flocksLeft > 0 AND flockWait <= 0 THEN NewFlock: flockWait = 330 - wave * 20
    MoveTractor pressed
    MoveShots
    MoveVisitors
    MoveSlime
    MovePumpkins
    DrawAll
    IF intro < 70 THEN
      intro = intro + 1
      COLOR 15: Center 11, "Wave" + STR$(wave) + ": " + figure$((wave - 1) MOD WAVES + 1)
    END IF
    PCOPY 1, 0
    Pace .033
  LOOP UNTIL visitorsLeft = 0 OR pumpkinsLeft = 0
  FOR i = 1 TO 50                   ' Let the last one fall
    MoveTractor 0: MoveShots: MovePumpkins: DrawAll: PCOPY 1, 0: Pace .033
  NEXT
END SUB

SUB PlantPumpkins
  FOR n = 1 TO PUMPKINS
    pumpkin(n).state = GROWING
    pumpkin(n).x = 16 + (n - .5) * 288 / PUMPKINS + INT(RND * 7) - 3
    pumpkin(n).home = FIELDTOP + 6 + (n MOD 2) * 11
    pumpkin(n).y = pumpkin(n).home
  NEXT
  pumpkinsLeft = PUMPKINS
END SUB

' Puts a picture on page 1, but only the ones that are wholly on the screen.
SUB PutPicture (x, y, n)
  IF x < 0 OR x > 304 OR y < 8 OR y > 183 THEN EXIT SUB
  PUT (x, y), pic(0, n + MASKS), AND
  PUT (x, y), pic(0, n), OR
END SUB

' The number of the key that was pressed: 0 for none, and 1000 more for arrows and the like. A finger or the
' mouse arrives as the touch of a light pen, and gives TAP.
FUNCTION ReadKey
  k$ = INKEY$
  IF LEN(k$) = 1 THEN ReadKey = ASC(k$)
  IF LEN(k$) = 2 THEN ReadKey = 1000 + ASC(RIGHT$(k$, 1))
  IF LEN(k$) = 0 THEN IF PEN(0) THEN ReadKey = TAP
END FUNCTION

' Finds out where the tractor should go. An arrow key moves it for as long as it's down: port 96 of the
' keyboard gives a key's number plus 128 when it comes up. (Left is 75 and Right is 77.) A finger leads it.
SUB ReadKeys (pressed)
  code = INP(96)
  IF code = 75 + 128 AND driving = -1 THEN driving = 0
  IF code = 77 + 128 AND driving = 1 THEN driving = 0
  pressed = 0
  DO
    k = ReadKey
    SELECT CASE k
      CASE LEFTKEY: driving = -1: fingerX = 0
      CASE RIGHTKEY: driving = 1: fingerX = 0
      CASE DOWNKEY: driving = 0: fingerX = 0
      CASE IS > 0: pressed = k
    END SELECT
    IF k = TAP THEN touching = -1
  LOOP WHILE k
  IF touching THEN fingerX = PEN(4) + 1: touching = PEN(3)
END SUB

SUB ReadPictures
  DIM part$(15)
  RESTORE Pictures
  FOR n = 1 TO 5
    FOR y = 0 TO 15: READ part$(y): NEXT
    SELECT CASE n
      CASE 1, 2                     ' The visitors look different in every wave
        FOR i = 0 TO WAVES - 1
          MakePicture part$(), VISITORPIC + i * 2 + n - 1, VAL(MID$("101311 91412", i * 2 + 1, 2)), 0
        NEXT
      CASE 3: MakePicture part$(), PUMPKINPIC, 0, 0
      CASE 4                        ' The tractor drives both ways
        MakePicture part$(), TRACTORPIC, 0, 0
        MakePicture part$(), TRACTORPIC + 1, 0, -1
      CASE 5: MakePicture part$(), TURNIPPIC, 0, 0
    END SELECT
  NEXT
  CLS
END SUB

' Turns the picture in part$ into a sprite and its mask.
SUB MakePicture (part$(), n, coat, mirrored)
  wide = LEN(part$(0))
  LINE (0, 0)-(60, 16), 0, BF
  LINE (30, 0)-(30 + wide - 1, 15), 15, BF
  FOR y = 0 TO 15
    FOR x = 0 TO wide - 1
      from = x: IF mirrored THEN from = wide - 1 - x
      dot$ = MID$(part$(y), from + 1, 1)
      IF dot$ <> "." AND dot$ <> " " THEN
        colour = coat: IF dot$ <> "x" THEN colour = VAL("&H" + dot$)
        PSET (x, y), colour
        PSET (30 + x, y), 0
      END IF
    NEXT
  NEXT
  GET (0, 0)-(wide - 1, 15), pic(0, n)
  GET (30, 0)-(30 + wide - 1, 15), pic(0, n + MASKS)
END SUB

SUB SetUpWave
  FOR n = 1 TO MAXVISITORS: visitor(n).doing = GONE: NEXT
  FOR n = 1 TO MAXSHOTS: shot(n).state = 0: NEXT
  FOR n = 1 TO MAXDROPS: slime(n).state = 0: NEXT
  FOR n = 1 TO MAXPUFFS: puffTime(n) = 0: NEXT
  flocksLeft = 1 + (wave + 1) \ 2: flocksOut = 0
  visitorsLeft = flocksLeft * FLOCK
  diveWait = 150
  tractorX! = 160: driving = 0: facing = 0: stuck = 0
  touching = 0: fingerX = 0
END SUB

SUB ShowNumbers
  SCREEN 7, , 2, 0
  COLOR 10
  LOCATE 1, 2: PRINT "Score"; : LOCATE 1, 17: PRINT "Wave"; : LOCATE 1, 29: PRINT "Best";
  LOCATE 25, 2: PRINT "Pumpkins"; : LOCATE 25, 26: PRINT "Visitors";
  COLOR 15
  LOCATE 1, 7: PRINT score&; : LOCATE 1, 21: PRINT wave;
  LOCATE 1, 33: IF score& > best& THEN PRINT score&;  ELSE PRINT best&;
  LOCATE 25, 10: PRINT pumpkinsLeft; : LOCATE 25, 34: PRINT visitorsLeft;
  SCREEN 7, , 1, 0
END SUB

SUB TitleScreen (answer)
  DIM word(3000)
  CLS
  BigText "ALIENS", 40, 40, 5
  GET (40, 40)-(279, 79), word
  wave = 2
  DrawFarm
  PlantPumpkins
  SetUpWave
  NewFlock
  SCREEN 7, , 2, 0
  PUT (40, 14), word, OR
  SCREEN 7, , 1, 0
  DO WHILE ReadKey: LOOP
  DO                                ' A flock flies its figure behind the words
    frame = (frame + 1) MOD 8000
    diveWait = 100
    MoveVisitors
    FOR n = 1 TO MAXDROPS: slime(n).state = 0: NEXT
    DrawAll
    COLOR 15: Center 9, "They have come for the pumpkins!"
    COLOR 7: Center 11, CHR$(27) + " " + CHR$(26) + " drive   " + CHR$(25) + " stop   Space fling"
    COLOR 11: Center 13, "Enter starts   Esc leaves"
    IF best& > 0 THEN COLOR 14: Center 25, "Best score" + STR$(best&)
    PCOPY 1, 0
    Pace .033
    answer = ReadKey
  LOOP UNTIL answer = ENTER OR answer = SPACEBAR OR answer = ESC OR answer = TAP
END SUB

' Points for the pumpkins that are still there.
SUB WaveBonus
  FOR n = 1 TO PUMPKINS
    IF pumpkin(n).state THEN
      score& = score& + 25
      AddPuff pumpkin(n).x, pumpkin(n).y
      SOUND 300 + n * 40, .7
      ShowNumbers
      FOR i = 1 TO 4: DrawAll: PCOPY 1, 0: Pace .033: NEXT
    END IF
  NEXT
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "ALIENS.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "ALIENS.DAT" FOR INPUT AS #1
  IF NOT EOF(1) THEN INPUT #1, best&
  CLOSE #1
END SUB

SUB SaveBest
  OPEN "ALIENS.DAT" FOR OUTPUT AS #1
  PRINT #1, best&
  CLOSE #1
END SUB
