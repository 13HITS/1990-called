' Title: Pip's Pantry
' Kind: Arcade
' About: Sneak past a cat with good ears, and take the crumbs home.
' Keys: Left and Right run, Down tiptoes or hides, Up climbs, Space jumps. Esc goes back.
' Touch: Hold a finger where Pip should run or climb, and tap a box to hide. Down tiptoes, Space jumps. Buttons: down, space
DEFINT A-Z

' Things to try: change these numbers, or draw your own screens in the DATA lines below.
CONST LIVES = 5
CONST RUN = 4             ' Pixels in each picture
CONST TIPTOE = 2
CONST JUMP! = 7.6         ' How high Pip jumps
CONST GRAVITY! = .8
CONST RUNNOISE! = 3       ' How loud Pip's feet are. Try 1 for thick socks
CONST CATWAIT = 14        ' Pictures that the cat crouches before it pounces. Less is harder
CONST LICKTIME = 200      ' How long the cat likes spilled jam
CONST LAMPTIME = 190      ' How long the lamp burns in the dark corner
CONST SCREENS = 5
CONST FRAME = .035        ' Seconds for each picture

CONST COLS = 40, ROWS = 22, CELLW = 16, CELLH = 14, TOPY = 20     ' The map of a screen
CONST MAXPLACES = 24, MAXSTRINGS = 8, CRUMBS = 8, MAXTHINGS = 8

' Places to stand on
CONST SHELF = 0, GROUND = 1, BOX = 2, TIN = 3, BUTTER = 4, LEFTPAN = 5, RIGHTPAN = 6

' Things that can happen: jars, bags and traps
CONST JAR = 1, BAG = 2, TRAP = 3
CONST STANDING = 0, FALLING = 1, DONE = 2

' What the cat does
CONST ASLEEP = 0, GUARDING = 1, LISTENING = 2, LEAPING = 3, PROWLING = 4, CROUCHING = 5, POUNCING = 6, PUZZLED = 7, LICKING = 8

' Pictures. Each looks to the right, and the one after it to the left.
CONST PRUN = 0, PSNEAK = 4, PCLIMB = 8, PSLEEP = 10, PSIT = 12, PWALK = 14, PCROUCH = 18, PLEAP = 20
CONST PJAR = 22, PJAM = 24, PBAG = 26, PTRAP = 28, PSNAP = 30, PCRUMB = 32, PHEART = 34, PZED = 36, PALERT = 38

DIM SHARED map$(ROWS)
DIM SHARED x1(MAXPLACES), x2(MAXPLACES), top(MAXPLACES), foot(MAXPLACES), sort(MAXPLACES), places
DIM SHARED sx(MAXSTRINGS), sy1(MAXSTRINGS), sy2(MAXSTRINGS), sKind$(MAXSTRINGS), strings
DIM SHARED crumbX(CRUMBS), crumbY(CRUMBS), crumbHere(CRUMBS), crumbBack(60, CRUMBS)
DIM SHARED tKind(MAXTHINGS), tDoing(MAXTHINGS), tx!(MAXTHINGS), ty!(MAXTHINGS), tvx!(MAXTHINGS), tvy!(MAXTHINGS)
DIM SHARED tHomeX(MAXTHINGS), tHomeY(MAXTHINGS), tOn(MAXTHINGS), things
DIM SHARED art(460, 39), mask(460, 39), wide(39), high(39)
DIM SHARED behind(520, 16), slotX(16), slotY(16), slots       ' What is behind the pictures that move
DIM SHARED x!, y!, vx!, vy!, onPlace, onString, inBox, low, faceLeft, steps, fellFrom!                     ' Pip
DIM SHARED catX!, catY!, catDoes, catTime, catLeft, catOn, catHome, homeX!, homeY!, afterLeap, alarm!, heardX!, heardY!
DIM SHARED fromX!, fromY!, toX!, toY!, flyTime, flyLong
DIM SHARED startX, startY, holeX, holeY, level, life, taken, tick&, level$, hint$, sayTime
DIM SHARED panY, tilt!, hasPans, dark, lamp, wall1
DIM SHARED held(127), downBefore, tapX, tapY, pressed$, jumpNow, downNow
DIM SHARED goalX, goalY                           ' Where the finger wants Pip to be. goalX is 0 when it doesn't

RANDOMIZE TIMER
SCREEN 9, , 1, 0          ' Draw on page 1, and copy it to page 0 when the picture is ready
PEN ON
wall1 = 24
Lights -1
ReadPictures

DO WHILE Title
  DO: LOOP WHILE PlayGame
LOOP
SCREEN 0: WIDTH 80, 25: CLS
PRINT "Pip sits in the wall and counts crumbs. Bye."
END

' The screens: a name, a hint, the colour of the wall, and a map. Every letter is 16 dots wide and 14 high.
'   = shelf   - buttered shelf   # floor   B box to hide in   T tin   $ sausages   | towel   c crumb   ^ trap
'   j jar   o bag of sugar   L R the pans of the scales   ! cord of the lamp   P Pip   H the way out
'   The cat: Z sleeps, G guards the hole, W wanders from shelf to shelf
Screen1:
DATA "The Bread Shelf", "The cat sleeps. Press Down to tiptoe past it, and don't touch the jar!", 24
DATA "                                        "
DATA "                                        "
DATA "                                        "
DATA "  H  c                                  "
DATA "========               c                "
DATA "                     ======             "
DATA "           TT                  c        "
DATA "           TT  c             ========== "
DATA "           ========                 $   "
DATA "                                    $   "
DATA "                                    $   "
DATA "                                    $   "
DATA "                                    $   "
DATA "                        c   Z    j  $   "
DATA "                      ================  "
DATA "                 TT                     "
DATA "              c  TT                     "
DATA "             =======                    "
DATA "         c                              "
DATA "        BBB                             "
DATA "  P     BBB           ^          c      "
DATA "########################################"
Screen2:
DATA "The Jam Shelf", "The cat sits by the hole. What if a jar fell down, far away from it?", 17
DATA "                                        "
DATA "                                        "
DATA "                                        "
DATA "                                        "
DATA "  P   c                                 "
DATA "========                                "
DATA "  $        j     c                      "
DATA "  $       =========                     "
DATA "  $                     c  j            "
DATA "  $                   =======           "
DATA "  $                                     "
DATA "  $                                c    "
DATA "  $      c                     ======== "
DATA " ============                         | "
DATA "     $                                | "
DATA "     $                                | "
DATA "     $            c                   | "
DATA "     $        =========               | "
DATA "     $                                | "
DATA "     $  BBB              BBB          | "
DATA "     $  BBB  c   ^    c  BBB    G  H  | "
DATA "########################################"
Screen3:
DATA "The Butter Shelf", "Butter is quiet, but it doesn't stop. Jump over the traps in time!", 16
DATA "                                        "
DATA "                                        "
DATA "                                      H "
DATA "                                     ==="
DATA "                  ^  c                  "
DATA "             ------------         TT    "
DATA "        c                     c   TT    "
DATA "    =======                ---------    "
DATA "     |                                  "
DATA "     |                                  "
DATA "  c  |                                  "
DATA " ======                                 "
DATA "   $        j  c   ^  c                 "
DATA "   $     ------------------             "
DATA "   $                     $              "
DATA "   $                     $              "
DATA "   $                     $ c            "
DATA "   $                    --------        "
DATA "   $                                    "
DATA "   $                              BBB   "
DATA "   $      c     Z           ^     BBB P "
DATA "########################################"
Screen4:
DATA "The Scales", "The left pan must go up. What is heavier than a mouse?", 40
DATA "                                        "
DATA "                                        "
DATA "                                        "
DATA "                                        "
DATA "                                   c    "
DATA "     c                           ====== "
DATA "   ======                            $  "
DATA "      |             H                $  "
DATA "      |          ======          o  c$  "
DATA "      |                         ========"
DATA "      |                               $ "
DATA "   c  |                               $ "
DATA "  ======                              $ "
DATA "    |                                 $ "
DATA "    |     LLLLL           RRRRR       $ "
DATA "    |                                 $ "
DATA "    |             c  c                $ "
DATA "    |            ======               $ "
DATA "    |                                 $ "
DATA "    |         BB                      $ "
DATA "    |   P     BB c     Z    ^     c   $ "
DATA "########################################"
Screen5:
DATA "The Dark Corner", "Pull a cord to light the lamp. In the dark a trap looks like a crumb.", 8
DATA "                  !                     "
DATA "                  !                     "
DATA "                  !                     "
DATA "                  !                     "
DATA "                  !                     "
DATA "                    c                   "
DATA "                =========          BB   "
DATA "          c ^                ^ c   BB   "
DATA "      ========             ==========   "
DATA " H         !                      $     "
DATA "====       !                      $     "
DATA "           !                      $     "
DATA "           !                 c  ^ $     "
DATA "           !               ========     "
DATA "           !         ^ c                "
DATA "           !      =======               "
DATA "             c                          "
DATA "        ========                        "
DATA "                                        "
DATA "    BB                                  "
DATA "  P BB              c       W    c      "
DATA "########################################"

