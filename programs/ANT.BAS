' Title: Ant
' Kind: Science
' About: An ant with a tiny brain draws chaos, and then builds a road.
' Keys: Left/Right another ant, Up/Down its pace, Space holds, Enter starts again, Esc ends.
' Touch: Tap the field to hold the ant, its name for another one, its pace, or its rules to write new ones. Buttons: enter
'
' The ant lives on squares. It looks at the colour of its square, turns left or
' right, gives the square the next colour, and takes one step ahead. That is all.
' A word says which way to turn on each colour: RL is right on the first and left
' on the second. Christopher Langton thought it up in 1986.
'
' Things to try: words of your own in the DATA lines, of 2 to 12 letters, or a
DEFINT A-Z
CONST CELL = 4                  ' Pixels
CONST WIDE = 108, HIGH = 102    ' The world, in squares
CONST LEFTEDGE = 4, TOPEDGE = 20
CONST ANTS = 9, PACES = 7

DIM SHARED ground(WIDE - 1, HIGH - 1)   ' The number of the colour, from 0
DIM SHARED antX, antY, facing, seen, pointed, word$, colours, steps&
DIM SHARED title$, text1$, text2$, turn(12), own$
DIM SHARED goX(3), goY(3)       ' Ahead when facing up, right, down and left

goY(0) = -1: goX(1) = 1: goY(2) = 1: goX(3) = -1
RANDOMIZE TIMER
SCREEN 12
PEN ON                          ' A tap or a click comes as the touch of a light pen
SetColors
ant = 1
pace = 2
StartAnt ant
ShowKeys

