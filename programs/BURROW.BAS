' Title: Home to the Burrow
' Kind: Arcade
' About: A rabbit's way home through meadow, marsh, road, railway and wheat.
' Keys: Arrow keys hop, Space leaps over two squares for a carrot, P pauses. Esc leaves.
' Touch: Tap beside, above or below the rabbit to hop that way. Space leaps, for a carrot. Buttons: space
DEFINT A-Z

' Things to try: more hearts, slower traffic, leaves that carry you longer, or another order of the way (below).
CONST DAYS = 3
CONST FIRSTHEARTS = 4
CONST FIRSTCARROTS = 1
CONST TRAFFIC = 1.3                 ' How fast the cars are, in dots for each picture. It grows every day
CONST SINKTIME = 40                 ' How many pictures a leaf in the marsh carries the rabbit
CONST WARNING = 60                  ' How long the signal blinks before a train comes

CONST COLUMNS = 100, ROWS = 9       ' The whole way, in squares of 16 dots
CONST SECTIONS = 5, SECTIONWIDE = 18, FIRSTCOLUMN = 4
CONST VIEWTOP = 8, PLAYTOP = 24, PLAYEND = 167
CONST GRASS = 0, BUSH = 1, RAILS = 2, WATER = 3, LEAF = 4, ROAD = 5, WHEAT = 6, STUBBLE = 7, HOLE = 8
CONST MAXLANES = 8, MAXSINKING = 12
CONST SIDEPIC = 1, MIRRORPIC = 2, FRONTPIC = 3, BACKPIC = 4, FOXPIC = 5, CARROTPIC = 7, MASKS = 7
CONST LEFTKEY = 1075, RIGHTKEY = 1077, UPKEY = 1072, DOWNKEY = 1080, ENTER = 13, ESC = 27, SPACEBAR = 32, TAP = 2000

DIM SHARED land(COLUMNS, ROWS), carrotAt(COLUMNS, ROWS)
DIM SHARED leftPart(12810), rightPart(12810), partWide, viewed, activePage, camera
DIM SHARED pic(70, 14), wayName$(SECTIONS), way$
DIM SHARED laneColumn(MAXLANES), laneSpeed!(MAXLANES), laneShift!(MAXLANES), laneGap(MAXLANES), lanes
DIM SHARED track(2), trackDoing(2), trackClock(2), trainY!(2), trainGoes(2), tracks
DIM SHARED foxX!, foxRow, foxGoes, foxFrom, foxTo
DIM SHARED cutX, cutY!, cutGoes, cutSide, cutFrom, cutTo
DIM SHARED sinkColumn(MAXSINKING), sinkRow(MAXSINKING), sinkClock(MAXSINKING)
DIM SHARED column, row, hopTime, hopLong, hopX, hopY, leaping, facing, wish, holding, touching
DIM SHARED farthest, hearts, carrots, score&, best&, day, frame

RANDOMIZE TIMER
PLAY "MB"                           ' Let sounds play while the game goes on
' The whole way is drawn once, side by side on pages 2 to 6. For each picture the piece around the rabbit
' is copied from there to page 1, everything that moves is put on top, and PCOPY shows it.
SCREEN 7, , 1, 0
PEN ON
LoadBest
activePage = 1
ReadPictures
DO
  TitleScreen answer
  IF answer = ESC THEN EXIT DO
  DO
    PlayGame answer
  LOOP UNTIL answer = ESC
LOOP
SCREEN 0: WIDTH 80
PRINT "Thanks for playing Home to the Burrow. Your best score was"; best&

' The way on each day: M meadow, R road, S marsh, T railway tracks, W wheat field.
Ways:
DATA "MRSTW", "TSWRM", "WRTMS"

' The rabbit from the side and from the front, a fox, twice, and a carrot. 1 to f are the colours of COLOR 1 to 15.
Pictures:
DATA "........ff.ff...", ".......fdffdf...", ".......fdffdf...", "........fdffd...", "........fffff...", ".......fffffff.."
DATA ".......ffff0fff.", "...ffffffffffffd", "..fffffffffffff.", ".ffffffffffff...", "7ffffffffffff...", "77fffffffffff..."
DATA "7ffffffffffff...", "..fffffffffff...", "..777ff..777....", ".7777....7777..."
DATA "....ff....ff....", "....fdf..fdf....", "....fdf..fdf....", "....fdf..fdf....", ".....ffffff.....", "....ffffffff...."
DATA "....f0ffff0f....", "....ffffffff....", "....fffddfff....", "...ffffffffff...", "..ff77777777ff..", "..ff77777777ff.."
DATA "..ff77777777ff..", "...ff777777ff...", "..ffff....ffff..", "................"
DATA "................", "..........c..c..", "..........cccc..", "cc.......cc0c0c.", "fccc.....ccccccc", "fccccccccccfff0."
DATA ".fccccccccccff..", "...ccccccccccc..", "...cffffccccc...", "...cc.ccc.ccc...", "...c...cc..c....", "...0....0..0...."
DATA "................", "................", "................", "................"
DATA "................", "..........c..c..", "..........cccc..", "cccc.....cc0c0c.", "fccccc...ccccccc", ".fcccccccccfff0."
DATA "...cccccccccff..", "...ccccccccccc..", "...cffffccccc...", "....ccc...ccc...", ".....cc...cc....", "....0.0..0.0...."
DATA "................", "................", "................", "................"
DATA "....aa.a.a......", ".....aaaa.......", "....aaaa........", "....ccca........", "...cccccc.......", "...cc4ccc......."
DATA "...ccccc4.......", "....ccccc.......", "....c4cc........", ".....ccc........", ".....cc.........", "......c........."
DATA "................", "................", "................", "................"
Names:
DATA "M", "Meadow", 10, "R", "Road", 7, "S", "Marsh", 9, "T", "Rails", 12, "W", "Wheat", 14

