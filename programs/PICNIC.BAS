' Title: Picnic
' Kind: Arcade
' About: A mouse clears up after a picnic while three cats prowl the garden.
' Keys: Arrow keys run any way, Space stops, P pauses. Esc leaves.
' Touch: Tap where the mouse should run, or hold your finger down and lead it.
DEFINT A-Z

' Things to try: lazier cats, a dog that stays awake, or a garden of your own (in the DATA lines below).
CONST GARDENS = 3
CONST FIRSTMICE = 3
CONST MOUSESPEED = 2.3              ' All speeds are in dots for each picture, 30 pictures a second
CONST CATSPEED = 1.5                ' In the first garden. Each one adds .15
CONST BEDSPEED = .6                 ' Among flowers the mouse gets only so much of its speed
CONST DOGTIME = 260                 ' How many pictures the dog runs about
CONST CATS = 3

CONST TILE = 8, ACROSS = 40, DOWNTO = 23            ' The garden in squares, for what is in the way
CONST HEDGE = 1, POND = 2, BED = 3, TREE = 4, KENNEL = 5, BLANKET = 6
CONST MAXFOOD = 40, BONE = 6
CONST GONE = 0, HUNTING = 1, RESTING = 2, FLEEING = 3                   ' What a cat is doing
CONST MOUSEPIC = 1, CATPIC = 9, DOGPIC = 21, MASKS = 24                 ' Each picture has a mask
CONST LEFTKEY = 1075, RIGHTKEY = 1077, UPKEY = 1072, DOWNKEY = 1080, ENTER = 13, ESC = 27, SPACEBAR = 32, TAP = 2000

TYPE Animal
  x AS SINGLE                       ' Its middle, in dots
  y AS SINGLE
  toX AS SINGLE                     ' Where it wants to be
  toY AS SINGLE
  doing AS INTEGER
  clock AS INTEGER                  ' How long it goes on doing that
  facing AS INTEGER                 ' 0 to the right, 2 to the left
  side AS INTEGER                   ' Which way round it goes when something is in the way
END TYPE

DIM SHARED cat(CATS) AS Animal, mouse AS Animal, dog AS Animal
DIM SHARED ground(ACROSS, 25)       ' 0 is free, or HEDGE and so on
DIM SHARED pic(70, 48), foodPic(20, BONE * 2), under(20, MAXFOOD), underBone(20)
DIM SHARED foodX(MAXFOOD), foodY(MAXFOOD), eaten(MAXFOOD), food, foodLeft
DIM SHARED boneX, boneY, boneTime, startX, startY, kennelX, kennelY
DIM SHARED wayX!(15), wayY!(15), goX, goY, mousePicture, hidden, frame
DIM SHARED touching, led            ' Does a finger lead the mouse? 1 for straight, 2 for round something
DIM SHARED score&, best&, mice, garden, gardenName$

RANDOMIZE TIMER
PLAY "MB"                           ' Let sounds play while the game goes on
FOR i = 0 TO 15                     ' Sixteen ways to go
  wayX!(i) = COS(i * .3926991): wayY!(i) = SIN(i * .3926991)
NEXT
' Page 2 keeps the garden. For each picture it is copied to page 1, the animals are put on top, and
' then page 1 is copied to page 0, which you see.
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
PRINT "Thanks for playing Picnic. Your best score was"; best&

' For each garden: its name, the place of the mouse hole, how many things there are, and then what each is
' (1 hedge, 2 pond, 3 flower bed, 4 tree, 5 kennel, 6 blanket), its place, width and height, in squares of
' 8 dots: 40 from left to right, and 1 to 23 down. Last, six places for food.
Plans:
DATA "The lawn", 20, 21, 9
DATA 6, 15, 3, 10, 5,  1, 3, 5, 9, 2,  1, 28, 5, 9, 2,  2, 15, 10, 10, 6,  3, 3, 11, 7, 4,  3, 30, 11, 7, 4
DATA 1, 9, 18, 7, 2,  1, 24, 18, 7, 2,  5, 34, 18, 4, 3
DATA 20, 5, 6, 9, 33, 9, 12, 12, 27, 12, 4, 20
DATA "The orchard", 3, 21, 11
DATA 6, 16, 9, 9, 5,  4, 5, 3, 4, 4,  4, 14, 3, 4, 4,  4, 24, 3, 4, 4,  1, 32, 4, 2, 9,  3, 3, 10, 9, 3
DATA 1, 13, 16, 13, 2,  4, 28, 9, 4, 4,  4, 5, 15, 4, 4,  2, 29, 15, 8, 6,  5, 35, 2, 4, 3
DATA 20, 11, 11, 4, 21, 4, 12, 20, 26, 20, 36, 11
DATA "The old park", 20, 12, 13
DATA 2, 4, 3, 9, 5,  2, 27, 17, 9, 5,  1, 15, 4, 2, 6,  1, 23, 4, 2, 6,  1, 5, 12, 8, 2,  1, 27, 12, 8, 2
DATA 3, 27, 4, 7, 4,  3, 6, 16, 7, 4,  1, 16, 15, 8, 2,  4, 35, 5, 4, 4,  4, 1, 17, 4, 4,  6, 18, 18, 7, 4
DATA 5, 35, 13, 4, 3
DATA 21, 20, 20, 6, 11, 9, 28, 9, 22, 12, 31, 15

