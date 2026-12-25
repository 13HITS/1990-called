' Title: Hangman
' Kind: Puzzles
' About: Guess the word, letter by letter, before the drawing is done.
' Keys: Type a letter, or choose one with the arrows and Enter. Esc goes back.
' Touch: Tap a topic, and then the letters.
DEFINT A-Z
CONST PIECES = 8              ' The drawing has eight parts: see DrawPart
CONST MISTAKES = 8            ' Try 5, and the first three parts are there already
CONST SPEED = 12              ' Dots of chalk between two pauses. Try 4 or 40

DIM SHARED shape(32 TO 126, 15), bit(8)       ' Letters for BigText
DIM SHARED topic$(1 TO 20), first(1 TO 20), last(1 TO 20), topics
DIM SHARED word$(1 TO 500), used(1 TO 500)    ' All words, and which have been asked
DIM SHARED tried(1 TO 26)                     ' 1 if the letter is right, -1 if it's wrong
DIM SHARED topic, won, lost, atLetter
DIM SHARED tapX, tapY                         ' Where the screen was touched

SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
LoadFont
SetColours
ReadWords
topic = 1
DO
  TitleScreen
  IF topic = 0 THEN EXIT DO
  DO
    PlayWord again
  LOOP WHILE again
LOOP
SCREEN 0
PRINT "Thanks for playing Hangman. You guessed"; won; "of"; won + lost; "words."
END

' First the name of a topic, then its words of at most 12 letters, and * at the end.
' Write your own words here, or a topic of your own: there is room for seven.
Words:
DATA Animals
DATA ELEPHANT, GIRAFFE, PENGUIN, CROCODILE, KANGAROO, HEDGEHOG, SQUIRREL, DOLPHIN, OCTOPUS
DATA BUTTERFLY, TORTOISE, CAMEL, LEOPARD, OSTRICH, LOBSTER, RABBIT, PARROT, GORILLA, WALRUS
DATA BADGER, FALCON, ZEBRA, OTTER, RHINOCEROS, SALMON, *
DATA Food
DATA PANCAKE, SPAGHETTI, CHOCOLATE, STRAWBERRY, SANDWICH, PINEAPPLE, CUCUMBER, OMELETTE
DATA BISCUIT, MUSHROOM, HONEY, NOODLES, PUMPKIN, YOGURT, CINNAMON, AVOCADO, BROCCOLI, RAISIN
DATA POPCORN, WALNUT, TOMATO, CUSTARD, PORRIDGE, GINGER, LEMONADE, *
DATA Countries
DATA AUSTRALIA, BRAZIL, CANADA, DENMARK, EGYPT, FINLAND, GREECE, HUNGARY, ICELAND, JAPAN
DATA KENYA, LUXEMBOURG, MEXICO, NORWAY, PORTUGAL, ROMANIA, SWEDEN, THAILAND, URUGUAY, VIETNAM
DATA MOROCCO, IRELAND, SINGAPORE, ARGENTINA, BELGIUM, *
DATA At home
DATA TELEPHONE, CUPBOARD, WARDROBE, MIRROR, KETTLE, TEASPOON, CUSHION, CARPET, LADDER, BLANKET
DATA CANDLE, TOOTHBRUSH, UMBRELLA, SCISSORS, CHIMNEY, BATHTUB, WINDOW, CURTAIN, BOOKSHELF
DATA FREEZER, TOASTER, DOORBELL, PILLOW, STAIRCASE, ARMCHAIR, *
DATA Nature
DATA RAINBOW, THUNDER, VOLCANO, WATERFALL, GLACIER, MOUNTAIN, ISLAND, DESERT, SUNFLOWER, BLOSSOM
DATA LIGHTNING, HURRICANE, MEADOW, RIVER, FOREST, EARTHQUAKE, MOONLIGHT, PEBBLE, SNOWFLAKE
DATA VALLEY, HORIZON, TWILIGHT, ICEBERG, JUNGLE, BREEZE, *
DATA Jobs
DATA CARPENTER, DENTIST, FARMER, PILOT, TEACHER, PLUMBER, ASTRONAUT, BAKER, LIBRARIAN, GARDENER
DATA MUSICIAN, SURGEON, ENGINEER, JOURNALIST, WAITER, FIREFIGHTER, PAINTER, LAWYER, CHEMIST
DATA BUTCHER, MECHANIC, TAILOR, ELECTRICIAN, ARCHITECT, SAILOR, *
DATA Computers
DATA KEYBOARD, PROGRAM, MONITOR, PRINTER, MEMORY, VARIABLE, FUNCTION, INTERNET, PASSWORD
DATA SOFTWARE, PROCESSOR, DIRECTORY, GRAPHICS, JOYSTICK, ALGORITHM, COMPILER, SCREEN, MODEM
DATA BINARY, NETWORK, DISKETTE, CURSOR, LANGUAGE, ROBOT, PIXEL, *
DATA *

