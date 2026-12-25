' Title: Racer
' Kind: Arcade
' About: Dodge the traffic and reach the sea before the fuel runs out.
' Keys: Left and Right steer, Up drives faster, Down slower. Esc goes back.
' Touch: Hold a finger on the road, and the car follows it. Up drives faster, Down slower. Buttons: up, down
DEFINT A-Z

' Things to try: change these numbers.
CONST BURN = 85           ' How fast the fuel goes. 60 is easy, 110 is hard
CONST CANFUEL = 22        ' What a can gives, out of 100
CONST TOPGEAR = 6         ' The highest gear
CONST TRAFFIC = 3         ' Pixels that the other cars drive in a frame

CONST ROADW = 480         ' The road's part of the screen. The dashboard is to its right
CONST STRIP = 8           ' The road is drawn in strips of this height
CONST STAGES = 5, CARS = 5, TREES = 6
CONST FRAME = .04         ' Seconds for each picture

' Sprites
CONST MYCAR = 0, REDCAR = 1, BLUECAR = 2, PINKCAR = 3, TRUCK = 4, TREE = 5, CAN = 6

TYPE ThingType
  at AS LONG              ' How far along the road it is
  kind AS INTEGER
  lane AS SINGLE          ' -1 is the left edge of the road, 1 the right one
  x AS INTEGER
END TYPE

DIM SHARED art(560, 6), mask(560, 6), wide(6), high(6)
DIM SHARED middle(127), half(127)                 ' The road's middle and half its width in every strip
DIM SHARED car(1 TO CARS) AS ThingType, plant(1 TO TREES) AS ThingType, fuelcan AS ThingType
DIM SHARED dist&, stageEnd&, stageStart&, lastRow&, stage, stage$
DIM SHARED px!, sideways!, speed!, gear, fuel!, passed, crashes, clock!, bend!, roadHalf!, wantBend, wantHalf
DIM SHARED held(127), tap, pressed$, goalX        ' goalX is where the finger wants to go: 0 is nowhere
DIM SHARED note$, noteTime

RANDOMIZE TIMER
SCREEN 9, , 1, 0          ' Draw on page 1 and show page 0
PEN ON
CLS
MakeSprites
PALETTE 3, 3: PALETTE 6, 36: PALETTE 8, 56: PALETTE 9, 25: PALETTE 11, 59
PALETTE 12, 36: PALETTE 13, 45: PALETTE 14, 54: PALETTE 10, 18

DO WHILE Title
  DO
    IF Drive THEN again = PlayAgain ELSE again = 0
  LOOP WHILE again
LOOP
SCREEN 0: WIDTH 80, 25: CLS
PRINT "You park the car and take out the key. Bye."
END

' The name, length, width and bends of each stage, and its colours: ground twice, trees dark and light.
StageData:
DATA "Green Hills",  7000, 125,  35,  2, 34, 16, 18
DATA "Hot Desert",   8000, 115,  55, 46, 38, 16,  2
DATA "Autumn Wood",  8500, 108,  70,  6, 34, 36, 52
DATA "Snowy Pass",   9000, 100,  85, 63, 15, 16,  2
DATA "Sea Road",     9500,  92, 100, 62, 46,  2, 18

' C is the car's own colour, and a dot lets the road show through.
CarArt:
DATA 13, 17
DATA "....CCCCC....", "..CCCCCCCCC..", ".ECCCCCCCCCE.", "00CCCCCCCCC00", "00CCCCCCCCC00", "00CC33333CC00"
DATA "..C3BBBBB3C..", "..C3333333C..", "..CCCCCCCCC..", "..C3CCCCC3C..", "..C3CCCCC3C..", "..CCCCCCCCC.."
DATA "00CC33333CC00", "00C3333333C00", "00CCCCCCCCC00", ".66CCCCCCC66.", "..CCCCCCCCC.."
TruckArt:
DATA 13, 23
DATA "..999999999..", ".E999999999E.", "0993BBBBB3990", "0993333333990", "..999999999..", "....88888....", "7777777777777"
DATA "7FFFFFFFFFFF7", "7FFFFFFFFFFF7", "7F666666666F7", "7FFFFFFFFFFF7", "7F666666666F7", "7FFFFFFFFFFF7", "7F666666666F7"
DATA "7FFFFFFFFFFF7", "7F666666666F7", "7FFFFFFFFFFF7", "7FFFFFFFFFFF7", "7777777777777", "0077777777700", "0077777777700"
DATA "0066777776600", "..777777777.."
TreeArt:
DATA 14, 13
DATA ".....4444.....", "...44555544...", "..4555555554..", ".455555555554.", ".455455555554.", "45555555455554", "45545555555544"
DATA "45555554555544", ".455555555544.", ".445545555444.", "..4444554444..", "....444444....", "......66......"
CanArt:
DATA 11, 12
DATA ".66666..66.", "666666666..", "66FFFFF666.", "6666666666.", "66FFFFFF66.", "66F6666666.", "66FFFF6666.", "66F6666666."
DATA "66F6666666.", "66F6666666.", "6666666666.", ".00000000.."

