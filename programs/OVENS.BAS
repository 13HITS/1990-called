' Title: Nine Ovens
' Kind: Arcade
' About: Take the bread out when it is golden, not a moment sooner or later.
' Keys: 1 to 9 open an oven. Or move the glove with the arrows and open with Space. Esc goes back.
' Touch: Tap an oven to open it, when the bread is golden and shines.
DEFINT A-Z

' Things to try: change these numbers, and those in the DATA lines below.
CONST MORNING = 40        ' Seconds until the shop opens
CONST SOOTS = 4           ' Black loaves that fill the chimney. 8 is a big chimney
CONST DARKTIME = 34       ' Pictures from golden to black. More is easier
CONST SMOKETIME = 46      ' ... and from black to a chimney full of soot
CONST PATIENCE = 330      ' Pictures that a customer waits
CONST DAYS = 5
CONST FRAME = .035        ' Seconds for each picture

' What is in an oven, in this order
CONST NOTHING = 0, DOUGH = 1, PALE = 2, GOLDEN = 3, DARK = 4, BLACK = 5, OPENED = 6
CONST KINDS = 3           ' Rolls, a loaf, a cake

' Pictures: 0 to 17 are the breads, six colours for each kind
CONST GLOVE = 18, BAKER = 19, SADBAKER = 20, CUSTOMER = 21, CUSTOMERS = 4

TYPE OvenType
  x AS INTEGER
  y AS INTEGER
  kind AS INTEGER
  has AS INTEGER
  count AS INTEGER        ' Pictures until it goes on to the next state
  goldAt AS INTEGER       ' Pictures from pale to golden
  took AS INTEGER         ' What was taken out, while the door is open
  gain AS INTEGER
  dirty AS INTEGER        ' It has to be drawn again
END TYPE

DIM SHARED oven(1 TO 9) AS OvenType
DIM SHARED bread$(KINDS), price(KINDS), bakeTime(KINDS)
DIM SHARED day$(DAYS), lit(DAYS), need(DAYS), goldTime(DAYS), rolls(DAYS), loaves(DAYS), quick(DAYS)
DIM SHARED art(500, 26), mask(500, 26), wide(26), high(26)
DIM SHARED chosen, day, coins, total, soot, row, best, seconds!, tick&, mood, moodTime
DIM SHARED guest, wish, waits, note$, noteTime

RESTORE Breads
FOR i = 1 TO KINDS: READ bread$(i), price(i), bakeTime(i): NEXT
FOR i = 1 TO DAYS: READ day$(i), lit(i), need(i), goldTime(i), rolls(i), loaves(i), quick(i): NEXT
Breads:
' Each kind: its name, the coins for a golden one, and the pictures that it needs in the oven
DATA "rolls", 2, 125, "a loaf", 4, 180, "a cake", 7, 250
' Each day: how many ovens burn, the coins that you need, how long bread stays golden, how many of 100 are rolls and
' loaves (the others are cakes), and how long the ovens need: 100 is normal, 70 is hot
DATA "Monday", 5, 40, 62, 50, 45, 100
DATA "Tuesday", 6, 60, 54, 45, 40, 96
DATA "Wednesday", 7, 80, 47, 40, 40, 92
DATA "Thursday", 8, 95, 41, 35, 40, 88
DATA "Friday", 9, 115, 35, 35, 35, 84

FOR i = 1 TO 9
  oven(i).x = 14 + 148 * ((i - 1) MOD 3)
  oven(i).y = 10 + 112 * ((i - 1) \ 3)
NEXT

RANDOMIZE TIMER
SCREEN 9, , 1, 0          ' Draw on page 1, and copy it to page 0 when the picture is ready
PEN ON
PALETTE 1, 4: PALETTE 2, 32: PALETTE 3, 52: PALETTE 4, 38: PALETTE 5, 48: PALETTE 6, 20: PALETTE 7, 7
PALETTE 8, 56: PALETTE 9, 25: PALETTE 10, 18: PALETTE 11, 59: PALETTE 12, 36: PALETTE 13, 46: PALETTE 14, 62
ReadPictures