' The pictures: the number, the width, the height, and the rows. A digit or letter is a colour from 0 to F, a dot is a hole.
Pictures:
DATA 0, 14, 13
DATA "...7777.......", "..77DD77......", "..7DDDD777....", "..77DD777877..", "...7777777777.", "....77777777DD", "....AAAAAA...."
DATA "...AA77777....", "7..77777.77...", "7..77FF7......", ".7.77FF77.....", "..7777777.....", "...DD..DD....."
DATA 2, 14, 13
DATA "...7777.......", "..77DD77......", "..7DDDD777....", "..77DD777877..", "...7777777777.", "....77777777DD", "....AAAAAA...."
DATA "...AA77777....", "...7777777....", "...77FF7.7....", ".7777FF77.....", "7..777777.....", "....DDDD......"
DATA 4, 18, 9
DATA "............777...", "...........77D77..", "...........7DDD7..", "...7777777.77D777.", "..777777777777877.", ".77777777AA7777777"
DATA "7.77FFFFFAA77777DD", "7..77...77..77....", ".7.DD....DD..DD..."
DATA 6, 18, 9
DATA "............777...", "...........77D77..", "...........7DDD7..", "...7777777.77D777.", "..777777777777877.", ".77777777AA7777777"
DATA "7.77FFFFFAA77777DD", "7...77..77.77.....", ".7...DD.DD.DD....."
DATA 8, 12, 14
DATA ".777...777..", ".7777777777.", "..77777777..", "..77777777.7", "..77777777.7", "7.AAAAAAAA77", "777777777777"
DATA ".7777777777.", "..77777777..", "..77777777..", "...777777...", "...7.77.7...", "..DD..7.DD..", "......77...."
DATA 10, 26, 10
DATA "........44444444..........", "......444644464444...4..4.", "....444644464446444..44.44", "...44464446444644444444444"
DATA "..444644464446444444884488", ".4446444644464444444444444", ".444644464446444444444DD44", "44444444444444444444FFFFF."
DATA "444444444444444444FFF44FFF", ".444666666666666444444444."
DATA 12, 18, 16
DATA ".4......4.........", ".44....44.........", ".4D4444D4.........", ".44444444.......4.", "44E8448E44.....44.", "44EE44EE44.....44."
DATA "444FDDF444....44..", ".4FF88FF4.....44..", "..44FF4444444.44..", "..4444444644444...", "..44FF446446444...", "..44FF4446444644.."
DATA "..44FF4464444644..", "..44444444444444..", "..44.44..444.444..", ".FFF.FFF.FFF.FFF.."
DATA 14, 28, 15
DATA "44.....................4..4.", ".44....................44.44", "..4....................44444", "..44..................44E844"
DATA "...4.44444444444444444444444", "...444644464446444444444444D", "...44464446444644444444FFFF.", "...4446444644464444444FFF..."
DATA "...444644464446444444444....", "...44444444444444444444.....", "...444444FFFFFFFFF4444......", "...444...444....444..444...."
DATA "..444.....44...444....44....", "..44......44...44.....44....", "..FFF.....FFF..FFF....FFF..."
DATA 16, 28, 15
DATA ".44....................4..4.", "44.....................44.44", "4......................44444", "44....................44E844"
DATA ".444.44444444444444444444444", "...444644464446444444444444D", "...44464446444644444444FFFF.", "...4446444644464444444FFF..."
DATA "...444644464446444444444....", "...44444444444444444444.....", "...444444FFFFFFFFF4444......", "....444.444......444.444...."
DATA ".....444444.......444444....", ".....44.44.........44.44....", ".....FFFFFF........FFFFFF..."
DATA 18, 28, 12
DATA "....................4...4...", "44..................44.44...", ".444................444444..", "...44.444444......44E844E8.."
DATA "....444644464444444444444444", "....4446444644464444444DD444", "....444644464446444444FFFFF.", "....44464446444644444FFFF..."
DATA "....4444444444444444444.....", "...444FFFFFFFFF4444444......", "..4444.......4444444........", "..FFFFF......FFFFFFFFF......"
DATA 20, 28, 12
DATA "......................4..4..", "......................44.44.", ".....................444444.", "4..................4444E8444"
DATA "44....4444444444444444444444", ".4444464446444644444444444DD", "..44464446444644444444FFFFF.", ".....4644464446444444FFFF..."
DATA "...44444444444444444444.....", "..4444..FFFFFFFF..4444444...", ".444..................444444", "FF.....................FFFF."
DATA 22, 8, 12
DATA ".999999.", ".999999.", ".BBBBBB.", "BBCCCCBB", "BCCCCCCB", "BFFFFFFB", "BFC9CCFB", "BFCCC9FB", "BFFFFFFB", "BCCCCCCB", "BCCCCCCB", ".BBBBBB."
DATA 24, 18, 6
DATA "......C...........", "...B.CC..B........", "..BCCCCCCBB..999..", ".CCCCCCCCCCCC999C.", "CCCCDCCCCCCCDCCCCC", ".CCCCCCCCCCCCCCCC."
DATA 26, 12, 13
DATA "...FF..FF...", "....FFFF....", "....CCCC....", "...FFFFFF...", "..FFFFFFFF..", ".FFFFFFFFFF.", ".FF999999FF.", ".FF9FFFF9FF."
DATA ".FF999999FF.", "FFFFFFFFFFFF", "FFFFFFFFFFFF", "FFFFFFFFFFFF", ".FFFFFFFFFF."
DATA 28, 12, 5
DATA "..........BB", "....EE...B..", "...EEEE.B...", "BBBBBBBBBBBB", "666666666666"
DATA 30, 12, 5
DATA "............", "....BBBB....", "...BEEEEB...", "BBBBBBBBBBBB", "666666666666"
DATA 32, 7, 5
DATA ".......", "...EE..", "..EEEE.", ".EEEEEE", "EEE6EE."
DATA 34, 7, 6
DATA ".CC.CC.", "CCCCCCC", "CCCCCCC", ".CCCCC.", "..CCC..", "...C..."
DATA 36, 5, 5
DATA "FFFFF", "...F.", "..F..", ".F...", "FFFFF"
DATA 38, 2, 7
DATA "EE", "EE", "EE", "EE", "..", "EE", "EE"
DATA -1, 0, 0