' The mouse from the side, twice, and from above. 1 to f are the colours of COLOR 1 to 15.
Pictures:
DATA "............", "....ff.ff...", "...fddfddf..", "...fddfddff.", "...fffffffff", "..fffffff0ff"
DATA ".ffffffffffd", "dfffffffff..", "dffffffff...", "d.fffffff...", ".dd.7..7....", "............"
DATA "............", "....ff.ff...", "...fddfddf..", "...fddfddff.", "...fffffffff", "..fffffff0ff"
DATA ".ffffffffffd", ".fffffff....", "dfffffffff..", "d.fffffff...", "d..7....7...", ".dd........."
DATA ".....dd.....", "....ffff....", "...f0ff0f...", ".ffffffffff.", ".fddffffddf.", ".fddffffddf."
DATA ".ffffffffff.", "..ffffffff..", "..ffffffff7.", ".7.ffffff...", "......d.....", ".......dd..."
' A cat, twice: x is its coat, and s the stripes
DATA "...........x..x.", "x..........xxxx.", "x..........xexe.", "x..........xxxxd", "xx........xxxxx.", ".xxxxsxxsxxxxx.."
DATA ".xxxxsxxsxxxx...", ".xxxxsxxsxxxx...", ".xxxxxxxxxxxx...", ".xx.xx...xx.xx..", ".x...x...x...x..", ".x...x...x...x.."
DATA "x..........x..x.", "x..........xxxx.", "xx.........xexe.", ".x.........xxxxd", ".x........xxxxx.", ".xxxxsxxsxxxxx.."
DATA ".xxxxsxxsxxxx...", ".xxxxsxxsxxxx...", ".xxxxxxxxxxxx...", "..xxx.....xxx...", "...xx......xx...", "..x..x....x..x.."
' The dog, twice
DATA "..........ff....", "f........fffff..", "f.......66f0fff.", ".f......66fffff0", ".f......66fffff.", ".ffffffffffffcc."
DATA ".ff66fffffffffc.", ".f6666ffffff....", ".ff66fffffff....", ".ff.ff..ff.ff...", ".f...f..f...f...", ".ff..ff.ff..ff.."
DATA "f.........ff....", "f........fffff..", ".f......66f0fff.", ".f......66fffff0", ".f......66fffff.", ".ffffffffffffcc."
DATA ".ff66fffffffffc.", ".f6666ffffff....", ".ff66fffffff....", "..fff....fff....", "...ff.....ff....", "..f..f...f..f..."
' Cheese, cherries, bread, grapes, cake, and the bone
DATA "......ee", "....eeee", "..ee6eee", "eeeeeeee", "66666666", "eee6eeee", "eeeeee6e", "........"
DATA "....66..", "...6.6..", "..6...6.", ".cc...c.", "cfcc.ccc", "cccc.cfc", ".cc..ccc", "......c."
DATA "........", "..6666..", ".6eee6e.", "6eeeeee6", "6e6e6ee6", "6eeeeee6", ".666666.", "........"
DATA "....66..", "...6....", ".dddd...", "ddfddd..", ".dddfd..", "..ddd...", "...dd...", "...d...."
DATA "..c.....", ".fff....", "ffffff..", "ffffffff", "dddddddd", "eeeeeeee", "dddddddd", "........"
DATA "ff....ff", "fff..fff", ".ffffff.", ".ffffff.", "fff..fff", "ff....ff", "........", "........"
Cats:
DATA "Ginger", "runs right at you", "Midnight", "waits, then leaps", "Smoke", "heads you off"

' Turns the picture in part$ into a sprite and its mask: as it is, mirrored or upside down. The coat and the
' stripes of a cat get their colours here.
SUB AddPicture (n, part$(), mirrored, turned, coat, stripes)
  high = 12: dots = LEN(part$(0))
  LINE (0, 0)-(40, 16), 0, BF
  LINE (20, 0)-(35, 11), 15, BF
  FOR y = 0 TO high - 1
    FOR x = 0 TO dots - 1
      fromX = x: IF mirrored THEN fromX = dots - 1 - x
      fromY = y: IF turned THEN fromY = high - 1 - y
      dot$ = MID$(part$(fromY), fromX + 1, 1)
      IF dot$ <> "." THEN
        SELECT CASE dot$
          CASE "x": colour = coat
          CASE "s": colour = stripes
          CASE ELSE: colour = VAL("&H" + dot$)
        END SELECT
        PSET (x, y), colour
        PSET (x + 20, y), 0
      END IF
    NEXT
  NEXT
  GET (0, 0)-(15, 11), pic(0, n)
  GET (20, 0)-(35, 11), pic(0, n + MASKS)
END SUB

' Writes in big letters, made of the small ones: it prints them and looks which dots are lit.
SUB BigText (text$, atX, atY, size)
  LOCATE 1, 1: COLOR 15: PRINT text$
  FOR row = 0 TO 7
    FOR column = 0 TO LEN(text$) * 8 - 1
      IF POINT(column, row) = 15 THEN
        px = atX + column * size: py = atY + row * size
        colour = 12: IF (column + row) MOD 2 THEN colour = 15       ' Like a picnic blanket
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

' What is under this dot of the garden?
FUNCTION GroundAt (x!, y!)
  GroundAt = HEDGE
  IF x! >= 4 AND x! < 316 AND y! >= 12 AND y! < 188 THEN GroundAt = ground(INT(x! / TILE), INT(y! / TILE))