DO WHILE Title
  DO: LOOP WHILE PlayGame
LOOP
SCREEN 0: WIDTH 80, 25: CLS
PRINT "The ovens cool down, and it still smells of bread. Bye."
END

' The pictures: the width, the height, and the rows. A digit or letter is a colour from 0 to F, and a dot is a hole.
' In the breads, C is the crust and S its darker part. First as dough, then baked.
Doughs:
DATA 22, 10
DATA "......................", "......................", "......................", "......................", "......................"
DATA "......................", "..CCC....CCC....CCC...", ".CCCCC..CCCCC..CCCCC..", ".CCCCC..CCCCC..CCCCC..", ".SSSSS..SSSSS..SSSSS.."
DATA "......................", "......................", "......................", "......................", "......................"
DATA "......................", "....CCCCCCCCCCCCCC....", "..CCCCCCCCCCCCCCCCCC..", ".CCCCCCCCCCCCCCCCCCCC.", ".SSSSSSSSSSSSSSSSSSSS."
DATA "......................", "......................", "......................", "......................", "......................"
DATA ".....CCCCCCCCCCCC.....", "....77777777777777....", "....77F77777777F77....", ".....777777777777.....", ".....777777777777....."
Baked:
DATA 22, 10
DATA "......................", "......................", "......................", "..CCC....CCC....CCC...", ".CCSCC..CCSCC..CCSCC.."
DATA "CCSSSCCCCSSSCCCCSSSCC.", "CCCSCCCCCCSCCCCCCSCCC.", "CCCCCCCCCCCCCCCCCCCCC.", "CCCCCCCCCCCCCCCCCCCCC.", ".SSSSS..SSSSS..SSSSS.."
DATA "......................", "....CCCCCCCCCCCCCC....", "..CCCCSCCCCSCCCCSCCC..", ".CCCCSSCCCSSCCCSSCCCC.", "CCCCSSCCCSSCCCSSCCCCCC"
DATA "CCCCSCCCCSCCCCSCCCCCCC", "CCCCCCCCCCCCCCCCCCCCCC", "CCCCCCCCCCCCCCCCCCCCCC", "SCCCCCCCCCCCCCCCCCCCCS", ".SSSSSSSSSSSSSSSSSSSS."
DATA "..........1...........", ".......CCC1CCCC.......", ".....CCCSCCCCSCCC.....", "....CCSCCCCSCCCSCC....", "....CCCCCCCCCCCCCC...."
DATA "....CCSCCCCCCSCCCC....", "....77777777777777....", "....77F77777777F77....", ".....777777777777.....", ".....777777777777....."
GloveArt:
DATA 12, 12
DATA "....999.....", "...99999....", "...999999.9.", "...99999999.", "...99999999.", "...9999999..", "...999999...", "...FFFFFF...", "...999999..."
DATA "...999999...", "............", "............"
BakerArt:
DATA 18, 22
DATA "....FFFFFFFFFF....", "...FFFFFFFFFFFF...", "..FFFFFFFFFFFFFF..", "..FFFFFFFFFFFFFF..", "...FF7FFFFFF7FF...", "...FF7FFFFFF7FF..."
DATA "....777777777.....", "....DDDDDDDDDD....", "...6DDDDDDDDDD6...", "...6DD8DDDD8DD6...", "...6DDDDDDDDDD6...", "....DDD6666DDD...."
DATA "....DD666666DD....", "....DDDCCCCDDD....", ".....DDDDDDDD.....", ".......DDDD.......", "..FFFFF1111FFFFF..", ".FFFFFFF11FFFFFFF."
DATA ".FFFFFFFFFFFFFFFF.", ".FFDFFFFFFFFFFDFF.", ".FFDFFFFFFFFFFDFF.", ".FFDFFFFFFFFFFDFF."
SadArt:
DATA 18, 22
DATA "..................", "....FFFFFFFFFF....", "..FFFFFFFFFFFFFF..", ".FFFFFFFFFFFFFFFF.", "..FFF7FFFFFF7FFF..", "...FF7FFFFFF7FF..."
DATA "....777777777.....", "....DDDDDDDDDD....", "...6DD8DDDD8DD6...", "...6D8DDDDDD8D6...", "...6DD8DDDD8DD6...", "....DDD6666DDD...."
DATA "....DD666666DD....", "....DDD8888DDD....", ".....DDDDDDDD.....", ".......DDDD.......", "..FFFFF1111FFFFF..", ".FFFFFFF11FFFFFFF."
DATA ".FFFFFFFFFFFFFFFF.", ".FFDFFFFFFFFFFDFF.", ".FFDFFFFFFFFFFDFF.", ".FFDFFFFFFFFFFDFF."
GuestArt:
DATA 16, 18
DATA "......7777......", ".....777777.....", "....77777777....", "...7777777777...", "..777DDDDDD777..", "..77DDDDDDDD77..", "..799999DD999997"
DATA "...9D8D9DD9D8D9.", "...99999DD99999.", "...DDDDDDDDDD...", "....DDCCCCDD....", ".....DDDDDD.....", ".......DD.......", "....AAAAAAAA...."
DATA "..AAAAAFFAAAAA..", ".AAAAAAAAAAAAAA.", ".AAAAAAAAAAAAAA.", ".AAAAAAAAAAAAAA."
DATA 16, 18
DATA "................", ".....CCCCCC.....", "...CCCCCCCCCC...", "...CCCCCCCCCCCC.", "...66DDDDDDDD...", "...6DDDDDDDDD...", "...DD8DDDD8DD..."
DATA "...DD8DDDD8DD...", "...DDDDDDDDDD...", "...D1DD66DD1D...", "...DDCDDDDCDD...", "....DDCCCCDD....", ".....DDDDDD.....", ".......DD......."
DATA "....EEEEEEEE....", "...EE99EE99EE...", "...EE99EE99EE...", "...EE99EE99EE..."
DATA 16, 18
DATA ".....888888.....", ".....888888.....", ".....888888.....", ".....CCCCCC.....", "..888888888888..", "...DDDDDDDDDD...", "...D88DDDD88D..."
DATA "...DD8DDDD8DD...", "...DDDDDDDDDD...", "...DDDDDDDDDD...", "...D88888888D...", "...88DDDDDD88...", "....DDDCCDDD....", ".....DDDDDD....."
DATA "...9999FF9999...", "..99999FF99999..", ".999999CC999999.", ".99999FFFF99999."
DATA 16, 18
DATA ".....666666.....", "...6666666666...", "..666666666666..", "..66DDDDDDDD66..", "..66DDDDDDDD66..", "..6DD8DDDD8DD6..", "..6DD8DDDD8DD6.."
DATA "..6DDDDDDDDDD6..", "..66DDDDDDDD66..", "..66DCDDDDCD66..", "..666DCCCCD666..", "..66.DDDDDD.66..", ".66....DD....66.", ".....CCCCCC....."
DATA "...CCCFFFFCCC...", "...CCFFFFFFCC...", "...CCFFFFFFCC...", "...CCFFFFFFCC..."