SUB BigText (text$, atX, atY, size)
  LOCATE 1, 1: COLOR 15: PRINT text$
  FOR y = 0 TO 7
    FOR x = 0 TO LEN(text$) * 8 - 1
      IF POINT(x, y) = 15 THEN
        px = atX + x * size: py = atY + y * size
        LINE (px, py)-STEP(size - 1, size - 1), VAL(MID$("151414141212 4 4", y * 2 + 1, 2)), BF
      END IF
    NEXT
  NEXT
  LINE (0, 0)-(LEN(text$) * 8, 7), 0, BF
END SUB

' Thinks out the way of a day, piece by piece, and draws it.
SUB BuildWay
  RESTORE Ways
  FOR n = 1 TO (day - 1) MOD 3 + 1: READ way$: NEXT
  FOR x = 0 TO COLUMNS - 1
    FOR y = 0 TO ROWS - 1
      land(x, y) = GRASS: carrotAt(x, y) = 0
    NEXT
  NEXT
  lanes = 0: tracks = 0
  FOR n = 1 TO MAXSINKING: sinkClock(n) = 0: NEXT
  FOR n = 1 TO SECTIONS
    from = FIRSTCOLUMN + (n - 1) * SECTIONWIDE      ' Two columns of grass at both ends of each piece
    SELECT CASE MID$(way$, n, 1)
      CASE "M"                      ' Bushes, and a fox
        FOR x = from + 2 TO from + 15 STEP 2
          FOR i = 1 TO 4: land(x, INT(RND * ROWS)) = BUSH: NEXT
        NEXT
        FOR i = 1 TO 3: PutCarrot from + 3 + INT(RND * 6) * 2, INT(RND * ROWS): NEXT
        foxFrom = (from + 1) * 16: foxTo = (from + 15) * 16
        foxX! = foxTo: foxRow = INT(RND * ROWS): foxGoes = -1
      CASE "R"
        AddRoad from + 3, 3
        AddRoad from + 10, 2 + day
        PutCarrot from + 8, INT(RND * ROWS)
      CASE "S"                      ' One sure way over the leaves, and some more leaves
        y = INT(RND * (ROWS - 2)) + 1
        FOR x = from + 2 TO from + 15
          FOR i = 0 TO ROWS - 1
            land(x, i) = WATER: IF RND < .24 THEN land(x, i) = LEAF
          NEXT
          land(x, y) = LEAF
          IF RND < .45 THEN
            y = y + INT(RND * 2) * 2 - 1
            IF y < 0 THEN y = 1
            IF y > ROWS - 1 THEN y = ROWS - 2
            land(x, y) = LEAF
          END IF
          IF x = from + 8 THEN PutCarrot x, y
        NEXT
      CASE "T"
        AddTrack from + 4
        AddTrack from + 11
        PutCarrot from + 8, INT(RND * ROWS)
      CASE "W"                      ' Wheat, and a harvester
        FOR x = from + 2 TO from + 15
          FOR y = 0 TO ROWS - 1: land(x, y) = WHEAT: NEXT
        NEXT
        FOR i = 1 TO 2: PutCarrot from + 3 + INT(RND * 12), INT(RND * ROWS): NEXT
        cutFrom = from + 2: cutTo = from + 14
        cutX = cutTo * 16: cutY! = 0: cutGoes = 1: cutSide = -1
    END SELECT
  NEXT
  FOR x = COLUMNS - 3 TO COLUMNS - 1                ' A hedge at the end, with the burrow in it
    FOR y = 0 TO ROWS - 1: land(x, y) = BUSH: NEXT
  NEXT
  land(COLUMNS - 4, 4) = HOLE
  FOR n = 0 TO 4                    ' Hills along the top of each page
    UsePage n + 2
    CLS
    LINE (0, VIEWTOP)-(319, PLAYTOP), 11, BF
    FOR x = 0 TO 319
      LINE (x, PLAYTOP - 5 - 4 * SIN((x + n * 320) / 23) - 2 * SIN((x + n * 320) / 9))-(x, PLAYTOP), 2
    NEXT
  NEXT
  FOR x = 0 TO COLUMNS - 1
    FOR y = 0 TO ROWS - 1: PaintSquare x, y: NEXT
  NEXT
  PaintSquare COLUMNS - 4, 4        ' The burrow once more, as it's wider than its square
  UsePage 1
END SUB

SUB AddRoad (from, many)
  FOR n = 0 TO many - 1
    IF lanes < MAXLANES THEN
      lanes = lanes + 1
      laneColumn(lanes) = from + n
      laneSpeed!(lanes) = (TRAFFIC + .35 * (day - 1)) * (.75 + RND * .6)
      IF n >= many \ 2 THEN laneSpeed!(lanes) = -laneSpeed!(lanes)
      laneGap(lanes) = 74 + INT(RND * 40)
      laneShift!(lanes) = RND * 100
      FOR y = 0 TO ROWS - 1: land(from + n, y) = ROAD: NEXT
    END IF
  NEXT
END SUB

SUB AddTrack (from)
  tracks = tracks + 1
  track(tracks) = from
  trackDoing(tracks) = 0: trackClock(tracks) = 40 + INT(RND * 160)
  trainGoes(tracks) = 1: IF tracks = 2 THEN trainGoes(tracks) = -1
  FOR y = 0 TO ROWS - 1
    land(from, y) = RAILS: land(from + 1, y) = RAILS
  NEXT