END FUNCTION

' Can an animal stand here? Flowers are no obstacle.
FUNCTION IsFree (x!, y!)
  IsFree = 0
  FOR i = 0 TO 3
    there = GroundAt(x! - 4 + (i MOD 2) * 8, y! - 3 + (i \ 2) * 7)
    IF there = HEDGE OR there = POND OR there = TREE OR there = KENNEL THEN EXIT FUNCTION
  NEXT
  IsFree = -1
END FUNCTION

' Draws a garden on page 2 from its plan, and lays out the food.
SUB DrawGarden
  RESTORE Plans
  FOR n = 1 TO garden
    READ gardenName$, holeX, holeY, things
    SCREEN 7, , 2, 0
    LINE (0, 0)-(319, 199), 0, BF
    LINE (0, 8)-(319, 191), 2, BF
    FOR column = 0 TO 319           ' A mown lawn has stripes
      IF (column \ 20) MOD 2 THEN LINE (column, 8 + (column * 7) MOD 5)-(column, 191), 10, , &H1010
    NEXT
    FOR y = 0 TO 24: FOR column = 0 TO ACROSS: ground(column, y) = 0: NEXT: NEXT
    FOR i = 1 TO things
      READ kind, column, y, wide, high
      IF n = garden THEN DrawThing kind, column, y, wide, high
    NEXT
    FOR i = 0 TO 5
      READ column, y
      IF n = garden THEN
        FOR j = 0 TO 4              ' Five of a kind lie together
          foodX(i * 5 + j + 1) = column * TILE + VAL(MID$("  0-12 12 -7  9", j * 3 + 1, 3))
          foodY(i * 5 + j + 1) = y * TILE + VAL(MID$(" 0-4-6 9 8", j * 2 + 1, 2))
        NEXT
      END IF
    NEXT
  NEXT
  LINE (0, 8)-(319, 191), 6, B: LINE (1, 9)-(318, 190), 14, B, &HF0F0           ' The fence
  startX = holeX * TILE + 4: startY = holeY * TILE + 4
  CIRCLE (startX, startY), 7, 6: PAINT (startX, startY), 0, 6                   ' The mouse hole
  food = 30
  FOR i = 1 TO food
    eaten(i) = 0
    GET (foodX(i), foodY(i))-STEP(7, 7), under(0, i)
    sort = ((i - 1) \ 5) MOD 5 + 1
    PUT (foodX(i), foodY(i)), foodPic(0, sort + BONE), AND
    PUT (foodX(i), foodY(i)), foodPic(0, sort), OR
  NEXT
  SCREEN 7, , 1, 0
  foodLeft = food
  boneTime = 150: boneX = 0
END SUB