' Red, green and blue, from 0 to 63, for each of the sixteen colours
ColourData:
DATA 7,20,16,  5,15,12,  10,27,22,  24,40,33,  30,18,8,  44,28,14,  18,10,4,  34,48,42
DATA 20,20,20,  30,30,30,  62,40,20,  34,52,62,  63,36,38,  46,60,40,  63,57,28,  61,62,58

SUB BigText (x, y, s$, scale, c)
  ' Draws text of any scale over whatever is there. PRINT can't do either.
  FOR i = 1 TO LEN(s$)
    char = ASC(MID$(s$, i, 1))
    charX = x + (i - 1) * 8 * scale
    FOR down = 0 TO 15
      bits = shape(char, down)
      IF bits > 0 THEN
        dots = 0
        FOR across = 0 TO 8
          IF bits AND bit(across) THEN
            dots = dots + 1
          ELSEIF dots > 0 THEN
            px = charX + (across - dots) * scale
            LINE (px, y + down * scale)-STEP(dots * scale - 1, scale - 1), c, BF
            dots = 0
          END IF
        NEXT
      END IF
    NEXT
  NEXT
END SUB

SUB Center (x, y, s$, scale, c)
  ' Text with its middle at x.
  BigText x - LEN(s$) * 4 * scale, y, s$, scale, c
END SUB

SUB Chalk (x1, y1, x2, y2, c)
  ' A line of chalk, drawn as slowly as a hand does it, with a few crumbs beside it.
  length = SQR((x2 - x1) * 1! * (x2 - x1) + (y2 - y1) * 1! * (y2 - y1))
  parts = length \ SPEED + 1
  px = x1: py = y1
  FOR i = 1 TO parts
    x = x1 + (x2 - x1) * i \ parts: y = y1 + (y2 - y1) * i \ parts
    IF i < parts THEN x = x + INT(RND * 3) - 1: y = y + INT(RND * 3) - 1
    LINE (px, py)-(x, y), c
    LINE (px + 1, py)-(x + 1, y), c
    LINE (px, py + 1)-(x, y + 1), c
    PSET (x + INT(RND * 9) - 4, y + INT(RND * 9) - 4), c
    px = x: py = y
    Pause .008
  NEXT
  SOUND 1500 + INT(RND * 1000), .1
END SUB

SUB ChalkRing (x, y, r, c)
  FOR i = 0 TO 15
    a! = i * .3927: b! = (i + 1) * .3927
    LINE (x + r * SIN(a!), y - r * COS(a!))-(x + r * SIN(b!), y - r * COS(b!)), c
    LINE (x + 1 + r * SIN(a!), y - r * COS(a!))-(x + 1 + r * SIN(b!), y - r * COS(b!)), c
    LINE (x + r * SIN(a!), y + 1 - r * COS(a!))-(x + r * SIN(b!), y + 1 - r * COS(b!)), c
    Pause .01
  NEXT
  SOUND 1500 + INT(RND * 1000), .1
END SUB

SUB DrawAlphabet
  FOR i = 1 TO 26: DrawLetter i: NEXT
END SUB

SUB DrawBoard
  ' The blackboard in its wooden frame, with chalk on the ledge.
  CLS
  LINE (0, 0)-(639, 479), 4, BF
  LINE (0, 0)-(639, 3), 5, BF: LINE (0, 0)-(3, 479), 5, BF
  LINE (14, 14)-(625, 457), 6, BF
  LINE (16, 16)-(623, 455), 0, BF
  FOR i = 1 TO 40                             ' What the sponge has left
    x = 30 + INT(RND * 500): y = 24 + INT(RND * 420)
    LINE (x, y)-STEP(INT(RND * 80), INT(RND * 9) - 4), 2, , &H1111
  NEXT
  LINE (60, 462)-(104, 468), 15, BF
  LINE (120, 463)-(150, 469), 14, BF
  LINE (164, 462)-(188, 468), 12, BF
  LINE (500, 458)-(580, 471), 9, BF: LINE (500, 458)-(580, 462), 11, BF
END SUB

