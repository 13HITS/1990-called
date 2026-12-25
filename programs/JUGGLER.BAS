' Title: The Juggling Bear
' Kind: Arcade
' About: A bear on a unicycle keeps balls, fish and teapots in the air.
' Keys: Left and Right ride, Down stops, Space throws higher, P pauses. Esc leaves.
' Touch: Tap or hold where the bear should ride. High up in the tent, it also throws higher.
DEFINT A-Z

' Things to try: another programme (in the DATA lines below), a slower balloon, higher throws, wider paws.
CONST ACTS = 5
CONST MAXDROPS = 8                  ' So many things may fall in one show
CONST LOWTHROW = 144, HIGHTHROW = 212               ' How high the bear throws, in dots
CONST PAWS = 38                     ' How far from its middle the bear can catch
CONST RIDESPEED = 8
CONST APPLAUSE = 60                 ' So much applause ends the first act. Each act needs 25 more

CONST KINDS = 8, MAXTHINGS = 6
CONST PAWLINE = 236, FLOORLINE = 306, BEARTOP = 208
CONST CLEARED = 10                  ' In the drawings of the sprites this colour is left out
CONST SHADOWPIC = 9, MASKS = 10, BEARWIDE = 72, BEARHIGH = 100
CONST LEFTKEY = 1075, RIGHTKEY = 1077, UPKEY = 1072, DOWNKEY = 1080, ENTER = 13, ESC = 27, SPACEBAR = 32, TAP = 2000

TYPE Thing
  x AS SINGLE                       ' Its middle
  y AS SINGLE
  dx AS SINGLE
  dy AS SINGLE
  kind AS INTEGER                   ' 0 for none
END TYPE

DIM SHARED thing(MAXTHINGS) AS Thing
DIM SHARED pic(180, 20), picWide(10), picHigh(10)
DIM SHARED bearPic(1810, 3), bearMask(1810, 3), underBear(1810)       ' It's too big for the other arrays
DIM SHARED under(180, 14), underX(14), underY(14), covered, bearIs
DIM SHARED title$(KINDS), pull!(KINDS), actName$, actThings$, actColour
DIM SHARED bearX!, bearDX!, riding, armsUp, frame
DIM SHARED touching, fingerX        ' Where a finger wants the bear, or 0
DIM SHARED act, clapped, wanted, drops, nextThing, waiting, score&, best&

RANDOMIZE TIMER
PLAY "MB"                           ' Let sounds play while the game goes on
SCREEN 9, , 1, 0                    ' Draw on page 1. PCOPY shows it when it's ready
PEN ON
LoadBest
COLOR 14: LOCATE 12, 28: PRINT "Ladies and gentlemen ..."
PCOPY 1, 0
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
PRINT "Thanks for coming to the circus. Your best score was"; best&

' All sixteen colours, as numbers for PALETTE from 0 to 63: black, three reds, dark fur, orange, light fur,
' two greys, blue, green, light blue, pink, cream, yellow, white
Colours:
DATA 0, 32, 4, 36, 20, 38, 46, 7, 56, 9, 18, 27, 61, 55, 54, 63
' Everything that can be juggled, and how strongly it is pulled down
Things:
DATA "ball", .16, "club", .18, "plate", .155, "fish", .2, "teapot", .19, "torch", .17, "balloon", .075, "hen", .11
' The programme: the name of each act, and what flies, as numbers from the list above
Programme:
DATA "Three balls", "111"
DATA "The kitchen", "3523"
DATA "Fish and fowl", "4818"
DATA "Fire!", "66276"
DATA "Everything at once", "153847"

SUB Center (row, text$)
  LOCATE row, 41 - LEN(text$) \ 2
  PRINT text$;
END SUB