' One thing of a plan, and the squares where nobody can walk because of it.
SUB DrawThing (kind, column, row, wide, high)
  x = column * TILE: y = row * TILE
  x2 = x + wide * TILE - 1: y2 = y + high * TILE - 1
  middleX = (x + x2) \ 2: middleY = (y + y2) \ 2
  FOR i = 0 TO wide - 1
    FOR j = 0 TO high - 1
      mark = kind
      IF kind = POND OR kind = TREE THEN            ' These are round
        farX! = (i + .5 - wide / 2) / (wide / 2): farY! = (j + .5 - high / 2) / (high / 2)
        IF farX! * farX! + farY! * farY! > .85 THEN mark = 0
      END IF
      IF mark <> BLANKET THEN ground(column + i, row + j) = mark
    NEXT
  NEXT
  SELECT CASE kind
    CASE HEDGE
      LINE (x + 2, y + 3)-(x2 + 2, y2 + 3), 0, BF
      LINE (x, y)-(x2, y2), 2, BF
      FOR i = 1 TO wide * high * 16 ' Leaves: dark ones below, light ones above
        py = INT(RND * (high * 8 - 1))
        colour = 0: IF RND * high * 8 > py THEN colour = 10
        LINE (x + INT(RND * (wide * 8 - 2)), y + py)-STEP(1 + i MOD 2, 1), colour
      NEXT
      FOR i = 1 TO wide * 2         ' White blossom
        PSET (x + 2 + INT(RND * (wide * 8 - 5)), y + 2 + INT(RND * (high * 8 - 4))), 15
      NEXT
    CASE POND
      flat! = high / wide * .83
      CIRCLE (middleX, middleY), wide * 4 + 2, 7, , , flat!: PAINT (middleX, middleY), 7, 7
      CIRCLE (middleX, middleY), wide * 4 - 1, 1, , , flat!: PAINT (middleX, middleY), 1, 1
      FOR i = 1 TO wide
        LINE (middleX - wide * 2 + INT(RND * wide * 4), middleY - high * 2 + INT(RND * high * 4))-STEP(5, 0), 9
      NEXT
      FOR i = -1 TO 1 STEP 2        ' Water lilies
        CIRCLE (middleX + i * wide * 2, middleY + i * 6), 5, 10, , , .6
        PAINT (middleX + i * wide * 2, middleY + i * 6), 10
        LINE (middleX + i * wide * 2 - 1, middleY + i * 6 - 2)-STEP(2, 2), 13, BF
      NEXT
    CASE BED
      LINE (x, y)-(x2, y2), 6, BF
      FOR i = 0 TO wide * high * 2 - 1
        px = x + 2 + (i MOD (wide * 2)) * 4: py = y + 3 + (i \ (wide * 2)) * 8 + (i MOD 2) * 3
        IF py < y2 - 2 THEN
          LINE (px, py + 1)-(px, py + 3), 10
          LINE (px - 1, py)-(px + 1, py), VAL(MID$("1314121511", (i MOD 5) * 2 + 1, 2))
          PSET (px, py - 1), VAL(MID$("1314121511", (i MOD 5) * 2 + 1, 2))
        END IF
      NEXT
      LINE (x, y)-(x2, y2), 7, B, &HDDDD
    CASE TREE
      CIRCLE (middleX + 3, middleY + 4), wide * 4 + 1, 0: PAINT (middleX + 3, middleY + 4), 0
      CIRCLE (middleX, middleY), wide * 4 + 1, 10: PAINT (middleX, middleY), 2, 10
      FOR i = 1 TO wide * high * 22 ' Leaves, lighter toward the top left
        way! = RND * 6.28: far! = SQR(RND) * wide * 3.8
        px = far! * COS(way!): py = far! * SIN(way!) * .9
        colour = 10: IF px + py > RND * 24 - 12 THEN colour = 0
        LINE (middleX + px, middleY + py)-STEP(1 + i MOD 2, 1), colour
      NEXT
      FOR i = 1 TO 7                ' Apples
        way! = RND * 6.28: far! = SQR(RND) * wide * 3
        LINE (middleX + far! * COS(way!), middleY + far! * SIN(way!) * .83)-STEP(1, 1), 12, BF
      NEXT
    CASE KENNEL
      kennelX = middleX: kennelY = y2 + 4
      LINE (x + 2, y + 8)-(x2 - 2, y2), 6, BF
      FOR i = 0 TO 9: LINE (middleX - 3 - i * 1.5, y + i)-(middleX + 3 + i * 1.5, y + i), 4: NEXT
      CIRCLE (middleX, y2 - 5), 6, 0: PAINT (middleX, y2 - 5), 0
      LINE (middleX - 6, y2 - 5)-(middleX + 6, y2), 0, BF
    CASE BLANKET
      FOR i = 0 TO wide - 1
        FOR j = 0 TO high - 1
          colour = 15: IF (i + j) MOD 2 THEN colour = 12
          LINE (x + i * 8, y + j * 8)-STEP(7, 7), colour, BF
        NEXT
      NEXT
      LINE (x, y)-(x2, y2), 4, B
      LINE (x + 3, y + 6)-(x + 16, y + 15), 6, BF: LINE (x + 3, y + 6)-(x + 16, y + 8), 14, BF
      CIRCLE (x + 9, y + 6), 6, 6, 0, 3.14
  END SELECT
END SUB

' Puts everybody on page 1.
SUB DrawAll (withMouse)
  PCOPY 2, 1
  IF withMouse THEN PutAnimal mouse, mousePicture
  FOR n = 1 TO CATS
    IF cat(n).doing <> GONE THEN
      walk = 0: IF cat(n).doing <> RESTING THEN walk = (frame \ 4) MOD 2
      PutAnimal cat(n), CATPIC + (n - 1) * 4 + cat(n).facing + walk
      IF cat(n).doing = FLEEING THEN COLOR 15: LINE (cat(n).x, cat(n).y - 14)-STEP(1, 4), 15, BF: PSET (cat(n).x, cat(n).y - 8), 15
    END IF
  NEXT
  IF dog.doing THEN
    PutAnimal dog, DOGPIC + dog.facing + (frame \ 3) MOD 2
  ELSE                              ' Its nose looks out of the kennel
    LINE (kennelX - 3, kennelY - 9)-STEP(6, 4), 15, BF: LINE (kennelX - 1, kennelY - 7)-STEP(2, 1), 0, BF
  END IF
END SUB

' The mouse eats what it touches. A bone wakes the dog.
SUB EatFood
  FOR i = 1 TO food
    IF eaten(i) = 0 THEN
      IF ABS(foodX(i) + 4 - mouse.x) < 8 AND ABS(foodY(i) + 4 - mouse.y) < 8 THEN
        eaten(i) = -1
        foodLeft = foodLeft - 1
        score& = score& + 10
        SCREEN 7, , 2, 0
        PUT (foodX(i), foodY(i)), under(0, i), PSET
        SCREEN 7, , 1, 0
        SOUND 500, .3: SOUND 700, .3
        together = 0
        FOR j = ((i - 1) \ 5) * 5 + 1 TO ((i - 1) \ 5) * 5 + 5: together = together + eaten(j): NEXT
        IF together = -5 THEN score& = score& + 50: PLAY "MB T255 O4 L32 C E G"
        ShowNumbers
      END IF
    END IF
  NEXT
  IF boneX > 0 THEN
    IF ABS(boneX + 4 - mouse.x) < 9 AND ABS(boneY + 4 - mouse.y) < 9 THEN
      HideBone
      boneTime = 700
      dog.doing = 1: dog.clock = DOGTIME
      dog.x = kennelX: dog.y = kennelY - 4
      PLAY "MB T200 O2 L16 G P32 G P32 L8 > C"      ' Woof, woof
      FOR n = 1 TO CATS
        IF cat(n).doing <> GONE THEN cat(n).doing = FLEEING: cat(n).clock = 0
      NEXT
    END IF
  END IF