SUB DrawLetter (i)
  x = 322 + ((i - 1) MOD 9) * 33: y = 262 + ((i - 1) \ 9) * 36
  LINE (x - 6, y - 1)-(x + 21, y + 33), 0, BF
  SELECT CASE tried(i)
    CASE 0: c = 15
    CASE 1: c = 14
    CASE ELSE: c = 3
  END SELECT
  BigText x, y, CHR$(64 + i), 2, c
  IF tried(i) = -1 THEN                       ' Crossed out
    LINE (x - 2, y + 24)-(x + 17, y + 5), 12
    LINE (x - 2, y + 25)-(x + 17, y + 6), 12
  END IF
  IF i = atLetter THEN                        ' The frame of the cursor
    LINE (x - 6, y - 1)-(x + 21, y + 33), 11, B
    LINE (x - 5, y)-(x + 20, y + 32), 11, B
  END IF
END SUB

SUB DrawPart (part, x, y)
  ' One part of the drawing for each mistake. x and y are the foot of the pole.
  SELECT CASE part
    CASE 1: Chalk x - 45, y, x + 195, y, 13: Chalk x - 45, y + 5, x + 190, y + 6, 13
    CASE 2: Chalk x, y, x, y - 292, 10: Chalk x + 6, y, x + 6, y - 286, 10
    CASE 3
      Chalk x - 6, y - 292, x + 140, y - 292, 10: Chalk x + 6, y - 286, x + 140, y - 286, 10
      Chalk x + 6, y - 246, x + 46, y - 286, 10
    CASE 4: Chalk x + 130, y - 286, x + 130, y - 250, 14
    CASE 5: ChalkRing x + 130, y - 228, 22, 15
    CASE 6: Chalk x + 130, y - 206, x + 130, y - 122, 15
    CASE 7: Chalk x + 130, y - 186, x + 92, y - 148, 15: Chalk x + 130, y - 186, x + 168, y - 148, 15
    CASE 8: Chalk x + 130, y - 122, x + 100, y - 58, 15: Chalk x + 130, y - 122, x + 160, y - 58, 15
  END SELECT
END SUB

SUB DrawWord (w$)
  ' The letters that are known, and a line for each of the others.
  x = 468 - LEN(w$) * 13
  LINE (300, 100)-(622, 152), 0, BF
  FOR i = 1 TO LEN(w$)
    c$ = MID$(w$, i, 1)
    LINE (x + (i - 1) * 26 + 2, 143)-STEP(20, 2), 7, BF
    IF tried(ASC(c$) - 64) = 1 THEN BigText x + (i - 1) * 26 + 4, 108, c$, 2, 14
  NEXT
END SUB

SUB LoadFont
  ' Reads the shapes of the letters from the screen, for BigText.
  FOR across = 0 TO 7: bit(across) = 2 ^ (7 - across): NEXT
  PALETTE 8, 0                    ' Nobody sees this: black on black
  COLOR 8
  FOR char = 32 TO 126
    LOCATE 1, 1: PRINT CHR$(char);
    FOR down = 0 TO 15
      FOR across = 0 TO 7
        IF POINT(across, down) > 0 THEN shape(char, down) = shape(char, down) + bit(across)
      NEXT
    NEXT
  NEXT
  LOCATE 1, 1: PRINT " ";
END SUB

