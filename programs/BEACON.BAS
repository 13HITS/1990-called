' Title: Beacon
' Kind: Arcade
' About: Guide boats home past the singing mermaids with a lighthouse beam.
' Keys: Left and Right turn the light, Down stops it, Space sounds the horn, P pauses. Esc leaves.
' Touch: Tap the sea, and the light turns there. Tap the lighthouse to sound the horn.
DEFINT A-Z

' Things to try: a wider beam, slower boats, more horns, or sailors who remember the light for longer.
CONST NIGHTS = 5
CONST MAXWRECKS = 5                 ' So many wrecks end the game
CONST HORNSIGNALS = 3               ' For each night
CONST BEAMWIDTH = .17               ' In radians, to each side. All the way round is 6.28
CONST BEAMLONG = 330                ' How far the light reaches, in dots
CONST FASTEST = .075                ' The fastest that the light turns
CONST REMEMBER = 85                 ' How many pictures a boat knows the way after the light has gone
CONST BOATSPEED = .95               ' Each night adds .06

CONST PI = 3.141593
CONST SEALEFT = 112, SEATOP = 16, SEAEND = 333      ' The sea. Left of it is the land with the harbour
CONST LAMPX = 372, LAMPY = 142, GATEX = 124, GATEY = 184
CONST MAXBOATS = 8, MAXROCKS = 9, WAVELETS = 40, DROPS = 14
CONST GONE = 0, SAILING = 1, SINKING = 2
CONST BOATPIC = 1, ROCKPIC = 5, MERMAIDPIC = 9, NOTEPIC = 10, MASKS = 10
CONST LEFTKEY = 1075, RIGHTKEY = 1077, DOWNKEY = 1080, ENTER = 13, ESC = 27, SPACEBAR = 32, TAP = 2000

TYPE Boat
  x AS SINGLE                       ' Its middle
  y AS SINGLE
  way AS SINGLE                     ' Where it's heading, as an angle
  state AS INTEGER
  knows AS INTEGER                  ' For so many pictures it still knows the way
  side AS INTEGER                   ' Which way round a rock it goes
  clock AS INTEGER
END TYPE
TYPE Rock
  x AS INTEGER
  y AS INTEGER
  form AS INTEGER
  sings AS INTEGER                  ' Is there a mermaid on it?
  hush AS INTEGER                   ' How long she stays under water
END TYPE

DIM SHARED boat(MAXBOATS) AS Boat, rock(MAXROCKS) AS Rock, rocks
DIM SHARED pic(340, 20), tower(1040), towerMask(1040), letter(780, 17)
DIM SHARED waveX(WAVELETS), waveY(WAVELETS), waveLong(WAVELETS)
DIM SHARED angle!, turning, turnSpeed!, frame, storm
DIM SHARED touching, led, fingerAngle!                ' Where a finger wants the light, if led
DIM SHARED night, toCome, home, wrecks, horns, hornTime, score&, best&

RANDOMIZE TIMER
PLAY "MB"                           ' Let sounds play while the game goes on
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
PRINT "Thanks for playing Beacon. Your best score was"; best&

' The sixteen colours, as numbers for PALETTE from 0 to 63: the night sea, three blues for the waves, black
' for the rocks in the dark, three kinds of light, grey, brown, dark green, red, skin, green, yellow, white.
Colours:
DATA 8, 1, 8, 9, 0, 62, 23, 11, 56, 20, 16, 36, 46, 18, 54, 63

' The pictures. In the first two rows of names, every letter gets a colour in the light and one in the dark.
Pictures:
' A boat: s is its sail, h the hull, m the mast, y a lantern, w the water in front of it
DATA "............s...........", "...........ss.m.........", "..........sss.m.........", ".........ssss.mt........"
DATA "........sssss.mtt.......", ".......ssssss.mttt......", "......sssssss.mtttt.....", ".....ssssssss.mttttt...."
DATA "..............m.........", "yy............m.........", "yyhhhhhhhhhhhhhhhhhhhh..", "..hhhhhhhhhhhhhhhhhhhh.."
DATA "...hhhhhhhhhhhhhhhhhh...", "....hhhhhhhhhhhhhhhh....", ".ww..wwww..wwwww..www.w.", "...ww...www....www...w.."
' A mermaid: h is her hair, s her skin, t her tail
DATA ".....hhhh...............", "....hhsshh..............", "....hssssh..............", "....hhsshh.............."
DATA "...hhhsshhh.............", "...hh.sshsss............", "...h.sssss.s............", "....sssss.ss............"
DATA ".....sss................", ".....tttt...........t...", ".....tttttt........ttt..", "......tttttttt...tttt..."
DATA ".......tttttttttttt.....", ".........ttttttttt......", "........................", "........................"