' Draws the tent: striped cloth, the rows of the audience and the ring.
SUB DrawTent
  covered = 0
  LINE (0, 13)-(639, 232), 2, BF
  FOR y = 14 TO 150                 ' Dark stripes that spread from the top of the tent
    wider! = 1 + (y - 14) / 30
    FOR n = -14 TO 14
      x1! = 320 + (n * 22 - 5) * wider!: x2! = 320 + (n * 22 + 5) * wider!
      IF x2! > 0 AND x1! < 639 THEN LINE (x1!, y)-(x2!, y), 1
    NEXT
  NEXT
  FOR x = 0 TO 639                  ' A fringe along the top
    LINE (x, 14)-(x, 20 + 5 * ABS(SIN(x / 13))), 14
    PSET (x, 21 + 5 * ABS(SIN(x / 13))), 5
  NEXT
  LINE (0, 150)-(639, 232), 0, BF
  FOR row = 0 TO 2                  ' The audience: mice, cats, rabbits, pigs and dogs
    FOR i = 0 TO 20
      x = i * 32 + (row MOD 2) * 16: y = 166 + row * 20
      Spectator x, y, INT(RND * 5), VAL(MID$(" 7 8 512 6 4", INT(RND * 6) * 2 + 1, 2))
    NEXT
  NEXT
  LINE (0, 216)-(639, 234), 3, BF   ' The edge of the ring, with stars
  LINE (0, 216)-(639, 218), 14, BF: LINE (0, 233)-(639, 235), 14, BF
  FOR x = 20 TO 639 STEP 40
    FOR i = 0 TO 4
      way! = i * 2.513 - 1.571: way2! = way! + 2.513
      LINE (x + 7 * COS(way!), 226 + 5 * SIN(way!))-(x + 7 * COS(way2!), 226 + 5 * SIN(way2!)), 15
    NEXT
  NEXT
  LINE (0, 236)-(639, 349), 6, BF   ' Sawdust
  FOR i = 1 TO 500: PSET (INT(RND * 640), 237 + INT(RND * 112)), 5: NEXT
  CIRCLE (320, 306), 290, 13, , , .1: CIRCLE (320, 306), 288, 13, , , .1
  LINE (0, 0)-(639, 13), 0, BF
END SUB

' A head in the audience. Its ears tell who it is.
SUB Spectator (x, y, who, colour)
  SELECT CASE who
    CASE 0: Disc x - 9, y - 7, 6, colour, .73: Disc x + 9, y - 7, 6, colour, .73
    CASE 1
      FOR i = 0 TO 5
        LINE (x - 10 + i, y - 4 - i)-(x - 4, y - 4 - i), colour: LINE (x + 4, y - 4 - i)-(x + 10 - i, y - 4 - i), colour
      NEXT
    CASE 2: LINE (x - 7, y - 20)-(x - 3, y - 4), colour, BF: LINE (x + 3, y - 20)-(x + 7, y - 4), colour, BF
    CASE 3: LINE (x - 10, y - 9)-(x - 5, y - 4), colour, BF: LINE (x + 5, y - 9)-(x + 10, y - 4), colour, BF
    CASE 4: LINE (x - 13, y - 6)-(x - 9, y + 4), 4, BF: LINE (x + 9, y - 6)-(x + 13, y + 4), 4, BF
  END SELECT
  CIRCLE (x, y), 11, 0: PAINT (x, y), 0
  CIRCLE (x, y), 10, colour: PAINT (x, y), colour
  LINE (x - 5, y - 2)-(x - 3, y - 1), 0, BF: LINE (x + 3, y - 2)-(x + 5, y - 1), 0, BF
  LINE (x - 1, y + 2)-(x + 1, y + 3), 0, BF
END SUB

' Puts everything that moves on page 1. TakeAway takes it off again.
SUB DrawAll (withBear)
  frame = (frame + 1) MOD 8000
  FOR n = 1 TO MAXTHINGS            ' Where it will come down there's a shadow, darker when it's near
    IF thing(n).kind THEN
      IF Landing!(n, turns) > -1 THEN PutPicture INT(Landing!(n, turns)) - 16, FLOORLINE - 3, SHADOWPIC + (turns < 34) * -1
    END IF
  NEXT
  IF withBear THEN
    pose = (INT(bearX! / 14) + 100) MOD 2
    IF armsUp > 0 THEN pose = pose + 2
    covered = covered + 1: bearIs = covered
    underX(covered) = INT(bearX!) - 36: underY(covered) = BEARTOP
    GET (underX(covered), BEARTOP)-STEP(BEARWIDE - 1, BEARHIGH - 1), underBear
    PUT (underX(covered), BEARTOP), bearMask(0, pose), AND
    PUT (underX(covered), BEARTOP), bearPic(0, pose), OR
  END IF
  FOR n = 1 TO MAXTHINGS
    IF thing(n).kind THEN PutPicture INT(thing(n).x) - 14, INT(thing(n).y) - 10, thing(n).kind
  NEXT