' The nearest place under a point where there is room for a cat, so no boxes and tins
FUNCTION Below (px!, py!)
  best = 9999: found = 0
  FOR i = 1 TO places
    IF sort(i) <> BOX AND sort(i) <> TIN AND px! >= x1(i) - 8 AND px! <= x2(i) + 8 THEN
      IF top(i) >= py! - 4 AND top(i) < best THEN best = top(i): found = i
    END IF
  NEXT
  Below = found
END FUNCTION

' Writes text in big letters: prints it small first, reads the dots there and draws each as a block.
SUB BigText (text$, y0, size, c, shade)
  w = LEN(text$) * 8
  DIM dot(w, 13)
  LINE (240, 140)-STEP(w, 13), 0, BF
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

' The lamp burns down, and a cord lights it again.
SUB BurnLamp
  before = lamp
  IF lamp > 0 THEN lamp = lamp - 1
  FOR i = 1 TO strings
    IF sKind$(i) = "!" AND ABS(x! - sx(i)) < 12 AND y! - 28 < sy2(i) AND y! > sy1(i) AND lamp < LAMPTIME - 25 THEN
      lamp = LAMPTIME: SOUND 1200, .5
    END IF
  NEXT
  IF lamp = 0 AND before > 0 THEN Lights 0: SOUND 300, 1
  IF lamp > 0 AND before = 0 THEN Lights -1
END SUB

' The cat jumps in a bow to a point, and goes on with something else there.
SUB CatLeaps (px!, py!, does, after)
  p = Below(px!, py!)
  fromX! = catX!: fromY! = catY!
  toX! = px!
  IF toX! < x1(p) + 22 THEN toX! = x1(p) + 22
  IF toX! > x2(p) - 22 THEN toX! = x2(p) - 22
  toY! = top(p): catOn = p
  flyLong = 9 + (ABS(toX! - fromX!) + ABS(toY! - fromY!)) / 26: flyTime = 0
  IF toX! <> fromX! THEN catLeft = (toX! < fromX!)
  catDoes = does: afterLeap = after
END SUB

' Pip is caught. True when that was the last life.
FUNCTION Caught (why$)
  life = life - 1
  Lights -1
  HideAll: DrawStatus
  Say why$, 60
  SOUND 180, 2: SOUND 130, 2: SOUND 90, 3
  FOR i = 1 TO 12
    t# = TIMER
    HideAll
    ShowAll
    FOR j = 0 TO 2                                ' Stars around the head
      a! = i * .7 + j * 2.1
      px = x! + COS(a!) * 20: py = y! - 30 + SIN(a!) * 7
      IF px > 3 AND px < 632 AND py > 16 THEN LINE (px, py)-STEP(2, 1), 14, BF
    NEXT
    PCOPY 1, 0
    WaitUntil t# + .1
  NEXT
  Caught = (life = 0)
END FUNCTION

SUB Center (row, text$, c)
  COLOR c
  LOCATE row, 41 - LEN(text$) \ 2: PRINT text$;
END SUB

' Draws all that doesn't move.
SUB DrawLevel
  CLS
  slots = 0
  LINE (0, 16)-(639, 333), 1, BF
  FOR i = 0 TO 19                                 ' The wall: boards on some screens, tiles on others
    LINE (i * 32, 16)-(i * 32, 333), 8
    IF level MOD 2 = 0 THEN LINE (0, 16 + i * 16)-(639, 16 + i * 16), 8
  NEXT
  FOR i = 1 TO places: IF foot(i) - top(i) <= CELLH THEN DrawPlace i
  NEXT
  FOR i = 1 TO places: IF foot(i) - top(i) > CELLH THEN DrawPlace i           ' Boxes and tins in front
  NEXT
  FOR i = 1 TO strings: DrawString i: NEXT
  IF holeX > 0 THEN
    LINE (holeX - 14, holeY - 26)-(holeX + 14, holeY - 1), 14, BF
    LINE (holeX - 9, holeY - 30)-(holeX + 9, holeY - 26), 14, BF
    LINE (holeX - 11, holeY - 23)-(holeX + 11, holeY - 1), 0, BF
    LINE (holeX - 7, holeY - 26)-(holeX + 7, holeY - 23), 0, BF
  END IF
  FOR i = 1 TO CRUMBS
    IF crumbHere(i) THEN
      GET (crumbX(i) - 7, crumbY(i) - 10)-STEP(13, 9), crumbBack(0, i)
      Stamp PCRUMB, crumbX(i) - 7, crumbY(i) - 10
    END IF
  NEXT
END SUB

SUB DrawNoise
  much = alarm! / 2: IF much > 50 THEN much = 50
  c = 10: IF much > 25 THEN c = 14
  IF much > 40 THEN c = 12
  LINE (479, 3)-(529, 10), 0, BF
  IF much > 0 THEN LINE (479, 3)-(478 + much, 10), c, BF
END SUB