' Writes text in big letters: prints it small first, reads the dots there and draws each as a block.
SUB BigText (text$, middle, y0, size, c, shade)
  w = LEN(text$) * 8
  DIM dot(w, 13)
  COLOR 15: LOCATE 11, 21: PRINT text$;
  FOR j = 0 TO 13: FOR i = 0 TO w - 1: dot(i, j) = POINT(160 + i, 140 + j): NEXT i, j
  LINE (160, 140)-STEP(w, 13), 0, BF
  FOR layer = 1 TO 0 STEP -1
    x0 = middle - LEN(text$) * 4 * size + layer * 3
    ink = c: IF layer = 1 THEN ink = shade
    FOR j = 0 TO 13: FOR i = 0 TO w - 1
      IF dot(i, j) > 0 THEN LINE (x0 + i * size, y0 + j * size + layer * 3)-STEP(size - 1, size - 1), ink, BF
    NEXT i, j
  NEXT
END SUB

' Bread bakes on by itself: dough, pale, golden, dark, black. Empty ovens get new dough.
SUB BakeOn
  FOR i = 1 TO 9
    IF Burns(i) THEN oven(i).count = oven(i).count - 1 ELSE oven(i).count = 1
    IF oven(i).count <= 0 THEN
      oven(i).dirty = -1
      SELECT CASE oven(i).has
        CASE NOTHING: NewDough i
        CASE DOUGH: oven(i).has = PALE: oven(i).count = oven(i).goldAt
        CASE PALE: oven(i).has = GOLDEN: oven(i).count = goldTime(day)
        CASE GOLDEN: oven(i).has = DARK: oven(i).count = DARKTIME
        CASE DARK: oven(i).has = BLACK: oven(i).count = SMOKETIME
        CASE BLACK
          soot = soot + 1: row = 0
          Feel SADBAKER
          Tell "Number" + STR$(i) + " is full of smoke!"
          SOUND 80, 4
          oven(i).has = NOTHING: oven(i).count = 40
          DrawSoot
        CASE OPENED: oven(i).has = NOTHING: oven(i).count = 20 + RND * 60
      END SELECT
    END IF
  NEXT