' Writes a word in big letters. Every letter becomes three pictures: in the dark, in the light, and its mask.
SUB MakeLetters (word$)
  FOR version = 0 TO 2
    FOR i = 1 TO LEN(word$)
      LINE (0, 0)-(100, 80), 0, BF
      IF version = 2 THEN LINE (20, 20)-(75, 74), 15, BF
      LOCATE 1, 1: COLOR 15: PRINT MID$(word$, i, 1);
      FOR y = 2 TO 12
        FOR x = 0 TO 7
          IF POINT(x, y) = 15 THEN
            colour = 8: IF version = 1 THEN colour = 14: IF y > 7 THEN colour = 12
            IF version = 2 THEN colour = 0
            LINE (20 + x * 7, 20 + (y - 2) * 5)-STEP(6, 4), colour, BF
          END IF
        NEXT
      NEXT
      GET (20, 20)-(75, 74), letter(0, (i - 1) * 3 + version)
    NEXT
  NEXT
  LINE (0, 0)-(100, 80), 0, BF
END SUB

' Is this place in the beam?
FUNCTION InLight (x!, y!)
  dx! = x! - LAMPX: dy! = (y! - LAMPY) * 1.37
  InLight = 0
  IF dx! * dx! + dy! * dy! < CSNG(BEAMLONG) * BEAMLONG THEN
    InLight = ABS(Turned(AngleOf(dx!, dy!) - angle!)) < BEAMWIDTH + .03
  END IF
END FUNCTION

' The angle of a direction, from 0 (to the right) round to 6.28.
FUNCTION AngleOf! (dx!, dy!)
  wide! = dx!: IF wide! = 0 THEN wide! = .001
  a! = ATN(dy! / wide!)
  IF wide! < 0 THEN a! = a! + PI
  IF a! < 0 THEN a! = a! + 2 * PI
  AngleOf! = a!
END FUNCTION

' The same turn, but the short way round: from -3.14 to 3.14.
FUNCTION Turned! (a!)
  b! = a!
  DO WHILE b! > PI: b! = b! - 2 * PI: LOOP
  DO WHILE b! < -PI: b! = b! + 2 * PI: LOOP
  Turned! = b!
END FUNCTION

' Draws the light: three pieces, the farther away the darker.
SUB DrawBeam
  c1! = COS(angle! - BEAMWIDTH): s1! = SIN(angle! - BEAMWIDTH) * .73
  c2! = COS(angle! + BEAMWIDTH): s2! = SIN(angle! + BEAMWIDTH) * .73
  near! = 4
  FOR part = 1 TO 3
    far! = BEAMLONG * part / 3
    colour = 4 + part
    LINE (LAMPX + near! * c1!, LAMPY + near! * s1!)-(LAMPX + far! * c1!, LAMPY + far! * s1!), colour
    LINE -(LAMPX + far! * 1.02 * COS(angle!), LAMPY + far! * 1.02 * SIN(angle!) * .73), colour
    LINE -(LAMPX + far! * c2!, LAMPY + far! * s2!), colour
    LINE -(LAMPX + near! * c2!, LAMPY + near! * s2!), colour
    LINE -(LAMPX + near! * c1!, LAMPY + near! * s1!), colour
    FOR try = 1 TO 3                ' Fill it from a place that is on the screen
      middle! = near! + (far! - near!) * (.8 - .25 * try)
      x = LAMPX + middle! * COS(angle!): y = LAMPY + middle! * SIN(angle!) * .73
      IF x > SEALEFT AND x < 639 AND y > SEATOP AND y < SEAEND THEN PAINT (x, y), colour: EXIT FOR
    NEXT
    near! = far! + 1
  NEXT
END SUB

