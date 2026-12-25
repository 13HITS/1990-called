' Title: Balloon Mail
' Kind: Arcade
' About: Deliver the mail by balloon: only the wind knows the way.
' Keys: Up heats the air, Down lets it out, Space drops a sack of letters, P pauses. Esc leaves.
' Touch: Tap the height where you want to fly. Tap the balloon to drop a sack.
DEFINT A-Z

' Things to try: gentler winds, a bigger target, more sacks, or a balloon that rises faster.
CONST DAYS = 5
CONST FIRSTPATCHES = 3              ' So many holes can be mended
CONST SPARESACKS = 5                ' More sacks than letters are wanted
CONST TARGET = 32                   ' A sack may land so far from the middle of a village
CONST BREEZE = .7                   ' The wind on the first day. Each day adds .12
CONST HEATING = .05, LETTINGOUT = .05, COOLING = .011

CONST LEFTEDGE = 64, RIGHTEDGE = 575, SKYTOP = 30, LANDEND = 319      ' The picture on the stamp
CONST LAYERS = 4, LAYERHIGH = 53    ' Each height has a wind of its own
CONST VILLAGES = 5, MAXSACKS = 3, MAXBIRDS = 2, MAXSTORMS = 2, CLOUDS = 6
CONST MAXTHINGS = 24
CONST SKY = 1                       ' In the drawings of the sprites this colour is left out
CONST BALLOONPIC = 1, CLOUDPIC = 2, STORMPIC = 4, SACKPIC = 5, BIRDPIC = 6, FLAGPIC = 10, FLASHPIC = 12, MASKS = 12
CONST UPKEY = 1072, DOWNKEY = 1080, ENTER = 13, ESC = 27, SPACEBAR = 32, TAP = 2000

TYPE Flier
  x AS SINGLE                       ' The top left corner of its picture
  y AS SINGLE
  dx AS SINGLE
  state AS INTEGER                  ' 0 for none
  clock AS INTEGER
END TYPE

DIM SHARED balloon AS Flier, sack(MAXSACKS) AS Flier, bird(MAXBIRDS) AS Flier, storm(MAXSTORMS) AS Flier, cloud(CLOUDS) AS Flier
DIM SHARED pic(470, 24), picWide(12), picHigh(12)
DIM SHARED under(470, MAXTHINGS), thingX(MAXTHINGS), thingY(MAXTHINGS), things, covered
DIM SHARED wind!(LAYERS), wanted!(LAYERS), ground(639), villageX(VILLAGES), asks(VILLAGES)
DIM SHARED rise!, burning, letting, safe, patches, sacks, letters, wantedLetters
DIM SHARED touching, fingerY        ' The height where a finger wants the balloon, or 0
DIM SHARED day, dayName$(DAYS), skyColour(DAYS), score&, best&, frame

RANDOMIZE TIMER
PLAY "MB"                           ' Let sounds play while the game goes on
FOR i = 1 TO DAYS: READ dayName$(i), skyColour(i): NEXT
SCREEN 9, , 1, 0                    ' Draw on page 1. PCOPY shows it when it's ready
PEN ON
LoadBest
SetColours
MakePictures
DO
  TitleScreen answer
  IF answer = ESC THEN EXIT DO
  DO
    PlayGame answer
  LOOP UNTIL answer = ESC
LOOP
SCREEN 0: WIDTH 80
PRINT "Thanks for flying with the Balloon Mail. Your best score was"; best&

' The days, and the colour of the sky on each, as a number for PALETTE from 0 to 63.
DATA "Monday", 43, "Tuesday", 59, "Wednesday", 15, "Thursday", 27, "Friday", 46
' All sixteen colours: white paper, sky, haze, cloud shadow, red, dark red, brown, grey, the album page,
' blue ink, light, middle and dark green, orange, yellow, black
Colours:
DATA 63, 43, 31, 7, 36, 4, 20, 56, 32, 1, 50, 18, 2, 38, 54, 0