END SUB

SUB PutPicture (atX, atY, n)
  x = atX: y = atY
  IF x < 0 THEN x = 0
  IF x + picWide(n) > 640 THEN x = 640 - picWide(n)
  IF y < 14 THEN y = 14
  IF y + picHigh(n) > 349 THEN y = 349 - picHigh(n)
  covered = covered + 1
  underX(covered) = x: underY(covered) = y
  GET (x, y)-(x + picWide(n) - 1, y + picHigh(n) - 1), under(0, covered)
  PUT (x, y), pic(0, n + MASKS), AND
  PUT (x, y), pic(0, n), OR
END SUB

SUB TakeAway
  FOR n = covered TO 1 STEP -1
    IF n = bearIs THEN PUT (underX(n), underY(n)), underBear, PSET ELSE PUT (underX(n), underY(n)), under(0, n), PSET
  NEXT
  covered = 0: bearIs = 0
END SUB

' Where will this thing come down to the paws, and in how many pictures? -1 if it's already below them.
FUNCTION Landing! (n, turns)
  g! = pull!(thing(n).kind)
  drop! = PAWLINE - thing(n).y
  Landing! = -1
  turns = 0
  IF drop! < 0 AND thing(n).dy > 0 THEN EXIT FUNCTION
  root! = thing(n).dy * thing(n).dy + 2 * g! * drop!
  IF root! < 0 THEN EXIT FUNCTION
  turns = (SQR(root!) - thing(n).dy) / g!
  x! = thing(n).x + thing(n).dx * turns
  IF x! < 24 THEN x! = 48 - x!      ' It bounces off the poles at the sides
  IF x! > 616 THEN x! = 1232 - x!
  Landing! = x!
END FUNCTION

' Shows how the show went, and waits for Enter or Esc.
SUB GameOver (won, answer)
  IF score& > best& THEN best& = score&: SaveBest: record = -1
  ShowNumbers
  LINE (180, 60)-(459, 185), 0, BF
  LINE (180, 60)-(459, 185), 14, B: LINE (183, 62)-(456, 183), 3, B
  IF won THEN
    PLAY "MB T160 O3 L8 C E G > C < G > L4 C"
    COLOR 14: Center 6, "WHAT A SHOW! ENCORE!"
  ELSE
    PLAY "MB T110 O2 L8 E D C < L4 G"
    COLOR 3: Center 6, "TOO MUCH HAS FALLEN DOWN"
  END IF
  COLOR 15: Center 8, "Score" + STR$(score&)
  IF record THEN COLOR 10: Center 10, "Your best show yet"
  COLOR 13: Center 12, "Enter  again    Esc  leave"
  PCOPY 1, 0
  FOR i = 1 TO 12: Pace .05: NEXT
  DO WHILE ReadKey: LOOP            ' Forget the keys from before
  DO: answer = ReadKey: LOOP UNTIL answer = ENTER OR answer = ESC OR answer = TAP
  IF answer = TAP AND ABS(PEN(6) - 12) < 2 AND PEN(7) > 41 THEN answer = ESC           ' On "Esc  leave"
END SUB

' Makes a mask next to the drawing at the top left.
SUB MakeMask (wide, high)
  FOR y = 0 TO high - 1
    FOR x = 0 TO wide - 1
      IF POINT(x, y) = CLEARED THEN PSET (x, y), 0: PSET (100 + x, y), 15 ELSE PSET (100 + x, y), 0
    NEXT
  NEXT
END SUB