DO
  t# = TIMER
  IF NOT held THEN
    SELECT CASE pace
      CASE 1: many = 1: rest! = .5
      CASE 2: many = 1: rest! = .12
      CASE 3: many = 1: rest! = .03
      CASE 4: many = 4: rest! = .04
      CASE 5: many = 20: rest! = .04
      CASE 6: many = 80: rest! = .04
      CASE 7: many = 300: rest! = .04
    END SELECT
    FOR i = 1 TO many: Walk: NEXT
    ' At first show each step, then hurry up, unless the pace was set by hand
    IF NOT byHand THEN
      SELECT CASE steps&
        CASE IS < 40: IF hurried THEN pace = 5 ELSE pace = 2
        CASE IS < 200: IF hurried THEN pace = 5 ELSE pace = 3
        CASE IS < 600: IF hurried THEN pace = 5 ELSE pace = 4
        CASE IS < 1800: pace = 5
        CASE IS < 20000: pace = 6
        CASE ELSE: pace = 7
      END SELECT
    END IF
  END IF
  DrawAnt
  ShowSteps pace, held
  DO
    k$ = INKEY$
    IF PEN(0) THEN k$ = Tapped$
  LOOP UNTIL k$ <> "" OR ABS(TIMER - t#) >= rest!
  SELECT CASE k$
    CASE CHR$(0) + "K", CHR$(0) + "M"
      IF k$ = CHR$(0) + "K" THEN ant = ant - 1 ELSE ant = ant + 1
      IF ant < 1 THEN ant = ANTS
      IF ant > ANTS THEN ant = 1
      own$ = ""
      hurried = -1              ' Only the first ant takes its time
      StartAnt ant
      held = 0
    CASE CHR$(0) + "H": IF pace < PACES THEN pace = pace + 1: byHand = -1
    CASE CHR$(0) + "P": IF pace > 1 THEN pace = pace - 1: byHand = -1
    CASE CHR$(13)
      StartAnt ant
      held = 0
    CASE " ": held = NOT held
    CASE "w", "W"
      AskWord
      IF own$ <> "" THEN ant = ANTS: StartAnt ant: held = 0: hurried = -1
      ShowTexts
  END SELECT
LOOP UNTIL k$ = CHR$(27)
SCREEN 0: WIDTH 80
PRINT "The ant took"; steps&; "steps."
END

' Each ant: a name, its word, and two lines about it
Words:
DATA "Langton's ant", RL
DATA "It draws chaos for some 10,000 steps. Then, all at once, it builds a road:"
DATA "104 steps that it repeats forever. Nobody has proved why it always ends so."
DATA "The mirror", LLRR
DATA "A little world whose two halves grow alike. The ant comes home again and again"
DATA "to where it began, and makes its picture a bit larger each time."
DATA "The temple", LRRL
DATA "It has the same letters as the mirror, in another order. This one is a mirror"
DATA "too, but it builds with walls and floors."
DATA "The square", LRRRRRLLR
DATA "A mess in the middle, and around it a square that grows and stays a square."
DATA "The ant walks along the edge and puts one row after another to it."
DATA "The tiler", RRLRR
DATA "After a short search it finds a way to lay tiles, one round after the other."
DATA "The floor grows evenly on all four sides."
DATA "The road builder", LRRRRLLLRRR
DATA "Towns with roads between them, in a field that gets larger and larger."
DATA "Give it time: the best of it comes after 20,000 steps."
DATA "The weaver", RRL
DATA "It soon runs off the edge. This world's edges are joined, so it comes back on"
DATA "the other side, and weaves a cloth out of its own road."
DATA "The sailor", RRLLLRLLLRRR
DATA "First a harbor, and then orange sails that grow out of it. Twelve letters are"
DATA "enough for all this."
DATA "A new word", ""
DATA "This word was made by chance. Most ants make a mess, and some a masterpiece."
DATA "Enter makes up another word. W lets you type your own."

SUB AskWord
  ' Lets people type a word of L and R. INPUT$ makes phones show their keyboard.
  own$ = ""
  COLOR 14
  LOCATE 28, 2: PRINT SPACE$(78);
  LOCATE 29, 2: PRINT SPACE$(78);
  LOCATE 28, 2: PRINT "Type 2 to 12 letters L and R, and then Enter:";
  DO
    LOCATE 28, 49: PRINT own$; "_ ";
    k$ = UCASE$(INPUT$(1))
    IF (k$ = "L" OR k$ = "R") AND LEN(own$) < 12 THEN own$ = own$ + k$
    IF k$ = CHR$(8) AND own$ <> "" THEN own$ = LEFT$(own$, LEN(own$) - 1)
    IF k$ = CHR$(27) THEN own$ = "": EXIT DO
  LOOP UNTIL k$ = CHR$(13) AND LEN(own$) >= 2
  tap = PEN(0)                  ' That was only for the keyboard
END SUB

SUB DrawAnt
  x = LEFTEDGE + antX * CELL
  y = TOPEDGE + antY * CELL
  LINE (x, y)-(x + CELL - 1, y + CELL - 1), 15, BF
  LINE (x + 1, y + 1)-(x + CELL - 2, y + CELL - 2), 12, BF
END SUB

SUB SetColors
  ' Red + 256 * green + 65536 * blue, each from 0 to 63.
  ' Ground colours are 1 to 11 and 13; 0 is what nobody has walked on
  PALETTE 0, 65536 * 9 + 256 * 1 + 1
  PALETTE 1, 65536 * 20 + 256& * 54 + 62
  PALETTE 2, 65536 * 58 + 256& * 38 + 18
  PALETTE 3, 65536 * 22 + 256 * 20 + 60
  PALETTE 4, 65536 * 28 + 256& * 54 + 20
  PALETTE 5, 65536 * 60 + 256 * 28 + 52
  PALETTE 6, 65536 * 12 + 256& * 38 + 62
  PALETTE 7, 65536 * 56 + 256& * 56 + 18
  PALETTE 8, 65536 * 50 + 256& * 44 + 40
  PALETTE 9, 65536 * 18 + 256 * 26 + 40
  PALETTE 10, 65536 * 40 + 256& * 58 + 48
  PALETTE 11, 65536 * 36 + 256& * 34 + 34
  PALETTE 13, 65536 * 46 + 256& * 42 + 62
END SUB

SUB ShowKeys
  COLOR 8: LOCATE 30, 2
  PRINT CHR$(27); CHR$(26); " ant  "; CHR$(24); CHR$(25);
  PRINT " pace  Space hold  Enter start again  W type a word  Esc end";
END SUB

SUB ShowSteps (pace, held)
  COLOR 15: LOCATE 5, 58: PRINT USING "Steps #########"; steps&;
  LOCATE 6, 58
  IF held THEN PRINT "Held         "; ELSE PRINT "Pace  "; STRING$(pace, 254); STRING$(PACES - pace, 250);
  LOCATE 9 + pointed, 58: PRINT " ";
  IF pace <= 3 AND steps& > 0 THEN      ' Point at the rule that it has just used
    pointed = seen
    COLOR 14: LOCATE 9 + pointed, 58: PRINT CHR$(16);
  END IF
END SUB

SUB StartAnt (number)
  RESTORE Words
  FOR i = 1 TO number
    READ title$, word$, text1$, text2$
  NEXT
  IF word$ = "" THEN
    IF own$ <> "" THEN
      word$ = own$
      title$ = "Your own word"
      text1$ = "Is it a mess or a masterpiece? Give it a few thousand steps."
      text2$ = "Enter starts it again. W lets you type another word."
    ELSE
      DO                        ' Both letters have to be in it
        word$ = ""
        FOR i = 1 TO 3 + INT(RND * 7)
          IF RND < .5 THEN word$ = word$ + "L" ELSE word$ = word$ + "R"
        NEXT
      LOOP UNTIL INSTR(word$, "L") > 0 AND INSTR(word$, "R") > 0
    END IF
  END IF
  colours = LEN(word$)
  FOR y = 0 TO HIGH - 1
    FOR x = 0 TO WIDE - 1
      ground(x, y) = 0
    NEXT
  NEXT
  antX = WIDE \ 2: antY = HIGH \ 2
  facing = 0
  steps& = 0

  LINE (LEFTEDGE - 2, TOPEDGE - 2)-STEP(WIDE * CELL + 3, HIGH * CELL + 3), 8, B
  LINE (LEFTEDGE, TOPEDGE)-STEP(WIDE * CELL - 1, HIGH * CELL - 1), 0, BF
  COLOR 14: LOCATE 1, 2: PRINT "ANT";
  COLOR 15
  LOCATE 2, 58: PRINT LEFT$(title$ + SPACE$(22), 22);
  COLOR 8
  LOCATE 3, 58: PRINT LEFT$(word$ + SPACE$(22), 22);
  LOCATE 8, 58: PRINT "On this      it turns";
  FOR i = 0 TO 11
    LOCATE 9 + i, 58: PRINT SPACE$(22);
    IF i < colours THEN
      turn(i) = 3
      IF MID$(word$, i + 1, 1) = "R" THEN turn(i) = 1
      y = (8 + i) * 16
      LINE (480, y + 2)-(504, y + 13), Ink(i), BF
      LINE (480, y + 2)-(504, y + 13), 8, B
      LOCATE 9 + i, 71
      IF turn(i) = 1 THEN PRINT "right"; ELSE PRINT "left";
    END IF
  NEXT
  ShowTexts
END SUB

SUB ShowTexts
  COLOR 7
  LOCATE 28, 2: PRINT LEFT$(text1$ + SPACE$(78), 78);
  LOCATE 29, 2: PRINT LEFT$(text2$ + SPACE$(78), 78);
END SUB

FUNCTION Tapped$
  ' The key that does what somebody has tapped
  IF PEN(1) < 448 OR PEN(2) > 430 THEN
    Tapped$ = " "
  ELSEIF PEN(2) < 60 THEN       ' Its name
    Tapped$ = CHR$(0) + "M"
  ELSEIF PEN(2) > 108 THEN      ' Its rules
    Tapped$ = "W"
  ELSEIF PEN(1) < 532 THEN      ' The left or the right part of its pace
    Tapped$ = CHR$(0) + "P"
  ELSE
    Tapped$ = CHR$(0) + "H"
  END IF
END FUNCTION

SUB Walk
  seen = ground(antX, antY)
  facing = (facing + turn(seen)) MOD 4
  c = seen + 1
  IF c = colours THEN c = 0
  ground(antX, antY) = c
  x = LEFTEDGE + antX * CELL
  y = TOPEDGE + antY * CELL
  IF c = 12 THEN c = 13
  LINE (x, y)-(x + CELL - 1, y + CELL - 1), c, BF
  antX = antX + goX(facing)
  antY = antY + goY(facing)
  IF antX < 0 THEN antX = WIDE - 1
  IF antX = WIDE THEN antX = 0
  IF antY < 0 THEN antY = HIGH - 1
  IF antY = HIGH THEN antY = 0
  steps& = steps& + 1
END SUB

FUNCTION Ink (i)
  Ink = i
  IF i = 12 THEN Ink = 13
END FUNCTION