' The road ahead: a new strip for each STRIP pixels, out of two waves.
SUB AddRoad
  DO WHILE lastRow& < dist& \ STRIP + 75
    lastRow& = lastRow& + 1
    IF bend! < wantBend THEN bend! = bend! + .3
    IF roadHalf! > wantHalf THEN roadHalf! = roadHalf! - .25
    i = lastRow& AND 127
    middle(i) = 240 + bend! * (.62 * SIN(lastRow& / 27) + .4 * SIN(lastRow& / 11.3))
    half(i) = roadHalf!
  LOOP
END SUB

' After the race. True for another go.
FUNCTION PlayAgain
  DO WHILE KeyOrTap$ <> "": LOOP
  DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
  PlayAgain = (k$ <> CHR$(27))
END FUNCTION

' Writes text in big letters: prints it small first, reads the dots there and draws each as a block.
SUB BigText (text$, x, y, size, c)
  w = LEN(text$) * 8
  DIM dot(w, 13)
  COLOR 15: LOCATE 8, 11: PRINT text$;
  FOR j = 0 TO 13: FOR i = 0 TO w - 1: dot(i, j) = POINT(80 + i, 98 + j): NEXT i, j
  LINE (80, 98)-STEP(w, 13), 0, BF
  FOR j = 0 TO 13: FOR i = 0 TO w - 1
    IF dot(i, j) > 0 THEN LINE (x + i * size, y + j * size)-STEP(size - 1, size - 1), c, BF
  NEXT i, j
END SUB

SUB Center (row, text$, c)
  COLOR c
  LOCATE row, 31 - LEN(text$) \ 2: PRINT text$;
END SUB

SUB CrashNow (x, y)
  FOR i = 1 TO 9
    DrawRoad
    FOR j = 1 TO 14
      a! = RND * 6.283: far = i * 4 + RND * 8
      IF RND < .5 THEN c = 14 ELSE c = 6
      CIRCLE (x + COS(a!) * far, y + SIN(a!) * far * .7), 9 - i * .7, c
      PAINT STEP(0, 0), c
    NEXT
    PCOPY 1, 0
    IF i = 1 THEN SOUND 70, 5
    t# = TIMER: WaitUntil t# + .05
  NEXT
  crashes = crashes + 1
  fuel! = fuel! - 5
  speed! = 0: sideways! = 0: gear = 2: goalX = 0
  px! = middle((dist& + 80) \ STRIP AND 127)
END SUB

' What stays the same on the right: the words and the frames.
SUB Dashboard
  LINE (ROADW, 0)-(639, 349), 0, BF
  LINE (ROADW + 3, 3)-(636, 346), 8, B
  LINE (ROADW + 5, 5)-(634, 344), 8, B
  Label 2, "R A C E R", 14
  Label 5, "Fuel", 7
  LINE (499, 71)-(621, 82), 7, B
  Label 8, "Gear", 7
  Label 20, CHR$(27) + " " + CHR$(26) + "  steer", 7
  Label 21, CHR$(24) + "    faster", 7
  Label 22, CHR$(25) + "    slower", 7
  Label 23, "Esc  stop", 7
END SUB