' Keeps the drawing at the top left as picture n, with its mask.
SUB KeepPicture (n, wide, high)
  picWide(n) = wide: picHigh(n) = high
  MakeMask wide, high
  GET (0, 0)-(wide - 1, high - 1), pic(0, n)
  GET (100, 0)-(100 + wide - 1, high - 1), pic(0, n + MASKS)
  LINE (0, 0)-(200, 110), CLEARED, BF
END SUB

SUB Disc (x, y, radius, colour, aspect!)
  CIRCLE (x, y), radius, colour, , , aspect!
  PAINT (x, y), colour
END SUB

' Draws everything once: what flies, the shadows, and the bear.
SUB MakePictures
  RESTORE Things
  FOR n = 1 TO KINDS: READ title$(n), pull!(n): NEXT
  LINE (0, 0)-(200, 110), CLEARED, BF
  FOR n = 1 TO KINDS
    SELECT CASE n
      CASE 1                        ' A ball
        Disc 14, 10, 12, 3, .73: LINE (3, 7)-(25, 12), 14, BF: LINE (7, 3)-(10, 4), 15, BF
      CASE 2                        ' A club
        FOR x = 0 TO 27
          thick = 2: IF x > 9 THEN thick = 2 + 4 * SIN((x - 9) / 6)
          LINE (x, 10 - thick)-(x, 10 + thick), 13
        NEXT
        LINE (0, 7)-(2, 13), 9, BF: LINE (16, 5)-(18, 15), 3, BF
      CASE 3: Disc 14, 10, 13, 15, .5: CIRCLE (14, 10), 10, 9, , , .5: Disc 14, 10, 4, 11, .5          ' A plate
      CASE 4                        ' A fish
        Disc 12, 10, 11, 11, .55: FOR i = 0 TO 5: LINE (21 + i, 9 - i)-(21 + i, 11 + i), 9: NEXT
        LINE (5, 7)-(6, 8), 0, BF: FOR i = 9 TO 17 STEP 4: LINE (i, 8)-(i, 12), 9: NEXT
      CASE 5                        ' A teapot
        CIRCLE (22, 10), 5, 9, , , .9: CIRCLE (22, 10), 4, 9, , , .9
        Disc 13, 11, 9, 9, .75: LINE (0, 5)-(6, 10), 9: LINE (0, 6)-(6, 11), 9: LINE (0, 7)-(6, 12), 9
        LINE (9, 3)-(17, 4), 11, BF: LINE (12, 1)-(14, 2), 14, BF: LINE (9, 9)-(17, 12), 15, BF
      CASE 6                        ' A torch
        LINE (0, 9)-(16, 11), 4, BF: LINE (13, 7)-(17, 13), 8, BF
        Disc 21, 10, 6, 3, .9: Disc 21, 10, 4, 5, .9: Disc 20, 10, 2, 14, .9
      CASE 7                        ' A balloon
        Disc 14, 8, 9, 12, .9: LINE (10, 4)-(11, 6), 15, BF: LINE (13, 16)-(15, 17), 12, BF: LINE (14, 18)-(14, 20), 15
      CASE 8                        ' A hen, not amused
        Disc 13, 12, 9, 15, .7: Disc 21, 6, 4, 15, .8: LINE (20, 1)-(22, 2), 3, BF: LINE (25, 6)-(27, 7), 5, BF
        PSET (22, 5), 0: LINE (8, 10)-(15, 12), 7, BF: FOR i = 0 TO 4: LINE (3, 6 + i)-(7, 9 + i), 15: NEXT
        LINE (10, 19)-(10, 20), 5: LINE (15, 19)-(15, 20), 5
    END SELECT
    KeepPicture n, 28, 21
  NEXT
  Disc 16, 3, 9, 4, .3: KeepPicture SHADOWPIC, 32, 7
  Disc 16, 3, 15, 0, .2: KeepPicture SHADOWPIC + 1, 32, 7
  FOR pose = 0 TO 3
    DrawBear pose MOD 2, pose \ 2
    MakeMask BEARWIDE, BEARHIGH
    GET (0, 0)-(BEARWIDE - 1, BEARHIGH - 1), bearPic(0, pose)
    GET (100, 0)-(99 + BEARWIDE, BEARHIGH - 1), bearMask(0, pose)
    LINE (0, 0)-(200, 110), CLEARED, BF
  NEXT