END SUB

SUB Center (line1, text$)
  LOCATE line1, 21 - LEN(text$) \ 2
  PRINT text$;
END SUB

' Copies the piece of the way that starts at camera to page 1.
SUB CopyView
  IF viewed <> camera THEN
    viewed = camera
    n = camera \ 320: from = camera MOD 320
    partWide = 320 - from
    UsePage n + 2
    GET (from, VIEWTOP)-(319, PLAYEND), leftPart
    IF from > 0 THEN UsePage n + 3: GET (0, VIEWTOP)-(from - 1, PLAYEND), rightPart
    UsePage 1
  END IF
  PUT (0, VIEWTOP), leftPart, PSET
  IF partWide < 320 THEN PUT (partWide, VIEWTOP), rightPart, PSET
END SUB

SUB DrawCar (x, y, goesDown, colour)
  LINE (x + 1, y + 1)-(x + 13, y + 22), 0, BF
  LINE (x + 2, y)-(x + 12, y + 21), colour, BF
  LINE (x + 1, y + 3)-(x + 13, y + 6), 0, B: LINE (x + 1, y + 15)-(x + 13, y + 18), 0, B
  LINE (x + 2, y + 3)-(x + 12, y + 18), colour, BF
  front = y + 13: back = y + 4: IF goesDown = 0 THEN front = y + 5: back = y + 15
  PSET (x + 2, y), 0: PSET (x + 12, y), 0: PSET (x + 2, y + 21), 0: PSET (x + 12, y + 21), 0     ' Round corners
  LINE (x + 3, front)-(x + 11, front + 3), 11, BF
  LINE (x + 4, back)-(x + 10, back + 2), 3, BF
  lamps = y + 21: rear = y: IF goesDown = 0 THEN lamps = y: rear = y + 21
  LINE (x + 3, lamps)-(x + 4, lamps), 14: LINE (x + 10, lamps)-(x + 11, lamps), 14
  LINE (x + 3, rear)-(x + 4, rear), 4: LINE (x + 10, rear)-(x + 11, rear), 4
END SUB

SUB DrawHarvester (x)
  y = PLAYTOP + cutY!
  LINE (x + 5, y + 2)-(x + 26, y + 23), 4, BF: LINE (x + 5, y + 2)-(x + 26, y + 4), 12, BF
  LINE (x + 10, y + 8)-(x + 21, y + 16), 12, BF: LINE (x + 12, y + 10)-(x + 19, y + 14), 11, BF
  LINE (x + 2, y + 5)-(x + 4, y + 11), 0, BF: LINE (x + 27, y + 5)-(x + 29, y + 11), 0, BF
  LINE (x + 2, y + 15)-(x + 4, y + 21), 0, BF: LINE (x + 27, y + 15)-(x + 29, y + 21), 0, BF
  reel = y + 24: IF cutGoes < 0 THEN reel = y - 5
  LINE (x, reel)-(x + 31, reel + 6), 6, BF: LINE (x, reel)-(x + 31, reel + 6), 14, B
  FOR i = 0 TO 4                    ' The reel turns
    LINE (x + (i * 7 + frame) MOD 32, reel)-STEP(0, 6), 14
  NEXT
END SUB

' Puts the rabbit's surroundings and everything that moves on page 1.
SUB DrawAll (withRabbit)
  camera = (column * 16 + RabbitX) - 128
  IF camera < 0 THEN camera = 0
  IF camera > COLUMNS * 16 - 321 THEN camera = COLUMNS * 16 - 321
  CopyView
  VIEW SCREEN (0, PLAYTOP - 2)-(319, PLAYEND)       ' Cars and trains end where the meadow ends
  FOR n = 1 TO lanes
    x = laneColumn(n) * 16 - camera
    IF x > -16 AND x < 320 THEN
      FOR i = 0 TO 2
        y = CarY(n, i): colour = VAL(MID$("1214 9101315", ((n * 5 + i * 3) MOD 6) * 2 + 1, 2))
        IF y < ROWS * 16 THEN DrawCar x, PLAYTOP + y, laneSpeed!(n) > 0, colour
      NEXT
    END IF
  NEXT
  FOR n = 1 TO tracks
    x = track(n) * 16 - camera
    IF x > -40 AND x < 330 THEN
      IF trackDoing(n) = 2 THEN DrawTrain x, PLAYTOP + trainY!(n), trainGoes(n)
      light = 10: IF trackDoing(n) > 0 THEN light = 12: IF (frame \ 4) MOD 2 THEN light = 4
      FOR y = PLAYTOP + 12 TO PLAYTOP + 108 STEP 96 ' Two signals beside each track
        LINE (x - 5, y)-(x - 4, y + 18), 8, BF
        LINE (x - 8, y - 6)-(x - 1, y + 3), 0, BF: LINE (x - 6, y - 4)-(x - 3, y + 1), light, BF
      NEXT
    END IF
  NEXT
  x = cutX - camera
  IF INSTR(way$, "W") > 0 AND x > -32 AND x < 320 THEN DrawHarvester x
  VIEW
  IF INSTR(way$, "M") > 0 THEN PutPicture foxX! - camera, PLAYTOP + foxRow * 16 + 2, FOXPIC + (foxGoes < 0) * -1
  IF withRabbit THEN
    x = column * 16 + RabbitX - camera: y = PLAYTOP + row * 16 + RabbitY
    high = 0                        ' In a hop it leaves the ground, and its shadow stays there
    IF hopTime THEN high = 7: IF leaping THEN high = 15
    IF hopTime THEN high = high * SIN(3.1416 * (hopLong - hopTime + .5) / hopLong)
    IF high THEN LINE (x + 3, y + 14)-(x + 12, y + 15), 0, BF
    PutPicture x, y - high - 1, facing
  END IF