SUB DashNumbers
  full = fuel!: IF full < 0 THEN full = 0
  LINE (500, 72)-(500 + full * 1.2, 81), 10 + 4 * (full < 25), BF
  IF full < 100 THEN LINE (501 + full * 1.2, 72)-(620, 81), 0, BF
  FOR i = 1 TO TOPGEAR
    IF i <= gear THEN c = 11 ELSE c = 8
    LINE (480 + i * 20, 130 - i * 2)-STEP(14, 2 + i * 2), c, BF
  NEXT
  Label 12, stage$ + "  ", 15
  ' The way to go, as a small road.
  way = 120& * (dist& + 80 - stageStart&) \ (stageEnd& - stageStart&)
  IF way > 120 THEN way = 120
  LINE (500, 173)-(620, 181), 8, BF
  LINE (614, 173)-(620, 181), 15, BF
  LINE (500 + way * .93, 172)-STEP(6, 10), 14, BF
  Label 15, "Passed" + STR$(passed) + "  ", 7
  Label 16, "Time" + STR$(INT(clock!)) + "  ", 7
END SUB

SUB DrawRoad
  ' The ground, in bands that move with the road
  band = dist& MOD 98
  FOR i = 0 TO 4
    y1 = i * 98 + band - 98
    y2 = y1 + 48
    IF y1 < 0 THEN y1 = 0
    IF y2 >= 0 AND y1 < 350 THEN LINE (0, y1)-(ROADW - 1, y2), 1, BF
    y1 = i * 98 + band - 49: y2 = y1 + 48
    IF y1 < 0 THEN y1 = 0
    IF y2 >= 0 AND y1 < 350 THEN LINE (0, y1)-(ROADW - 1, y2), 2, BF
  NEXT
  ' The road, with a kerb on both sides
  first& = dist& \ STRIP
  slip = dist& MOD STRIP
  goal& = stageEnd& \ STRIP
  FOR i = 0 TO 350 \ STRIP + 1
    row& = first& + i
    n = row& AND 127
    m = middle(n): h = half(n)
    y = 350 - STRIP - i * STRIP + slip
    IF (row& AND 7) < 4 THEN c = 6 ELSE c = 15
    LINE (m - h, y)-(m + h, y + STRIP - 1), 8, BF
    LINE (m - h - 7, y)-STEP(7, STRIP - 1), c, BF
    LINE (m + h, y)-STEP(7, STRIP - 1), c, BF
    IF (row& AND 7) < 4 THEN
      LINE (m - h \ 3 - 1, y)-STEP(2, STRIP - 1), 7, BF
      LINE (m + h \ 3 - 1, y)-STEP(2, STRIP - 1), 7, BF
    END IF
    IF row& >= goal& AND row& < goal& + 3 THEN
      FOR x = m - h TO m + h - 8 STEP 20
        LINE (x - 10 * ((row& AND 1) = 1), y)-STEP(9, STRIP - 1), 15, BF
      NEXT
    END IF
  NEXT
  FOR i = 1 TO TREES
    y = 350 - (plant(i).at - dist&)
    IF plant(i).x >= 0 THEN PutSprite TREE, plant(i).x, y
  NEXT
  IF fuelcan.at > 0 THEN PutSprite CAN, LaneX(fuelcan.at, fuelcan.lane, 11), 350 - (fuelcan.at - dist&)
  FOR i = 1 TO CARS
    y = 350 - (car(i).at - dist&)
    IF y > -60 AND y < 350 THEN PutSprite car(i).kind, LaneX(car(i).at, car(i).lane, 13), y
  NEXT
END SUB