END SUB

SUB DrawBear (pedal, up)
  LINE (33, 74)-(39, 99), 8, BF: LINE (34, 73)-(38, 73), 8: LINE (35, 76)-(37, 97), 7, BF       ' The unicycle, from the front
  LINE (35, 62)-(37, 84), 15, BF
  left1 = 82 + pedal * 8: right1 = 90 - pedal * 8
  LINE (24, left1)-(32, left1 + 2), 0, BF: LINE (40, right1)-(48, right1 + 2), 0, BF
  FOR i = -3 TO 3                   ' Legs, and arms that are held out or up
    LINE (29 + i, 58)-(27 + i, left1 - 1), 4: LINE (43 + i, 58)-(45 + i, right1 - 1), 4
    IF up THEN
      LINE (22 + i, 42)-(10 + i, 14), 4: LINE (50 + i, 42)-(62 + i, 14), 4
    ELSE
      LINE (24, 40 + i)-(7, 30 + i), 4: LINE (48, 40 + i)-(65, 30 + i), 4
    END IF
  NEXT
  high = 29: IF up THEN high = 12
  spread = 30: IF up THEN spread = 26
  Disc 36 - spread, high, 6, 15, .75: Disc 36 + spread, high, 6, 15, .75        ' White gloves
  Disc 36, 48, 17, 4, 1: Disc 36, 51, 10, 13, 1
  Disc 24, 14, 6, 4, .75: Disc 48, 14, 6, 4, .75: Disc 24, 14, 3, 13, .75: Disc 48, 14, 3, 13, .75
  Disc 36, 23, 15, 4, .75: Disc 36, 28, 7, 13, .7
  LINE (30, 19)-(32, 21), 15, BF: LINE (40, 19)-(42, 21), 15, BF: PSET (31, 20), 0: PSET (41, 20), 0
  LINE (34, 25)-(38, 27), 0, BF: LINE (36, 28)-(36, 30), 0: LINE (33, 31)-(39, 31), 0
  FOR i = 0 TO 5: LINE (28 + i, 35 + i \ 2)-(28 + i, 41 - i \ 2), 3: LINE (44 - i, 35 + i \ 2)-(44 - i, 41 - i \ 2), 3: NEXT
  LINE (35, 37)-(37, 39), 14, BF
  LINE (27, 11)-(45, 12), 0, BF: LINE (30, 1)-(42, 11), 0, BF: LINE (30, 8)-(42, 10), 3, BF
END SUB

SUB MoveBear
  IF riding THEN bearDX! = bearDX! + riding * 1.3 ELSE bearDX! = bearDX! * .55
  IF bearDX! > RIDESPEED THEN bearDX! = RIDESPEED
  IF bearDX! < -RIDESPEED THEN bearDX! = -RIDESPEED
  bearX! = bearX! + bearDX!
  IF bearX! < 40 THEN bearX! = 40: bearDX! = 0
  IF bearX! > 599 THEN bearX! = 599: bearDX! = 0
  IF armsUp > 0 THEN armsUp = armsUp - 1
END SUB