END SUB

' Shows how the game went, and waits for Enter or Esc.
SUB GameOver (won, answer)
  IF score& > best& THEN best& = score&: SaveBest: record = -1
  ShowNumbers
  DrawAll 0
  LINE (52, 56)-(267, 143), 0, BF
  LINE (52, 56)-(267, 143), 15, B: LINE (54, 58)-(265, 141), 12, B
  IF won THEN
    PLAY "MB T160 O3 L8 C E G > C < G > L4 C"
    COLOR 14: Center 9, "NOT A CRUMB IS LEFT!"
  ELSE
    PLAY "MB T120 O2 L8 E D C < L4 G"
    COLOR 12: Center 9, "THE CATS GOT YOU"
  END IF
  COLOR 15: Center 11, "Score" + STR$(score&)
  IF record THEN COLOR 10: Center 13, "Your best yet" ELSE COLOR 7: Center 13, "Best" + STR$(best&)
  COLOR 11: Center 16, "Enter again   Esc leave"
  PCOPY 1, 0
  FOR i = 1 TO 12: Pace .05: NEXT
  DO WHILE ReadKey: LOOP            ' Forget the keys from before
  DO: answer = ReadKey: LOOP UNTIL answer = ENTER OR answer = ESC OR answer = TAP
  IF answer = TAP AND ABS(PEN(6) - 16) < 2 AND PEN(7) > 22 THEN answer = ESC           ' On "Esc leave"
END SUB

SUB HideBone
  SCREEN 7, , 2, 0
  PUT (boneX, boneY), underBone, PSET
  SCREEN 7, , 1, 0
  boneX = 0
END SUB

' Moves an animal toward its goal. When something is in the way, it goes round it on one side.
SUB MoveAnimal (it AS Animal, speed!)
  dx! = it.toX - it.x: dy! = it.toY - it.y
  IF ABS(dx!) + ABS(dy!) < speed! + 1 THEN EXIT SUB
  IF dx! = 0 THEN dx! = .01
  way! = ATN(dy! / dx!): IF dx! < 0 THEN way! = way! + 3.141593
  straight = CINT(way! / .3926991 + 16) MOD 16
  IF it.side = 0 THEN               ' Choose the side with the shorter way round
    it.side = 1
    FOR turn = 1 TO 8
      IF CanGo(it, straight + turn) THEN EXIT FOR
      IF CanGo(it, straight - turn) THEN it.side = -1: EXIT FOR
    NEXT
  END IF
  FOR turn = 0 TO 15
    go = straight + turn * it.side
    IF CanGo(it, go) THEN
      IF turn = 0 THEN it.clock = it.clock + 1 ELSE it.clock = 0
      IF it.clock > 12 THEN it.side = 0
      go = (go + 32) MOD 16
      it.x = it.x + wayX!(go) * speed!: it.y = it.y + wayY!(go) * speed!
      IF ABS(wayX!(go)) > .3 THEN it.facing = 0: IF wayX!(go) < 0 THEN it.facing = 2
      EXIT SUB
    END IF
  NEXT
END SUB

' Is the way free in this of the sixteen directions?
FUNCTION CanGo (it AS Animal, go)
  g = (go + 32) MOD 16
  CanGo = 0
  IF IsFree(it.x + wayX!(g) * 4, it.y + wayY!(g) * 4) THEN CanGo = IsFree(it.x + wayX!(g) * 9, it.y + wayY!(g) * 9)
END FUNCTION

SUB MoveCats (caught)
  speed! = CATSPEED + .15 * (garden - 1)
  FOR n = 1 TO CATS
    fast! = speed!
    away! = SQR((cat(n).x - mouse.x) ^ 2 + (cat(n).y - mouse.y) ^ 2)
    seesMouse = hidden = 0 OR away! < 26            ' Among the flowers a cat must come close
    SELECT CASE cat(n).doing
      CASE GONE
        cat(n).clock = cat(n).clock - 1
        IF cat(n).clock <= 0 AND dog.doing = 0 THEN ComeIn n
      CASE FLEEING
        fast! = 2.6
        cat(n).toX = -20: IF cat(n).x > 160 THEN cat(n).toX = 340
        cat(n).toY = cat(n).y
        MoveAnimal cat(n), fast!
        IF cat(n).x < 14 OR cat(n).x > 306 THEN cat(n).doing = GONE: cat(n).clock = 120 + n * 60
      CASE RESTING                  ' Midnight waits for you to come near
        cat(n).clock = cat(n).clock - 1
        IF cat(n).clock <= 0 OR (seesMouse AND away! < 62) THEN
          cat(n).doing = HUNTING: cat(n).side = 0: cat(n).clock = 0
          IF seesMouse AND away! < 62 THEN SOUND 220, .5: SOUND 330, .5
        END IF
      CASE HUNTING
        IF seesMouse THEN
          cat(n).toX = mouse.x: cat(n).toY = mouse.y
          IF n = 3 AND away! > 40 THEN              ' Smoke runs to where you will be
            cat(n).toX = mouse.x + goX * 60: cat(n).toY = mouse.y + goY * 60
          END IF
          IF n = 2 THEN IF away! < 62 THEN fast! = fast! * 1.6 ELSE fast! = fast! * .8
        ELSEIF ABS(cat(n).x - cat(n).toX) + ABS(cat(n).y - cat(n).toY) < 12 OR RND < .01 THEN
          cat(n).toX = 20 + RND * 280: cat(n).toY = 24 + RND * 150              ' She has lost you
        END IF
        IF n = 2 AND RND < .012 THEN cat(n).doing = RESTING: cat(n).clock = 40 + INT(RND * 90)
        MoveAnimal cat(n), fast!
    END SELECT
    IF cat(n).doing <> GONE AND cat(n).doing <> FLEEING AND away! < 10 THEN caught = -1
  NEXT