' Draws the sea with everything on it.
SUB DrawSea
  frame = (frame + 1) MOD 8000
  FOR i = 0 TO 2                    ' The waves move because three colours take turns
    IF frame MOD 6 = 0 THEN PALETTE 1 + i, VAL(MID$(" 1 1 9", ((i + frame \ 6) MOD 3) * 2 + 1, 2))
  NEXT
  IF storm > 0 THEN storm = storm - 1: IF storm = 0 THEN PALETTE 0, 8
  VIEW SCREEN (SEALEFT, SEATOP)-(639, SEAEND)
  LINE (SEALEFT, SEATOP)-(639, SEAEND), 0, BF
  DrawBeam
  FOR i = 1 TO WAVELETS
    LINE (waveX(i), waveY(i))-STEP(waveLong(i), 0), 1 + i MOD 3
  NEXT
  FOR i = 1 TO DROPS                ' Rain
    LINE (SEALEFT + RND * 520, SEATOP + RND * 310)-STEP(-4, 11), 8
  NEXT
  VIEW

  FOR i = 1 TO rocks
    lit = InLight(CSNG(rock(i).x), CSNG(rock(i).y))
    PutPicture rock(i).x - 24, rock(i).y - 14, ROCKPIC + rock(i).form * 2 + lit * -1
    IF rock(i).sings THEN
      IF rock(i).hush = 0 THEN
        PutPicture rock(i).x - 14, rock(i).y - 24, MERMAIDPIC
        t = (frame + i * 17) MOD 48 ' Her song rises
        PutPicture rock(i).x + 6 + 3 * SIN(t / 6), rock(i).y - 28 - t \ 3, NOTEPIC
      ELSEIF rock(i).hush > 165 THEN
        CIRCLE (rock(i).x - 20, rock(i).y + 8), 181 - rock(i).hush, 15
      END IF
    END IF
  NEXT
  FOR i = 1 TO MAXBOATS
    IF boat(i).state = SAILING THEN
      n = BOATPIC + InLight(boat(i).x, boat(i).y) * -1
      IF COS(boat(i).way) > 0 THEN n = n + 2
      PutPicture boat(i).x - 12, boat(i).y - 10, n
      IF boat(i).knows > REMEMBER THEN PSET (boat(i).x, boat(i).y - 16), 15
    ELSEIF boat(i).state = SINKING THEN             ' Rings, and a mast that goes under
      CIRCLE (boat(i).x, boat(i).y + 4), 4 + (40 - boat(i).clock) \ 2, 15
      IF boat(i).clock > 12 THEN LINE (boat(i).x, boat(i).y + 4)-STEP(5, -boat(i).clock \ 4), 9
    END IF
  NEXT
  PUT (LAMPX - 28, LAMPY - 12), towerMask, AND
  PUT (LAMPX - 28, LAMPY - 12), tower, OR
  IF hornTime > 0 THEN              ' The sound of the horn, in rings
    VIEW SCREEN (SEALEFT, SEATOP)-(639, SEAEND)     ' Nothing is drawn outside the sea
    CIRCLE (LAMPX, LAMPY), (60 - hornTime) * 5, 14
    VIEW
    hornTime = hornTime - 1
  END IF
END SUB

' Draws the land on the left with its little town, and the harbour gate.
SUB DrawLand
  CLS
  LINE (0, SEATOP)-(SEALEFT - 1, SEAEND), 10, BF
  FOR y = SEATOP TO SEAEND          ' Sand along the shore
    wide = 9 + 5 * SIN(y / 13) + 3 * SIN(y / 5)
    LINE (SEALEFT - wide, y)-(SEALEFT - 1, y), 9
  NEXT
  FOR i = 1 TO 80
    LINE (INT(RND * 92), SEATOP + 4 + INT(RND * 305))-STEP(3, -2), 4
  NEXT
  FOR i = 0 TO 10                   ' Houses with lights in their windows
    x = 6 + (i MOD 3) * 27 + (i \ 3 MOD 2) * 8: y = 44 + (i \ 3) * 74 + (i MOD 2) * 9
    LINE (x, y)-(x + 21, y + 20), VAL(MID$(" 81511", (i MOD 3) * 2 + 1, 2)), BF
    FOR j = 0 TO 7: LINE (x - 2 + j * 1.6, y - j)-(x + 23 - j * 1.6, y - j), 4: NEXT
    LINE (x + 3, y + 5)-(x + 7, y + 10), 14, BF: LINE (x + 14, y + 5)-(x + 18, y + 10), 14, BF
    LINE (x + 9, y + 11)-(x + 12, y + 20), 9, BF
  NEXT
  LINE (70, GATEY - 13)-(SEALEFT - 1, GATEY + 15), 1, BF                          ' The harbour
  LINE (70, GATEY - 17)-(SEALEFT - 1, GATEY - 13), 8, BF: LINE (70, GATEY + 15)-(SEALEFT - 1, GATEY + 19), 8, BF
  LINE (SEALEFT - 8, GATEY - 27)-(SEALEFT - 3, GATEY - 17), 15, BF: CIRCLE (SEALEFT - 5, GATEY - 29), 4, 13
  PAINT (SEALEFT - 5, GATEY - 29), 13
  LINE (SEALEFT - 8, GATEY + 7)-(SEALEFT - 3, GATEY + 17), 15, BF: CIRCLE (SEALEFT - 5, GATEY + 5), 4, 11
  PAINT (SEALEFT - 5, GATEY + 5), 11