' Draws the stamp with its picture: the land and the villages.
SUB DrawStamp
  LINE (0, 0)-(639, 349), 8, BF
  LINE (16, 6)-(623, 343), 0, BF
  FOR x = 16 TO 624 STEP 12         ' The holes along its edges
    CIRCLE (x, 6), 4, 8: PAINT (x, 6), 8: CIRCLE (x, 343), 4, 8: PAINT (x, 343), 8
  NEXT
  FOR y = 6 TO 343 STEP 9
    CIRCLE (16, y), 4, 8: PAINT (16, y), 8: CIRCLE (623, y), 4, 8: PAINT (623, y), 8
  NEXT
  things = 0
  LINE (LEFTEDGE, SKYTOP)-(RIGHTEDGE, LANDEND), SKY, BF
  FOR y = 0 TO 5: LINE (LEFTEDGE, 206 + y * y)-(RIGHTEDGE, 206 + y * y), 2: NEXT
  LINE (LEFTEDGE, 232)-(RIGHTEDGE, LANDEND), 2, BF
  FOR x = LEFTEDGE TO RIGHTEDGE     ' Far hills, and near ones in three greens
    LINE (x, 246 - 14 * SIN(x / 60) - 6 * SIN(x / 23))-(x, LANDEND), 12
    LINE (x, ground(x))-(x, LANDEND), 11
    LINE (x, ground(x))-(x, ground(x) + 1), 10
    LINE (x, 311 + 5 * SIN(x / 40 + 2))-(x, LANDEND), 10
  NEXT
  FOR i = 1 TO 26                   ' Trees
    x = LEFTEDGE + 8 + INT(RND * 496): y = 296 + INT(RND * 14)
    CIRCLE (x, y), 5, 12: PAINT (x, y), 12: LINE (x, y + 4)-(x, y + 8), 6
  NEXT
  FOR n = 1 TO VILLAGES: DrawVillage n: NEXT
  LINE (LEFTEDGE - 1, SKYTOP - 1)-(RIGHTEDGE + 1, LANDEND + 1), 9, B
END SUB

SUB DrawHouse (x, y, wide, high, wall, roof)
  LINE (x, y - high)-(x + wide, y), wall, BF
  LINE (x, y - high)-(x + wide, y), 7, B
  FOR i = 0 TO wide \ 2 + 1: LINE (x - 2 + i, y - high - i * .8)-(x + wide + 2 - i, y - high - i * .8), roof: NEXT
  LINE (x + wide \ 2 - 2, y - 6)-(x + wide \ 2 + 2, y), 6, BF
  LINE (x + 3, y - high + 3)-(x + 5, y - high + 6), 9, BF: LINE (x + wide - 5, y - high + 3)-(x + wide - 3, y - high + 6), 9, BF
END SUB

' Every village has something that you know it by.
SUB DrawVillage (n)
  x = villageX(n): y = ground(x) + 1
  LINE (x - TARGET, y)-(x + TARGET, y + 3), 14, BF  ' The square where the sacks should land
  SELECT CASE n
    CASE 1                          ' A church
      DrawHouse x - 26, y - 1, 16, 12, 0, 4
      LINE (x + 8, y - 34)-(x + 18, y - 1), 0, BF: LINE (x + 8, y - 34)-(x + 18, y - 1), 7, B
      FOR i = 0 TO 6: LINE (x + 7 + i, y - 36 - i * 2)-(x + 19 - i, y - 35 - i * 2), 5, BF: NEXT
      LINE (x + 12, y - 28)-(x + 14, y - 24), 9, BF
    CASE 2                          ' A windmill
      DrawHouse x + 8, y - 1, 16, 11, 13, 5
      FOR i = 0 TO 26: LINE (x - 20 + i \ 6, y - 1 - i)-(x - 6 - i \ 6, y - 1 - i), 6: NEXT
      LINE (x - 26, y - 40)-(x, y - 16), 0: LINE (x, y - 40)-(x - 26, y - 16), 0
      LINE (x - 26, y - 38)-(x, y - 14), 7: LINE (x, y - 38)-(x - 26, y - 14), 7
    CASE 3                          ' A castle
      LINE (x - 20, y - 20)-(x + 20, y - 1), 3, BF
      FOR i = -20 TO 16 STEP 8: LINE (x + i, y - 24)-(x + i + 4, y - 20), 3, BF: NEXT
      LINE (x - 24, y - 34)-(x - 14, y - 1), 7, BF: LINE (x + 14, y - 34)-(x + 24, y - 1), 7, BF
      FOR i = 0 TO 6
        LINE (x - 25 + i, y - 35 - i)-(x - 13 - i, y - 35 - i), 9
        LINE (x + 13 + i, y - 35 - i)-(x + 25 - i, y - 35 - i), 9
      NEXT
      LINE (x - 4, y - 11)-(x + 4, y - 1), 6, BF
    CASE 4                          ' Three red roofs
      DrawHouse x - 28, y - 1, 15, 11, 14, 4: DrawHouse x - 7, y - 1, 15, 15, 0, 4: DrawHouse x + 14, y - 1, 14, 10, 13, 4
    CASE 5                          ' A farm
      DrawHouse x - 24, y - 1, 24, 15, 5, 7
      LINE (x + 10, y - 26)-(x + 20, y - 1), 3, BF: CIRCLE (x + 15, y - 26), 5, 3: PAINT (x + 15, y - 28), 3
  END SELECT