END SUB

' On Monday only some of the ovens are lit. The digits tell in which order more of them follow.
FUNCTION Burns (i)
  Burns = (INSTR("524681379", LTRIM$(STR$(i))) <= lit(day))
END FUNCTION

SUB Center (line0, text$, middle, c)
  COLOR c
  LOCATE line0, middle - LEN(text$) \ 2: PRINT text$;
END SUB

' The wall with nine ovens, and the shop at the right
SUB DrawKitchen
  LINE (0, 0)-(455, 349), 2, BF
  FOR y = 0 TO 349 STEP 10
    FOR x = -14 * ((y \ 10) AND 1) TO 455 STEP 28
      edge = x + 26: IF edge > 455 THEN edge = 455
      LINE (x, y)-(edge, y + 8), 1, BF
    NEXT
  NEXT
  LINE (0, 336)-(455, 349), 0, BF
  FOR i = 1 TO 9: oven(i).dirty = -1: NEXT
  LINE (456, 0)-(639, 349), 0, BF
  LINE (456, 0)-(639, 349), 6, B: LINE (457, 0)-(638, 349), 6, B
  LINE (462, 252)-(633, 258), 6, BF: LINE (462, 259)-(633, 344), 5, BF     ' The counter
  FOR x = 470 TO 630 STEP 20: LINE (x, 259)-(x, 344), 0: NEXT
  DrawSoot
END SUB