END SUB

SUB DrawTrain (x, y, goes)
  FOR i = 0 TO 4
    top = y + 44 + i * 38: IF goes > 0 THEN top = y + i * 38
    LINE (x + 14, top - 4)-(x + 17, top + 38), 0, BF
    LINE (x + 3, top)-(x + 28, top + 33), VAL(MID$(" 1 4 5", (i MOD 3) * 2 + 1, 2)), BF
    LINE (x + 7, top + 2)-(x + 24, top + 31), VAL(MID$(" 91213", (i MOD 3) * 2 + 1, 2)), BF
    LINE (x + 11, top + 6)-(x + 20, top + 27), 7, B
  NEXT
  top = y: IF goes > 0 THEN top = y + 190
  LINE (x + 6, top)-(x + 25, top + 40), 0, BF       ' The engine
  LINE (x + 9, top + 2)-(x + 22, top + 38), 8, BF
  cab = top + 26: chimney = top + 8: IF goes > 0 THEN cab = top: chimney = top + 31
  LINE (x + 3, cab)-(x + 28, cab + 13), 4, BF: LINE (x + 6, cab + 3)-(x + 25, cab + 10), 12, BF
  LINE (x + 13, chimney)-(x + 18, chimney + 5), 14, B: LINE (x + 14, chimney + 1)-(x + 17, chimney + 4), 0, BF
END SUB

FUNCTION CarY (lane, number)
  around = laneGap(lane) * 3
  CarY = (INT(laneShift!(lane)) + number * laneGap(lane)) MOD around - 24
END FUNCTION

' Shows how the journey went, and waits for Enter or Esc.
SUB GameOver (won, answer)
  IF score& > best& THEN best& = score&: SaveBest: record = -1
  ShowNumbers
  LINE (52, 48)-(267, 135), 0, BF
  LINE (52, 48)-(267, 135), 14, B: LINE (54, 50)-(265, 133), 6, B
  IF won THEN
    PLAY "MB T160 O3 L8 C E G > C < G > L4 C"
    COLOR 14: Center 8, "HOME EVERY EVENING!"
  ELSE
    PLAY "MB T120 O2 L8 E D C < L4 G"
    COLOR 12: Center 8, "NO FURTHER TODAY"
  END IF
  COLOR 15: Center 10, "Score" + STR$(score&)
  IF record THEN COLOR 10: Center 12, "Your best yet" ELSE COLOR 7: Center 12, "Best" + STR$(best&)
  COLOR 11: Center 15, "Enter again   Esc leave"
  PCOPY 1, 0
  FOR i = 1 TO 12: Pace .05: NEXT
  DO WHILE ReadKey: LOOP            ' Forget the keys from before
  DO: answer = ReadKey: LOOP UNTIL answer = ENTER OR answer = ESC OR answer = TAP
  IF answer = TAP AND ABS(PEN(6) - 15) < 2 AND PEN(7) > 22 THEN answer = ESC           ' On "Esc leave"
END SUB

' Is the rabbit in this box? In dots, from the start of the way and the top of the meadow.
FUNCTION Hits (x1, y1, x2, y2)
  x = column * 16 + RabbitX + 8: y = row * 16 + RabbitY + 9
  Hits = x + 4 > x1 AND x - 4 < x2 AND y + 4 > y1 AND y - 4 < y2
END FUNCTION

' Moves the rabbit, and tells what happened to it: 0 nothing, 1 it was hit, 2 it fell into the water, 3 it's home.
SUB MoveRabbit (fate)
  IF hopTime THEN
    hopTime = hopTime - 1
    IF hopTime > 0 THEN EXIT SUB
    column = column + hopX: row = row + hopY
    hopX = 0: hopY = 0: leaping = 0
    IF column > farthest THEN score& = score& + 5 * (column - farthest): farthest = column: ShowNumbers
    IF carrotAt(column, row) THEN
      carrotAt(column, row) = 0
      carrots = carrots + 1: score& = score& + 20
      PaintSquare column, row: UsePage 1
      SOUND 700, .4: SOUND 1000, .4: SOUND 1400, .4
      ShowNumbers
    END IF
    SELECT CASE land(column, row)
      CASE WATER: fate = 2: EXIT SUB
      CASE HOLE: fate = 3: EXIT SUB
      CASE LEAF: StartSinking
    END SELECT
  ELSE
    IF land(column, row) = WATER THEN fate = 2: EXIT SUB
  END IF
  IF wish = 0 THEN wish = holding
  IF wish = 0 THEN EXIT SUB
  SELECT CASE wish
    CASE LEFTKEY: hopX = -1: facing = MIRRORPIC
    CASE RIGHTKEY: hopX = 1: facing = SIDEPIC
    CASE UPKEY: hopY = -1: facing = BACKPIC
    CASE DOWNKEY: hopY = 1: facing = FRONTPIC
    CASE SPACEBAR                   ' The leap goes where it looks, and costs a carrot
      IF facing = MIRRORPIC THEN hopX = -2
      IF facing = SIDEPIC THEN hopX = 2
      IF facing = BACKPIC THEN hopY = -2
      IF facing = FRONTPIC THEN hopY = 2
      IF carrots = 0 THEN SOUND 150, 1: hopX = 0: hopY = 0
  END SELECT
  toX = column + hopX: toY = row + hopY
  IF toX < 0 OR toY < 0 OR toY >= ROWS THEN
    hopX = 0: hopY = 0
  ELSEIF land(toX, toY) = BUSH THEN
    hopX = 0: hopY = 0
  END IF
  IF hopX <> 0 OR hopY <> 0 THEN
    hopLong = 5: IF land(column, row) = WHEAT THEN hopLong = 9          ' Wheat holds it back
    IF wish = SPACEBAR THEN
      hopLong = 9: leaping = -1: carrots = carrots - 1
      ShowNumbers
      SOUND 400, .4: SOUND 600, .4: SOUND 900, .4
    ELSE
      IF PLAY(0) < 2 THEN SOUND 300, .3: SOUND 420, .3
    END IF
    hopTime = hopLong
  END IF
  wish = 0