END SUB

' Prints on the paper around the picture.
SUB DrawNumbers
  COLOR 9
  LOCATE 2, 9: PRINT dayName$(day); SPC(10 - LEN(dayName$(day)));
  PRINT "Letters"; letters; "of"; wantedLetters; "  Sacks"; sacks; "  ";
  COLOR 4: LOCATE 2, 46: PRINT "Patches"; patches; : LOCATE 2, 60: PRINT "Score"; score&; "  ";
  COLOR 9
  LOCATE 24, 9: PRINT "BALLOON MAIL"; : LOCATE 24, 60
  IF score& > best& THEN PRINT "Best"; score&;  ELSE PRINT "Best"; best&;
END SUB

' Arrows beside the picture show the winds.
SUB DrawWinds
  FOR n = 1 TO LAYERS
    LOCATE VAL(MID$(" 5 9 1216", n * 2 - (n > 2) * 1 - 1, 2)), 4
    arrow = 26: COLOR 4: IF wind!(n) < 0 THEN arrow = 27: COLOR 9
    many = INT(ABS(wind!(n)) * 2 + .7): IF many > 4 THEN many = 4
    IF many < 1 THEN many = 1
    PRINT STRING$(many, arrow); SPACE$(4 - many);
  NEXT
END SUB

' Takes everything that moves off page 1 again, in the opposite order.
SUB TakeAway
  FOR n = things TO 1 STEP -1
    PUT (thingX(n), thingY(n)), under(0, n), PSET
  NEXT
  things = 0
END SUB

' Puts a picture on page 1, and keeps what was there before.
SUB PutThing (x, y, n)
  IF things = MAXTHINGS OR x < 24 OR x + picWide(n) > 616 OR y < SKYTOP OR y + picHigh(n) > LANDEND THEN EXIT SUB
  things = things + 1
  thingX(things) = x: thingY(things) = y
  GET (x, y)-(x + picWide(n) - 1, y + picHigh(n) - 1), under(0, things)
  PUT (x, y), pic(0, n + MASKS), AND
  PUT (x, y), pic(0, n), OR
  ' What leaves the picture slides under the paper
  IF x < LEFTEDGE - 1 THEN LINE (x, y)-(LEFTEDGE - 2, y + picHigh(n) - 1), 0, BF: covered = -1
  IF x + picWide(n) > RIGHTEDGE + 2 THEN LINE (RIGHTEDGE + 2, y)-(x + picWide(n) - 1, y + picHigh(n) - 1), 0, BF
END SUB

SUB DrawAll
  frame = (frame + 1) MOD 8000
  covered = 0
  FOR i = 1 TO CLOUDS: PutThing INT(cloud(i).x), INT(cloud(i).y), CLOUDPIC + i MOD 2: NEXT
  FOR i = 1 TO VILLAGES             ' A flag waves where they wait for a letter
    IF asks(i) THEN PutThing villageX(i) - 6, ground(villageX(i)) - 65, FLAGPIC + (frame \ 6) MOD 2
  NEXT
  FOR i = 1 TO MAXSTORMS
    IF storm(i).state THEN
      PutThing INT(storm(i).x), INT(storm(i).y), STORMPIC
      IF storm(i).clock < 12 THEN PutThing INT(storm(i).x) + 14, INT(storm(i).y) + 18, FLASHPIC
    END IF
  NEXT
  FOR i = 1 TO MAXSACKS
    IF sack(i).state THEN PutThing INT(sack(i).x), INT(sack(i).y), SACKPIC
  NEXT
  IF safe MOD 6 < 4 THEN PutThing INT(balloon.x), INT(balloon.y), BALLOONPIC
  FOR i = 1 TO MAXBIRDS
    IF bird(i).state THEN PutThing INT(bird(i).x), INT(bird(i).y), BIRDPIC + (bird(i).dx < 0) * -2 + (frame \ 6) MOD 2
  NEXT
  IF covered THEN DrawWinds
  IF burning > 0 AND safe MOD 6 < 4 THEN               ' The flame is inside the picture of the balloon, so it goes away with it
    LINE (balloon.x + 18, balloon.y + 35)-(balloon.x + 20, balloon.y + 28 + RND * 4), 14, BF
    LINE (balloon.x + 21, balloon.y + 35)-(balloon.x + 21, balloon.y + 30 + RND * 4), 13
  END IF
END SUB