SUB DrawPlace (i)
  a = x1(i): b = x2(i): t = top(i)
  SELECT CASE sort(i)
    CASE SHELF, BUTTER
      ' Bottles at the back, as dark shapes: they are only there to look at.
      FOR j = a + 10 TO b - 24 STEP 26
        tall = 8 + (j * 7 + t) MOD 15
        IF (j + t) MOD 5 > 0 THEN LINE (j, t - tall)-STEP(11, tall), 2, BF: LINE (j + 3, t - tall - 5)-STEP(5, 5), 2, BF
      NEXT
      LINE (a, t)-(b, t + 2), 3, BF
      LINE (a, t + 3)-(b, t + 6), 6, BF
      FOR j = a + 12 TO b - 12 STEP 60
        LINE (j, t + 7)-STEP(3, 7), 8, BF: LINE (j + 4, t + 7)-STEP(3, 3), 8, BF
      NEXT
      IF sort(i) = BUTTER THEN
        LINE (a, t)-(b, t + 3), 14, BF
        FOR j = a + 5 TO b - 5 STEP 22: LINE (j, t + 4)-STEP(4, 2 + j MOD 7), 14, BF: NEXT
      END IF
    CASE GROUND
      LINE (a, t)-(b, 333), 6, BF
      LINE (a, t)-(b, t + 2), 3, BF
      FOR j = 40 TO 639 STEP 80: LINE (j, t + 3)-(j, 333), 8: NEXT
    CASE BOX
      LINE (a, t)-(b, foot(i) - 1), 5, BF
      LINE (a, t)-(b, foot(i) - 1), 8, B
      LINE (a, t + 5)-(b, t + 5), 8
      LINE ((a + b) \ 2 - 11, foot(i) - 17)-((a + b) \ 2 + 11, foot(i) - 1), 0, BF
    CASE TIN
      LINE (a + 1, t)-(b - 1, foot(i) - 1), 7, BF
      LINE (a + 1, t + 6)-(b - 1, foot(i) - 6), 9, BF
      LINE (a + 5, t + 11)-(b - 5, foot(i) - 11), 15, BF
      LINE (a + 1, t)-(b - 1, foot(i) - 1), 8, B
    CASE LEFTPAN, RIGHTPAN
      ' The pole that the pan slides on, and the cord over the wheels from one to the other
      m = (a + b) \ 2
      LINE (m - 2, 84)-(m + 2, 313), 8, BF: LINE (m, 84)-(m, 313), 7
      IF sort(i) = LEFTPAN THEN LINE (m, 77)-(m + 256, 77), 7
      CIRCLE (m, 84), 9, 7: PAINT (m, 84), 8, 7
  END SELECT
END SUB

SUB DrawStatus
  LINE (0, 0)-(639, 13), 0, BF
  COLOR 14: LOCATE 1, 2: PRINT "Crumbs"; taken;
  Center 1, level$, 15
  COLOR 7: LOCATE 1, 54: PRINT "Noise";
  LINE (478, 2)-(530, 11), 7, B
  FOR i = 1 TO life: IF i <= 5 THEN Stamp PHEART, 640 - i * 18, 1
  NEXT
END SUB

SUB DrawString (i)
  a = sx(i): t = sy1(i): b = sy2(i)
  SELECT CASE sKind$(i)
    CASE "$"                                      ' Sausages, one under the other
      FOR j = t TO b - 20 STEP 21
        LINE (a - 1, j - 2)-STEP(2, 22), 8, BF
        LINE (a - 5, j + 3)-STEP(10, 13), 12, BF
        LINE (a - 3, j + 1)-STEP(6, 17), 12, BF
        LINE (a - 3, j + 4)-STEP(1, 9), 13, BF
      NEXT
    CASE "|"                                      ' A towel
      LINE (a - 10, t)-(a + 10, b - 5), 15, BF
      FOR j = t + 6 TO b - 10 STEP 14: LINE (a - 10, j)-STEP(20, 4), 9, BF: NEXT
      LINE (a - 10, t)-(a - 10, b - 5), 8: LINE (a + 10, t)-(a + 10, b - 5), 8
    CASE "!"                                      ' The cord of a lamp
      LINE (a - 12, t)-STEP(24, 5), 14, BF: LINE (a - 7, t - 4)-STEP(14, 4), 14, BF
      LINE (a, t)-(a, b - 4), 14
      LINE (a - 2, b - 6)-STEP(4, 5), 14, BF
  END SELECT
END SUB

' Pip runs until the finger is above or below, climbs up and down to it where a string hangs, and hides in a box under it.
SUB FollowFinger (goX, goY)
  px = goalX: hangs = 0: hides = 0
  FOR i = 1 TO strings
    IF sKind$(i) <> "!" AND ABS(goalX - sx(i)) < 22 AND goalY > sy1(i) - 60 AND goalY < sy2(i) THEN px = sx(i): hangs = -1
  NEXT
  IF onString THEN
    IF goalY < sy1(onString) + 24 THEN
      goY = -1                                    ' All the way up, onto the shelf
    ELSEIF goalY > sy2(onString) - 50 - 30 * hangs THEN
      goY = 1                                     ' ... or all the way down
    ELSEIF ABS(goalY + 14 - y!) > 3 THEN
      goY = SGN(goalY + 14 - y!)
    END IF
    IF goY = 0 OR jumpNow THEN goX = SGN(px - INT(x!))
    IF goY = 0 AND NOT PEN(3) THEN goalX = 0
    EXIT SUB
  END IF
  IF onPlace > 0 AND NOT hangs THEN
    FOR i = 1 TO places
      IF sort(i) = BOX AND foot(i) = top(onPlace) AND goalX > x1(i) AND goalX < x2(i) AND goalY > top(i) AND goalY < foot(i) + 20 THEN
        px = (x1(i) + x2(i)) \ 2: hides = -1
      END IF
    NEXT
  END IF
  IF ABS(px - x!) > 5 THEN goX = SGN(px - x!)
  IF inBox THEN
    IF NOT PEN(3) THEN goalX = 0
    EXIT SUB
  END IF
  IF hangs AND ABS(px - x!) < 13 THEN
    IF goalY < y! - 28 THEN GrabString -1: IF onString THEN goX = 0: goY = -1: EXIT SUB
    IF goalY > y! + 31 THEN GrabString 0: IF onString THEN goX = 0: goY = 1: EXIT SUB
  END IF
  IF goX = 0 AND onPlace > 0 THEN
    IF hides THEN downNow = -1
    IF NOT PEN(3) THEN goalX = 0
  END IF
END SUB

' The first place that something meets when it falls from oldY to newY, or 0
FUNCTION FloorUnder (px!, oldY!, newY!)
  best = 9999: found = 0
  FOR i = 1 TO places
    IF px! >= x1(i) - 5 AND px! <= x2(i) + 5 AND oldY! <= top(i) + 1 AND newY! >= top(i) AND top(i) < best THEN best = top(i): found = i
  NEXT
  FloorUnder = found
END FUNCTION

FUNCTION GoesOn
  WaitUntil TIMER + .5
  DO WHILE KeyOrTap$ <> "": LOOP
  DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
  GoesOn = (k$ <> CHR$(27))
END FUNCTION

' Keeps what is behind a picture, so that HideAll can put it back.
SUB Grab (px, py, w, h)
  slots = slots + 1
  slotX(slots) = px: slotY(slots) = py
  GET (px, py)-STEP(w - 1, h - 1), behind(0, slots)
END SUB

' Up: takes hold of sausages or a towel, also in the air. Down: climbs down from the shelf that they hang from.
SUB GrabString (up)
  FOR i = 1 TO strings
    IF sKind$(i) <> "!" AND ABS(x! - sx(i)) < 13 THEN
      IF up THEN fits = (y! > sy1(i) + 12 AND y! - 24 < sy2(i)) ELSE fits = (ABS(sy1(i) - 7 - y!) < 3)
      IF fits THEN
        onString = i: onPlace = 0: x! = sx(i): low = 0: tapX = 0: vx! = 0
        IF NOT up THEN y! = y! + 12
        EXIT SUB
      END IF
    END IF
  NEXT
END SUB

SUB HideAll
  FOR i = slots TO 1 STEP -1
    PUT (slotX(i), slotY(i)), behind(0, i), PSET
  NEXT
  slots = 0
END SUB

' A key, or Enter for a tap anywhere. A tap or a click arrives as the touch of a light pen.
FUNCTION KeyOrTap$
  KeyOrTap$ = INKEY$
  IF PEN(0) THEN KeyOrTap$ = CHR$(13)
