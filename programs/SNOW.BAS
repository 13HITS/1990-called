' Title: Winter village
' Kind: Graphics
' About: Evening falls over a village, and the snow piles up on its roofs.
' Keys: Space a gust of wind. Arrows wind and snow. Enter music. Esc ends.
' Touch: Tap for a gust, or slide to turn the wind. Enter is for the music, and Up and Down for more or less snow. Buttons: enter, up, down
'
' How it works: the village is painted once. A copy of it is kept in an array,
' so that a flake that moves on can put back the dot that it covered. Lights
' and nightfall are only the palette, which changes without any painting.
DEFINT A-Z

' Things to try:
CONST FLAKES = 330            ' The most flakes in the air
CONST DEEP = 7                ' How high the snow gets on a roof
CONST NIGHTFALL = 90          ' Seconds until it is quite dark

CONST PUFFS = 27              ' Puffs of smoke from three chimneys
CONST SNOW1 = 100, SNOW2 = 101

DIM SHARED scene(32001)       ' The village, two dots to a number
DIM SHARED x!(FLAKES), y!(FLAKES), old(FLAKES) AS LONG
DIM SHARED catch(319), pile(319)           ' Roofs and trees: where snow lands
DIM SHARED bare(319, DEEP)                 ' What each layer of snow has covered
DIM SHARED drift(319)                      ' And in front, at the bottom
DIM SHARED puffx!(PUFFS), puffy!(PUFFS), age(PUFFS)
DIM SHARED chimneyx(2), chimneyy(2), chimneys
DIM SHARED wind!, falling, gust, evening!, tick, notice#
DIM SHARED tune, music

RANDOMIZE TIMER
SCREEN 13
PEN ON
DEF SEG = &HA000              ' Where the dots of SCREEN 13 are, for PEEK and POKE
Nightfall
Lights
PaintVillage
GET (0, 0)-(319, 199), scene
FOR i = 1 TO FLAKES
  x!(i) = RND * 319: y!(i) = RND * 199
  old(i) = -1
NEXT
FOR i = 1 TO PUFFS: age(i) = -RND * 90: NEXT
wind! = .3: falling = 220: music = 1
Tell
notice# = TIMER + 10
begin# = TIMER