' One race, from the first stage to the sea or an empty tank. False when Esc stops it.
FUNCTION Drive
  StartRoad 1
  Dashboard
  fuel! = 100: gear = 3: passed = 0: crashes = 0: clock! = 0
  ERASE held
  Tell stage$, 60
  began# = TIMER
  DO
    t# = TIMER
    ReadKeys
    IF pressed$ = CHR$(27) THEN Drive = 0: EXIT FUNCTION
    MoveAll

    ' My own car
    here = (dist& + 65) \ STRIP AND 127
    limit! = gear * 2.6
    IF ABS(px! - middle(here)) > half(here) - 4 THEN
      IF limit! > 4 THEN limit! = 4
      IF speed! > 4 THEN SOUND 50, .5
    END IF
    IF fuel! <= 0 THEN limit! = 0
    IF speed! < limit! THEN speed! = speed! + .25 ELSE speed! = speed! - .35
    IF speed! < 0 THEN speed! = 0
    steer = held(75) - held(77)
    IF tap <> 0 THEN steer = SGN(tap): tap = tap - SGN(tap)
    IF steer <> 0 THEN goalX = 0
    IF goalX > 0 THEN                             ' To the finger. The car still slides a little when nobody steers.
      off! = goalX - px! - sideways! * 2.6
      IF ABS(off!) > 6 THEN steer = SGN(off!) ELSE IF NOT PEN(3) AND ABS(sideways!) < 1 THEN goalX = 0
    END IF
    sideways! = sideways! * .72 + steer * 2.6
    IF speed! < 1 THEN sideways! = 0
    px! = px! + sideways!
    IF px! < 16 THEN px! = 16
    IF px! > ROADW - 17 THEN px! = ROADW - 17

    ' A car, a truck or a tree in the way?
    hit = 0
    FOR i = 1 TO CARS
      y = 350 - (car(i).at - dist&)
      IF y > 270 - high(car(i).kind) + 3 AND y < 270 + 30 THEN
        x = LaneX(car(i).at, car(i).lane, 13)
        IF ABS(x + 13 - px!) < 23 THEN hit = i
      END IF
    NEXT
    FOR i = 1 TO TREES
      y = 350 - (plant(i).at - dist&)
      IF y > 250 AND y < 295 AND ABS(plant(i).x + 14 - px!) < 22 AND plant(i).x >= 0 THEN hit = CARS + i
    NEXT
    IF hit > 0 THEN
      DrawRoad
      CrashNow INT(px!), 285
      IF hit <= CARS THEN NewCar hit ELSE plant(hit - CARS).x = -1
      fresh = 25
    END IF
    y = 350 - (fuelcan.at - dist&)
    IF y > 244 AND y < 304 AND ABS(LaneX(fuelcan.at, fuelcan.lane, 11) + 11 - px!) < 26 THEN
      fuel! = fuel! + CANFUEL: IF fuel! > 100 THEN fuel! = 100
      fuelcan.at = 0: NewCan
      PLAY "MB T240 L32 O4 C E G"
      Tell "Fuel!", 20
    END IF

    ' The finish of a stage
    IF dist& + 80 > stageEnd& THEN
      IF stage = STAGES THEN won = -1: EXIT DO
      stage = stage + 1
      NextStage
      fuel! = fuel! + 20: IF fuel! > 100 THEN fuel! = 100
      Tell "Next: " + stage$, 60
      PLAY "MB T200 L16 O4 C E G > C"
    END IF

    DrawRoad
    ' After a crash the car blinks for a moment.
    IF fresh > 0 THEN fresh = fresh - 1
    IF fresh MOD 4 < 2 THEN PutSprite MYCAR, INT(px!) - 13, 270 + INT(RND * 2)
    IF noteTime > 0 THEN noteTime = noteTime - 1: Center 4, " " + note$ + " ", 15
    fuel! = fuel! - (.3 + speed! / 13) * BURN / 1000
    IF fuel! < 25 AND n MOD 12 = 0 THEN SOUND 900, .6
    clock! = TIMER - began#
    n = n + 1: IF n MOD 4 = 1 THEN DashNumbers
    PCOPY 1, 0
    IF fuel! <= 0 AND speed! < .2 THEN EXIT DO
    WaitUntil t# + FRAME
  LOOP

  LINE (60, 90)-(420, 240), 0, BF
  LINE (64, 93)-(416, 237), 15, B
  IF won THEN
    BigText "THE SEA!", 144, 106, 3, 11
    Center 12, "You made it, with" + STR$(INT(fuel!)) + "% of the fuel left.", 15
    PLAY "MB T180 L8 O3 C E G > C P8 < G > L4 C"
  ELSE
    BigText "NO FUEL", 156, 106, 3, 14
    part = 100& * (dist& - stageStart&) \ (stageEnd& - stageStart&)
    IF part > 99 THEN part = 99
    Center 12, "Stage" + STR$(stage) + " of" + STR$(STAGES) + "," + STR$(part) + "% done.", 15
    PLAY "MB T140 L8 O3 E D C < A"
  END IF
  Center 13, "Cars passed:" + STR$(passed) + "   Crashes:" + STR$(crashes) + "   Time:" + STR$(INT(clock!)), 7
  Center 16, "Enter drives again, Esc goes back", 14
  PCOPY 1, 0
  Drive = -1
END FUNCTION

' A key, or Enter for a tap anywhere. A tap or a click arrives as the touch of a light pen.
FUNCTION KeyOrTap$
  KeyOrTap$ = INKEY$
  IF PEN(0) THEN KeyOrTap$ = CHR$(13)