' Shows how the week went, and waits for Enter or Esc.
SUB GameOver (won, why$, answer)
  IF score& > best& THEN best& = score&: SaveBest: record = -1
  DrawNumbers
  LINE (176, 88)-(463, 227), 0, BF
  LINE (176, 88)-(463, 227), 4, B: LINE (179, 90)-(460, 225), 9, B
  IF won THEN PLAY "MB T160 O3 L8 C E G > C < G > L4 C" ELSE PLAY "MB T110 O2 L8 E D C < L4 G"
  COLOR 4: Center 9, why$
  COLOR 15: Center 11, "Score" + STR$(score&)
  IF record THEN COLOR 12: Center 12, "Your best week yet"
  COLOR 9: Center 14, "Enter  again    Esc  leave"
  PCOPY 1, 0
  FOR i = 1 TO 12: Pace .05: NEXT
  DO WHILE ReadKey: LOOP            ' Forget the keys from before
  DO: answer = ReadKey: LOOP UNTIL answer = ENTER OR answer = ESC OR answer = TAP
  IF answer = TAP AND ABS(PEN(6) - 14) < 2 AND PEN(7) > 41 THEN answer = ESC           ' On "Esc  leave"
  things = 0
END SUB

SUB Center (row, text$)
  LOCATE row, 41 - LEN(text$) \ 2
  PRINT text$;
END SUB

' Keeps the drawing at the top left as picture n, and makes its mask. The sky is left out.
SUB KeepPicture (n, wide, high)
  picWide(n) = wide: picHigh(n) = high
  FOR y = 0 TO high - 1
    FOR x = 0 TO wide - 1
      IF POINT(x, y) = SKY THEN PSET (x, y), 0: PSET (100 + x, y), 15 ELSE PSET (100 + x, y), 0
    NEXT
  NEXT
  GET (0, 0)-(wide - 1, high - 1), pic(0, n)
  GET (100, 0)-(100 + wide - 1, high - 1), pic(0, n + MASKS)
  LINE (0, 0)-(160, 70), SKY, BF
END SUB

SUB MakePictures
  LINE (0, 0)-(639, 349), SKY, BF
  FOR y = 0 TO 33                   ' The balloon, with stripes that bend around it
    half! = 19 * SQR(1 - ((y - 15) / 18.5) ^ 2): IF y > 15 THEN half! = half! * (1 - (y - 15) / 60)
    FOR x = -INT(half!) TO INT(half!)
      stripe = INT(3 * ATN(x / (half! + .5) * 2) + 10)
      colour = 4: IF stripe MOD 2 THEN colour = 14
      IF x > half! * .7 THEN colour = 13 - (colour = 4) * -8
      PSET (20 + x, y), colour
    NEXT
  NEXT
  LINE (14, 33)-(16, 38), 15: LINE (26, 33)-(24, 38), 15
  LINE (14, 38)-(26, 45), 6, BF: LINE (14, 38)-(26, 39), 13, BF: LINE (18, 41)-(22, 43), 0, BF
  KeepPicture BALLOONPIC, 40, 46

  FOR n = 0 TO 2                    ' Two clouds, and one with thunder in it
    colour = 0: shade = 3: IF n = 2 THEN colour = 7: shade = 15
    FOR layer = 0 TO 1
      IF layer THEN c = colour ELSE c = shade
      CIRCLE (11 + n, 11 - layer), 9, c: PAINT (11 + n, 11 - layer), c
      CIRCLE (22, 8 - layer + n), 10, c: PAINT (22, 8 - layer + n), c
      CIRCLE (31 - n, 11 - layer), 8, c: PAINT (31 - n, 11 - layer), c
    NEXT
    KeepPicture CLOUDPIC + n, 40, 18
  NEXT

  FOR x = -8 TO 8                   ' A sack on a parachute
    LINE (9 + x, 7 - SQR(64 - x * x) * .8)-(9 + x, 7), 4 + (ABS(x) \ 3 MOD 2) * -4
  NEXT
  LINE (1, 7)-(7, 15), 15: LINE (17, 7)-(11, 15), 15
  LINE (5, 14)-(13, 21), 6, BF: LINE (7, 16)-(11, 19), 0, BF
  KeepPicture SACKPIC, 18, 22

  FOR way = 0 TO 1                  ' A stork, with its wings up and down, both ways
    FOR flap = 0 TO 1
      FOR i = 0 TO 5
        Dash way, 8 + i, 9 + i \ 3, 22 - i, 9 + i \ 3, 0
      NEXT
      Dash way, 20, 9, 27, 7, 0: Dash way, 27, 7, 35, 8, 4: Dash way, 27, 8, 34, 8, 4
      Dash way, 25, 6, 28, 7, 0: Dash way, 0, 12, 10, 11, 4: Dash way, 2, 13, 11, 12, 4
      FOR i = 0 TO 6
        top = 1: IF flap THEN top = 17
        Dash way, 11 + i, 10, 6 + i, top, 0
        IF i < 3 THEN Dash way, 8 + i, (10 + top) \ 2, 6 + i, top, 15
      NEXT
      KeepPicture BIRDPIC + way * 2 + flap, 36, 19
    NEXT
  NEXT

  FOR n = 0 TO 1                    ' A flag
    LINE (1, 0)-(2, 63), 15, BF
    FOR x = 0 TO 17
      y = 2 + 2 * SIN(x / 3 + n * 3)
      LINE (3 + x, y)-(3 + x, y + 12), 4: LINE (3 + x, y + 5)-(3 + x, y + 7), 0
    NEXT
    KeepPicture FLAGPIC + n, 22, 64
  NEXT
  LINE (6, 0)-(1, 14), 14: LINE -(8, 14), 14: LINE -(2, 30), 14                 ' Lightning
  LINE (7, 0)-(2, 14), 14: LINE (9, 14)-(2, 30), 14
  KeepPicture FLASHPIC, 12, 31

  FOR n = 1 TO VILLAGES             ' Every village stands on level ground, with a hill or a dip before the next
    villageX(n) = 112 + (n - 1) * 103
    high = 282 + (n * 5) MOD 3 * 5: nextHigh = 282 + (n * 5 + 5) MOD 3 * 5
    FOR x = 0 TO 102
      u! = 0: IF x > 38 THEN u! = (x - 38) / 26: IF u! > 1 THEN u! = 1
      at = villageX(n) + x
      slope! = high + (nextHigh - high) * (1 - COS(u! * 3.1416)) / 2
      IF at <= RIGHTEDGE THEN ground(at) = slope! - 7 * SIN(u! * 3.1416) * SGN(n MOD 2 - .5)
    NEXT
  NEXT
  FOR x = LEFTEDGE TO villageX(1): ground(x) = ground(villageX(1)): NEXT