END SUB

' A cat jumps over the fence, at a place that is far from the mouse.
SUB ComeIn (n)
  DO
    cat(n).x = 14: IF RND < .5 THEN cat(n).x = 305
    cat(n).y = 24 + RND * 150
    IF RND < .4 THEN cat(n).x = 20 + RND * 280: cat(n).y = 18: IF RND < .5 THEN cat(n).y = 180
    away! = ABS(cat(n).x - mouse.x) + ABS(cat(n).y - mouse.y)
  LOOP UNTIL IsFree(cat(n).x, cat(n).y) AND away! > 110
  cat(n).doing = HUNTING: cat(n).clock = 0: cat(n).side = 0
  cat(n).toX = mouse.x: cat(n).toY = mouse.y
  SOUND 700, .6: SOUND 600, .6
END SUB

' The dog jumps over everything and runs after the nearest cat. Then it trots home.
SUB MoveDog
  IF dog.doing = 0 THEN EXIT SUB
  dog.clock = dog.clock - 1
  nearest! = 1000: dog.toX = kennelX: dog.toY = kennelY - 4
  IF dog.clock > 0 THEN
    FOR n = 1 TO CATS
      IF cat(n).doing <> GONE THEN
        away! = SQR((cat(n).x - dog.x) ^ 2 + (cat(n).y - dog.y) ^ 2)
        IF away! < nearest! THEN nearest! = away!: dog.toX = cat(n).x: dog.toY = cat(n).y: prey = n
      END IF
    NEXT
    IF prey > 0 AND nearest! < 12 THEN              ' Got her by the tail
      cat(prey).doing = GONE: cat(prey).clock = 330
      score& = score& + 100
      ShowNumbers
      PLAY "MB T255 O5 L32 C < G E C"
    END IF
  END IF
  dx! = dog.toX - dog.x: dy! = dog.toY - dog.y
  away! = SQR(dx! * dx! + dy! * dy!)
  IF away! > 4 THEN
    dog.x = dog.x + dx! / away! * 3.1: dog.y = dog.y + dy! / away! * 3.1
    dog.facing = 0: IF dx! < 0 THEN dog.facing = 2
  ELSEIF dog.clock <= 0 THEN
    dog.doing = 0
  END IF
END SUB

SUB MoveMouse
  hidden = GroundAt(mouse.x, mouse.y) = BED
  speed! = MOUSESPEED: IF hidden THEN speed! = speed! * BEDSPEED
  wasX! = mouse.x: wasY! = mouse.y
  IF led = 2 THEN
    MoveAnimal mouse, speed!
    goX = CINT((mouse.x - wasX!) / speed!): goY = CINT((mouse.y - wasY!) / speed!)
    IF mouse.clock > 3 THEN led = 1
  ELSE
    IF goX <> 0 AND goY <> 0 THEN speed! = speed! * .72
    IF goX THEN IF IsFree(mouse.x + goX * speed!, mouse.y) THEN mouse.x = mouse.x + goX * speed!
    IF goY THEN IF IsFree(mouse.x, mouse.y + goY * speed!) THEN mouse.y = mouse.y + goY * speed!
    IF led = 1 AND mouse.x = wasX! AND mouse.y = wasY! THEN
      IF IsFree(mouse.toX, mouse.toY) THEN led = 2: mouse.side = 0: mouse.clock = 0
    END IF
  END IF
  walk = 0: IF goX <> 0 OR goY <> 0 THEN walk = (frame \ 4) MOD 2
  IF goX > 0 THEN mouse.facing = 0
  IF goX < 0 THEN mouse.facing = 2
  IF goX = 0 AND goY < 0 THEN mouse.facing = 4
  IF goX = 0 AND goY > 0 THEN mouse.facing = 6
  mousePicture = MOUSEPIC + mouse.facing + walk
END SUB

' Waits until this many seconds have gone by since the last time it was called.
SUB Pace (seconds!)
  STATIC last#
  DO: LOOP WHILE TIMER >= last# AND TIMER < last# + seconds!
  last# = TIMER
END SUB

SUB PlayGame (answer)
  score& = 0: mice = FIRSTMICE
  FOR garden = 1 TO GARDENS
    DrawGarden
    ShowNumbers
    DO
      PlayRound caught, answer
      IF answer = ESC THEN
        IF score& > best& THEN best& = score&: SaveBest
        EXIT SUB
      END IF
      IF caught THEN mice = mice - 1: ShowNumbers
      IF mice = 0 THEN GameOver 0, answer: EXIT SUB
    LOOP WHILE caught
    PLAY "MB T200 O3 L16 C E G > C E L8 G"
    score& = score& + 200
    mice = mice + 1                 ' One more for the next garden
    FOR i = 1 TO 24: Pace .05: NEXT
  NEXT
  garden = GARDENS
  GameOver -1, answer
END SUB