DO
  t# = TIMER
  tick = (tick + 1) MOD 30000
  k$ = INKEY$
  ' A finger that slides makes the wind. If it only taps, there is a gust.
  IF PEN(0) THEN held = 1
  IF held THEN
    slid = PEN(4) - PEN(1)
    IF ABS(slid) > 16 THEN held = 2
    IF ABS(slid) > 112 THEN slid = 112 * SGN(slid)
    IF held = 2 THEN wind! = slid / 80
    IF PEN(3) = 0 THEN
      IF held = 1 THEN k$ = " "
      held = 0
    END IF
  END IF
  SELECT CASE k$
    CASE " ": gust = 70: Whoosh
    CASE CHR$(13): music = 1 - music: tune = 0
    CASE CHR$(0) + "K": IF wind! > -1.4 THEN wind! = wind! - .3
    CASE CHR$(0) + "M": IF wind! < 1.4 THEN wind! = wind! + .3
    CASE CHR$(0) + "H": IF falling < FLAKES - 40 THEN falling = falling + 55
    CASE CHR$(0) + "P": IF falling > 40 THEN falling = falling - 55
  END SELECT
  IF notice# > 0 AND t# > notice# THEN HideWords
  IF gust > 0 THEN gust = gust - 1: BlowAway

  IF tick MOD 4 = 0 THEN
    evening! = (t# - begin#) / NIGHTFALL
    IF evening! > 1 THEN evening! = 1
    IF evening! < 0 THEN evening! = 0
    Lights
    IF tick MOD 32 = 0 AND evening! < 1 OR tick < 8 THEN Nightfall
  END IF
  MoveSmoke
  MoveSnow
  Sleigh
  IF music AND PLAY(0) < 3 THEN PlayMore
  DO: LOOP WHILE TIMER < t# + .033
LOOP UNTIL k$ = CHR$(27)

SCREEN 0: WIDTH 80
PRINT "Sleep well!"

' While the wind blows, it takes the snow off the roofs.
SUB BlowAway
  FOR n = 1 TO 40
    x = RND * 319
    IF pile(x) > 0 THEN
      catch(x) = catch(x) + 1
      Cover x, catch(x), bare(x, pile(x))
      pile(x) = pile(x) - 1
      IF pile(x) > 0 THEN Cover x, catch(x) + 1, SNOW1
    END IF
  NEXT
END SUB

' A church with a pointed tower
SUB Church (x, y)
  LINE (x, y - 26)-(x + 44, y), 83, BF                 ' The nave
  FOR i = 0 TO 15
    LINE (x + i \ 2, y - 27 - i)-(x + 46, y - 27 - i), 78
    IF i MOD 4 = 3 THEN LINE (x + i \ 2, y - 27 - i)-(x + 46, y - 27 - i), 79
  NEXT
  Roof x, x + 44, y - 42
  FOR i = 0 TO 3
    LINE (x + 19 + i * 7 - 1, y - 17)-(x + 19 + i * 7 + 1, y - 7), 85 + i MOD 3, BF
    PSET (x + 19 + i * 7, y - 18), 85 + i MOD 3
  NEXT
  LINE (x - 4, y - 50)-(x + 13, y), 83, BF             ' The tower
  LINE (x + 9, y - 50)-(x + 13, y), 84, BF
  FOR i = 0 TO 30                                      ' Its spire
    LINE (x - 5 + i * 10 \ 31, y - 51 - i)-(x + 14 - i * 10 \ 31, y - 51 - i), 79
    LINE (x - 5 + i * 10 \ 31, y - 51 - i)-(x + 3, y - 51 - i), 78
    Catches x - 5 + i * 10 \ 31, y - 52 - i
    Catches x + 14 - i * 10 \ 31, y - 52 - i
  NEXT
  LINE (x + 4, y - 92)-(x + 4, y - 81), 94
  LINE (x + 2, y - 89)-(x + 6, y - 89), 94
  CIRCLE (x + 4, y - 41), 4, 85: PAINT (x + 4, y - 41), 85
  LINE (x + 4, y - 41)-(x + 4, y - 43), 112
  LINE (x + 4, y - 41)-(x + 6, y - 41), 112
  LINE (x + 2, y - 30)-(x + 6, y - 22), 86, BF
  LINE (x + 1, y - 10)-(x + 7, y), 82, BF
END SUB

' Snow lands here from now on
SUB Catches (x, y)
  IF x < 0 OR x > 319 THEN EXIT SUB
  IF y < catch(x) THEN catch(x) = y
END SUB

' Changes a dot of the village for good.
SUB Cover (x, y, c)
  p& = y * 320& + x
  POKE p&, c
  i = 2 + p& \ 2
  IF p& AND 1 THEN scene(i) = (scene(i) AND 255) OR c * 256 ELSE scene(i) = (scene(i) AND &HFF00) OR c
END SUB

' What the village has here, without what is falling in front of it
FUNCTION Dot (x, y)
  p& = y * 320& + x
  IF p& AND 1 THEN Dot = (scene(2 + p& \ 2) AND &HFF00) \ 256 AND 255 ELSE Dot = scene(2 + p& \ 2) AND 255
END FUNCTION

SUB Dye (n, r!, g!, b!)
  r& = r!: g& = g!: b& = b!
  PALETTE n, b& * 65536 + g& * 256 + r&
END SUB

' The dots under the words come back from the array. The size that PUT needs
' takes the place of four dots for a moment.
SUB HideWords
  notice# = 0
  i = 184 * 160
  a = scene(i): b = scene(i + 1)
  scene(i) = 2560: scene(i + 1) = 16
  PUT (0, 184), scene(i), PSET
  scene(i) = a: scene(i + 1) = b
END SUB

' A house with its left bottom corner here. The wall and the roof have a dark
' colour right after the light one.
SUB House (x, y, w, h, wall, roof1, lit)
  LINE (x, y - h)-(x + w, y), wall, BF
  LINE (x + w - 3, y - h)-(x + w, y), wall + 1, BF
  LINE (x, y - h)-(x + w, y - h + 1), wall + 1, BF     ' In the shade of the roof
  high = w * 2 \ 5
  FOR i = 0 TO high
    a = x - 4 + i * 3 \ 4: b = x + w + 4 - i * 3 \ 4
    c = roof1: IF i MOD 4 = 3 THEN c = roof1 + 1
    LINE (a, y - h - i)-(b, y - h - i), c
    Catches a, y - h - i - 1: Catches b, y - h - i - 1
  NEXT
  Roof a, b, y - h - high
  LINE (x - 4, y - h + 1)-(x + w + 4, y - h + 1), SNOW2
  ' Chimney
  cx = x + w - 11: cy = y - h - high - 5
  LINE (cx, cy)-(cx + 4, cy + 9), 80, BF
  LINE (cx + 4, cy)-(cx + 4, cy + 9), 81
  LINE (cx - 1, cy)-(cx + 5, cy), SNOW1
  IF chimneys < 3 AND lit > 1 THEN
    chimneyx(chimneys) = cx + 2: chimneyy(chimneys) = cy - 2
    chimneys = chimneys + 1
  END IF
  ' Windows on both sides of the door
  d = x + w \ 2 - 3
  LINE (d, y - 11)-(d + 6, y), 82, BF
  PSET (d + 5, y - 5), 94
  FOR i = 0 TO 1
    wx = x + 4 + i * (w - 16)
    LINE (wx - 1, y - h + 5)-(wx + 8, y - h + 13), 82, BF
    LINE (wx, y - h + 6)-(wx + 7, y - h + 12), 85 + (lit + i * 2) MOD 5, BF
    LINE (wx, y - h + 9)-(wx + 7, y - h + 9), 82
    LINE (wx + 3, y - h + 6)-(wx + 3, y - h + 12), 82
    LINE (wx - 1, y - h + 14)-(wx + 8, y - h + 14), SNOW1
    FOR j = 0 TO 5                                     ' Light on the snow
      LINE (wx - 1 - j, y + 2 + j)-(wx + 6 + j, y + 2 + j), 66 + (j > 2) * -1, , &H7777 + j * 257
    NEXT
  NEXT
END SUB

' Windows flicker like candles, and the lights on the tree take turns.
SUB Lights
  FOR i = 0 TO 4
    a! = .84 + SIN(tick * .05 + i * 2) * .05 + RND * .09
    Dye 85 + i, 63 * a!, (50 - i * 2) * a!, (20 - i * 3) * a!
  NEXT
  FOR i = 0 TO 3
    IF ((tick \ 12 + i) AND 3) < 2 THEN a! = 1 ELSE a! = .3
    SELECT CASE i
      CASE 0: Dye 90, 63 * a!, 12 * a!, 10 * a!
      CASE 1: Dye 91, 63 * a!, 52 * a!, 10 * a!
      CASE 2: Dye 92, 14 * a!, 36 * a!, 63 * a!
      CASE 3: Dye 93, 62 * a!, 20 * a!, 56 * a!
    END SELECT
  NEXT
  a! = .8 + SIN(tick * .12) * .2
  Dye 94, 63 * a!, 58 * a!, 24 * a!
END SUB

SUB MoveSmoke
  FOR i = 1 TO PUFFS
    age(i) = age(i) + 1
    IF age(i) > 0 THEN
      size = 1 + age(i) \ 30
      IF age(i) > 1 THEN Uncover2 INT(puffx!(i)), INT(puffy!(i)), size
      IF age(i) = 1 OR age(i) > 100 OR puffy!(i) < 5 THEN
        n = i MOD chimneys
        puffx!(i) = chimneyx(n): puffy!(i) = chimneyy(n) - 1
        age(i) = 1 + RND * 5
      END IF
      push! = wind!: IF gust > 0 THEN push! = push! + 2
      puffx!(i) = puffx!(i) + push! * (.25 + age(i) * .006) + (RND - .5) * .5
      puffy!(i) = puffy!(i) - .52 + age(i) * .002
      IF puffx!(i) < 2 OR puffx!(i) > 312 THEN age(i) = 101
      size = 1 + (age(i) + 1) \ 30
      c = 106 + age(i) \ 38
      x = INT(puffx!(i)): y = INT(puffy!(i))
      FOR yy = y TO y + size
        FOR xx = x + (yy AND 1) TO x + size STEP 2     ' Every other dot: thin
          POKE yy * 320& + xx, c
        NEXT
      NEXT
    END IF
  NEXT
END SUB

' Moves the flakes. A third of them are far away, small and slow, and the last
' third are near, large and fast. Those between them settle on the roofs.
SUB MoveSnow
  push! = wind!
  IF gust > 0 THEN push! = push! + 5 * SIN(gust / 70 * 3.14)
  limit = 199: IF notice# > 0 THEN limit = 183
  FOR i = 1 TO FLAKES
    p& = old(i)
    kind = i MOD 3
    IF p& >= 0 THEN           ' Put back what was there
      IF p& AND 1 THEN c = (scene(2 + p& \ 2) AND &HFF00) \ 256 AND 255 ELSE c = scene(2 + p& \ 2) AND 255
      POKE p&, c
      IF kind = 2 THEN
        q& = p& + 1
        IF q& AND 1 THEN c = (scene(2 + q& \ 2) AND &HFF00) \ 256 AND 255 ELSE c = scene(2 + q& \ 2) AND 255
        POKE q&, c
      END IF
      old(i) = -1
    ELSEIF y!(i) >= limit AND i > falling THEN
      kind = 9                ' It has stopped snowing here
    END IF

    IF kind < 9 THEN
      y! = y!(i) + .55 + kind * .5
      x! = x!(i) + push! * (.5 + kind * .4) + SIN(tick * .04 + i) * .3
      IF x! < 0 THEN x! = x! + 319
      IF x! >= 319 THEN x! = x! - 319
      IF x! >= 319 OR x! < 0 THEN x! = 0
      x = INT(x!): y = INT(y!)
      down = 0
      IF kind = 1 THEN
        IF y >= catch(x) AND y < catch(x) + 5 AND (i AND 3) THEN down = 1: Settle x
        IF y > 125 + (i * 7) MOD 62 THEN down = 1: Whiten x, y
      ELSEIF kind = 2 THEN
        IF y >= drift(x) THEN down = 1: PileUp x
      ELSEIF y > 112 + (i * 5) MOD 50 THEN
        down = 1
      END IF
      IF down OR y > 199 THEN
        y! = 0
        IF i > falling THEN y! = 250: x! = RND * 318
        IF y! = 0 THEN x! = RND * 318
      ELSEIF y <= limit THEN
        p& = y * 320& + x
        old(i) = p&
        POKE p&, 103 + kind
        IF kind = 2 THEN POKE p& + 1, 105
      END IF
      x!(i) = x!: y!(i) = y!
      IF i <= falling AND y!(i) > 200 THEN y!(i) = 0
    ELSEIF i <= falling THEN
      y!(i) = 0
    END IF
  NEXT
END SUB

' Mixes the colours of the dusk and of the night.
SUB Nightfall
  RESTORE Skies
  DIM a!(5), b!(5)
  FOR part = 1 TO 4           ' Sky at the top, sky below, snow far and near
    READ first, last
    FOR j = 0 TO 5: READ dusk, night: a!(j) = dusk + (night - dusk) * evening!: NEXT
    FOR i = first TO last
      p! = (i - first) / (last - first)
      Dye i, a!(0) + (a!(3) - a!(0)) * p!, a!(1) + (a!(4) - a!(1)) * p!, a!(2) + (a!(5) - a!(2)) * p!
    NEXT
  NEXT
  DO
    READ n
    IF n = 0 THEN EXIT DO
    READ r1, g1, b1, r2, g2, b2
    Dye n, r1 + (r2 - r1) * evening!, g1 + (g2 - g1) * evening!, b1 + (b2 - b1) * evening!
  LOOP
END SUB

' First and last colour. Then red, green and blue where it starts and where it
' ends, each one by dusk and by night.
Skies:
DATA 1, 22, 10,1, 14,3, 34,12, 36,5, 26,9, 42,24
DATA 23, 40, 37,5, 26,9, 42,24, 63,12, 40,17, 30,32
DATA 50, 57, 34,12, 34,18, 48,34, 42,17, 43,24, 54,40
DATA 58, 65, 43,18, 44,25, 54,41, 54,30, 55,37, 61,52
' One colour each: by dusk, and by night
DATA 41, 34,24,42, 60,60,56,  42, 62,58,46, 63,62,54,  43, 54,48,40, 54,54,48
DATA 44, 34,26,44, 14,18,36,  45, 26,22,42, 8,12,29
DATA 46, 30,22,40, 8,10,24,  47, 50,40,52, 18,22,40,  48, 38,32,48, 12,16,32
DATA 66, 60,50,30, 58,46,22,  67, 54,48,40, 46,40,34
DATA 70, 48,36,26, 28,21,20,  71, 36,26,20, 19,14,15,  72, 44,28,24, 27,17,18
DATA 73, 33,20,18, 18,11,13,  74, 36,38,42, 20,22,30,  75, 26,28,32, 13,15,22
DATA 76, 40,14,12, 23,8,11,  77, 30,9,9, 16,5,8,  78, 24,26,34, 12,14,24
DATA 79, 17,19,27, 8,9,17,  80, 34,18,14, 19,10,10,  81, 24,12,10, 13,6,8
DATA 82, 14,9,8, 8,5,6,  83, 42,40,42, 24,24,32,  84, 31,30,34, 16,16,24
DATA 95, 5,17,14, 3,10,11,  96, 9,25,17, 5,15,14,  97, 15,33,22, 9,20,18
DATA 100, 63,60,62, 48,53,62,  101, 53,51,58, 36,41,54,  102, 43,42,53, 26,30,46
DATA 103, 48,42,54, 28,33,48,  104, 60,56,60, 48,52,60,  105, 63,62,63, 60,62,63
DATA 106, 50,46,50, 34,34,42,  107, 44,38,48, 24,25,36,  108, 40,33,47, 16,18,32
DATA 110, 62,34,8, 50,26,8,  111, 56,8,12, 40,6,12,  112, 6,5,8, 3,3,6
DATA 113, 36,30,34, 18,18,28,  114, 63,55,30, 63,55,30
DATA 120, 63,63,63, 63,63,63,  121, 50,50,58, 44,48,60, 0

' Paints everything that stays, from far away to near.
SUB PaintVillage
  FOR i = 0 TO 319: catch(i) = 999: drift(i) = 200: NEXT
  FOR y = 0 TO 109: LINE (0, y)-(319, y), 1 + y * 40 \ 110: NEXT
  FOR i = 1 TO 75: PSET (RND * 319, RND * 78), 41: NEXT
  CIRCLE (62, 32), 21, 45: PAINT (62, 32), 45
  CIRCLE (62, 32), 17, 44: PAINT (62, 32), 44
  CIRCLE (62, 32), 13, 42: PAINT (62, 32), 42
  CIRCLE (58, 29), 3, 43: CIRCLE (66, 35), 4, 43, 1, 5: PSET (65, 26), 43

  ' Mountains, with snow on the side of the light
  FOR x = 0 TO 319
    top! = 88 - ABS(((x + 37) MOD 92) - 46) * -.5 - 16 + 5 * SIN(x * .21) + 2.5 * SIN(x * .57)
    LINE (x, top!)-(x, 112), 46
    IF (x + 37) MOD 92 < 46 THEN c = 47 ELSE c = 48
    LINE (x, top!)-(x, top! + 7 + 4 * SIN(x * .9)), c
  NEXT
  ' Hills, then the ground
  FOR x = 0 TO 319
    y = 106 + 5 * SIN(x * .025 + 1) + 2 * SIN(x * .07)
    FOR i = y TO 199
      c = 50 + (i - 101) \ 6
      IF c > 65 THEN c = 65
      IF ((i - 101) MOD 6) > 3 AND ((x + i) AND 1) AND c < 65 THEN c = c + 1
      PSET (x, i), c
    NEXT
  NEXT
  FOR i = 0 TO 26
    x = (i * 47 + RND * 20) MOD 318
    Spruce x, 113 + RND * 7, 7 + RND * 7, 0
  NEXT

  ' The path winds from the front to the church
  FOR y = 134 TO 199
    x = 158 + 26 * SIN((y - 134) * .045)
    w = 3 + (y - 134) \ 6
    LINE (x - w, y)-(x + w, y), 113
    IF y AND 1 THEN LINE (x - w, y)-(x + w, y), 58 + (y - 134) \ 11, , &H5A5A
  NEXT

  Spruce 12, 139, 30, 0
  Spruce 119, 131, 22, 0
  Spruce 306, 140, 34, 0
  Church 138, 134
  House 28, 144, 40, 21, 70, 76, 2
  House 78, 138, 33, 18, 74, 78, 1
  House 198, 137, 34, 19, 72, 80, 3
  House 262, 146, 42, 22, 74, 76, 4
  Lamp 124, 166
  Snowman 92, 184
  Spruce 224, 182, 74, 1
END SUB

' A lamp post, with light on the snow below it
SUB Lamp (x, y)
  FOR i = 0 TO 5
    LINE (x - 16 + i * i \ 2, y + i)-(x + 16 - i * i \ 2, y + i), 66 + (i AND 1)
    LINE (x - 16 + i * i \ 2, y - i)-(x + 16 - i * i \ 2, y - i), 66 + (i AND 1)
  NEXT
  LINE (x, y - 28)-(x + 1, y), 112, BF
  LINE (x - 2, y)-(x + 3, y), 112
  LINE (x - 2, y - 35)-(x + 3, y - 29), 114, BF
  LINE (x - 3, y - 36)-(x + 4, y - 36), 112
  LINE (x - 1, y - 37)-(x + 2, y - 37), 112
  FOR i = x - 3 TO x + 4: Catches i, y - 38: NEXT
END SUB

' A flake at the very front makes the snow there a bit higher. It rolls to the
' lowest place near it, so the snow gets no holes.
SUB PileUp (x)
  IF notice# > 0 THEN EXIT SUB             ' The words are in the way
  FOR n = 1 TO 3
    at = x
    FOR i = x - 4 TO x + 4
      IF i >= 0 AND i <= 319 THEN IF drift(i) > drift(at) THEN at = i
    NEXT
    IF drift(at) > 180 + 5 * SIN(at * .03) THEN
      drift(at) = drift(at) - 1
      Cover at, drift(at), SNOW1
      IF drift(at) < 199 THEN Cover at, drift(at) + 1, SNOW2
    END IF
  NEXT
END SUB

' Two old carols, some notes at a time, so that the snow doesn't wait.
SUB PlayMore
  tune = tune + 1
  RESTORE Carols
  FOR i = 1 TO tune: READ notes$: NEXT
  IF notes$ = "end" THEN music = 0: tune = 0 ELSE PLAY "MB" + notes$
END SUB

Carols:
' Silent Night, by Gruber, 1818
DATA "T90 MN O3 L8 G. A16 G E4.", "G. A16 G E4.", "O4 D4 D O3 B4.", "O4 C4 C O3 G4."
DATA "A4 A O4 C. O3 B16 A", "G. A16 G E4.", "A4 A O4 C. O3 B16 A", "G. A16 G E4."
DATA "O4 D4 D F. D16 O3 B", "O4 C4. E4.", "C. O3 G16 E G. F16 D", "C2. P2"
' O Christmas Tree, an old folk tune
DATA "T100 O3 L8 C", "F. F16 F4 G", "A. A16 A4.", "A G A B-4 E4", "G4 F4 P8"
DATA "O4 C C O3 A O4 D4.", "C C O3 B- B-4.", "B- B- G O4 C4.", "O3 B- B- A A4 C"
DATA "F. F16 F4 G", "A. A16 A4.", "A G A B-4 E4", "G4 F2 P2", "end"

' The ridge of a roof, where snow lands and some lies already
SUB Roof (x1, x2, y)
  LINE (x1, y - 1)-(x2, y - 1), SNOW1
  LINE (x1, y)-(x2, y), SNOW2
  FOR i = x1 TO x2: Catches i, y - 2: NEXT
END SUB

' A flake lands on a roof or a tree. If it is lower next to it, it rolls there.
SUB Settle (x)
  at = x
  IF x > 0 THEN IF catch(x - 1) > catch(at) AND catch(x - 1) < catch(x) + 4 THEN at = x - 1
  IF x < 319 THEN IF catch(x + 1) > catch(at) AND catch(x + 1) < catch(x) + 4 THEN at = x + 1
  IF pile(at) >= DEEP THEN EXIT SUB
  IF pile(at) > 0 THEN Cover at, catch(at) + 1, SNOW2
  pile(at) = pile(at) + 1
  bare(at, pile(at)) = Dot(at, catch(at))
  Cover at, catch(at), SNOW1
  catch(at) = catch(at) - 1
END SUB

' Now and then somebody flies past the moon.
SUB Sleigh STATIC
  IF flying = 0 THEN
    IF tick MOD 900 = 260 THEN flying = 1: where! = -30
    EXIT SUB
  END IF
  FOR pass = 0 TO 1
    RESTORE Shape
    x = INT(where!): y = 34 + 7 * SIN(where! * .03)
    FOR j = 0 TO 6
      READ dots$
      FOR i = 1 TO LEN(dots$)
        IF MID$(dots$, i, 1) = "#" AND x + i >= 0 AND x + i < 320 THEN
          IF pass = 0 THEN Uncover x + i, y + j ELSE POKE (y + j) * 320& + x + i, 112
        END IF
      NEXT
    NEXT
    IF pass = 0 THEN where! = where! + 1.3
  NEXT
  IF where! > 325 THEN flying = 0
END SUB

Shape:
DATA "                   #  #    #  #"
DATA "  ##                ##      ## "
DATA " ####                ##      ##"
DATA " ####  #    #########  ######  "
DATA " #######         ####    ####  "
DATA "  #####          #  #    #  #  "
DATA " #######        #    #  #    # "

SUB Snowman (x, y)
  CIRCLE (x, y - 6), 9, SNOW2: PAINT (x, y - 6), SNOW2
  CIRCLE (x - 1, y - 7), 7, SNOW1: PAINT (x - 1, y - 7), SNOW1
  CIRCLE (x, y - 18), 6, SNOW2: PAINT (x, y - 18), SNOW2
  CIRCLE (x - 1, y - 18), 5, SNOW1: PAINT (x - 1, y - 18), SNOW1
  CIRCLE (x, y - 26), 5, SNOW2: PAINT (x, y - 26), SNOW2
  CIRCLE (x - 1, y - 26), 4, SNOW1: PAINT (x - 1, y - 26), SNOW1
  LINE (x - 5, y - 31)-(x + 5, y - 30), 112, BF        ' Hat
  LINE (x - 3, y - 36)-(x + 3, y - 31), 112, BF
  LINE (x - 3, y - 32)-(x + 3, y - 32), 111
  PSET (x - 3, y - 27), 112: PSET (x + 1, y - 27), 112
  LINE (x - 1, y - 25)-(x + 4, y - 25), 110            ' A carrot
  LINE (x - 5, y - 22)-(x + 5, y - 21), 111, BF        ' Scarf
  LINE (x + 3, y - 21)-(x + 4, y - 15), 111, BF
  PSET (x - 1, y - 17), 112: PSET (x - 1, y - 13), 112: PSET (x - 1, y - 9), 112
  LINE (x + 6, y - 18)-(x + 13, y - 24), 82            ' Arms
  LINE (x + 11, y - 22)-(x + 13, y - 20), 82
  LINE (x - 6, y - 18)-(x - 12, y - 22), 82
  FOR i = x - 3 TO x + 3: Catches i, y - 37: NEXT
END SUB

' A fir of any size, with candles if you want
SUB Spruce (x, y, high, candles)
  LINE (x - high \ 24, y - high \ 8)-(x + high \ 24, y), 82, BF
  tiers = 3 + high \ 16
  FOR i = 0 TO high - high \ 9
    row = y - high \ 9 - i
    part! = i / (high - high / 9)
    ' Each tier starts wide and gets narrow
    f! = part! * tiers - INT(part! * tiers)
    w = high * .36 * (1 - part!) * (1.18 - f! * .5) + .5
    LINE (x - w, row)-(x + w, row), 96
    LINE (x + w \ 3, row)-(x + w, row), 95
    IF w > 3 THEN LINE (x - w, row)-(x - w * 2 \ 3, row), 97
    IF f! < .16 AND w > 2 THEN             ' Snow on the ends of the branches
      LINE (x - w, row)-(x + w, row), SNOW2, , &H6DB6
      IF high > 20 THEN Catches x - w, row - 1: Catches x + w, row - 1
    END IF
  NEXT
  IF high > 20 THEN Catches x, y - high - 1
  IF candles = 0 THEN EXIT SUB
  FOR i = 0 TO 46
    part! = (i + .5) / 47
    w = high * .33 * (1 - part!)
    cx = x + w * SIN(i * 2.4): cy = y - high / 8 - part! * high * .84
    LINE (cx, cy)-(cx + 1, cy + 1), 90 + (i AND 3), BF
  NEXT
  LINE (x - 4, y - high - 1)-(x + 4, y - high - 1), 94
  LINE (x, y - high - 5)-(x, y - high + 3), 94
  LINE (x - 2, y - high - 3)-(x + 2, y - high + 1), 94
  LINE (x + 2, y - high - 3)-(x - 2, y - high + 1), 94
END SUB

SUB Tell
  LINE (0, 184)-(319, 199), 0, BF
  COLOR 120
  LOCATE 24, 2: PRINT "Space: a gust        Enter: music";
  COLOR 121
  LOCATE 25, 2: PRINT "Up, Down: snow       Left, Right: wind";
END SUB

' Puts back a dot of the village.
SUB Uncover (x, y)
  p& = y * 320& + x
  IF p& AND 1 THEN c = (scene(2 + p& \ 2) AND &HFF00) \ 256 AND 255 ELSE c = scene(2 + p& \ 2) AND 255
  POKE p&, c
END SUB

' And a small square of them
SUB Uncover2 (x, y, size)
  FOR yy = y TO y + size
    FOR xx = x TO x + size + 1: Uncover xx, yy: NEXT
  NEXT
END SUB

' A flake on the ground covers the path bit by bit.
SUB Whiten (x, y)
  IF y >= drift(x) THEN EXIT SUB
  p& = y * 320& + x
  c = PEEK(p&)
  IF c = 113 OR c = 82 THEN Cover x, y, 59 + (y - 134) \ 11
END SUB

SUB Whoosh
  SOUND 100, 0
  FOR i = 1 TO 14
    SOUND 120 + 260 * SIN(i * .22) + RND * 90, .5
  NEXT
END SUB