END FUNCTION

' With the lamp out, most colours turn black. What stays: Pip, the eyes of the cat, crumbs, and the edges of the shelves.
SUB Lights (lit)
  PALETTE 7, 7: PALETTE 10, 18: PALETTE 13, 61: PALETTE 14, 54: PALETTE 8, 0
  IF lit THEN
    PALETTE 1, wall1: PALETTE 2, 56: PALETTE 3, 46: PALETTE 4, 38: PALETTE 5, 14: PALETTE 6, 20
    PALETTE 9, 25: PALETTE 11, 59: PALETTE 12, 36
  ELSE
    PALETTE 1, 0: PALETTE 2, 0: PALETTE 3, 8: PALETTE 4, 0: PALETTE 5, 0: PALETTE 6, 0
    PALETTE 9, 0: PALETTE 11, 0: PALETTE 12, 32
  END IF
END SUB

' Reads a screen's map, and makes lists out of the letters. Crumbs that are gone stay gone when Pip tries again.
SUB LoadLevel (again)
  SELECT CASE level
    CASE 1: RESTORE Screen1
    CASE 2: RESTORE Screen2
    CASE 3: RESTORE Screen3
    CASE 4: RESTORE Screen4
    CASE 5: RESTORE Screen5
  END SELECT
  READ level$, hint$, wall1
  FOR r = 0 TO ROWS - 1: READ map$(r): NEXT
  places = 0: strings = 0: things = 0: n = 0: hasPans = 0: dark = 0: tilt! = 0
  FOR r = 0 TO ROWS - 1
    FOR c = 1 TO COLS
      a$ = MapAt$(c, r): px = (c - 1) * CELLW + CELLW \ 2: py = TOPY + r * CELLH
      wider = c: DO WHILE MapAt$(wider + 1, r) = a$ AND a$ <> " ": wider = wider + 1: LOOP
      deeper = r: DO WHILE MapAt$(c, deeper + 1) = a$ AND a$ <> " ": deeper = deeper + 1: LOOP
      starts = (MapAt$(c - 1, r) <> a$ AND MapAt$(c, r - 1) <> a$)       ' Its upper left corner
      SELECT CASE a$
        CASE "=", "-", "#", "L", "R", "B", "T"
          IF starts THEN
            places = places + 1
            x1(places) = (c - 1) * CELLW: x2(places) = wider * CELLW - 1
            top(places) = py: foot(places) = TOPY + (deeper + 1) * CELLH
            sort(places) = INSTR("=#BT-LR", a$) - 1
            IF a$ = "L" THEN hasPans = -1: panY = py
          END IF
        CASE "$", "|", "!"
          IF starts THEN
            strings = strings + 1
            sx(strings) = px: sy1(strings) = py: sy2(strings) = TOPY + (deeper + 1) * CELLH: sKind$(strings) = a$
            IF a$ = "!" THEN
              dark = -1
            ELSEIF INSTR("=-", MapAt$(c, r - 1)) > 0 THEN
              sy1(strings) = py - CELLH + 7       ' It hangs from a shelf.
            END IF
          END IF
        CASE "c"
          n = n + 1: crumbX(n) = px: crumbY(n) = py + CELLH
          IF NOT again THEN crumbHere(n) = -1
        CASE "j": NewThing JAR, px, py + CELLH
        CASE "o": NewThing BAG, px, py + CELLH
        CASE "^": NewThing TRAP, px, py + CELLH
        CASE "P": startX = px: startY = py + CELLH
        CASE "H": holeX = px: holeY = py + CELLH
        CASE "Z", "G", "W"
          homeX! = px: homeY! = py + CELLH
          catHome = ASLEEP
          IF a$ = "G" THEN catHome = GUARDING
          IF a$ = "W" THEN catHome = PROWLING
      END SELECT
    NEXT
  NEXT
  FOR i = 1 TO things: tOn(i) = Below(tx!(i), ty!(i)): NEXT

  catX! = homeX!: catY! = homeY!: catOn = Below(catX!, catY!)
  catDoes = catHome: catTime = 90: catLeft = -1: alarm! = 0
  lamp = LAMPTIME
  x! = startX: y! = startY: vx! = 0: vy! = 0: low = 0: inBox = 0: onString = 0
  onPlace = FloorUnder(x!, y! - 2, y! + 2): fellFrom! = y!
  faceLeft = (startX > 320): tapX = 0: tapY = 0: jumpNow = 0: downNow = 0: goalX = 0
END SUB

' The nearer a noise is to the cat, the more it hears. At 100 it wakes up and goes there.
SUB MakeNoise (much!, nx!, ny!)
  near! = 1.4 - SQR((nx! - catX!) ^ 2 + (ny! - catY!) ^ 2) / 350
  IF near! < .15 THEN near! = .15
  alarm! = alarm! + much! * near!
  heardX! = nx!: heardY! = ny!
END SUB

' A letter of the map, or a space outside of it
FUNCTION MapAt$ (c, r)
  IF r < 0 OR r >= ROWS OR c < 1 OR c > COLS THEN MapAt$ = " " ELSE MapAt$ = MID$(map$(r), c, 1)
END FUNCTION

SUB MoveCat
  IF alarm! > 0 THEN alarm! = alarm! - .6
  IF catDoes <> LEAPING AND catDoes <> POUNCING THEN catY! = top(catOn)
  SELECT CASE catDoes
    CASE ASLEEP, GUARDING, PROWLING
      IF catDoes <> ASLEEP THEN
        IF SeesPip THEN catDoes = CROUCHING: catTime = CATWAIT: SOUND 220, 1: EXIT SUB
      END IF
      IF alarm! > 100 THEN
        catDoes = LISTENING: catTime = 20: alarm! = 100
        catLeft = (heardX! < catX!)
        Say "The cat is listening!", 50
        PLAY "MB T200 L32 O2 A > C E"
      ELSEIF catDoes = PROWLING THEN
        Prowl
      END IF
    CASE LISTENING
      catTime = catTime - 1
      IF catTime = 0 THEN alarm! = 0: catTime = 150: CatLeaps heardX!, heardY!, LEAPING, PROWLING
    CASE LEAPING, POUNCING
      flyTime = flyTime + 1
      part! = flyTime / flyLong
      catX! = fromX! + (toX! - fromX!) * part!
      catY! = fromY! + (toY! - fromY!) * part! - 4 * (24 + flyLong) * part! * (1 - part!)
      IF flyTime >= flyLong THEN
        IF catDoes = POUNCING THEN catDoes = PUZZLED: catTime = 40 ELSE catDoes = afterLeap
        IF catDoes = LICKING THEN catTime = LICKTIME
        SOUND 70, 1
        FOR i = 1 TO things                       ' A trap doesn't care who steps on it.
          IF tKind(i) = TRAP AND tDoing(i) = STANDING AND ABS(tx!(i) - catX!) < 26 AND ABS(ty!(i) - catY!) < 6 THEN
            tDoing(i) = DONE: catDoes = PUZZLED: catTime = 90
            Say "Snap! That was the cat's tail.", 60
            SOUND 1500, 1: SOUND 500, 2
          END IF
        NEXT
      END IF
    CASE CROUCHING
      catLeft = (x! < catX!)
      catTime = catTime - 1
      IF catTime <= 0 THEN CatLeaps x!, y!, POUNCING, PUZZLED: SOUND 330, 1: SOUND 440, 1
    CASE PUZZLED, LICKING
      catTime = catTime - 1
      IF catTime MOD 20 = 0 AND catDoes = PUZZLED THEN catLeft = NOT catLeft
      IF catTime <= 0 THEN catDoes = PROWLING: catTime = 60: alarm! = 0
  END SELECT