' Goes on until the mouse is caught or all the food is gone.
SUB PlayRound (caught, answer)
  answer = 0: caught = 0
  mouse.x = startX: mouse.y = startY: mouse.facing = 0
  goX = 0: goY = 0: dog.doing = 0
  touching = 0: led = 0
  FOR n = 1 TO CATS                 ' One after the other they jump over the fence
    cat(n).doing = GONE: cat(n).clock = 60 + (n - 1) * (260 - garden * 50)
  NEXT
  FOR i = 1 TO 40
    MoveMouse
    DrawAll -1
    COLOR 15: Center 25, "  " + gardenName$ + "  "
    PCOPY 1, 0
    ReadKeys pressed
    IF pressed = ESC THEN answer = ESC: EXIT SUB
    Pace .033
  NEXT
  DO
    frame = (frame + 1) MOD 8000
    ReadKeys pressed
    IF pressed = ESC THEN answer = ESC: EXIT SUB
    IF pressed = 80 OR pressed = 112 THEN           ' The letter P
      COLOR 15: Center 25, "     Paused     ": PCOPY 1, 0
      DO: LOOP UNTIL ReadKey
      goX = 0: goY = 0
    END IF
    IF boneX = 0 AND dog.doing = 0 THEN boneTime = boneTime - 1: IF boneTime <= 0 THEN ShowBone
    MoveMouse
    EatFood
    MoveCats caught
    MoveDog
    DrawAll -1
    PCOPY 1, 0
    Pace .033
  LOOP UNTIL caught OR foodLeft = 0
  IF caught THEN
    PLAY "MB T200 O4 L16 C < G E C < G"
    FOR i = 1 TO 24                 ' Stars around the mouse
      DrawAll -1
      FOR star = 0 TO 4
        way! = star * 1.2566 + i * .25
        LINE (mouse.x + 12 * COS(way!), mouse.y + 9 * SIN(way!))-STEP(1, 1), 14 + star MOD 2, BF
      NEXT
      PCOPY 1, 0
      Pace .05
    NEXT
  END IF
END SUB

SUB PutAnimal (it AS Animal, n)
  px = it.x - 8: py = it.y - 6
  IF n < CATPIC THEN px = it.x - 6  ' The mouse is smaller
  IF px < 0 THEN px = 0
  IF px > 304 THEN px = 304
  IF py < 8 THEN py = 8
  PUT (px, py), pic(0, n + MASKS), AND
  PUT (px, py), pic(0, n), OR
END SUB

' The number of the key that was pressed: 0 for none, and 1000 more for arrows and the like. A finger or the
' mouse arrives as the touch of a light pen, and gives TAP.
FUNCTION ReadKey
  k$ = INKEY$
  IF LEN(k$) = 1 THEN ReadKey = ASC(k$)
  IF LEN(k$) = 2 THEN ReadKey = 1000 + ASC(RIGHT$(k$, 1))
  IF LEN(k$) = 0 THEN IF PEN(0) THEN ReadKey = TAP
END FUNCTION