END SUB

' Shows how the game went, and waits for Enter or Esc.
SUB GameOver (won, answer)
  IF score& > best& THEN best& = score&: SaveBest: record = -1
  ShowNumbers
  LINE (230, 196)-(521, 321), 0, BF
  LINE (230, 196)-(521, 321), 14, B: LINE (233, 198)-(518, 319), 9, B
  IF won THEN
    PLAY "MB T160 O3 L8 C E G > C < G > L4 C"
    COLOR 14: LOCATE 16, 37: PRINT "THE STORM HAS PASSED";
  ELSE
    PLAY "MB T100 O2 L8 E D C < L4 G"
    COLOR 11: LOCATE 16, 37: PRINT "THE MERMAIDS HAVE WON";
  END IF
  COLOR 15: LOCATE 18, 38: PRINT "Score"; score&;
  IF record THEN COLOR 13: LOCATE 19, 38: PRINT "Your best yet";
  COLOR 7: LOCATE 21, 35: PRINT "Enter  again    Esc  leave";
  PCOPY 1, 0
  FOR i = 1 TO 12: Pace .05: NEXT
  DO WHILE ReadKey: LOOP            ' Forget the keys from before
  DO: answer = ReadKey: LOOP UNTIL answer = ENTER OR answer = ESC OR answer = TAP
  IF answer = TAP AND ABS(PEN(6) - 21) < 2 AND PEN(7) > 48 THEN answer = ESC           ' On "Esc  leave"
END SUB