END SUB

' Running, tiptoeing, hiding, climbing, jumping and falling
SUB MovePip
  goX = held(75) - held(77)
  goY = held(72) - held(80)
  IF tapX <> 0 THEN goX = SGN(tapX): tapX = tapX - SGN(tapX)
  IF tapY <> 0 THEN goY = SGN(tapY): tapY = tapY - SGN(tapY)
  IF goX <> 0 OR goY < 0 THEN goalX = 0
  IF goalX > 0 THEN FollowFinger goX, goY
  jumps = jumpNow: jumpNow = 0
  ducks = downNow: downNow = 0

  IF inBox THEN
    IF goX <> 0 OR goY < 0 OR ducks OR jumps THEN inBox = 0: tapY = 0
    EXIT SUB
  END IF

  IF onString THEN
    y! = y! + goY * 3
    IF goY <> 0 THEN steps = steps + 1
    p = FloorUnder(x!, y! - 3, y! + 3)
    IF y! <= sy1(onString) THEN
      y! = sy1(onString)
      p = FloorUnder(x!, y! - 12, y!)             ' Is there a shelf at its top?
      IF p > 0 THEN onString = 0: onPlace = p: y! = top(p): tapY = 0
    ELSEIF p > 0 AND (goX <> 0 OR y! >= sy2(onString)) THEN
      onString = 0: onPlace = p: y! = top(p): tapY = 0
    ELSEIF jumps OR y! > sy2(onString) + 14 THEN
      onString = 0: fellFrom! = y!: vx! = goX * RUN: vy! = 0
      IF jumps THEN vy! = -5
    END IF
    EXIT SUB
  END IF

  IF goY < 0 THEN GrabString -1
  IF ducks AND onPlace > 0 THEN GrabString 0
  IF onString THEN EXIT SUB
  IF goX <> 0 THEN faceLeft = (goX < 0): steps = steps + 1

  IF onPlace THEN
    IF ducks THEN
      FOR i = 1 TO places
        IF sort(i) = BOX AND foot(i) = top(onPlace) AND x! > x1(i) - 4 AND x! < x2(i) + 4 THEN
          inBox = -1: x! = (x1(i) + x2(i)) / 2: vx! = 0: low = 0: tapX = 0
          EXIT SUB
        END IF
      NEXT
      low = NOT low
    END IF
    IF goY < 0 THEN low = 0
    speed = RUN: IF low THEN speed = TIPTOE
    IF sort(onPlace) = BUTTER THEN
      vx! = vx! * .96 + goX * speed * .05         ' It takes a while to start, and to stop.
    ELSE
      vx! = goX * speed
      IF goX <> 0 AND NOT low THEN MakeNoise RUNNOISE!, x!, y!
    END IF
    x! = x! + vx!
    y! = top(onPlace)
    IF jumps THEN
      vy! = -JUMP!: onPlace = 0: low = 0: fellFrom! = y!
      SOUND 500, .4: SOUND 700, .4
    ELSEIF x! < x1(onPlace) - 6 OR x! > x2(onPlace) + 6 THEN
      onPlace = 0: vy! = 0: fellFrom! = y!        ' Over the edge
    END IF
  ELSE
    IF goX <> 0 THEN vx! = goX * RUN ELSE vx! = vx! * .94
    oldY! = y!
    x! = x! + vx!: y! = y! + vy!
    vy! = vy! + GRAVITY!: IF vy! > 9 THEN vy! = 9
    IF y! < fellFrom! THEN fellFrom! = y!
    IF vy! > 0 THEN
      onPlace = FloorUnder(x!, oldY!, y!)
      IF onPlace THEN
        y! = top(onPlace): vy! = 0
        MakeNoise 6 + (y! - fellFrom!) * .25, x!, y!
        SOUND 110, .4
      END IF
    END IF
  END IF
  IF x! < 14 THEN x! = 14: vx! = 0
  IF x! > 625 THEN x! = 625: vx! = 0
END SUB

' The scales. Pip is lighter than a bag of sugar.
SUB MovePans
  pull! = 0
  IF onPlace > 0 THEN pull! = (sort(onPlace) = RIGHTPAN) - (sort(onPlace) = LEFTPAN)
  FOR i = 1 TO things
    IF tKind(i) = BAG AND tDoing(i) = DONE AND sort(tOn(i)) = RIGHTPAN THEN pull! = -1
  NEXT
  tilt! = tilt! + SGN(pull! - tilt!) * .025
  IF ABS(tilt! - pull!) < .03 THEN tilt! = pull!
  FOR i = 1 TO places
    IF sort(i) = LEFTPAN THEN top(i) = panY + tilt! * 56
    IF sort(i) = RIGHTPAN THEN top(i) = panY - tilt! * 56
  NEXT
END SUB

' Jars and bags that Pip runs into slide off the shelf. Spilled jam is what the cat likes best.
SUB MoveThings
  FOR i = 1 TO things
    IF tKind(i) <> TRAP THEN
      SELECT CASE tDoing(i)
        CASE STANDING
          touches = (ABS(x! - tx!(i)) < 13 AND y! > ty!(i) - 20 AND y! < ty!(i) + 4)
          IF touches AND ABS(vx!) > 2.5 AND inBox = 0 AND onString = 0 THEN
            tDoing(i) = FALLING: tvx!(i) = SGN(vx!) * 3: tvy!(i) = 0
            SOUND 260, 1
          END IF
        CASE FALLING
          tx!(i) = tx!(i) + tvx!(i)
          IF tx!(i) < 12 THEN tx!(i) = 12
          IF tx!(i) > 627 THEN tx!(i) = 627
          oldY! = ty!(i)
          tvy!(i) = tvy!(i) + GRAVITY!: ty!(i) = ty!(i) + tvy!(i)
          p = FloorUnder(tx!(i), oldY!, ty!(i))
          IF p > 0 AND p = tOn(i) THEN
            ty!(i) = top(p): tvy!(i) = 0          ' It still slides on its own shelf.
          ELSEIF p > 0 THEN
            ty!(i) = top(p): tOn(i) = p: tDoing(i) = DONE: tvx!(i) = 0
            Landed i
          ELSEIF tvy!(i) > 2 THEN
            tvx!(i) = SGN(tvx!(i)) * 1.5
          END IF
        CASE DONE
          ty!(i) = top(tOn(i))
          IF tKind(i) = BAG AND sort(tOn(i)) <> RIGHTPAN THEN
            tvx!(i) = tvx!(i) + 1                 ' Next to the pan: after a while there is a new one.
            IF tvx!(i) > 80 THEN tx!(i) = tHomeX(i): ty!(i) = tHomeY(i): tDoing(i) = STANDING: tOn(i) = Below(tx!(i), ty!(i))
          END IF
      END SELECT
    END IF
  NEXT