END SUB

' A line in the picture of a bird, mirrored when it flies the other way.
SUB Dash (way, x1, y1, x2, y2, colour)
  IF way THEN LINE (35 - x1, y1)-(35 - x2, y2), colour ELSE LINE (x1, y1)-(x2, y2), colour
END SUB

' Which wind blows at this height?
FUNCTION LayerAt (y!)
  n = INT((y! - SKYTOP) / LAYERHIGH) + 1
  IF n < 1 THEN n = 1
  IF n > LAYERS THEN n = LAYERS
  LayerAt = n
END FUNCTION

SUB MoveBalloon
  rise! = rise! + COOLING
  IF burning > 0 THEN
    burning = burning - 1: rise! = rise! - HEATING
    IF PLAY(0) < 1 THEN SOUND 80 + INT(RND * 50), .5
  END IF
  IF letting > 0 THEN letting = letting - 1: rise! = rise! + LETTINGOUT
  rise! = rise! * .985
  balloon.dx = balloon.dx + (wind!(LayerAt(balloon.y + 23)) - balloon.dx) * .04
  balloon.x = balloon.x + balloon.dx: balloon.y = balloon.y + rise!
  IF balloon.x < LEFTEDGE + 2 THEN balloon.x = LEFTEDGE + 2: balloon.dx = 0
  IF balloon.x > RIGHTEDGE - 42 THEN balloon.x = RIGHTEDGE - 42: balloon.dx = 0
  IF balloon.y < SKYTOP + 1 THEN balloon.y = SKYTOP + 1: rise! = 0
  low = ground(INT(balloon.x) + 20) - 45
  IF balloon.y >= low THEN          ' It stands on the ground. In a village they take the letter from the basket
    balloon.y = low: balloon.dx = 0: IF rise! > 0 THEN rise! = 0
    Deliver balloon.x + 20!, 0
  END IF
  IF safe > 0 THEN safe = safe - 1
END SUB

' A letter arrives at this place. Does somebody wait for it here?
SUB Deliver (x!, bySack)
  FOR n = 1 TO VILLAGES
    IF asks(n) <> 0 AND ABS(x! - villageX(n)) <= TARGET THEN
      asks(n) = 0
      letters = letters + 1
      score& = score& + 100 + (TARGET - ABS(x! - villageX(n))) * 2
      IF bySack = 0 THEN score& = score& + 50
      PLAY "MB T220 O4 L16 C E G > C"
      AskForPost
      DrawNumbers
      EXIT SUB
    END IF
  NEXT
  IF bySack THEN SOUND 110, 2       ' It's lost in the fields, or nobody wanted it here
END SUB