SUB DrawOven (i)
  x = oven(i).x: y = oven(i).y
  oven(i).dirty = 0
  LINE (x, y)-STEP(131, 93), 0, BF
  c = 8: IF i = chosen THEN c = 14
  LINE (x + 1, y + 1)-STEP(129, 91), c, B
  LINE (x + 2, y + 2)-STEP(127, 89), c, B
  ' The window, or the open door
  has = oven(i).has
  glow = 2: IF has = OPENED THEN glow = 3
  LINE (x + 26, y + 12)-STEP(79, 45), 8, BF
  LINE (x + 29, y + 15)-STEP(73, 39), glow, BF
  IF NOT Burns(i) THEN
    LINE (x + 29, y + 15)-STEP(73, 39), 0, BF
    LINE (x + 29, y + 47)-STEP(73, 1), 8, BF
    LINE (x + 36, y + 63)-STEP(59, 4), 8, BF
    IF i = chosen THEN Stamp GLOVE, x + 98, y + 60
    EXIT SUB
  END IF
  FOR j = 0 TO 8                                  ' Embers
    k = 2 + RND * 5
    LINE (x + 31 + j * 8, y + 54 - k)-STEP(4, k), 3, BF
  NEXT
  LINE (x + 29, y + 47)-STEP(73, 1), 7, BF
  see = has: IF has = OPENED THEN see = oven(i).took
  IF see > NOTHING THEN Stamp (oven(i).kind - 1) * 6 + see, x + 44, y + 27
  IF has = GOLDEN THEN                            ' It shines.
    k = (tick& \ 4 + i) MOD 3
    LINE (x + 40 + k * 22, y + 21 + k * 3)-STEP(0, 6), 14: LINE (x + 37 + k * 22, y + 24 + k * 3)-STEP(6, 0), 14
  END IF
  IF has = BLACK THEN
    FOR j = 0 TO 5
      LINE (x + 32 + RND * 58, y + 4 + RND * 30)-STEP(7 + RND * 6, 5 + RND * 4), 8 - (j AND 1), BF
    NEXT
  END IF
  ' Handle and number, or what it gave
  LINE (x + 36, y + 63)-STEP(59, 4), 7, BF: LINE (x + 36, y + 63)-STEP(59, 1), 15, BF
  IF has = OPENED THEN
    k = oven(i).gain
    IF k > 0 THEN COLOR 14: t$ = "+" + LTRIM$(STR$(k)) ELSE COLOR 7: t$ = "no"
    LOCATE (y + 74) \ 14 + 1, (x + 66) \ 8 + 1 - LEN(t$) \ 2: PRINT t$;
  ELSE
    COLOR 15: LOCATE (y + 74) \ 14 + 1, (x + 66) \ 8 + 1: PRINT LTRIM$(STR$(i));
  END IF
  IF i = chosen THEN Stamp GLOVE, x + 98, y + 60
END SUB

SUB DrawShop
  Center 2, day$(day), 69, 14
  COLOR 15
  LOCATE 4, 60: PRINT "Time";
  LINE (510, 44)-(626, 53), 7, B
  LINE (511, 45)-(625, 52), 0, BF
  c = 10: IF seconds! < 8 THEN c = 12
  IF seconds! > 0 THEN LINE (511, 45)-(511 + seconds! * 114 / MORNING, 52), c, BF
  COLOR 15
  LOCATE 6, 60: PRINT "Coins"; coins; "of"; need(day); " ";
  LOCATE 7, 60: PRINT "In a row"; row; " ";
  LOCATE 9, 60: PRINT "Soot";

  ' The customer and the wish
  LINE (462, 128)-(633, 251), 0, BF
  IF guest > 0 THEN
    Stamp CUSTOMER + guest - 1, 474, 216
    LINE (516, 134)-(626, 200), 15, BF
    LINE (516, 200)-(508, 212), 15: LINE -(530, 200), 15: PAINT (514, 203), 15, 15
    Stamp (wish - 1) * 6 + GOLDEN, 548, 144
    LINE (524, 188)-(618, 195), 8, B
    c = 10: IF waits < 90 THEN c = 12
    LINE (525, 189)-(525 + 92& * waits \ PATIENCE, 194), c, BF
    Center 16, "pays double", 74, 14
  END IF
  who = BAKER: IF moodTime > 0 THEN moodTime = moodTime - 1: who = mood
  LINE (529, 268)-(566, 312), 5, BF
  Stamp who, 530, 268
  LINE (476, 313)-(620, 318), 6, BF
END SUB

SUB DrawSoot
  FOR i = 1 TO SOOTS
    x = 500 + i * 18
    LINE (x, 113)-STEP(13, 11), 8, B
    LINE (x + 1, 114)-STEP(11, 9), 0, BF
    IF i <= soot THEN Smudge x + 7, 118
  NEXT
END SUB

SUB Feel (face)
  mood = face: moodTime = 30
END SUB