END SUB

' A jar or a bag has come down on another shelf.
SUB Landed (i)
  IF tKind(i) = JAR THEN
    SOUND 1800, 1: SOUND 900, 1: SOUND 1400, 1
    IF catDoes <> LEAPING AND catDoes <> POUNCING THEN
      Say "Crash! The cat loves jam.", 60
      alarm! = 0: CatLeaps tx!(i), ty!(i), LEAPING, LICKING
    END IF
  ELSE
    SOUND 60, 3
    MakeNoise 60, tx!(i), ty!(i)
    IF sort(tOn(i)) = RIGHTPAN THEN Say "Up goes the left pan!", 60 ELSE Say "The bag has to land on the pan.", 60
  END IF
END SUB

SUB NewThing (what, px, py)
  things = things + 1
  tKind(things) = what: tx!(things) = px: ty!(things) = py: tHomeX(things) = px: tHomeY(things) = py
  tDoing(things) = STANDING: tvx!(things) = 0: tvy!(things) = 0
END SUB

' From the bread shelf to the dark corner. True when the player wants to play again.
FUNCTION PlayGame
  level = 1: life = LIVES: taken = 0
  DO
    again = 0: finished = 0: lost = 0
    DO
      LoadLevel again
      DrawLevel
      DrawStatus
      Say "", 0
      Lights -1                     ' Now, as the old picture is there until here
      DO
        t# = TIMER
        tick& = tick& + 1
        ReadKeys
        IF pressed$ = CHR$(27) THEN Lights -1: PlayGame = 0: EXIT FUNCTION
        IF hasPans THEN MovePans
        MoveThings
        MovePip
        MoveCat
        why$ = Danger$
        HideAll
        TakeCrumbs
        IF dark THEN BurnLamp
        ShowAll
        IF sayTime > 0 THEN sayTime = sayTime - 1: IF sayTime = 0 THEN Say "", 0
        IF tick& MOD 3 = 0 THEN DrawNoise
        PCOPY 1, 0
        finished = (onPlace > 0 AND ABS(x! - holeX) < 10 AND ABS(y! - holeY) < 3)
        WaitUntil t# + FRAME
      LOOP UNTIL why$ <> "" OR finished
      IF why$ <> "" THEN lost = Caught(why$): again = -1: finished = 0
    LOOP UNTIL lost OR finished
    IF finished THEN
      PLAY "MB T200 L16 O3 C E G > C E G > L8 C"
      IF level < SCREENS THEN
        Report "Done: " + level$, "Crumbs:" + STR$(taken) + " of" + STR$(level * CRUMBS), "Enter goes on", 10
        IF NOT GoesOn THEN PlayGame = 0: EXIT FUNCTION
      END IF
      level = level + 1
    END IF
  LOOP UNTIL lost OR level > SCREENS

  Lights -1
  IF lost THEN
    PLAY "MB T140 L8 O3 E D C < A"
    Report "Pip goes to bed hungry", "Crumbs:" + STR$(taken) + " of" + STR$(SCREENS * CRUMBS), "Enter tries again, Esc goes back", 12
  ELSE
    t$ = "Home, with" + STR$(taken) + " of" + STR$(SCREENS * CRUMBS) + " crumbs"
    IF taken = SCREENS * CRUMBS THEN t$ = "Home, with every single crumb!"
    Report "PIP WINS!", t$, "Enter plays again, Esc goes back", 14
  END IF
  PlayGame = GoesOn
END FUNCTION

' Why Pip loses a life now, or nothing
FUNCTION Danger$
  Danger$ = ""
  IF inBox THEN EXIT FUNCTION
  IF catDoes <> ASLEEP AND catDoes <> LICKING AND catDoes <> PUZZLED THEN
    IF ABS(x! - catX!) < 26 AND y! > catY! - 32 AND y! < catY! + 20 THEN Danger$ = "The cat got you!"
  END IF
  IF onPlace = 0 THEN EXIT FUNCTION
  FOR i = 1 TO things
    IF tKind(i) = TRAP AND tDoing(i) = STANDING AND ABS(x! - tx!(i)) < 12 AND ABS(y! - ty!(i)) < 5 THEN
      tDoing(i) = DONE: Danger$ = "Snap! Jump over the traps."
    END IF
  NEXT
END FUNCTION

' Up and down on one shelf, and then back home or, for a wanderer, to another shelf
SUB Prowl
  catTime = catTime - 1
  IF catLeft THEN catX! = catX! - 2 ELSE catX! = catX! + 2
  IF catX! < x1(catOn) + 24 THEN catX! = x1(catOn) + 24: catLeft = 0
  IF catX! > x2(catOn) - 24 THEN catX! = x2(catOn) - 24: catLeft = -1
  IF catTime > 0 THEN EXIT SUB
  IF catHome = PROWLING THEN
    DO: i = INT(RND * places) + 1: LOOP UNTIL (sort(i) = SHELF OR sort(i) = GROUND) AND x2(i) - x1(i) > 100
    catTime = 110 + RND * 60
    CatLeaps x1(i) + 30 + RND * (x2(i) - x1(i) - 60), top(i) * 1!, LEAPING, PROWLING
  ELSE
    CatLeaps homeX!, homeY!, LEAPING, catHome
  END IF
END SUB

SUB ReadKeys
  pressed$ = ""
  DO
    k$ = INKEY$
    IF k$ <> "" THEN pressed$ = k$
    IF k$ = " " OR k$ = CHR$(13) THEN jumpNow = -1
    IF LEN(k$) = 2 THEN
      SELECT CASE ASC(RIGHT$(k$, 1))              ' A tap works for some pictures
        CASE 75: tapX = -8
        CASE 77: tapX = 8
        CASE 72: tapY = -10
        CASE 80
          IF NOT downBefore THEN downNow = -1     ' A key that is held down counts only once.
          tapY = 10
      END SELECT
    END IF
  LOOP UNTIL k$ = "" OR k$ = CHR$(27)
  touched = PEN(0)
  IF touched OR (PEN(3) AND goalX > 0) THEN
    goalX = PEN(4): goalY = PEN(5)
    IF goalX < 14 THEN goalX = 14
    IF goalX > 625 THEN goalX = 625
  END IF
  downBefore = held(80)
END SUB

' Makes the pictures out of the DATA lines. Every dot gets 2 by 2 pixels. The mask cuts a hole, and the art fills it.
SUB ReadPictures
  DIM row$(16)
  RESTORE Pictures
  READ n, w, h
  DO WHILE n >= 0
    FOR j = 0 TO h - 1: READ row$(j): NEXT
    FOR mirror = 0 TO 1
      p = n + mirror
      wide(p) = w * 2: high(p) = h * 2
      FOR layer = 0 TO 1
        LINE (0, 0)-(60, 40), 15 * (1 - layer), BF
        FOR j = 0 TO h - 1: FOR i = 0 TO w - 1
          d$ = MID$(row$(j), i + 1, 1)
          IF d$ <> "." THEN
            IF mirror THEN px = w - 1 - i ELSE px = i
            LINE (px * 2, j * 2)-STEP(1, 1), VAL("&H" + d$) * layer, BF
          END IF
        NEXT i, j
        IF layer = 0 THEN
          GET (0, 0)-(w * 2 - 1, h * 2 - 1), mask(0, p)
        ELSE
          GET (0, 0)-(w * 2 - 1, h * 2 - 1), art(0, p)
        END IF
      NEXT
    NEXT
    READ n, w, h
  LOOP