END SUB

' Moves everything that can hurt the rabbit. In a leap it's above all of them but the train.
SUB MoveOthers (fate)
  FOR n = 1 TO lanes
    around = laneGap(n) * 3
    laneShift!(n) = laneShift!(n) + laneSpeed!(n)
    IF laneShift!(n) < 0 THEN laneShift!(n) = laneShift!(n) + around
    IF laneShift!(n) >= around THEN laneShift!(n) = laneShift!(n) - around
    IF ABS(laneColumn(n) - column) < 3 AND leaping = 0 THEN
      x = laneColumn(n) * 16
      FOR i = 0 TO 2
        IF Hits(x + 2, CarY(n, i), x + 12, CarY(n, i) + 21) THEN fate = 1
      NEXT
    END IF
  NEXT
  FOR n = 1 TO tracks
    x = track(n) * 16
    near = ABS(track(n) - column) < 12
    trackClock(n) = trackClock(n) - 1
    SELECT CASE trackDoing(n)
      CASE 0
        IF trackClock(n) <= 0 THEN trackDoing(n) = 1: trackClock(n) = WARNING
      CASE 1
        IF near AND trackClock(n) MOD 10 = 0 THEN SOUND 1300, 1
        IF trackClock(n) <= 0 THEN
          trackDoing(n) = 2: trainY!(n) = -236: IF trainGoes(n) < 0 THEN trainY!(n) = 150
        END IF
      CASE 2
        trainY!(n) = trainY!(n) + trainGoes(n) * 9
        IF near AND PLAY(0) < 1 THEN SOUND 60 + INT(RND * 60), .9
        IF Hits(x + 3, INT(trainY!(n)), x + 28, INT(trainY!(n)) + 232) THEN fate = 1
        IF trainY!(n) < -240 OR trainY!(n) > 156 THEN trackDoing(n) = 0: trackClock(n) = 70 + INT(RND * 130)
    END SELECT
  NEXT
  IF INSTR(way$, "M") THEN          ' The fox runs along a row, and turns back in yours
    foxX! = foxX! + foxGoes * (1.7 + .3 * day)
    IF foxX! < foxFrom OR foxX! > foxTo THEN
      foxGoes = -foxGoes
      foxX! = foxX! + foxGoes * 6
      foxRow = INT(RND * ROWS): IF ABS(foxX! - column * 16) < 260 THEN foxRow = row
    END IF
    IF leaping = 0 THEN IF Hits(INT(foxX!) + 2, foxRow * 16 + 3, INT(foxX!) + 13, foxRow * 16 + 12) THEN fate = 1
  END IF
  IF INSTR(way$, "W") THEN          ' The harvester goes up and down, and from side to side
    cutY! = cutY! + cutGoes * (1 + .2 * day)
    y = INT((cutY! + 13) / 16)
    IF y >= 0 AND y < ROWS THEN
      FOR x = cutX \ 16 TO cutX \ 16 + 1
        IF land(x, y) = WHEAT THEN land(x, y) = STUBBLE: PaintSquare x, y
      NEXT
      UsePage 1
    END IF
    IF cutY! < -36 OR cutY! > ROWS * 16 + 10 THEN
      cutGoes = -cutGoes
      cutY! = cutY! + cutGoes * 4
      IF cutX \ 16 + cutSide * 2 < cutFrom OR cutX \ 16 + cutSide * 2 > cutTo THEN cutSide = -cutSide
      cutX = cutX + cutSide * 32
    END IF
    IF leaping = 0 THEN IF Hits(cutX + 2, INT(cutY!) - 4, cutX + 29, INT(cutY!) + 28) THEN fate = 1
  END IF
  FOR n = 1 TO MAXSINKING           ' Leaves go down, and come up again later
    IF sinkClock(n) THEN
      sinkClock(n) = sinkClock(n) + 1
      IF sinkClock(n) = SINKTIME \ 2 THEN PaintSquare sinkColumn(n), sinkRow(n)
      IF sinkClock(n) = SINKTIME THEN land(sinkColumn(n), sinkRow(n)) = WATER: PaintSquare sinkColumn(n), sinkRow(n)
      IF sinkClock(n) = SINKTIME + 90 THEN
        land(sinkColumn(n), sinkRow(n)) = LEAF: sinkClock(n) = 0
        PaintSquare sinkColumn(n), sinkRow(n)
      END IF
      UsePage 1
    END IF
  NEXT
END SUB

' Waits until this many seconds have gone by since the last time it was called.
SUB Pace (seconds!)
  STATIC last#
  DO: LOOP WHILE TIMER >= last# AND TIMER < last# + seconds!
  last# = TIMER
END SUB