' Two villages at a time put up their flags, as long as letters are wanted.
SUB AskForPost
  waiting = 0
  FOR n = 1 TO VILLAGES: waiting = waiting - asks(n): NEXT
  DO WHILE waiting < 2 AND letters + waiting < wantedLetters
    n = INT(RND * VILLAGES) + 1
    IF asks(n) = 0 AND ABS(villageX(n) - balloon.x - 20) > 60 THEN asks(n) = -1: waiting = waiting + 1
  LOOP
END SUB

SUB MoveOthers
  FOR n = 1 TO LAYERS
    IF RND < .003 THEN              ' The wind changes its mind, but never its direction from one layer to the next
      wanted!(n) = SGN(wanted!(n)) * (BREEZE + .12 * (day - 1)) * (.5 + RND)
    END IF
    wind!(n) = wind!(n) + (wanted!(n) - wind!(n)) * .02
  NEXT
  IF frame MOD 30 = 0 THEN DrawWinds
  FOR i = 1 TO CLOUDS
    cloud(i).x = cloud(i).x + wind!(LayerAt(cloud(i).y + 8))
    IF cloud(i).x < 24 THEN cloud(i).x = 576
    IF cloud(i).x > 576 THEN cloud(i).x = 24
  NEXT
  FOR i = 1 TO MAXSTORMS
    IF storm(i).state THEN
      storm(i).x = storm(i).x + wind!(LayerAt(storm(i).y + 8)) * .8
      IF storm(i).x < 24 THEN storm(i).x = 576
      IF storm(i).x > 576 THEN storm(i).x = 24
      storm(i).clock = storm(i).clock - 1
      IF storm(i).clock = 11 THEN SOUND 50, 2: SOUND 40, 3
      IF storm(i).clock < 0 THEN storm(i).clock = 100 + INT(RND * 90)
      reach = 14: IF storm(i).clock < 12 THEN reach = 42            ' The lightning reaches farther down
      IF ABS(storm(i).x - balloon.x) < 30 AND storm(i).y < balloon.y + 34 AND storm(i).y + reach > balloon.y THEN Hurt
    END IF
  NEXT
  FOR i = 1 TO MAXBIRDS
    IF bird(i).state THEN
      bird(i).x = bird(i).x + bird(i).dx: bird(i).y = bird(i).y + SIN(bird(i).x / 25) * .6
      IF bird(i).x < 24 OR bird(i).x > 579 THEN bird(i).state = 0: bird(i).clock = 100 + INT(RND * 160)
      IF ABS(bird(i).x - balloon.x) < 28 AND ABS(bird(i).y + 9 - balloon.y - 16) < 20 THEN Hurt
    ELSEIF day > i * 2 - 1 THEN     ' No storks on Monday
      bird(i).clock = bird(i).clock - 1
      IF bird(i).clock <= 0 THEN
        bird(i).state = 1: bird(i).x = 26: bird(i).dx = 1.7 + day * .15
        IF RND < .5 THEN bird(i).x = 577: bird(i).dx = -bird(i).dx
        bird(i).y = SKYTOP + 14 + RND * 170
        SOUND 1200, .5: SOUND 1500, .5: SOUND 1200, .5
      END IF
    END IF
  NEXT
  FOR i = 1 TO MAXSACKS
    IF sack(i).state THEN
      sack(i).dx = sack(i).dx + (wind!(LayerAt(sack(i).y + 10)) - sack(i).dx) * .08
      sack(i).x = sack(i).x + sack(i).dx: sack(i).y = sack(i).y + 1.3
      IF sack(i).x < LEFTEDGE THEN sack(i).x = LEFTEDGE
      IF sack(i).x > RIGHTEDGE - 18 THEN sack(i).x = RIGHTEDGE - 18
      IF sack(i).y + 22 >= ground(INT(sack(i).x) + 9) THEN
        sack(i).state = 0
        Deliver sack(i).x + 9!, -1
      END IF
    END IF
  NEXT
END SUB

' A hole in the balloon. It's mended at once, but patches are few.
SUB Hurt
  IF safe > 0 THEN EXIT SUB
  safe = 90: patches = patches - 1: rise! = rise! + .8
  PLAY "MB T200 O2 L16 G E C < G"
  DrawNumbers
END SUB

SUB DropSack
  IF sacks = 0 OR balloon.y > 226 THEN SOUND 150, 1: EXIT SUB
  FOR i = 1 TO MAXSACKS
    IF sack(i).state = 0 THEN
      sack(i).state = 1: sack(i).dx = balloon.dx
      sack(i).x = balloon.x + 11: sack(i).y = balloon.y + 40
      sacks = sacks - 1
      SOUND 700, .5: SOUND 500, .5
      DrawNumbers
      EXIT SUB
    END IF
  NEXT