END SUB

SUB Report (line1$, line2$, line3$, c)
  LINE (150, 122)-(490, 228), 0, BF
  LINE (150, 122)-(490, 228), c, B
  LINE (153, 124)-(487, 226), c, B
  Center 11, line1$, c
  Center 13, line2$, 15
  Center 15, line3$, 7
  PCOPY 1, 0
END SUB

' The line at the bottom: a message for some pictures, or the hint of the screen
SUB Say (text$, pictures)
  LINE (0, 335)-(639, 349), 0, BF
  IF text$ = "" THEN Center 25, hint$, 7 ELSE Center 25, text$, 14
  sayTime = pictures
END SUB

FUNCTION SeesPip
  SeesPip = 0
  IF inBox THEN EXIT FUNCTION
  far! = x! - catX!
  IF ABS(y! - catY!) > 40 OR ABS(far!) > 270 THEN EXIT FUNCTION
  SeesPip = ((far! < 0) = (catLeft <> 0)) OR ABS(far!) < 40
END FUNCTION

' Shows a picture with the middle of its feet at a point, and never over the edge of the screen: PUT would give an error.
SUB Show (n, px!, py!)
  ix = INT(px!) - wide(n) \ 2: iy = INT(py!) - high(n)
  IF ix < 0 THEN ix = 0
  IF ix > 640 - wide(n) THEN ix = 640 - wide(n)
  IF iy < 15 THEN iy = 15
  IF iy > 333 - high(n) THEN iy = 333 - high(n)
  Grab ix, iy, wide(n), high(n)
  Stamp n, ix, iy
END SUB

SUB ShowAll
  FOR i = 1 TO places
    IF sort(i) = LEFTPAN OR sort(i) = RIGHTPAN THEN
      Grab x1(i), top(i), 80, 8
      LINE (x1(i), top(i))-(x2(i), top(i) + 2), 15, BF
      LINE (x1(i) + 6, top(i) + 3)-(x2(i) - 6, top(i) + 7), 7, BF
    END IF
  NEXT
  FOR i = 1 TO things
    SELECT CASE tKind(i)
      CASE JAR: n = PJAR: IF tDoing(i) = DONE THEN n = PJAM
      CASE BAG: n = PBAG
      CASE TRAP: n = PTRAP: IF tDoing(i) = DONE THEN n = PSNAP
    END SELECT
    Show n, tx!(i), ty!(i)
  NEXT
  ShowCat
  IF inBox THEN
    Grab INT(x!) - 8, INT(y!) - 12, 16, 6         ' Two eyes in the hole of the box
    IF tick& MOD 60 > 3 THEN LINE (x! - 6, y! - 11)-STEP(3, 3), 15, BF: LINE (x! + 2, y! - 11)-STEP(3, 3), 15, BF
  ELSE
    n = PRUN + 2 * ((steps \ 3) AND 1)
    IF low THEN n = PSNEAK + 2 * ((steps \ 4) AND 1)
    IF onPlace = 0 THEN n = PRUN
    IF faceLeft THEN n = n + 1
    IF onString THEN n = PCLIMB + ((steps \ 3) AND 1)
    Show n, x!, y!
  END IF
END SUB

SUB ShowCat
  SELECT CASE catDoes
    CASE ASLEEP: n = PSLEEP
    CASE GUARDING, LISTENING, PUZZLED: n = PSIT
    CASE PROWLING: n = PWALK + 2 * ((catTime \ 5) AND 1)
    CASE CROUCHING, LICKING: n = PCROUCH
    CASE ELSE: n = PLEAP
  END SELECT
  IF catLeft THEN n = n + 1
  Show n, catX!, catY!
  IF catDoes = ASLEEP THEN
    puff = (tick& \ 3) MOD 24
    Show PZED, catX! + 16 + puff \ 3, catY! - 22 - puff
  ELSEIF catDoes = LISTENING OR catDoes = CROUCHING THEN
    Show PALERT, catX!, catY! - 34
  END IF
END SUB

SUB Stamp (n, px, py)
  PUT (px, py), mask(0, n), AND
  PUT (px, py), art(0, n), OR
END SUB

SUB TakeCrumbs
  FOR i = 1 TO CRUMBS
    IF crumbHere(i) AND ABS(x! - crumbX(i)) < 16 AND ABS(y! - crumbY(i)) < 22 AND inBox = 0 THEN
      crumbHere(i) = 0: taken = taken + 1
      PUT (crumbX(i) - 7, crumbY(i) - 10), crumbBack(0, i), PSET
      PLAY "MB T255 L64 O4 C E G"
      DrawStatus
    END IF
  NEXT
END SUB

' The first screen: Pip tiptoes past the cat, again and again. False for Esc.
FUNCTION Title
  level = 1: places = 1: strings = 0: things = 1: holeX = 0: hasPans = 0: wall1 = 24
  sort(1) = SHELF: x1(1) = 0: x2(1) = 639: top(1) = 300
  tKind(1) = JAR: tDoing(1) = STANDING: tx!(1) = 560: ty!(1) = 300
  FOR i = 1 TO CRUMBS: crumbHere(i) = 0: NEXT
  Lights -1
  DrawLevel
  LINE (130, 34)-(510, 236), 0, BF
  LINE (130, 34)-(510, 236), 14, B
  LINE (133, 36)-(507, 234), 14, B
  BigText "PANTRY", 46, 6, 14, 6
  Center 11, "Pip wants the crumbs, the cat wants Pip.", 15
  Center 12, "Noise wakes the cat, so tiptoe!", 15
  Center 14, CHR$(27) + CHR$(26) + " run    " + CHR$(25) + " tiptoe, hide    " + CHR$(24) + " climb", 7
  Center 15, "Space jumps", 7
  Center 16, "Enter starts, Esc stops", 14
  catX! = 330: catY! = 300: catOn = 1: catDoes = ASLEEP: catLeft = 0
  x! = 20: y! = 300: onPlace = 1: onString = 0: inBox = 0: low = -1: faceLeft = 0
  DO
    t# = TIMER
    tick& = tick& + 1
    x! = x! + 1.5: steps = steps + 1
    IF x! > 622 THEN x! = 18: steps = 0
    HideAll
    ShowAll
    PCOPY 1, 0
    WaitUntil t# + FRAME
    k$ = KeyOrTap$
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
  Title = (k$ <> CHR$(27))
END FUNCTION

' Waits, and watches the keyboard's port at the same time: it gives a key's number when the key goes down, and 128 more
' when it comes up. That is how a held arrow works without a break.
SUB WaitUntil (t#)
  DO
    scan = INP(&H60)
    IF scan < 128 THEN held(scan) = -1 ELSE held(scan - 128) = 0
  LOOP WHILE TIMER < t#
END SUB