END FUNCTION

SUB Label (row, text$, c)
  COLOR c: LOCATE row, 63: PRINT text$;
END SUB

' Where a thing that is this far along, in this lane, is on the screen
FUNCTION LaneX (at&, lane!, halfWide)
  n = at& \ STRIP AND 127
  LaneX = middle(n) + lane! * (half(n) - 24) - halfWide
END FUNCTION

SUB MakeSprites
  RESTORE CarArt: ReadSprite MYCAR, 14
  RESTORE CarArt: ReadSprite REDCAR, 12
  RESTORE CarArt: ReadSprite BLUECAR, 9
  RESTORE CarArt: ReadSprite PINKCAR, 13
  RESTORE TruckArt: ReadSprite TRUCK, 0
  RESTORE TreeArt: ReadSprite TREE, 0
  RESTORE CanArt: ReadSprite CAN, 0
END SUB

' The road goes by, the traffic drives on, and what is behind us comes back in front.
SUB MoveAll
  dist& = dist& + INT(speed!)
  AddRoad
  FOR i = 1 TO CARS
    car(i).at = car(i).at + TRAFFIC
    y& = car(i).at - dist&
    IF y& < -10 THEN passed = passed + 1: NewCar i
    IF y& > 1600 THEN NewCar i
  NEXT
  FOR i = 1 TO TREES
    IF plant(i).at < dist& - 5 THEN NewTree i
  NEXT
  IF fuelcan.at < dist& - 5 THEN NewCan
END SUB

SUB NewCan
  fuelcan.at = dist& + 1300 + INT(RND * 700)
  fuelcan.lane = INT(RND * 3) - 1
END SUB

' Puts a car behind the last one, so that there is always a way between them.
SUB NewCar (n)
  far& = dist& + 420
  FOR i = 1 TO CARS
    IF i <> n AND car(i).at > far& AND car(i).at < dist& + 1500 THEN far& = car(i).at
  NEXT
  car(n).at = far& + 170 - stage * 8 + INT(RND * 90)
  car(n).kind = 1 + INT(RND * 4)
  car(n).lane = (INT(RND * 3) - 1) * .95
END SUB

SUB NewTree (n)
  far& = dist& + 380
  FOR i = 1 TO TREES
    IF plant(i).at > far& THEN far& = plant(i).at
  NEXT
  plant(n).at = far& + 15 + INT(RND * 90)
  plant(n).x = -1
  IF plant(n).at \ STRIP + 1 > lastRow& THEN plant(n).at = dist& + 380
  i = plant(n).at \ STRIP AND 127
  IF RND < .5 THEN
    free = middle(i) - half(i) - 52
    IF free > 0 THEN plant(n).x = INT(RND * free)
  ELSE
    free = ROADW - 40 - (middle(i) + half(i) + 22)
    IF free > 0 THEN plant(n).x = ROADW - 30 - INT(RND * free)
  END IF
END SUB

' Reads the stage's DATA line and takes its colours. The road gets narrower and starts to wind from here on.
SUB NextStage
  RESTORE StageData
  FOR i = 1 TO stage
    READ stage$, length, wantHalf, wantBend, c1, c2, c3, c4
  NEXT
  PALETTE 1, c1: PALETTE 2, c2: PALETTE 4, c3: PALETTE 5, c4
  stageStart& = stageEnd&
  stageEnd& = stageStart& + length
END SUB

' Draws a sprite: the mask cuts a hole in the picture, and the art fills it. PUT gives an error when a part of it is off
' the screen, so at the top and the bottom only the rows that are on it are drawn. The array starts with the width and
' the height, and then come the rows, so a "smaller" sprite can start at any row.
SUB PutSprite (n, x, y)
  skip = 0: rows = high(n)
  IF y < 0 THEN skip = -y
  IF y + rows > 350 THEN rows = 350 - y
  rows = rows - skip
  IF rows <= 0 OR skip >= high(n) THEN EXIT SUB
  s = skip * ((wide(n) + 7) \ 8) * 2
  a1 = mask(s, n): a2 = mask(s + 1, n): b1 = art(s, n): b2 = art(s + 1, n)
  mask(s, n) = wide(n): mask(s + 1, n) = rows
  art(s, n) = wide(n): art(s + 1, n) = rows
  PUT (x, y + skip), mask(s, n), AND
  PUT (x, y + skip), art(s, n), OR
  mask(s, n) = a1: mask(s + 1, n) = a2: art(s, n) = b1: art(s + 1, n) = b2