' Everything flies on. What comes down to the paws is thrown up again, to the side of the paw that caught it.
SUB MoveThings
  flying = 0
  FOR n = 1 TO MAXTHINGS: flying = flying + SGN(thing(n).kind): NEXT
  FOR n = 1 TO MAXTHINGS
    IF thing(n).kind THEN
      was! = thing(n).y
      thing(n).dy = thing(n).dy + pull!(thing(n).kind)
      thing(n).x = thing(n).x + thing(n).dx: thing(n).y = thing(n).y + thing(n).dy
      IF thing(n).x < 24 THEN thing(n).x = 24: thing(n).dx = ABS(thing(n).dx)
      IF thing(n).x > 616 THEN thing(n).x = 616: thing(n).dx = -ABS(thing(n).dx)
      IF was! < PAWLINE AND thing(n).y >= PAWLINE AND ABS(thing(n).x - bearX!) <= PAWS THEN
        high = LOWTHROW: IF armsUp > 0 THEN high = HIGHTHROW
        thing(n).y = PAWLINE
        turns! = AirTime!(n, high)  ' So long it will be in the air
        thing(n).dy = -turns! * pull!(thing(n).kind) / 2
        far! = (thing(n).x - bearX!) * 2.4 + RND * 30 - 15
        IF thing(n).kind = 4 THEN far! = RND * 160 - 80             ' A fish is slippery
        IF thing(n).x + far! < 70 OR thing(n).x + far! > 570 THEN far! = -far!
        thing(n).dx = far! / turns!
        clapped = clapped + flying: score& = score& + 5 * flying
        IF armsUp > 0 THEN clapped = clapped - flying + 1           ' A high throw is easy, so they clap less
        SOUND 260 + thing(n).kind * 45, .5: SOUND 400 + thing(n).kind * 45, .5
        ShowNumbers
      ELSEIF thing(n).y > FLOORLINE - 6 THEN
        Smash thing(n).x, FLOORLINE - 6
        thing(n).kind = 0
        drops = drops + 1: waiting = 45
        PLAY "MB T200 O1 L16 G E C"
        ShowNumbers
      END IF
    END IF
  NEXT
END SUB

' How long a throw of this height lasts. The bear knows its trade: it throws a little higher when two
' things would come down at the same time.
FUNCTION AirTime! (n, high)
  FOR try = 0 TO 4
    time1! = 2 * SQR(2 * (high + try * 12) / pull!(thing(n).kind))
    clash = 0
    FOR i = 1 TO MAXTHINGS
      IF i <> n AND thing(i).kind > 0 THEN
        x! = Landing!(i, turns)
        IF ABS(turns - time1!) < 13 THEN clash = -1
      END IF
    NEXT
    IF clash = 0 THEN EXIT FOR
  NEXT
  AirTime! = time1!
END FUNCTION

' The pieces of what has fallen stay on the sawdust.
SUB Smash (x!, y!)
  TakeAway
  FOR i = 1 TO 14
    way! = RND * PIE!: far = 4 + INT(RND * 22)
    LINE (x! + far * COS(way!), y! + 6 + far * .25 * SIN(way!))-STEP(2, 1), VAL(MID$("151411 712", (i MOD 5) * 2 + 1, 2)), BF
  NEXT
END SUB

FUNCTION PIE!
  PIE! = 6.283
END FUNCTION

' Somebody in the audience throws the next thing into the ring.
SUB ThrowIn
  flying = 0
  FOR n = 1 TO MAXTHINGS
    IF thing(n).kind THEN flying = flying + 1 ELSE free = n
  NEXT
  IF flying >= LEN(actThings$) OR free = 0 THEN EXIT SUB
  nextThing = nextThing MOD LEN(actThings$) + 1
  thing(free).kind = VAL(MID$(actThings$, nextThing, 1))
  thing(free).x = 30: IF RND < .5 THEN thing(free).x = 610
  thing(free).y = 170
  thing(free).dy = -SQR(2 * pull!(thing(free).kind) * 110)
  turns! = -2.2 * thing(free).dy / pull!(thing(free).kind)
  toX! = 220 + RND * 200
  thing(free).dx = (toX! - thing(free).x) / turns!
  waiting = 120: IF flying = 0 THEN waiting = 50
  SOUND 800, .4: SOUND 1000, .4
END SUB

' Waits until this many seconds have gone by since the last time it was called.
SUB Pace (seconds!)
  STATIC last#
  DO: LOOP WHILE TIMER >= last# AND TIMER < last# + seconds!
  last# = TIMER
END SUB

' On the title screen the bear plays by itself: it rides to where the next thing comes down.
SUB PlayItself
  soon = 1000: goal! = 320
  FOR n = 1 TO MAXTHINGS
    IF thing(n).kind THEN
      x! = Landing!(n, turns)
      IF x! > -1 AND turns < soon THEN soon = turns: goal! = x!
    END IF
  NEXT
  riding = 0
  IF goal! + 6 * SGN(goal! - 320) > bearX! + 9 THEN riding = 1
  IF goal! + 6 * SGN(goal! - 320) < bearX! - 9 THEN riding = -1