END SUB

' Waits until this many seconds have gone by since the last time it was called.
SUB Pace (seconds!)
  STATIC last#
  DO: LOOP WHILE TIMER >= last# AND TIMER < last# + seconds!
  last# = TIMER
END SUB

SUB PlayGame (answer)
  score& = 0: patches = FIRSTPATCHES
  FOR day = 1 TO DAYS
    SetUpDay
    PlayDay why$, answer
    IF answer = ESC THEN
      IF score& > best& THEN best& = score&: SaveBest
      EXIT SUB
    END IF
    IF why$ <> "" THEN GameOver 0, why$, answer: EXIT SUB
    score& = score& + 25 * sacks
    IF patches < 5 THEN patches = patches + 1
    DrawNumbers
    COLOR 4: Center 9, " The mail has arrived. Good night! "
    PCOPY 1, 0
    PLAY "MB T200 O3 L16 C E G > C E L8 G"
    FOR i = 1 TO 36: Pace .05: NEXT
  NEXT
  day = DAYS
  GameOver -1, "IT'S THE WEEKEND!", answer
END SUB

' A day ends when all the letters have come, or when there is no more hope. Then why$ says why.
SUB PlayDay (why$, answer)
  answer = 0: why$ = ""
  DO
    ReadKeys pressed
    SELECT CASE pressed
      CASE ESC: answer = ESC: EXIT SUB
      CASE SPACEBAR: DropSack
      CASE 80, 112                  ' The letter P
        PCOPY 1, 0                  ' Only on the page that you see, so that nothing is left of it
        SCREEN 9, , 0, 0
        COLOR 4: Center 12, " Paused "
        DO: LOOP UNTIL ReadKey
        SCREEN 9, , 1, 0
        burning = 0: letting = 0
    END SELECT
    TakeAway
    MoveBalloon
    MoveOthers
    DrawAll
    PCOPY 1, 0
    IF intro < 90 THEN              ' Written on the picture that you see only, too
      intro = intro + 1
      SCREEN 9, , 0, 0
      COLOR 4: Center 11, " " + dayName$(day) + ":" + STR$(wantedLetters) + " letters "
      SCREEN 9, , 1, 0
    END IF
    Pace .033
    inTheAir = 0
    FOR i = 1 TO MAXSACKS: inTheAir = inTheAir + sack(i).state: NEXT
    IF patches = 0 THEN why$ = "TOO MANY HOLES"
    ' Without sacks you can still land in a village. Give up only on the ground
    IF sacks = 0 AND inTheAir = 0 AND letters < wantedLetters THEN stranded = stranded + 1 ELSE stranded = 0
    IF stranded > 1500 THEN why$ = "NO MORE SACKS"
  LOOP UNTIL letters = wantedLetters OR why$ <> ""
END SUB

' The number of the key that was pressed: 0 for none, and 1000 more for arrows and the like. A finger or the
' mouse arrives as the touch of a light pen, and gives TAP.
FUNCTION ReadKey
  k$ = INKEY$
  IF LEN(k$) = 1 THEN ReadKey = ASC(k$)
  IF LEN(k$) = 2 THEN ReadKey = 1000 + ASC(RIGHT$(k$, 1))
  IF LEN(k$) = 0 THEN IF PEN(0) THEN ReadKey = TAP
END FUNCTION

' The burner and the vent work for as long as their keys are down: port 96 of the keyboard gives a key's
' number plus 128 when it comes up. (Up is 72 and Down is 80.) Buttons on a screen give nothing there, so
' then each touch is a short burst.
SUB ReadKeys (pressed)
  code = INP(96)
  IF code = 72 + 128 THEN burning = 0
  IF code = 80 + 128 THEN letting = 0
  pressed = 0
  DO
    k = ReadKey
    SELECT CASE k
      CASE UPKEY: burning = 14: IF code THEN burning = 2000
        letting = 0: fingerY = 0
      CASE DOWNKEY: letting = 14: IF code THEN letting = 2000
        burning = 0: fingerY = 0
      CASE TAP                      ' On the balloon it drops a sack. Anywhere else it shows how high to fly
        touching = ABS(PEN(1) - balloon.x - 20) > 36 OR ABS(PEN(2) - balloon.y - 23) > 36
        IF touching = 0 THEN pressed = SPACEBAR
      CASE IS > 0: pressed = k
    END SELECT
  LOOP WHILE k
  IF touching THEN fingerY = PEN(5) + 1: touching = PEN(3)
  IF fingerY THEN                   ' Short bursts bring the balloon there, and keep it there
    want! = (fingerY - balloon.y - 23) * .03
    IF rise! > want! + .12 THEN burning = 5: letting = 0
    IF rise! < want! - .12 THEN letting = 2: burning = 0
  END IF