' Draws one square of the way on its page.
SUB PaintSquare (atColumn, atRow)
  UsePage 2 + atColumn \ 20
  viewed = -1                       ' What was copied from there is no longer true
  x = (atColumn MOD 20) * 16: y = PLAYTOP + atRow * 16
  SELECT CASE land(atColumn, atRow)
    CASE GRASS, BUSH, HOLE
      LINE (x, y)-(x + 15, y + 15), 2, BF
      FOR i = 1 TO 4: LINE (x + INT(RND * 15), y + 3 + INT(RND * 12))-STEP(1, -2), 10: NEXT
      IF RND < .2 THEN LINE (x + 3 + INT(RND * 9), y + 3 + INT(RND * 9))-STEP(1, 1), 11 + INT(RND * 5), BF
    CASE RAILS
      LINE (x, y)-(x + 15, y + 15), 8, BF
      FOR i = 1 TO 5: PSET (x + INT(RND * 16), y + INT(RND * 16)), 7: NEXT
      rightHalf = land(atColumn - 1, atRow) = RAILS
      x1 = x + 3: x2 = x + 15: IF rightHalf THEN x1 = x: x2 = x + 12
      LINE (x1, y + 2)-(x2, y + 5), 6, BF: LINE (x1, y + 10)-(x2, y + 13), 6, BF
      LINE (x + 7, y)-(x + 7, y + 15), 15: LINE (x + 8, y)-(x + 8, y + 15), 0
    CASE WATER, LEAF
      LINE (x, y)-(x + 15, y + 15), 1, BF
      LINE (x + INT(RND * 9), y + 2 + INT(RND * 4))-STEP(5, 0), 9: LINE (x + INT(RND * 9), y + 10 + INT(RND * 4))-STEP(5, 0), 9
    CASE ROAD
      LINE (x, y)-(x + 15, y + 15), 8, BF
      LINE (x + 15, y + 3)-(x + 15, y + 10), 7
      IF land(atColumn - 1, atRow) <> ROAD THEN LINE (x, y)-(x, y + 15), 15
      IF land(atColumn + 1, atRow) <> ROAD THEN LINE (x + 15, y)-(x + 15, y + 15), 15
    CASE WHEAT
      LINE (x, y)-(x + 15, y + 15), 6, BF
      FOR i = 0 TO 7
        high = INT(RND * 5)
        LINE (x + i * 2, y + 15)-(x + i * 2, y + high), 14
        PSET (x + i * 2 + 1, y + high + 1), 15
        PSET (x + i * 2, y + high + 7), 6
      NEXT
    CASE STUBBLE
      LINE (x, y)-(x + 15, y + 15), 6, BF
      FOR i = 1 TO 9: LINE (x + INT(RND * 16), y + 2 + INT(RND * 13))-STEP(0, -1), 14: NEXT
  END SELECT
  SELECT CASE land(atColumn, atRow)
    CASE BUSH
      LINE (x + 3, y + 13)-(x + 13, y + 14), 0, BF
      FOR i = 1 TO 46
        turn! = RND * 6.28: far! = SQR(RND) * 6.5
        px = far! * COS(turn!): py = far! * SIN(turn!)
        colour = 10: IF px + py > RND * 12 - 6 THEN colour = 0
        LINE (x + 8 + px, y + 7 + py)-STEP(1, 0), colour
      NEXT
      FOR i = 1 TO 3: PSET (x + 4 + INT(RND * 8), y + 4 + INT(RND * 7)), 12: NEXT
    CASE LEAF
      sunk = 0
      FOR i = 1 TO MAXSINKING
        IF sinkClock(i) >= SINKTIME \ 2 AND sinkColumn(i) = atColumn AND sinkRow(i) = atRow THEN sunk = -1
      NEXT
      size = 7: rim = 10: IF sunk THEN size = 5: rim = 3
      CIRCLE (x + 8, y + 8), size, rim: PAINT (x + 8, y + 8), 2, rim
      LINE (x + 8, y + 8)-(x + 8 + size, y + 8 - size \ 2), 1: LINE (x + 8, y + 9)-(x + 8 + size, y + 9 - size \ 2), 1
    CASE HOLE                       ' The burrow, as wide as three squares
      CIRCLE (x + 8, y + 12), 22, 6: PAINT (x + 8, y + 4), 6
      FOR i = 1 TO 50
        turn! = RND * 6.28: far = INT(RND * 20)
        LINE (x + 8 + far * COS(turn!), y + 12 + far * .8 * SIN(turn!))-STEP(1, 0), 10 + (i MOD 2) * 4
      NEXT
      CIRCLE (x + 8, y + 8), 8, 0: PAINT (x + 8, y + 8), 0
  END SELECT
  IF carrotAt(atColumn, atRow) THEN
    PUT (x, y + 2), pic(0, CARROTPIC + MASKS), AND
    PUT (x, y + 2), pic(0, CARROTPIC), OR
  END IF
END SUB

SUB PlayGame (answer)
  score& = 0: hearts = FIRSTHEARTS: carrots = FIRSTCARROTS
  FOR day = 1 TO DAYS
    UsePage 1
    CLS
    COLOR 14: Center 12, "Day" + STR$(day)
    PCOPY 1, 0
    BuildWay
    CLS
    farthest = 0
    ShowNumbers
    ToStart
    DO
      PlayRound fate, answer
      IF answer = ESC THEN
        IF score& > best& THEN best& = score&: SaveBest
        EXIT SUB
      END IF
      IF fate < 3 THEN hearts = hearts - 1: ShowNumbers
      IF hearts = 0 THEN GameOver 0, answer: EXIT SUB
      IF fate < 3 THEN ToStart
    LOOP UNTIL fate = 3
    score& = score& + 300
    hearts = hearts + 1
    ShowNumbers
    PLAY "MB T200 O3 L16 C E G > C E L8 G"
    FOR i = 1 TO 24: Pace .05: NEXT
  NEXT
  day = DAYS
  GameOver -1, answer