END SUB

SUB PlayAct (answer)
  answer = 0
  DO
    ReadKeys pressed
    SELECT CASE pressed
      CASE ESC: answer = ESC: EXIT SUB
      CASE SPACEBAR, UPKEY: armsUp = 14
      CASE 80, 112                  ' The letter P
        SCREEN 9, , 0, 0            ' Only on the page that you see, so that nothing is left of it
        COLOR 14: Center 8, " Paused "
        DO: LOOP UNTIL ReadKey
        SCREEN 9, , 1, 0
        riding = 0
    END SELECT
    TakeAway
    waiting = waiting - 1
    IF waiting <= 0 THEN ThrowIn
    MoveBear
    MoveThings
    DrawAll -1
    PCOPY 1, 0
    IF intro < 90 THEN
      intro = intro + 1
      SCREEN 9, , 0, 0
      COLOR 14: Center 7, "  Act" + STR$(act) + ": " + actName$ + "  "
      SCREEN 9, , 1, 0
    END IF
    Pace .033
  LOOP UNTIL clapped >= wanted OR drops >= MAXDROPS
END SUB

SUB PlayGame (answer)
  score& = 0: drops = 0
  DrawTent
  FOR act = 1 TO ACTS
    SetUpAct
    PlayAct answer
    TakeAway
    IF answer = ESC THEN
      IF score& > best& THEN best& = score&: SaveBest
      EXIT SUB
    END IF
    IF drops >= MAXDROPS THEN GameOver 0, answer: EXIT SUB
    score& = score& + 100 * act
    drops = drops - 2: IF drops < 0 THEN drops = 0  ' They forgive two mistakes
    ShowNumbers
    TakeABow
  NEXT
  act = ACTS
  GameOver -1, answer
END SUB

' The act is over: everything is put away, and the audience throws confetti.
SUB TakeABow
  FOR n = 1 TO MAXTHINGS: thing(n).kind = 0: NEXT
  PLAY "MB T200 O3 L16 C E G > C E L8 G"
  armsUp = 1
  DrawAll -1
  FOR i = 1 TO 40
    PCOPY 1, 0
    SCREEN 9, , 0, 0
    FOR j = 1 TO 26
      LINE (INT(RND * 636), 20 + INT(RND * 280))-STEP(3, 2), 9 + INT(RND * 7), BF
    NEXT
    COLOR 14: Center 9, "  Bravo!  "
    SCREEN 9, , 1, 0
    IF PLAY(0) < 2 THEN SOUND 200 + INT(RND * 900), .3
    Pace .05
  NEXT
  TakeAway
  armsUp = 0
END SUB

' The number of the key that was pressed: 0 for none, and 1000 more for arrows and the like. A finger or the
' mouse arrives as the touch of a light pen, and gives TAP.
FUNCTION ReadKey
  k$ = INKEY$
  IF LEN(k$) = 1 THEN ReadKey = ASC(k$)
  IF LEN(k$) = 2 THEN ReadKey = 1000 + ASC(RIGHT$(k$, 1))
  IF LEN(k$) = 0 THEN IF PEN(0) THEN ReadKey = TAP
END FUNCTION

' Finds out where the bear should ride. An arrow key counts for as long as it's down: port 96 of the
' keyboard gives a key's number plus 128 when it comes up. (Left is 75 and Right is 77.)
SUB ReadKeys (pressed)
  code = INP(96)
  IF code = 75 + 128 AND riding = -1 THEN riding = 0
  IF code = 77 + 128 AND riding = 1 THEN riding = 0
  pressed = 0
  DO
    k = ReadKey
    SELECT CASE k
      CASE LEFTKEY: riding = -1: fingerX = 0
      CASE RIGHTKEY: riding = 1: fingerX = 0
      CASE DOWNKEY: riding = 0: fingerX = 0
      CASE TAP: touching = -1
      CASE IS > 0: pressed = k
    END SELECT
  LOOP WHILE k
  IF touching THEN                  ' Above the audience a finger means high throws, too
    fingerX = PEN(4) + 1: IF PEN(5) < 150 THEN armsUp = 14
    touching = PEN(3)
  END IF
  IF fingerX THEN                   ' It needs some room to stop
    riding = 0
    IF ABS(fingerX - bearX!) > ABS(bearDX!) * 1.3 + 4 THEN riding = SGN(fingerX - bearX!) ELSE fingerX = 0
  END IF