' Makes all the sprites once: boats, rocks, a mermaid, a note and the lighthouse.
SUB MakePictures
  DIM part$(15)
  RESTORE Pictures
  FOR y = 0 TO 15: READ part$(y): NEXT
  ' First the boat to the left in the dark and in the light, then the same to the right
  MakePicture part$(), BOATPIC, "s 8t 8h 4m 4y14w 1", 0
  MakePicture part$(), BOATPIC + 1, "s15t11h 9m 4y14w15", 0
  MakePicture part$(), BOATPIC + 2, "s 8t 8h 4m 4y14w 1", -1
  MakePicture part$(), BOATPIC + 3, "s15t11h 9m 4y14w15", -1
  FOR y = 0 TO 15: READ part$(y): NEXT
  MakePicture part$(), MERMAIDPIC, "h11s12t13", 0

  FOR form = 0 TO 1                 ' Two rocks, each in the dark and in the light
    FOR lit = 0 TO 1
      LINE (0, 0)-(47, 27), 0, BF: LINE (60, 0)-(107, 27), 15, BF
      FOR x = 0 TO 47
        high = 24 * SIN(PI * (x + .5) / 48) - 5 * ABS(SIN(x / (5 + form * 3))) - form * 2
        IF high > 0 THEN
          LINE (x, 24 - high)-(x, 25), 4 + lit * 4: LINE (60 + x, 24 - high)-(60 + x, 25), 0
          IF lit AND (x + form) MOD 7 < 3 THEN LINE (x, 25 - high)-(x, 28 - high * .6), 15
          IF lit = 0 THEN PSET (x, 24 - high), 8
        END IF
        IF x MOD 9 < 6 THEN PSET (x, 26 + x MOD 2), 3: PSET (60 + x, 26 + x MOD 2), 0
      NEXT
      GET (0, 0)-(47, 27), pic(0, ROCKPIC + form * 2 + lit)
      GET (60, 0)-(107, 27), pic(0, ROCKPIC + form * 2 + lit + MASKS)
    NEXT
  NEXT

  LINE (0, 0)-(15, 15), 0, BF: LINE (60, 0)-(75, 15), 15, BF                    ' A note
  LINE (4, 1)-(4, 10), 12: LINE (4, 1)-(9, 3), 12: LINE (4, 2)-(9, 4), 12: LINE (1, 9)-(4, 11), 12, BF
  LINE (64, 1)-(64, 10), 0: LINE (64, 1)-(69, 3), 0: LINE (64, 2)-(69, 4), 0: LINE (61, 9)-(64, 11), 0, BF
  GET (0, 0)-(15, 15), pic(0, NOTEPIC): GET (60, 0)-(75, 15), pic(0, NOTEPIC + MASKS)

  LINE (0, 0)-(110, 80), 0, BF      ' The lighthouse on its island
  CIRCLE (28, 78), 27, 8: PAINT (28, 70), 8: LINE (0, 74)-(56, 80), 0, BF
  FOR y = 14 TO 62
    wide = 6 + (y - 14) \ 9
    colour = 15: IF ((y - 14) \ 10) MOD 2 THEN colour = 11
    LINE (28 - wide, y)-(28 + wide, y), colour
  NEXT
  LINE (18, 13)-(38, 15), 4, BF: LINE (22, 5)-(34, 12), 14, BF: LINE (22, 5)-(34, 12), 4, B
  FOR i = 0 TO 4: LINE (22 + i, 4 - i)-(34 - i, 4 - i), 11: NEXT
  LINE (25, 54)-(31, 62), 9, BF
  FOR y = 0 TO 73
    FOR x = 0 TO 55
      IF POINT(x, y) = 0 THEN colour = 15 ELSE colour = 0
      PSET (60 + x, y), colour
    NEXT
  NEXT
  GET (0, 0)-(55, 73), tower: GET (60, 0)-(115, 73), towerMask
  LINE (0, 0)-(120, 80), 0, BF
  FOR i = 1 TO WAVELETS
    waveX(i) = SEALEFT + INT(RND * 510): waveY(i) = SEATOP + 4 + INT(RND * 308): waveLong(i) = 8 + INT(RND * 14)
  NEXT
END SUB

' Turns a picture made of letters into a sprite and its mask. The colours come as a letter and two digits each.
SUB MakePicture (part$(), n, colours$, mirrored)
  LINE (0, 0)-(23, 15), 0, BF: LINE (60, 0)-(83, 15), 15, BF
  FOR y = 0 TO 15
    FOR x = 0 TO 23
      from = x: IF mirrored THEN from = 23 - x
      found = INSTR(colours$, MID$(part$(y), from + 1, 1))
      IF found THEN PSET (x, y), VAL(MID$(colours$, found + 1, 2)): PSET (60 + x, y), 0
    NEXT
  NEXT
  GET (0, 0)-(23, 15), pic(0, n)
  GET (60, 0)-(83, 15), pic(0, n + MASKS)
END SUB