' Finds out where the mouse should run. An arrow key counts for as long as it's down, so two of them make it
' run aslant: port 96 of the keyboard gives a key's number plus 128 when it comes up. (Up is 72, Left 75,
' Right 77 and Down 80.) Buttons on a screen give nothing there. Then the mouse runs on until the next one.
SUB ReadKeys (pressed)
  code = INP(96)
  SELECT CASE code - 128
    CASE 75: IF goX = -1 THEN goX = 0
    CASE 77: IF goX = 1 THEN goX = 0
    CASE 72: IF goY = -1 THEN goY = 0
    CASE 80: IF goY = 1 THEN goY = 0
  END SELECT
  pressed = 0
  DO
    k = ReadKey
    SELECT CASE k
      CASE LEFTKEY: goX = -1: IF code = 0 THEN goY = 0
      CASE RIGHTKEY: goX = 1: IF code = 0 THEN goY = 0
      CASE UPKEY: goY = -1: IF code = 0 THEN goX = 0
      CASE DOWNKEY: goY = 1: IF code = 0 THEN goX = 0
      CASE SPACEBAR: goX = 0: goY = 0
      CASE TAP: touching = -1
      CASE IS > 0: pressed = k
    END SELECT
    IF k > 0 THEN led = 0
  LOOP WHILE k
  IF touching THEN mouse.toX = PEN(4): mouse.toY = PEN(5): touching = PEN(3): IF led = 0 THEN led = 1
  IF led THEN                       ' Aslant at first, and then straight ahead
    goX = SGN(mouse.toX - mouse.x): IF ABS(mouse.toX - mouse.x) < 2 THEN goX = 0
    goY = SGN(mouse.toY - mouse.y): IF ABS(mouse.toY - mouse.y) < 2 THEN goY = 0
    IF goX = 0 AND goY = 0 THEN led = 0
  END IF
END SUB

SUB ReadPictures
  DIM part$(11)
  RESTORE Pictures
  FOR n = 1 TO 7
    FOR i = 0 TO 11: READ part$(i): NEXT
    SELECT CASE n
      CASE 1, 2                     ' The mouse to the right, and mirrored to the left
        AddPicture MOUSEPIC + n - 1, part$(), 0, 0, 0, 0
        AddPicture MOUSEPIC + n + 1, part$(), -1, 0, 0, 0
      CASE 3                        ' Up, and upside down. Mirrored it moves its feet
        FOR i = 0 TO 3
          AddPicture MOUSEPIC + 4 + i, part$(), i MOD 2, i \ 2, 0, 0
        NEXT
      CASE 4, 5                     ' Three coats for the cats: ginger, black and grey
        FOR c = 0 TO CATS - 1
          coat = VAL(MID$(" 6 0 7", c * 2 + 1, 2)): stripes = VAL(MID$("14 8 8", c * 2 + 1, 2))
          AddPicture CATPIC + c * 4 + n - 4, part$(), 0, 0, coat, stripes
          AddPicture CATPIC + c * 4 + n - 2, part$(), -1, 0, coat, stripes
        NEXT
      CASE 6, 7
        AddPicture DOGPIC + n - 6, part$(), 0, 0, 0, 0
        AddPicture DOGPIC + n - 4, part$(), -1, 0, 0, 0
    END SELECT
  NEXT
  FOR n = 1 TO BONE
    LINE (0, 0)-(7, 7), 0, BF: LINE (10, 0)-(17, 7), 15, BF
    FOR y = 0 TO 7
      READ dots$
      FOR x = 0 TO 7
        dot$ = MID$(dots$, x + 1, 1)
        IF dot$ <> "." THEN PSET (x, y), VAL("&H" + dot$): PSET (x + 10, y), 0
      NEXT
    NEXT
    GET (0, 0)-(7, 7), foodPic(0, n)
    GET (10, 0)-(17, 7), foodPic(0, n + BONE)       ' Its mask
  NEXT
  CLS
END SUB

' A bone turns up somewhere on the grass.
SUB ShowBone
  DO
    boneX = 20 + INT(RND * 270): boneY = 24 + INT(RND * 145)
    fits = IsFree(boneX + 4!, boneY + 4!) AND GroundAt(boneX + 4!, boneY + 4!) = 0
    FOR i = 1 TO food
      IF ABS(foodX(i) - boneX) < 12 AND ABS(foodY(i) - boneY) < 12 THEN fits = 0
    NEXT
  LOOP UNTIL fits
  SCREEN 7, , 2, 0
  GET (boneX, boneY)-STEP(7, 7), underBone
  PUT (boneX, boneY), foodPic(0, BONE * 2), AND
  PUT (boneX, boneY), foodPic(0, BONE), OR
  SCREEN 7, , 1, 0
  SOUND 900, .4: SOUND 1200, .4
END SUB

SUB ShowNumbers
  SCREEN 7, , 2, 0
  COLOR 10
  LOCATE 1, 2: PRINT "Score"; : LOCATE 1, 16: PRINT "Garden"; : LOCATE 1, 30: PRINT "Best";
  LOCATE 25, 2: PRINT "Mice"; : LOCATE 25, 29: PRINT "Food";
  COLOR 15
  LOCATE 1, 7: PRINT score&; : LOCATE 1, 22: PRINT garden;
  LOCATE 1, 34: IF score& > best& THEN PRINT score&;  ELSE PRINT best&;
  LOCATE 25, 6: PRINT mice; : LOCATE 25, 33: PRINT foodLeft;
  SCREEN 7, , 1, 0
END SUB

SUB TitleScreen (answer)
  DIM word(2500)
  LINE (0, 0)-(319, 199), 0, BF
  BigText "PICNIC", 40, 40, 5
  GET (40, 40)-(279, 79), word
  garden = 1: DrawGarden
  mouse.x = 160: mouse.y = 180: dog.doing = 0
  FOR n = 1 TO CATS: cat(n).doing = GONE: NEXT
  DO WHILE ReadKey: LOOP
  DO
    frame = (frame + 1) MOD 8000
    PCOPY 2, 1
    LINE (24, 16)-(295, 183), 0, BF
    LINE (24, 16)-(295, 183), 15, B: LINE (26, 18)-(293, 181), 12, B
    PUT (44, 24), word, PSET
    RESTORE Cats
    FOR n = 1 TO CATS
      READ who$, habit$
      cat(n).x = 48: cat(n).y = 70 + n * 16
      PutAnimal cat(n), CATPIC + (n - 1) * 4 + ((frame + n * 5) \ 8) MOD 2
      IF n = 2 THEN LINE (39, 94)-(56, 110), 2, BF: PutAnimal cat(n), CATPIC + 4 + (frame \ 8) MOD 2       ' A black cat needs grass
      COLOR VAL(MID$("14 8 7", n * 2 - 1, 2)): LOCATE 9 + n * 2, 9: PRINT who$; " ";
      COLOR 7: PRINT habit$;
    NEXT
    COLOR 10: Center 17, "Flowers hide you."
    Center 18, "A bone wakes the dog."
    COLOR 7: Center 20, CHR$(27) + CHR$(24) + CHR$(25) + CHR$(26) + " run   Space stop"
    COLOR 11: Center 22, "Enter starts   Esc leaves"
    PCOPY 1, 0
    Pace .033
    answer = ReadKey
  LOOP UNTIL answer = ENTER OR answer = SPACEBAR OR answer = ESC OR answer = TAP
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "PICNIC.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "PICNIC.DAT" FOR INPUT AS #1
  IF NOT EOF(1) THEN INPUT #1, best&
  CLOSE #1
END SUB

SUB SaveBest
  OPEN "PICNIC.DAT" FOR OUTPUT AS #1
  PRINT #1, best&
  CLOSE #1
END SUB