END SUB

SUB SetColours
  RESTORE Colours
  FOR i = 0 TO 15
    READ colour
    PALETTE i, colour
  NEXT
END SUB

SUB SetUpDay
  PALETTE SKY, skyColour(day)
  DrawStamp
  way = 1: IF RND < .5 THEN way = -1
  FOR n = 1 TO LAYERS               ' From one height to the next, the wind blows the other way
    wanted!(n) = way * (BREEZE + .12 * (day - 1)) * (.6 + RND * .7)
    wind!(n) = wanted!(n): way = -way
  NEXT
  FOR i = 1 TO CLOUDS
    cloud(i).x = 30 + RND * 530: cloud(i).y = SKYTOP + 8 + ((i - 1) MOD LAYERS) * LAYERHIGH + RND * 24
  NEXT
  FOR i = 1 TO MAXBIRDS: bird(i).state = 0: bird(i).clock = 120 + i * 130: NEXT
  FOR i = 1 TO MAXSTORMS            ' A thundercloud from Wednesday on, and two on Friday
    storm(i).state = (day > i * 2) * -1
    storm(i).x = 60 + RND * 480: storm(i).y = SKYTOP + 12 + (i * 2 - 2 + INT(RND * 2)) * LAYERHIGH
    storm(i).clock = 100 + i * 40
  NEXT
  FOR i = 1 TO MAXSACKS: sack(i).state = 0: NEXT
  FOR n = 1 TO VILLAGES: asks(n) = 0: NEXT
  letters = 0: wantedLetters = 3 + day: sacks = wantedLetters + SPARESACKS
  balloon.x = 300: balloon.y = 120: balloon.dx = 0: rise! = 0
  burning = 0: letting = 0: safe = 60
  touching = 0: fingerY = 0
  AskForPost
  DrawNumbers
  DrawWinds
END SUB

SUB TitleScreen (answer)
  day = 1
  SetUpDay
  LINE (LEFTEDGE - 20, 14)-(RIGHTEDGE + 20, 27), 0, BF
  LOCATE 24, 9: PRINT SPACE$(63);
  LOCATE 1, 1: COLOR 15: PRINT "BALLOON MAIL";
  FOR y = 2 TO 12                   ' Big letters, made of the small ones
    FOR x = 0 TO 95
      IF POINT(x, y) = 15 THEN LINE (82 + x * 5, 34 + y * 4)-STEP(4, 3), 4 + (x \ 8 MOD 2) * 5, BF
    NEXT
  NEXT
  LINE (0, 0)-(100, 5), 8, BF: LINE (0, 0)-(15, 20), 8, BF: LINE (16, 6)-(120, 15), 0, BF
  FOR x = 16 TO 124 STEP 12: CIRCLE (x, 6), 4, 8: PAINT (x, 6), 8: NEXT
  FOR y = 6 TO 15 STEP 9: CIRCLE (16, y), 4, 8: PAINT (16, y), 8: NEXT
  LINE (104, 98)-(535, 208), 0, BF: LINE (104, 98)-(535, 208), 9, B
  COLOR 15
  Center 9, "Each height has a wind of its own."
  Center 10, "Choose yours, and drop the mail where a flag waves."
  COLOR 9
  Center 12, CHR$(24) + "  hot air      " + CHR$(25) + "  let it out      Space  drop"
  COLOR 4: Center 14, "Enter starts.  Esc leaves."
  IF best& > 0 THEN COLOR 9: LOCATE 24, 9: PRINT "Best score"; best&;
  FOR i = 1 TO CLOUDS: cloud(i).y = 212 + i * 2: NEXT       ' Not in front of the words
  balloon.x = 490: balloon.y = 214
  DO WHILE ReadKey: LOOP
  DO
    TakeAway
    day = 1
    burning = 0: IF balloon.y > 222 THEN burning = 1
    MoveBalloon
    IF balloon.y < 211 THEN balloon.y = 211: rise! = .1
    safe = 0
    DrawAll
    PCOPY 1, 0
    Pace .033
    answer = ReadKey
  LOOP UNTIL answer = ENTER OR answer = SPACEBAR OR answer = ESC OR answer = TAP
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "BALLOON.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "BALLOON.DAT" FOR INPUT AS #1
  IF NOT EOF(1) THEN INPUT #1, best&
  CLOSE #1
END SUB

SUB SaveBest
  OPEN "BALLOON.DAT" FOR OUTPUT AS #1
  PRINT #1, best&
  CLOSE #1
END SUB