' Moves the boats. Who knows the way sails home and keeps clear of the rocks. Who doesn't goes to the
' mermaid that sings the nearest.
SUB MoveBoats
  FOR i = 1 TO MAXBOATS
    IF boat(i).state = SINKING THEN
      boat(i).clock = boat(i).clock - 1
      IF boat(i).clock = 0 THEN boat(i).state = GONE
    ELSEIF boat(i).state = SAILING THEN
      IF boat(i).knows > 0 THEN boat(i).knows = boat(i).knows - 1
      IF InLight(boat(i).x, boat(i).y) THEN boat(i).knows = REMEMBER
      IF boat(i).knows > 0 THEN
        want! = WayHome!(i)
      ELSE
        want! = boat(i).way: nearest! = 330: boat(i).side = 0
        IF boat(i).x < SEALEFT + 40 OR boat(i).x > 612 OR boat(i).y < 34 OR boat(i).y > 318 THEN
          want! = AngleOf!(LAMPX - boat(i).x, 180 - boat(i).y)
        END IF
        FOR r = 1 TO rocks
          IF rock(r).sings <> 0 AND rock(r).hush = 0 THEN
            dx! = rock(r).x - boat(i).x: dy! = (rock(r).y - boat(i).y) * 1.37
            away! = SQR(dx! * dx! + dy! * dy!)
            IF away! < nearest! THEN nearest! = away!: want! = AngleOf!(dx!, dy!)
          END IF
        NEXT
      END IF
      change! = Turned!(want! - boat(i).way)
      IF change! > .09 THEN change! = .09
      IF change! < -.09 THEN change! = -.09
      boat(i).way = boat(i).way + change!
      speed! = BOATSPEED + .06 * (night - 1)
      IF hornTime > 0 THEN speed! = speed! * .4     ' They listen
      boat(i).x = boat(i).x + speed! * COS(boat(i).way)
      boat(i).y = boat(i).y + speed! * SIN(boat(i).way) * .73
      IF boat(i).x < 124 THEN boat(i).x = 124
      IF boat(i).x > 626 THEN boat(i).x = 626
      IF boat(i).y < 28 THEN boat(i).y = 28
      IF boat(i).y > 326 THEN boat(i).y = 326

      IF boat(i).x < GATEX + 10 AND ABS(boat(i).y - GATEY) < 16 THEN
        boat(i).state = GONE: home = home + 1: score& = score& + 100
        PLAY "MB T220 O4 L16 C E G"
        ShowNumbers
      ELSEIF RoomAt(boat(i).x, boat(i).y, 0) = 0 THEN
        boat(i).state = SINKING: boat(i).clock = 40: wrecks = wrecks + 1
        PLAY "MB T200 O1 L16 G E C < G"
        ShowNumbers
      END IF
    END IF
  NEXT
END SUB

' Which way a boat should go to come home: straight there, or round what is in the way.
FUNCTION WayHome! (i)
  want! = AngleOf!(GATEX - boat(i).x, (GATEY - boat(i).y) * 1.37)
  FOR n = 0 TO 7
    FOR side = 1 TO -1 STEP -2
      IF n = 0 OR boat(i).side = 0 OR side = boat(i).side THEN
        a! = want! + n * side * .4
        IF RoomAt(boat(i).x + 24 * COS(a!), boat(i).y + 17 * SIN(a!), 7) THEN
          IF RoomAt(boat(i).x + 48 * COS(a!), boat(i).y + 35 * SIN(a!), 7) THEN
            IF n = 0 THEN boat(i).side = 0 ELSE boat(i).side = side
            WayHome! = a!
            EXIT FUNCTION
          END IF
        END IF
      END IF
    NEXT
  NEXT
  boat(i).side = 0
  WayHome! = want!
END FUNCTION

' Is this place free of rocks, with some distance?
FUNCTION RoomAt (x!, y!, distance)
  RoomAt = -1
  IF ABS(x! - LAMPX) < 34 + distance AND ABS(y! - LAMPY - 46) < 18 + distance THEN RoomAt = 0
  FOR r = 1 TO rocks
    IF ABS(x! - rock(r).x) < 29 + distance AND ABS(y! - rock(r).y) < 17 + distance THEN RoomAt = 0
  NEXT
END FUNCTION

' The light turns, and a mermaid in the light dives.
SUB MoveLight
  IF turning = 0 THEN turnSpeed! = turnSpeed! * .6 ELSE turnSpeed! = turnSpeed! + turning * .009
  IF turnSpeed! > FASTEST THEN turnSpeed! = FASTEST
  IF turnSpeed! < -FASTEST THEN turnSpeed! = -FASTEST
  angle! = Turned!(angle! + turnSpeed!)
  FOR i = 1 TO rocks
    IF rock(i).hush > 0 THEN rock(i).hush = rock(i).hush - 1
    IF rock(i).sings THEN
      IF InLight(CSNG(rock(i).x), CSNG(rock(i).y)) THEN
        IF rock(i).hush = 0 THEN SOUND 1500, .3: SOUND 900, .4
        IF rock(i).hush < 165 THEN rock(i).hush = 180
      END IF
    END IF
  NEXT
END SUB