SUB Pause (s!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + s! AND TIMER >= t#
END SUB

SUB PickWord (w$)
  ' A word that hasn't been asked yet, from the topic or from all of them.
  a = first(1): b = last(topics)
  IF topic <= topics THEN a = first(topic): b = last(topic)
  free = 0
  FOR i = a TO b
    IF used(i) = 0 THEN free = free + 1
  NEXT
  IF free = 0 THEN
    FOR i = a TO b: used(i) = 0: NEXT
  END IF
  DO
    i = a + INT(RND * (b - a + 1))
  LOOP WHILE used(i)
  used(i) = 1
  w$ = word$(i)
  FOR t = 1 TO topics
    IF i >= first(t) AND i <= last(t) THEN ShowTopic topic$(t)
  NEXT
END SUB

SUB PlayWord (again)
  DrawBoard
  BigText 332, 32, "Topic", 1, 7
  s$ = "Guessed" + STR$(won) + " of" + STR$(won + lost)
  BigText 604 - LEN(s$) * 8, 32, s$, 1, 7
  Center 320, 428, "Type a letter, or choose one with the arrows and Enter.   Esc  go back", 1, 7
  FOR i = 1 TO 26: tried(i) = 0: NEXT
  atLetter = 5
  PickWord w$
  DrawWord w$
  DrawAlphabet
  wrong = 0
  ShowMistakes wrong
  FOR i = 1 TO PIECES - MISTAKES: DrawPart i, 80, 404: NEXT
  Say "Which letters are in it?", 15
  early = PEN(0)                              ' Forget a second tap on the title
  DO
    k$ = WaitKey$
    old = atLetter
    guess = 0
    SELECT CASE k$
      CASE "left": atLetter = atLetter - 1: IF atLetter < 1 THEN atLetter = 26
      CASE "right": atLetter = atLetter + 1: IF atLetter > 26 THEN atLetter = 1
      CASE "up": IF atLetter > 9 THEN atLetter = atLetter - 9
      CASE "down": IF atLetter < 18 THEN atLetter = atLetter + 9
      CASE "enter", "space": guess = atLetter
      CASE "tap"                              ' The nearest letter
        i = ((tapY - 259) \ 36) * 9 + (tapX - 313) \ 33 + 1
        IF tapX >= 313 AND tapX < 610 AND tapY >= 259 AND i <= 26 THEN guess = i: atLetter = i
      CASE "esc": again = 0: EXIT SUB
      CASE ELSE
        IF LEN(k$) = 1 AND k$ >= "a" AND k$ <= "z" THEN guess = ASC(k$) - 96: atLetter = guess
    END SELECT
    IF guess > 0 THEN
      IF tried(guess) <> 0 THEN
        SOUND 110, 1
        Say "You have tried " + CHR$(64 + guess) + " already.", 12
      ELSEIF INSTR(w$, CHR$(64 + guess)) > 0 THEN
        tried(guess) = 1
        count = 0
        FOR i = 1 TO LEN(w$)
          IF MID$(w$, i, 1) = CHR$(64 + guess) THEN count = count + 1: SOUND 500 + count * 120, 1
        NEXT
        DrawWord w$
        s$ = "Yes, there is " + CHR$(64 + guess) + "."
        IF count > 1 THEN s$ = "Yes," + STR$(count) + " times " + CHR$(64 + guess) + "."
        Say s$, 14
      ELSE
        tried(guess) = -1
        wrong = wrong + 1
        DrawLetter guess
        Say "There is no " + CHR$(64 + guess) + ".", 12
        ShowMistakes wrong
        DrawPart PIECES - MISTAKES + wrong, 80, 404
      END IF
    END IF
    DrawLetter old
    DrawLetter atLetter
    solved = -1
    FOR i = 1 TO LEN(w$)
      IF tried(ASC(MID$(w$, i, 1)) - 64) = 0 THEN solved = 0
    NEXT
  LOOP UNTIL solved OR wrong = MISTAKES

  IF solved THEN
    won = won + 1
    PLAY "MB T180 L16 O3 C E G > C8 < G > L4 C"
    Say "That's it! Well done.", 14
    LINE (134, 122)-(284, 400), 0, BF         ' The man comes down and is happy
    IF wrong + PIECES - MISTAKES = 0 THEN DrawPart 1, 80, 404
    ChalkRing 200, 282, 22, 15
    Chalk 200, 304, 200, 352, 15
    Chalk 200, 318, 168, 286, 15: Chalk 200, 318, 232, 286, 15
    Chalk 200, 352, 178, 402, 15: Chalk 200, 352, 222, 402, 15
    PSET (192, 277), 15: PSET (208, 277), 15
    LINE (191, 276)-(193, 279), 15, BF: LINE (207, 276)-(209, 279), 15, BF
    CIRCLE (200, 284), 10, 15, 3.5, 5.9
  ELSE
    lost = lost + 1
    PLAY "MB T120 L8 O2 G E C < L4 G"
    FOR i = 0 TO 1                            ' Two crosses for the eyes
      LINE (199 + i * 16, 169)-STEP(6, 6), 15: LINE (205 + i * 16, 169)-STEP(-6, 6), 15
    NEXT
    LINE (203, 188)-(217, 188), 15
    x = 468 - LEN(w$) * 13                    ' The letters that were missing
    FOR i = 1 TO LEN(w$)
      c$ = MID$(w$, i, 1)
      IF tried(ASC(c$) - 64) <> 1 THEN BigText x + (i - 1) * 26 + 4, 108, c$, 2, 12
    NEXT
    Say "Too late. It was " + w$ + ".", 12
  END IF
  LINE (30, 424)-(610, 448), 0, BF
  Center 320, 428, "Enter  another word        Esc  go back", 1, 15
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0   ' Forget the keys and taps that came too early
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "enter" OR k$ = "esc" OR k$ = "tap"
  again = (k$ <> "esc")
END SUB

FUNCTION PressedKey$
  ' INKEY$ with names for the keys that have no letter, and "tap" for a tap or a click.
  k$ = INKEY$
  SELECT CASE k$
    CASE CHR$(0) + "H": k$ = "up"
    CASE CHR$(0) + "P": k$ = "down"
    CASE CHR$(0) + "K": k$ = "left"
    CASE CHR$(0) + "M": k$ = "right"
    CASE CHR$(13): k$ = "enter"
    CASE CHR$(27): k$ = "esc"
    CASE " ": k$ = "space"
    CASE ELSE: k$ = LCASE$(k$)
  END SELECT
  IF k$ = "" THEN IF PEN(0) THEN k$ = "tap": tapX = PEN(1): tapY = PEN(2)
  PressedKey$ = k$
END FUNCTION

SUB ReadWords
  RESTORE Words
  DO
    READ s$
    IF s$ = "*" THEN EXIT DO
    topics = topics + 1
    topic$(topics) = s$
    first(topics) = count + 1
    DO
      READ s$
      IF s$ = "*" THEN EXIT DO
      count = count + 1
      word$(count) = UCASE$(s$)
    LOOP
    last(topics) = count
  LOOP
END SUB

SUB Say (s$, c)
  LINE (300, 180)-(622, 206), 0, BF
  Center 468, 184, s$, 1, c
END SUB

SUB SetColours
  RESTORE ColourData
  FOR i = 0 TO 15
    READ r, g, b
    PALETTE i, 65536 * b + 256 * g + r
  NEXT
END SUB

SUB ShowMistakes (wrong)
  LINE (30, 30)-(280, 88), 0, BF
  BigText 34, 32, "Mistakes left", 1, 7
  FOR i = 1 TO MISTAKES                       ' A stroke of chalk for each
    c = 15: IF i > MISTAKES - wrong THEN c = 2
    LINE (24 + i * 14, 56)-STEP(4, 22), c, BF
  NEXT
END SUB

SUB ShowTopic (s$)
  BigText 332, 52, s$, 2, 11
END SUB

SUB TitleScreen
  ' Leaves the number of the topic, one more for a surprise, or 0 to stop.
  DrawBoard
  FOR i = 1 TO 7
    LINE (133 + i * 48, 102)-STEP(34, 2), 7, BF
    BigText 134 + i * 48, 34, MID$("HANGMAN", i, 1), 4, 14 + (i = 2 OR i = 6) * 2
  NEXT
  IF topic = 0 THEN topic = 1
  Center 450, 132, "Choose a topic", 1, 15
  Center 320, 428, "Arrows  choose          Enter  start          Esc  stop", 1, 7
  FOR i = 1 TO topics + 1: TopicSign i: NEXT
  part = 0
  DO
    DO                                        ' The drawing goes on until a key comes
      k$ = PressedKey$
      IF k$ = "" AND part < PIECES THEN part = part + 1: DrawPart part, 70, 404
    LOOP WHILE k$ = ""
    old = topic
    SELECT CASE k$
      CASE "up": IF topic > 2 THEN topic = topic - 2
      CASE "down": IF topic + 2 <= topics + 1 THEN topic = topic + 2
      CASE "left": IF topic > 1 THEN topic = topic - 1
      CASE "right": IF topic <= topics THEN topic = topic + 1
      CASE "enter", "space": RANDOMIZE TIMER: EXIT SUB
      CASE "tap"
        i = ((tapY - 157) \ 60) * 2 + (tapX - 280) \ 168 + 1
        IF tapX >= 280 AND tapX < 616 AND tapY >= 157 AND i <= topics + 1 THEN topic = i: RANDOMIZE TIMER: EXIT SUB
      CASE "esc": topic = 0: EXIT SUB
    END SELECT
    IF old <> topic THEN TopicSign old: TopicSign topic: SOUND 500, .4
  LOOP
END SUB

SUB TopicSign (i)
  x = 286 + ((i - 1) MOD 2) * 168: y = 164 + ((i - 1) \ 2) * 60
  s$ = "Surprise"
  IF i <= topics THEN s$ = topic$(i)
  c = 3: IF i = topic THEN c = 11
  LINE (x, y)-STEP(156, 46), c, B
  LINE (x + 1, y + 1)-STEP(154, 44), c, B
  IF i = topic THEN c = 14 ELSE c = 15
  Center x + 78, y + 8, s$, 2, c
END SUB

FUNCTION WaitKey$
  DO: k$ = PressedKey$: LOOP WHILE k$ = ""
  WaitKey$ = k$
END FUNCTION