' Waits for Enter or Space (true) or Esc (false). Keys that are still pressed from the game don't count at first.
FUNCTION GoesOn
  GoesOn = 0
  t# = TIMER
  DO
    IF KeyOrTap$ = CHR$(27) THEN EXIT FUNCTION
  LOOP WHILE TIMER < t# + .7
  DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
  GoesOn = (k$ <> CHR$(27))
END FUNCTION

' A key, or Enter for a tap anywhere. A tap or a click arrives as the touch of a light pen.
FUNCTION KeyOrTap$
  KeyOrTap$ = INKEY$
  IF PEN(0) THEN KeyOrTap$ = CHR$(13)
END FUNCTION

' Customers come one after the other. They wait for one thing, and not for long.
SUB MoveGuest
  waits = waits - 1
  IF waits > 0 THEN EXIT SUB
  IF guest > 0 THEN
    guest = 0: waits = 50
  ELSE
    guest = 1 + INT(RND * CUSTOMERS): wish = Pick: waits = PATIENCE
    SOUND 1100, .5: SOUND 1400, .5                ' The bell of the door
  END IF
END SUB

SUB MoveTo (i)
  oven(chosen).dirty = -1
  chosen = i
  oven(chosen).dirty = -1
END SUB

SUB NewDough (i)
  oven(i).kind = Pick
  oven(i).has = DOUGH
  bake = bakeTime(oven(i).kind) * (.85 + RND * .3) * quick(day) / 100
  oven(i).count = bake * .6
  oven(i).goldAt = bake * .4
END SUB

' The door goes open. Golden bread brings the full price, pale and dark bread half of it.
SUB OpenOven (i)
  MoveTo i
  has = oven(i).has: kind = oven(i).kind
  IF NOT Burns(i) THEN Tell "This oven is cold today": EXIT SUB
  IF has = NOTHING OR has = OPENED THEN SOUND 90, .5: EXIT SUB
  got = 0
  SELECT CASE has
    CASE DOUGH
      row = 0: Tell "That is still dough!": Feel SADBAKER: SOUND 110, 2
    CASE PALE, DARK
      got = price(kind) \ 2: row = 0
      IF has = PALE THEN Tell "A bit pale: half the price" ELSE Tell "A bit dark: half the price"
      SOUND 300, 1
    CASE GOLDEN
      got = price(kind): row = row + 1: IF row > best THEN best = row
      Tell "Golden!": Feel BAKER
      IF row MOD 5 = 0 THEN got = got + 5: Tell STR$(row) + " in a row: 5 coins more"
      IF guest > 0 AND wish = kind THEN
        got = got + price(kind)
        Tell "Thank you! Twice the price for " + bread$(kind)
        guest = 0: waits = 40
        PLAY "MB T255 L32 O4 C E G > C"
      ELSE
        PLAY "MB T255 L64 O4 C E G"
      END IF
    CASE BLACK
      row = 0: Tell "Black, but out before the smoke": Feel SADBAKER: SOUND 90, 2
  END SELECT
  coins = coins + got
  oven(i).took = has: oven(i).gain = got
  oven(i).has = OPENED: oven(i).count = 16
END SUB

' A kind of bread, by the chances of the day
FUNCTION Pick
  dice = RND * 100
  Pick = 3
  IF dice < rolls(day) + loaves(day) THEN Pick = 2
  IF dice < rolls(day) THEN Pick = 1
END FUNCTION