' Another boat comes in from the open sea.
SUB NewBoat
  FOR i = 1 TO MAXBOATS
    IF boat(i).state = GONE THEN
      DO
        boat(i).x = 620: boat(i).y = 40 + RND * 270
        IF RND < .5 THEN boat(i).x = 330 + RND * 280: boat(i).y = 30: IF RND < .5 THEN boat(i).y = 322
      LOOP UNTIL RoomAt(boat(i).x, boat(i).y, 20)
      boat(i).state = SAILING: boat(i).knows = 0: boat(i).side = 0
      boat(i).way = AngleOf!(GATEX - boat(i).x, (GATEY - boat(i).y) * 1.37)
      toCome = toCome - 1
      SOUND 250, 1: SOUND 200, 2    ' Its horn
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
  score& = 0: wrecks = 0: angle! = 3
  FOR night = 1 TO NIGHTS
    SetUpNight
    PlayNight answer
    IF answer = ESC THEN
      IF score& > best& THEN best& = score&: SaveBest
      EXIT SUB
    END IF
    IF wrecks >= MAXWRECKS THEN GameOver 0, answer: EXIT SUB
    score& = score& + 50 * horns
    IF wrecks > 0 THEN wrecks = wrecks - 1          ' One of them can be mended
    ShowNumbers
    PLAY "MB T200 O3 L16 C E G > C E L8 G"
    FOR i = 1 TO 24: Pace .05: NEXT
  NEXT
  night = NIGHTS
  GameOver -1, answer
END SUB

SUB PlayNight (answer)
  answer = 0: pause = 40
  DO
    ReadKeys pressed
    SELECT CASE pressed
      CASE ESC: answer = ESC: EXIT SUB
      CASE SPACEBAR
        IF horns > 0 AND hornTime = 0 THEN
          horns = horns - 1: hornTime = 60
          PLAY "MB T120 O1 L4 C E-"
          FOR i = 1 TO MAXBOATS: boat(i).knows = REMEMBER + 60: NEXT            ' Everybody hears it
          ShowNumbers
        END IF
      CASE 80, 112                  ' The letter P
        COLOR 15: LOCATE 13, 44: PRINT " Paused ";
        PCOPY 1, 0
        DO: LOOP UNTIL ReadKey
        turning = 0
    END SELECT
    pause = pause - 1
    IF toCome > 0 AND pause <= 0 THEN NewBoat: pause = 190 - night * 14
    MoveLight
    MoveBoats
    DrawSea
    IF frame MOD 700 = 350 THEN     ' Lightning, and then thunder
      PALETTE 0, 1: storm = 4
      SOUND 45, 5: SOUND 38, 8
    END IF
    IF intro < 80 THEN intro = intro + 1: COLOR 15: LOCATE 23, 42: PRINT "Night" + STR$(night) + " of" + STR$(NIGHTS);
    PCOPY 1, 0
    Pace .033
    busy = toCome
    FOR i = 1 TO MAXBOATS: busy = busy + boat(i).state: NEXT
  LOOP WHILE busy > 0 AND wrecks < MAXWRECKS
END SUB

SUB PutPicture (x, y, n)
  IF x < SEALEFT OR x > 590 OR y < SEATOP OR y > SEAEND - 27 THEN
    ' Only what is wholly on the sea can be drawn. The small ones may come nearer to the edge
    IF x < SEALEFT OR y < SEATOP OR (n >= ROCKPIC AND n < MERMAIDPIC) OR x > 615 OR y > SEAEND - 15 THEN EXIT SUB
  END IF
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

' Finds out where the light should turn. An arrow key turns it for as long as it's down: port 96 of the
' keyboard gives a key's number plus 128 when it comes up. (Left is 75 and Right is 77.)
SUB ReadKeys (pressed)
  code = INP(96)
  IF code = 75 + 128 AND turning = -1 THEN turning = 0
  IF code = 77 + 128 AND turning = 1 THEN turning = 0
  pressed = 0
  DO
    k = ReadKey
    SELECT CASE k
      CASE LEFTKEY: turning = -1: led = 0
      CASE RIGHTKEY: turning = 1: led = 0
      CASE DOWNKEY: turning = 0: led = 0
      CASE TAP                      ' On the lighthouse it sounds the horn. Anywhere else it leads the light
        touching = ABS(PEN(1) - LAMPX) > 30 OR ABS(PEN(2) - LAMPY - 25) > 40
        IF touching = 0 THEN pressed = SPACEBAR
      CASE IS > 0: pressed = k
    END SELECT
  LOOP WHILE k
  IF touching THEN
    dx! = PEN(4) - LAMPX: dy! = (PEN(5) - LAMPY) * 1.37
    fingerAngle! = AngleOf!(dx!, dy!): led = -1
    touching = PEN(3)
  END IF
  IF led THEN                       ' It needs some room to stop
    away! = Turned!(fingerAngle! - angle!)
    turning = 0
    IF ABS(away!) > ABS(turnSpeed!) * 1.5 + .02 THEN turning = SGN(away!) ELSE led = 0
  END IF