END SUB

' Goes on until something happens to the rabbit.
SUB PlayRound (fate, answer)
  answer = 0: fate = 0
  wish = 0: holding = 0
  DO
    frame = (frame + 1) MOD 8000
    ReadKeys pressed
    IF pressed = ESC THEN answer = ESC: EXIT SUB
    IF pressed = 80 OR pressed = 112 THEN           ' The letter P
      COLOR 15: Center 11, " Paused ": PCOPY 1, 0
      DO: LOOP UNTIL ReadKey
      wish = 0: holding = 0
    END IF
    MoveRabbit fate
    IF fate = 0 THEN MoveOthers fate
    DrawAll fate <> 3
    IF shown < 45 THEN shown = shown + 1: COLOR 15: Center 5, " Day" + STR$(day) + " "
    ShowPlace
    PCOPY 1, 0
    Pace .036
  LOOP UNTIL fate
  IF fate < 3 THEN Unlucky fate
END SUB

SUB PutCarrot (atColumn, atRow)
  IF land(atColumn, atRow) = BUSH THEN land(atColumn, atRow) = GRASS
  carrotAt(atColumn, atRow) = -1
END SUB

SUB PutPicture (x, y, n)
  IF x < 0 OR x > 304 THEN EXIT SUB
  PUT (x, y), pic(0, n + MASKS), AND
  PUT (x, y), pic(0, n), OR
END SUB

' How far the rabbit is in its hop, in dots.
FUNCTION RabbitX
  IF hopTime THEN RabbitX = hopX * 16 * (hopLong - hopTime) \ hopLong ELSE RabbitX = 0
END FUNCTION

FUNCTION RabbitY
  IF hopTime THEN RabbitY = hopY * 16 * (hopLong - hopTime) \ hopLong ELSE RabbitY = 0
END FUNCTION

' The number of the key that was pressed: 0 for none, and 1000 more for arrows and the like. A finger or the
' mouse arrives as the touch of a light pen, and gives TAP.
FUNCTION ReadKey
  k$ = INKEY$
  IF LEN(k$) = 1 THEN ReadKey = ASC(k$)
  IF LEN(k$) = 2 THEN ReadKey = 1000 + ASC(RIGHT$(k$, 1))
  IF LEN(k$) = 0 THEN IF PEN(0) THEN ReadKey = TAP
END FUNCTION

' Finds out where the rabbit should hop. It goes on for as long as an arrow key is down: port 96 of the
' keyboard gives a key's number (Up 72, Left 75, Right 77, Down 80), and 128 more when it comes up again.
' A button on a screen gives nothing there, so then each touch is one hop. A finger on the picture shows the way,
' and the rabbit goes on for as long as that is down.
SUB ReadKeys (pressed)
  code = INP(96)
  IF holding > 0 AND code = holding - 1000 + 128 THEN holding = 0
  pressed = 0
  DO
    k = ReadKey
    SELECT CASE k
      CASE LEFTKEY, RIGHTKEY, UPKEY, DOWNKEY
        wish = k
        IF code = k - 1000 THEN holding = k
      CASE SPACEBAR: wish = k
      CASE TAP
        farX = PEN(1) + camera - column * 16 - RabbitX - 8: farY = PEN(2) - PLAYTOP - row * 16 - RabbitY - 8
        wish = UPKEY: IF farY > 0 THEN wish = DOWNKEY
        IF ABS(farX) > ABS(farY) THEN wish = LEFTKEY: IF farX > 0 THEN wish = RIGHTKEY
        IF ABS(farX) < 7 AND ABS(farY) < 7 THEN wish = 0            ' The rabbit itself is no way
        holding = wish: touching = -1
      CASE IS > 0: pressed = k
    END SELECT
  LOOP WHILE k
  IF touching THEN IF PEN(3) = 0 THEN touching = 0: holding = 0
END SUB

SUB ReadPictures
  RESTORE Pictures
  FOR n = 1 TO 5
    LINE (0, 0)-(100, 16), 0, BF
    LINE (40, 0)-(80, 16), 15, BF
    FOR y = 0 TO 15
      READ part$
      FOR x = 0 TO 15
        dot$ = MID$(part$, x + 1, 1)
        IF dot$ <> "." THEN
          colour = VAL("&H" + dot$)
          PSET (x, y), colour: PSET (40 + x, y), 0
          IF n = 2 THEN             ' From behind it has no face, but a tail
            colour = 15
            IF x > 5 AND x < 10 AND y > 9 AND y < 13 THEN colour = 7
            PSET (20 + x, y), colour: PSET (60 + x, y), 0
          ELSE                      ' The others are mirrored
            PSET (35 - x, y), colour: PSET (75 - x, y), 0
          END IF
        END IF
      NEXT
    NEXT
    SELECT CASE n
      CASE 1, 2: first = n * 2 - 1: second = n * 2
      CASE 3: first = FOXPIC: second = FOXPIC + 1
      CASE 5: first = CARROTPIC: second = CARROTPIC
    END SELECT
    IF n <> 4 THEN
      GET (20, 0)-(35, 15), pic(0, second): GET (60, 0)-(75, 15), pic(0, second + MASKS)
      GET (0, 0)-(15, 15), pic(0, first): GET (40, 0)-(55, 15), pic(0, first + MASKS)
    END IF
  NEXT
  CLS
END SUB