END SUB

SUB SetColours
  RESTORE Colours
  FOR i = 0 TO 15
    READ colour
    PALETTE i, colour
  NEXT
END SUB

SUB SetUpAct
  RESTORE Programme
  FOR n = 1 TO act: READ actName$, actThings$: NEXT
  FOR n = 1 TO MAXTHINGS: thing(n).kind = 0: NEXT
  clapped = 0: wanted = APPLAUSE + 25 * (act - 1)
  nextThing = 0: waiting = 40
  bearX! = 320: bearDX! = 0: riding = 0: armsUp = 0
  touching = 0: fingerX = 0
  ShowNumbers
END SUB

SUB ShowNumbers
  LINE (0, 0)-(639, 13), 0, BF
  COLOR 13
  LOCATE 1, 2: PRINT "Act"; act; "of"; ACTS; : LOCATE 1, 17: PRINT "Applause";
  LOCATE 1, 45: PRINT "Fallen"; drops; "of"; MAXDROPS; : LOCATE 1, 64: PRINT "Score"; score&;
  LINE (206, 2)-(340, 11), 13, B
  full = 132& * clapped \ wanted: IF full > 132 THEN full = 132
  IF full > 0 THEN LINE (207, 3)-(207 + full, 10), 14, BF
END SUB

SUB TitleScreen (answer)
  DO WHILE ReadKey: LOOP
  act = 1
  DrawTent
  SetUpAct
  LINE (0, 0)-(639, 13), 0, BF
  LINE (80, 28)-(559, 121), 0, BF: LINE (80, 28)-(559, 121), 14, B: LINE (83, 30)-(556, 119), 3, B
  LOCATE 1, 1: COLOR 15: PRINT "JUGGLER";
  FOR y = 2 TO 12                   ' Big letters, made of the small ones
    FOR x = 0 TO 55
      IF POINT(x, y) = 15 THEN
        colour = 14: IF y > 7 THEN colour = 5
        LINE (98 + x * 8, 27 + y * 4)-STEP(7, 3), colour, BF
      END IF
    NEXT
  NEXT
  LINE (0, 0)-(80, 13), 0, BF
  COLOR 15: Center 7, "Keep it all in the air, and hear them clap!"
  COLOR 13: Center 8, CHR$(27) + " " + CHR$(26) + " ride   " + CHR$(25) + " stop   Space throw higher"
  actThings$ = "157"
  DO
    TakeAway
    waiting = waiting - 1
    IF waiting <= 0 THEN ThrowIn
    PlayItself
    MoveBear
    FOR n = 1 TO MAXTHINGS          ' Low throws only, below the words
      IF thing(n).kind THEN IF thing(n).y < 138 AND thing(n).dy < 0 THEN thing(n).dy = 0
    NEXT
    MoveThings
    LINE (0, 0)-(639, 13), 0, BF
    COLOR 14: Center 1, "Enter starts.  Esc leaves."
    IF best& > 0 THEN COLOR 13: LOCATE 1, 63: PRINT "Best"; best&;
    DrawAll -1
    PCOPY 1, 0
    Pace .033
    answer = ReadKey
  LOOP UNTIL answer = ENTER OR answer = SPACEBAR OR answer = ESC OR answer = TAP
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "JUGGLER.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "JUGGLER.DAT" FOR INPUT AS #1
  IF NOT EOF(1) THEN INPUT #1, best&
  CLOSE #1
END SUB

SUB SaveBest
  OPEN "JUGGLER.DAT" FOR OUTPUT AS #1
  PRINT #1, best&
  CLOSE #1
END SUB