END SUB

SUB SetColours
  RESTORE Colours
  FOR i = 0 TO 15
    READ colour
    PALETTE i, colour
  NEXT
END SUB

' Puts the rocks somewhere in the sea, but not too near to each other, to the island or to the harbour.
SUB SetUpNight
  rocks = 0
  DO WHILE rocks < 4 + night
    DO
      x = 200 + INT(RND * 390): y = 56 + INT(RND * 240)
      fits = ABS(x - LAMPX) > 78 OR ABS(y - LAMPY - 30) > 88
      FOR i = 1 TO rocks
        IF ABS(x - rock(i).x) < 88 AND ABS(y - rock(i).y) < 66 THEN fits = 0
      NEXT
      tries = tries + 1
    LOOP UNTIL fits OR tries > 400
    IF tries > 400 THEN EXIT DO
    rocks = rocks + 1
    rock(rocks).x = x: rock(rocks).y = y
    rock(rocks).form = INT(RND * 2)
    rock(rocks).sings = rocks <= 1 + night: rock(rocks).hush = 0
  LOOP
  FOR i = 1 TO MAXBOATS: boat(i).state = GONE: NEXT
  toCome = 4 + night * 2: home = 0
  horns = HORNSIGNALS: hornTime = 0
  turning = 0: turnSpeed! = 0
  touching = 0: led = 0
  DrawLand
  ShowNumbers
END SUB

SUB ShowNumbers
  LINE (0, 0)-(639, SEATOP - 1), 0, BF
  COLOR 7
  LOCATE 1, 2: PRINT "Score"; : LOCATE 1, 19: PRINT "Home"; : LOCATE 1, 34: PRINT "Wrecks"; : LOCATE 1, 53: PRINT "Horn";
  LOCATE 1, 67: PRINT "Best";
  COLOR 15
  LOCATE 1, 7: PRINT score&; : LOCATE 1, 23: PRINT home; "of"; 4 + night * 2;
  LOCATE 1, 40: PRINT wrecks; "of"; MAXWRECKS; : LOCATE 1, 57: PRINT horns;
  LOCATE 1, 71: IF score& > best& THEN PRINT score&;  ELSE PRINT best&;
END SUB

SUB TitleScreen (answer)
  MakeLetters "BEACON"
  night = 1: wrecks = 0
  SetUpNight
  LINE (0, 0)-(639, SEATOP - 1), 0, BF
  rocks = 2                         ' Two mermaids, and nobody comes to harm
  rock(1).x = 200: rock(1).y = 250: rock(1).sings = -1: rock(2).x = 560: rock(2).y = 170: rock(2).sings = -1
  angle! = 2.6
  DO WHILE ReadKey: LOOP
  DO
    turning = 1: IF turnSpeed! > .03 THEN turning = 0
    MoveLight
    DrawSea
    FOR i = 0 TO 5                  ' The letters light up when the beam passes
      x = 150 + i * 80
      lit = InLight(x + 28!, 72!) * -1
      PUT (x, 36), letter(0, i * 3 + 2), AND
      PUT (x, 36), letter(0, i * 3 + lit), OR
    NEXT
    COLOR 15
    LOCATE 17, 34: PRINT "In the dark they follow the mermaids' song.";
    LOCATE 18, 34: PRINT "Your light shows them the way for a while.";
    COLOR 7
    LOCATE 20, 34: PRINT CHR$(27); " "; CHR$(26); "  turn the light     Space  horn";
    COLOR 14: LOCATE 22, 34: PRINT "Enter starts.  Esc leaves.";
    IF best& > 0 THEN COLOR 13: LOCATE 23, 34: PRINT "Best score"; best&;
    PCOPY 1, 0
    Pace .033
    answer = ReadKey
  LOOP UNTIL answer = ENTER OR answer = SPACEBAR OR answer = ESC OR answer = TAP
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "BEACON.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "BEACON.DAT" FOR INPUT AS #1
  IF NOT EOF(1) THEN INPUT #1, best&
  CLOSE #1
END SUB

SUB SaveBest
  OPEN "BEACON.DAT" FOR OUTPUT AS #1
  PRINT #1, best&
  CLOSE #1
END SUB