END SUB

SUB ReadKeys
  pressed$ = ""
  DO
    k$ = INKEY$
    IF k$ <> "" THEN pressed$ = k$
    IF LEN(k$) = 2 THEN
      SELECT CASE ASC(RIGHT$(k$, 1))
        CASE 75: tap = -4         ' A tap steers for 4 frames
        CASE 77: tap = 4
        CASE 72: IF gear < TOPGEAR THEN gear = gear + 1
        CASE 80: IF gear > 1 THEN gear = gear - 1
      END SELECT
    END IF
  LOOP UNTIL k$ = "" OR k$ = CHR$(27)
  IF PEN(0) THEN IF PEN(1) < ROADW THEN goalX = PEN(1) + 1
  IF PEN(3) AND goalX > 0 THEN goalX = PEN(4) + 1
  IF goalX > ROADW - 17 THEN goalX = ROADW - 17
END SUB

' Reads a picture from DATA: a letter or digit for each dot is its colour, from 0 to F. Every dot gets 2 by 2 pixels.
SUB ReadSprite (n, own)
  READ w, h
  DIM row$(h)
  FOR j = 0 TO h - 1: READ row$(j): NEXT
  wide(n) = w * 2: high(n) = h * 2
  FOR layer = 0 TO 1
    LINE (0, 0)-(40, 60), 15 * (1 - layer), BF
    FOR j = 0 TO h - 1: FOR i = 0 TO w - 1
      d$ = MID$(row$(j), i + 1, 1)
      IF d$ <> "." THEN
        c = VAL("&H" + d$)
        IF d$ = "C" THEN c = own
        LINE (i * 2, j * 2)-STEP(1, 1), c * layer, BF
      END IF
    NEXT i, j
    IF layer = 0 THEN
      GET (0, 0)-(w * 2 - 1, h * 2 - 1), mask(0, n)
    ELSE
      GET (0, 0)-(w * 2 - 1, h * 2 - 1), art(0, n)
    END IF
  NEXT
END SUB

SUB StartRoad (n)
  dist& = 0: lastRow& = -1: stageEnd& = 0
  bend! = 0: roadHalf! = 140
  stage = n
  NextStage
  AddRoad
  FOR i = 1 TO CARS: car(i).at = 0: NEXT
  FOR i = 1 TO CARS: NewCar i: NEXT
  FOR i = 1 TO TREES: plant(i).at = i * 60: plant(i).x = 20 + 410 * (i AND 1): NEXT
  NewCan
  px! = 240: sideways! = 0: speed! = 0: tap = 0: goalX = 0
END SUB

SUB Tell (text$, frames)
  note$ = text$: noteTime = frames
END SUB

' The first screen: the car drives by itself behind the title. False for Esc.
FUNCTION Title
  DIM big(7800)
  CLS
  BigText "RACER", 13, 23, 7, 0
  BigText "RACER", 9, 19, 7, 14
  GET (0, 14)-(290, 118), big
  StartRoad 1
  Dashboard
  gear = 3: fuel! = 100: passed = 0: clock! = 0
  DO
    t# = TIMER
    speed! = 6
    MoveAll
    px! = middle((dist& + 65) \ STRIP AND 127) + 26
    IF dist& + 700 > stageEnd& THEN StartRoad stage MOD STAGES + 1
    DrawRoad
    PutSprite MYCAR, INT(px!) - 13, 270
    PUT (95, 50), big, PSET
    LINE (95, 50)-(385, 154), 15, B
    Center 13, " Five stages, one tank of fuel. Pick up the red cans! ", 15
    Center 18, " Enter starts, Esc stops ", 14
    passed = 0
    DashNumbers
    PCOPY 1, 0
    WaitUntil t# + FRAME
    k$ = KeyOrTap$
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
  Title = (k$ <> CHR$(27))
END FUNCTION

' Waits, and watches the keyboard's port at the same time: it gives a key's number when the key goes down, and 128 more
' when it comes up. That is how a held arrow can steer without a break.
SUB WaitUntil (t#)
  DO
    scan = INP(&H60)
    IF scan < 128 THEN held(scan) = -1 ELSE held(scan - 128) = 0
  LOOP WHILE TIMER < t#
END SUB