' The numbers, and a map of the way below the picture.
SUB ShowNumbers
  LINE (0, 0)-(319, VIEWTOP - 1), 0, BF
  LINE (0, PLAYEND + 1)-(319, 199), 0, BF
  COLOR 10
  LOCATE 1, 2: PRINT "Score"; : LOCATE 1, 18: PRINT "Day"; : LOCATE 1, 30: PRINT "Best";
  LOCATE 25, 2: PRINT "Hearts"; : LOCATE 25, 27: PRINT "Carrots";
  COLOR 15
  LOCATE 1, 7: PRINT score&; : LOCATE 1, 21: PRINT day;
  LOCATE 1, 34: IF score& > best& THEN PRINT score&;  ELSE PRINT best&;
  LOCATE 25, 34: PRINT carrots;
  COLOR 12: LOCATE 25, 9
  FOR i = 1 TO hearts
    IF i < 12 THEN PRINT CHR$(3);
  NEXT
  FOR n = 1 TO SECTIONS
    RESTORE Names
    DO: READ letter$, title$, colour: LOOP UNTIL letter$ = MID$(way$, n, 1)
    x = 10 + (FIRSTCOLUMN + (n - 1) * SECTIONWIDE) * 3
    LINE (x, 172)-(x + SECTIONWIDE * 3 - 2, 174), colour, BF
    COLOR colour: LOCATE 23, (x + SECTIONWIDE * 3 \ 2) \ 8 - LEN(title$) \ 2 + 1: PRINT title$;
  NEXT
END SUB

' A mark on the map shows where the rabbit is.
SUB ShowPlace
  LINE (0, 168)-(319, 171), 0, BF
  x = 10 + column * 3
  LINE (x - 3, 168)-(x + 3, 168), 15: LINE (x - 2, 169)-(x + 2, 169), 15: LINE (x - 1, 170)-(x + 1, 170), 15
END SUB

' The leaf under the rabbit begins to go down.
SUB StartSinking
  FOR n = 1 TO MAXSINKING
    IF sinkClock(n) > 0 AND sinkColumn(n) = column AND sinkRow(n) = row THEN EXIT SUB
  NEXT
  FOR n = 1 TO MAXSINKING
    IF sinkClock(n) = 0 THEN
      sinkClock(n) = 1: sinkColumn(n) = column: sinkRow(n) = row
      EXIT SUB
    END IF
  NEXT
END SUB

SUB TitleScreen (answer)
  DIM word(2500)
  UsePage 1
  CLS
  BigText "BURROW", 40, 40, 5
  GET (40, 40)-(279, 79), word
  day = 1: BuildWay
  ToStart
  DO WHILE ReadKey: LOOP
  DO                                ' The way goes by behind the board
    frame = (frame + 1) MOD 8000
    camera = frame MOD (COLUMNS * 16 - 330)
    CopyView
    LINE (24, 24)-(295, 159), 0, BF
    LINE (24, 24)-(295, 159), 14, B: LINE (26, 26)-(293, 157), 6, B
    PUT (44, 32), word, PSET
    COLOR 10: Center 11, "It's a long way home."
    COLOR 7: Center 13, CHR$(27) + CHR$(24) + CHR$(25) + CHR$(26) + " hop   Space leap (1 carrot)"
    PUT (152, 108), pic(0, SIDEPIC), PSET
    COLOR 11: Center 18, "Enter starts   Esc leaves"
    IF best& > 0 THEN COLOR 14: Center 24, "Best score" + STR$(best&)
    PCOPY 1, 0
    Pace .036
    answer = ReadKey
  LOOP UNTIL answer = ENTER OR answer = SPACEBAR OR answer = ESC OR answer = TAP
END SUB

' Back to the beginning of this piece of the way.
SUB ToStart
  n = (farthest - FIRSTCOLUMN) \ SECTIONWIDE
  column = FIRSTCOLUMN + n * SECTIONWIDE: IF farthest < FIRSTCOLUMN THEN column = 1
  row = 4
  hopTime = 0: hopX = 0: hopY = 0: leaping = 0
  facing = SIDEPIC: wish = 0: holding = 0: touching = 0
  i = PEN(0)                        ' A tap from before meant another place
END SUB

' Shows what happened to the rabbit: rings in the water, or stars.
SUB Unlucky (fate)
  PLAY "MB T200 O2 L16 G E C < G"
  x = column * 16 + RabbitX + 8 - camera: y = PLAYTOP + row * 16 + RabbitY + 8
  FOR i = 1 TO 26
    CopyView
    IF fate = 2 THEN
      CIRCLE (x, y), i \ 2 + 1, 15
      IF i > 6 THEN CIRCLE (x, y), i \ 2 - 2, 11
    ELSE
      PutPicture x - 8, y - 9, FRONTPIC
      FOR star = 0 TO 4
        turn! = star * 1.2566 + i * .2
        LINE (x + 13 * COS(turn!), y - 8 + 6 * SIN(turn!))-STEP(1, 1), 14 + star MOD 2, BF
      NEXT
    END IF
    PCOPY 1, 0
    Pace .045
  NEXT
END SUB

' Draws on another page from now on. Page 0 always stays the one that you see.
SUB UsePage (n)
  IF n <> activePage THEN SCREEN 7, , n, 0: activePage = n
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "BURROW.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "BURROW.DAT" FOR INPUT AS #1
  IF NOT EOF(1) THEN INPUT #1, best&
  CLOSE #1
END SUB

SUB SaveBest
  OPEN "BURROW.DAT" FOR OUTPUT AS #1
  PRINT #1, best&
  CLOSE #1
END SUB