' Morning after morning, as long as there are enough coins and not too much soot. True for another game.
FUNCTION PlayGame
  total = 0: best = 0
  FOR d = 1 TO DAYS
    day = d
    StartDay
    Tell day$(day) + ":" + STR$(need(day)) + " coins before the shop opens"
    last# = TIMER
    DO
      t# = TIMER
      seconds! = seconds! - (t# - last#): last# = t#
      tick& = tick& + 1
      DO
        k$ = INKEY$
        IF k$ = CHR$(27) THEN PlayGame = 0: EXIT FUNCTION
        IF k$ >= "1" AND k$ <= "9" THEN OpenOven VAL(k$)
        IF k$ = " " OR k$ = CHR$(13) THEN OpenOven chosen
        IF LEN(k$) = 2 THEN
          SELECT CASE ASC(RIGHT$(k$, 1))
            CASE 72: IF chosen > 3 THEN MoveTo chosen - 3
            CASE 80: IF chosen < 7 THEN MoveTo chosen + 3
            CASE 75: IF chosen MOD 3 <> 1 THEN MoveTo chosen - 1
            CASE 77: IF chosen MOD 3 <> 0 THEN MoveTo chosen + 1
          END SELECT
        END IF
      LOOP UNTIL k$ = ""
      IF PEN(0) THEN                              ' A tap or a click opens the oven there.
        c = (PEN(1) - 6) \ 148: r = PEN(2) \ 112
        IF r > 2 THEN r = 2
        IF c < 3 THEN OpenOven r * 3 + c + 1
      END IF
      BakeOn
      MoveGuest
      ShowKitchen
      PCOPY 1, 0
      DO: LOOP WHILE TIMER < t# + FRAME
    LOOP UNTIL seconds! <= 0 OR soot = SOOTS
    total = total + coins
    IF soot = SOOTS OR coins < need(day) THEN EXIT FOR
    IF day < DAYS THEN
      PLAY "MB T200 L16 O3 C E G > C"
      Report "WELL BAKED", 14, "Coins:" + STR$(coins) + ". You needed" + STR$(need(day)) + ".", "Tomorrow one more oven burns.", "Enter: next day   Esc: stop"
      IF NOT GoesOn THEN PlayGame = 0: EXIT FUNCTION
    END IF
  NEXT
  t$ = "Coins of the week:" + STR$(total) + ". Best row:" + STR$(best) + "."
  IF soot = SOOTS THEN
    PLAY "MB T140 L8 O3 E D C < A"
    Report "ALL SMOKE", 12, "The chimney sweep has to come. No bread!", t$, "Enter: bake again   Esc: stop"
  ELSEIF coins < need(day) THEN
    PLAY "MB T140 L8 O3 E D C < A"
    Report "TOO FEW", 12, "Coins:" + STR$(coins) + ". You needed" + STR$(need(day)) + ".", t$, "Enter: bake again   Esc: stop"
  ELSE
    PLAY "MB T200 L16 O3 C E G > C E G L4 > C"
    Report "YOU WIN!", 14, "The line goes around the corner now.", t$, "Enter: bake again   Esc: stop"
  END IF
  PlayGame = GoesOn
END FUNCTION

' Makes the pictures. Each bread comes in five colours, from dough to black.
SUB ReadPictures
  FOR has = DOUGH TO BLACK
    IF has = DOUGH THEN RESTORE Doughs ELSE RESTORE Baked
    READ w, h
    crust = VAL(MID$("1514040608", has * 2 - 1, 2))
    shade = VAL(MID$("0713060200", has * 2 - 1, 2))
    FOR kind = 1 TO KINDS: OnePicture (kind - 1) * 6 + has, w, h, crust, shade: NEXT
  NEXT
  RESTORE GloveArt: READ w, h: OnePicture GLOVE, w, h, 12, 0
  RESTORE BakerArt: READ w, h: OnePicture BAKER, w, h, 12, 0
  RESTORE SadArt: READ w, h: OnePicture SADBAKER, w, h, 12, 0
  RESTORE GuestArt
  FOR i = 0 TO CUSTOMERS - 1: READ w, h: OnePicture CUSTOMER + i, w, h, 12, 0: NEXT
END SUB

' Reads the rows of a picture. Every dot gets 2 by 2 pixels. The mask cuts a hole, and the art fills it.
SUB OnePicture (n, w, h, crust, shade)
  DIM dots$(h)
  FOR j = 0 TO h - 1: READ dots$(j): NEXT
  wide(n) = w * 2: high(n) = h * 2
  FOR layer = 0 TO 1
    LINE (0, 0)-(60, 60), 15 * (1 - layer), BF
    FOR j = 0 TO h - 1: FOR i = 0 TO w - 1
      d$ = MID$(dots$(j), i + 1, 1)
      IF d$ <> "." THEN
        IF d$ = "C" THEN
          c = crust
        ELSEIF d$ = "S" THEN
          c = shade
        ELSE
          c = VAL("&H" + d$)
        END IF
        LINE (i * 2, j * 2)-STEP(1, 1), c * layer, BF
      END IF
    NEXT i, j
    IF layer = 0 THEN GET (0, 0)-(w * 2 - 1, h * 2 - 1), mask(0, n) ELSE GET (0, 0)-(w * 2 - 1, h * 2 - 1), art(0, n)
  NEXT
END SUB

SUB Report (head$, c, line1$, line2$, line3$)
  LINE (36, 104)-(420, 254), 0, BF
  LINE (36, 104)-(420, 254), 6, B
  LINE (39, 106)-(417, 252), 14, B
  BigText head$, 228, 112, 4, c, 2
  Center 13, line1$, 30, 15
  Center 14, line2$, 30, 15
  Center 17, line3$, 30, 14
  PCOPY 1, 0
END SUB

' What has changed since the last picture. The ovens take turns with their embers.
SUB ShowKitchen
  FOR i = 1 TO 9
    IF oven(i).dirty OR (tick& + i) MOD 5 = 0 THEN DrawOven i
  NEXT
  IF tick& MOD 2 = 0 THEN DrawShop
  IF noteTime > 0 THEN
    noteTime = noteTime - 1
    LINE (0, 336)-(455, 349), 0, BF
    IF noteTime > 0 THEN Center 25, note$, 29, 14
  END IF
END SUB

SUB Smudge (x, y)
  LINE (x - 4, y - 3)-STEP(8, 6), 7, BF
  LINE (x - 2, y - 4)-STEP(5, 8), 7, BF
  LINE (x - 2, y - 2)-STEP(2, 1), 8, BF: LINE (x + 1, y + 1)-STEP(2, 1), 8, BF
END SUB

SUB Stamp (n, x, y)
  PUT (x, y), mask(0, n), AND
  PUT (x, y), art(0, n), OR
END SUB

SUB StartDay
  coins = 0: soot = 0: row = 0: seconds! = MORNING: chosen = 5
  guest = 0: waits = 90: moodTime = 0
  FOR i = 1 TO 9
    oven(i).has = NOTHING: oven(i).count = 5 + RND * 110
  NEXT
  DrawKitchen
END SUB

SUB Tell (text$)
  note$ = LTRIM$(text$): noteTime = 50
END SUB

' The first screen: the ovens bake by themselves. False for Esc.
FUNCTION Title
  DIM big(13000)
  day = 1
  StartDay
  LINE (76, 96)-(380, 260), 0, BF
  LINE (76, 96)-(380, 260), 6, B
  LINE (79, 98)-(377, 258), 14, B
  BigText "NINE", 228, 102, 3, 14, 2
  BigText "OVENS", 228, 142, 5, 14, 2
  Center 16, "Golden is right.", 29, 15
  Center 17, "Pale is too soon, dark is too late.", 29, 15
  Center 18, "Enter starts, Esc stops", 29, 14
  GET (76, 96)-(380, 260), big
  DO
    t# = TIMER
    tick& = tick& + 1
    BakeOn
    soot = 0
    MoveGuest
    FOR i = 1 TO 9                                ' Now and then somebody takes something out.
      IF oven(i).has = GOLDEN AND RND < .03 THEN OpenOven i: coins = 0: row = 0
    NEXT
    noteTime = 0
    ShowKitchen
    PUT (76, 96), big, PSET
    PCOPY 1, 0
    DO: LOOP WHILE TIMER < t# + FRAME
    k$ = KeyOrTap$
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
  Title = (k$ <> CHR$(27))
END FUNCTION
