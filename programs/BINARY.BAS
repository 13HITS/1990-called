' Title: Binary Switches
' Kind: Learning
' About: Eight switches teach you binary and hexadecimal numbers.
' Keys: Left and Right choose a switch, Up, Down or Space flips it, Enter answers. Esc goes back.
' Touch: Tap a line, an answer or a switch. When all switches are right, tap the text at the bottom.
DEFINT A-Z
CONST QUESTIONS = 10          ' How many in the quiz
CONST PASS = 7                ' So many right ones win
CONST LEVELS = 5
CONST HIDDEN = 1              ' A colour that looks like the background
CONST PANELX = 32, COLUMN = 72        ' Where the switches stand, and how far apart

DIM SHARED sw(7)              ' The switches from left to right: 0 is off, 1 is on
DIM SHARED worth(7)           ' What each of them counts: 128, 64, 32 ...
DIM SHARED esc                ' Whether Esc was pressed
DIM SHARED tapX, tapY         ' Where the last tap was

FOR i = 0 TO 7: worth(i) = 2 ^ (7 - i): NEXT
RANDOMIZE TIMER
SCREEN 12
PEN ON
Colours
choice = 1
DO
  choice = Menu(choice)
  esc = 0
  SELECT CASE choice
    CASE 1: Lesson
    CASE 2: TryOut
    CASE 3: Quiz
  END SELECT
LOOP UNTIL choice = 0
SCREEN 0: WIDTH 80: CLS
LOCATE 12, 25: PRINT "01000010 01111001 01100101  (Bye)"
END

lessonText:                   ' The switches for every page, and three lines of text
DATA 00000001, "A switch is off or on. Off is 0 and on is 1."
DATA "This is one bit, the smallest piece of information there is.", "Everything in a computer is made of bits."
DATA 11111111, "Eight bits together are a byte. The one at the right counts 1,"
DATA "and every other counts twice as much as its neighbor to the right:", "1, 2, 4, 8, 16, 32, 64, 128."
DATA 00001101, "To read a number, add up what is switched on."
DATA "Here that is 8 + 4 + 1.", "So 1101 in binary is 13."
DATA 00000111, "Now we count. Watch what happens after 7:"
DATA "1, 2 and 4 go off, and 8 goes on.", "That's like 99 and one more, which is 100."
DATA 11111111, "With all of them on, a byte is 255. With all of them off, it is 0."
DATA "That makes 256 different numbers.", "One more switch would make twice as many: 512."
DATA 00001010, "Hexadecimal is short for binary: one digit for every four switches."
DATA "Four switches go from 0 to 15, and after 9 come letters:", "A is 10, B 11, C 12, D 13, E 14 and F 15."
DATA 00101111, "So every byte has two hexadecimal digits. This one is 2F."
DATA "The 2 counts sixteens, and F is 15: 2 x 16 + 15 = 47.", "Now try the switches yourself, and then the quiz!"

FUNCTION Bits$ (n, size)
  ' The number n in binary, with so many digits.
  FOR i = 8 - size TO 7
    IF (n AND worth(i)) > 0 THEN t$ = t$ + "1" ELSE t$ = t$ + "0"
  NEXT
  Bits$ = t$
END FUNCTION

SUB Colours
  Ink 0, 54, 53, 47: Ink HIDDEN, 54, 53, 47  ' The computer's case
  Ink 3, 61, 47, 28: Ink 6, 38, 49, 60       ' Behind the left and the right four switches
  Ink 8, 9, 10, 16: Ink 7, 33, 34, 36        ' Dark and grey
  Ink 4, 63, 10, 6: Ink 5, 25, 9, 9          ' A lamp on and off
  Ink 9, 4, 14, 50: Ink 12, 50, 4, 8: Ink 2, 2, 32, 8     ' Blue, wrong and right
END SUB

FUNCTION Choice4 (n, hexa)
  ' Lets you choose the number n out of four. Gives the one you chose.
  DIM pick(4)
  pick(1) = n
  FOR i = 2 TO 4
    DO                                       ' Wrong ones come from typical mistakes
      SELECT CASE INT(RND * 5)
        CASE 0: c = n XOR worth(7 - INT(RND * LEN(Short$(n))))
        CASE 1: c = n + 1
        CASE 2: c = n - 1
        CASE 3: c = n * 2
        CASE 4: c = n \ 16 + (n AND 15) * 16
      END SELECT
      twice = (c < 0 OR c > 255)
      FOR j = 1 TO i - 1: IF pick(j) = c THEN twice = -1
      NEXT
    LOOP WHILE twice
    pick(i) = c
  NEXT
  FOR i = 4 TO 2 STEP -1: SWAP pick(i), pick(1 + INT(RND * i)): NEXT
  now = 1
  DO
    FOR i = 1 TO 4
      x = 32 + (i - 1) * 148
      IF i = now THEN c = 9 ELSE c = 7
      LINE (x, 392)-(x + 131, 436), 0, BF
      LINE (x, 392)-(x + 131, 436), c, B
      IF i = now THEN LINE (x + 1, 393)-(x + 130, 435), c, B: LINE (x + 2, 394)-(x + 129, 434), c, B
      IF hexa THEN t$ = HEX$(pick(i)) ELSE t$ = LTRIM$(STR$(pick(i)))
      TextAt x + 66 - LEN(t$) * 8, 398, t$, 2, c
    NEXT
    k$ = WaitKey$
    SELECT CASE k$
      CASE CHR$(0) + "K", CHR$(0) + "H": now = (now + 2) MOD 4 + 1
      CASE CHR$(0) + "M", CHR$(0) + "P": now = now MOD 4 + 1
      CASE "TAP"
        IF tapY > 370 THEN
          now = (tapX - 24) \ 148 + 1: k$ = CHR$(13)
          IF now > 4 THEN now = 4
        END IF
    END SELECT
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR esc
  Choice4 = pick(now)
END FUNCTION

SUB ClearText
  LINE (0, 352)-(639, 463), 0, BF
END SUB

SUB Disc (x, y, r, c)
  FOR i = -r TO r
    w = SQR(r * r - i * i + r)
    LINE (x - w, y + i)-(x + w, y + i), c
  NEXT
END SUB

SUB DrawPanel (head$, values)
  ' The front of the computer. The values over the switches can stay away.
  CLS
  TextAt 32, 6, head$, 1, 8
  LINE (PANELX, 30)-(PANELX + 4 * COLUMN - 1, 344), 3, BF
  LINE (PANELX + 4 * COLUMN, 30)-(PANELX + 8 * COLUMN - 1, 344), 6, BF
  LINE (PANELX - 2, 28)-(PANELX + 8 * COLUMN + 1, 346), 8, B
  FOR i = 0 TO 7
    x = PANELX + i * COLUMN + COLUMN \ 2
    IF values THEN t$ = LTRIM$(STR$(worth(i))): TextAt x - LEN(t$) * 8, 38, t$, 2, 8
    CIRCLE (x, 92), 15, 8
    LINE (x - 15, 116)-(x + 15, 188), 8, BF
    DrawSwitch i
  NEXT
END SUB

SUB DrawSwitch (i)
  ' One switch, its lamp and its digit.
  x = PANELX + i * COLUMN + COLUMN \ 2
  IF i < 4 THEN back = 3 ELSE back = 6
  Disc x, 92, 13, 5 - sw(i)
  IF sw(i) THEN Disc x - 4, 88, 3, 15
  LINE (x - 11, 120)-(x + 11, 184), 8, BF
  y = 154 - 34 * sw(i)
  LINE (x - 10, y)-(x + 10, y + 30), 7, BF
  LINE (x - 10, y)-(x + 10, y + 5), 15, BF
  LINE (x - 16, 196)-(x + 16, 256), back, BF
  TextAt x - 16, 194, CHR$(48 + sw(i)), 4, 8
END SUB

SUB Flip (i)
  sw(i) = 1 - sw(i)
  DrawSwitch i
  SOUND 300 + 200 * sw(i), .6
END SUB

SUB Ink (n, r, g, b)
  ' Makes colour n of red, green and blue, each from 0 to 63.
  PALETTE n, 65536 * b + 256& * g + r
END SUB

SUB Lesson
  ' Seven pages, each with its switches.
  RESTORE lessonText
  FOR i = 0 TO 7: sw(i) = 0: NEXT
  DrawPanel "THE LESSON", 1
  FOR page = 1 TO 7
    LINE (400, 6)-(639, 22), 0, BF
    TextAt 528, 6, STR$(page) + " of 7", 1, 8
    READ b$
    ClearText
    ShowSum 0
    FOR i = 1 TO 3
      READ t$
      Middle 330 + i * 24, t$, 1, 8
    NEXT
    FOR i = 7 TO 0 STEP -1                   ' One after the other, so that you can watch
      IF sw(i) <> VAL(MID$(b$, i + 1, 1)) THEN Flip i: Rest .25
    NEXT
    IF page <> 1 THEN ShowSum 1 - (page > 5)
    IF page = 4 THEN
      FOR n = 7 TO 20
        SetTo n
        ShowSum 1
        IF n = 7 THEN Rest 2 ELSE Rest 1
      NEXT
    END IF
    IF esc = 0 THEN Middle 440, "Enter goes on, Esc goes back", 1, 9
    DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
    DO UNTIL esc
      k$ = WaitKey$
      IF k$ = CHR$(13) OR k$ = " " OR k$ = "TAP" THEN EXIT DO
    LOOP
    IF esc THEN EXIT SUB
  NEXT
END SUB

FUNCTION Menu (choice)
  now = choice
  IF now = 0 THEN now = 1
  FOR i = 0 TO 7: sw(i) = 0: NEXT
  DrawPanel "", 1
  Middle 270, "BINARY SWITCHES", 4, 9
  Middle 460, "Up, Down and Enter choose, Esc ends", 1, 9
  DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
  DO
    FOR i = 1 TO 3
      y = 318 + i * 34
      LINE (190, y)-(449, y + 33), 0, BF
      IF i = now THEN LINE (190, y)-(449, y + 33), 8, BF
      Middle y, RTRIM$(MID$("The lesson    Try switches  The quiz      ", i * 14 - 13, 14)), 2, 8 - 7 * (i = now)
    NEXT
    DO                                       ' The switches count while you think
      n = (n + 1) MOD 256
      SetTo n
      start# = TIMER
      DO: k$ = INKEY$: tapped = PEN(0): LOOP UNTIL k$ <> "" OR tapped OR TIMER > start# + .4 OR TIMER < start#
    LOOP WHILE k$ = "" AND NOT tapped
    IF tapped AND PEN(2) > 346 AND PEN(2) < 460 THEN       ' A tap on a line chooses it
      now = (PEN(2) - 318) \ 34: k$ = CHR$(13)
      IF now < 1 THEN now = 1
      IF now > 3 THEN now = 3
    END IF
    SELECT CASE k$
      CASE CHR$(0) + "H": now = (now + 1) MOD 3 + 1
      CASE CHR$(0) + "P": now = now MOD 3 + 1
      CASE CHR$(27): now = 0
    END SELECT
  LOOP UNTIL now = 0 OR k$ = CHR$(13) OR k$ = " "
  Menu = now
END FUNCTION

SUB Middle (y, t$, size, c)
  s$ = LTRIM$(t$)
  TextAt 320 - LEN(s$) * 4 * size, y, s$, size, c
END SUB

SUB Quiz
  ' Ten questions that get harder: numbers to set and to read, and hexadecimal from level 3 on.
  level = 1
  FOR n = 1 TO QUESTIONS
    top = VAL(MID$("  7 15 63255255", level * 3 - 2, 3))
    old = number
    DO: number = 1 + INT(RND * top): LOOP WHILE number = old
    hexa = (level = 5 OR (level >= 3 AND n MOD 2 = 0))
    setting = (RND < .5)
    FOR i = 0 TO 7
      IF setting THEN sw(i) = 0 ELSE sw(i) = -((number AND worth(i)) > 0)
    NEXT
    DrawPanel "Question" + STR$(n) + " of" + STR$(QUESTIONS), level < 5
    t$ = "Level" + STR$(level) + "     " + LTRIM$(STR$(good)) + " right"
    TextAt 608 - LEN(t$) * 8, 6, t$, 1, 8
    IF hexa THEN goal$ = "hexadecimal " + HEX$(number) ELSE goal$ = LTRIM$(STR$(number))
    IF setting THEN
      Middle 358, "Set the switches to " + goal$, 2, 9
      Middle 404, "Left, Right: which one.  Up, Down or Space: flip it.  Enter: done.", 1, 8
      SetSwitches 0
      answer = Value
    ELSE
      IF hexa THEN Middle 356, "What is this in hexadecimal?", 2, 9 ELSE Middle 356, "Which number is this?", 2, 9
      Middle 446, "Left, Right and Enter", 1, 8
      answer = Choice4(number, hexa)
    END IF
    IF esc THEN EXIT SUB
    ClearText
    IF answer = number THEN
      good = good + 1: row = row + 1
      SOUND 660, 1: SOUND 880, 2
      Middle 362, "Right!", 3, 2
      IF row MOD 2 = 0 AND level < LEVELS THEN
        level = level + 1
        IF n < QUESTIONS THEN Middle 412, "Now a harder one.", 1, 8
      END IF
    ELSE
      SOUND 150, 4
      row = 0
      IF level > 1 THEN level = level - 1
      IF hexa THEN
        t$ = "You said " + HEX$(answer) + ". The right one is " + HEX$(number) + "."
      ELSE
        t$ = "You said" + STR$(answer) + ". The right one is" + STR$(number) + "."
      END IF
      Middle 362, t$, 2, 12
      Rest .8
      SetTo number                           ' The switches show how it goes
    END IF
    ShowSum 1 - hexa
    Middle 440, "Press Enter", 1, 9
    DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
    DO: k$ = WaitKey$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = "TAP" OR esc
    IF esc THEN EXIT SUB
  NEXT

  ' The result, which the switches show, too.
  DrawPanel "THE RESULT", 1
  SetTo good
  ShowSum 1
  IF good >= PASS THEN
    PLAY "MB T180 O3 L8 G > C E G L4 E L2 > C"
    Middle 356, "YOU SPEAK BINARY!", 3, 2
  ELSE
    PLAY "MB T140 O3 L8 G E L4 C"
    Middle 356, "A BIT MORE PRACTICE", 3, 12
  END IF
  Middle 412, STR$(good) + " of" + STR$(QUESTIONS) + " right. In binary that is " + Bits$(good, 4) + ".", 1, 8
  Middle 440, "Press Enter", 1, 9
  DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
  DO: k$ = WaitKey$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = "TAP" OR esc
END SUB

SUB Rest (secs!)
  ' Waits. Esc sets esc, and any other key ends the wait.
  start# = TIMER
  DO UNTIL esc
    k$ = INKEY$
    IF k$ = CHR$(27) THEN esc = 1
  LOOP UNTIL TIMER > start# + secs! OR TIMER < start# OR k$ <> "" OR PEN(0)
END SUB

SUB SetSwitches (counting)
  ' Left and Right choose a switch, Up, Down and Space flip it. Enter ends this, or counts on when counting is 1.
  now = 7
  DO
    x = PANELX + now * COLUMN
    LINE (x + 3, 112)-(x + COLUMN - 4, 192), 9, B: LINE (x + 4, 113)-(x + COLUMN - 5, 191), 9, B
    IF counting THEN ShowSum 2
    k$ = WaitKey$
    IF now < 4 THEN back = 3 ELSE back = 6
    LINE (x + 3, 112)-(x + COLUMN - 4, 192), back, B: LINE (x + 4, 113)-(x + COLUMN - 5, 191), back, B
    IF k$ = "TAP" THEN                       ' On a switch, or on the text below, which is like Enter
      IF tapY > 380 THEN k$ = CHR$(13)
      IF tapY < 350 THEN now = (tapX - PANELX) \ COLUMN: k$ = " "
      IF now > 7 THEN now = 7
    END IF
    SELECT CASE k$
      CASE CHR$(0) + "K": now = (now + 7) MOD 8
      CASE CHR$(0) + "M": now = (now + 1) MOD 8
      CASE CHR$(0) + "H", CHR$(0) + "P", " ": Flip now
      CASE CHR$(13): IF counting THEN SetTo (Value + 1) MOD 256
    END SELECT
  LOOP UNTIL esc OR (k$ = CHR$(13) AND counting = 0)
END SUB

SUB SetTo (n)
  ' Sets all switches to the number n.
  FOR i = 0 TO 7
    bit = -((n AND worth(i)) > 0)
    IF sw(i) <> bit THEN sw(i) = bit: DrawSwitch i
  NEXT
END SUB

FUNCTION Short$ (n)
  ' The number n in binary, without zeros in front.
  t$ = Bits$(n, 8)
  DO WHILE LEFT$(t$, 1) = "0" AND LEN(t$) > 1: t$ = MID$(t$, 2): LOOP
  Short$ = t$
END FUNCTION

SUB ShowSum (how)
  ' Under the switches: 0 shows nothing, 1 the sum of what is on, 2 the hexadecimal digits as well.
  LINE (PANELX, 262)-(PANELX + 4 * COLUMN - 1, 344), 3, BF
  LINE (PANELX + 4 * COLUMN, 262)-(PANELX + 8 * COLUMN - 1, 344), 6, BF
  IF how = 0 THEN EXIT SUB
  FOR i = 0 TO 7
    IF sw(i) THEN
      IF t$ <> "" THEN t$ = t$ + " +"
      t$ = t$ + STR$(worth(i))
    END IF
  NEXT
  IF t$ = "" THEN t$ = "nothing"
  IF how = 1 THEN
    IF INSTR(t$, "+") > 0 THEN Middle 272, t$ + " =", 1, 8
    Middle 292, STR$(Value), 3, 8
  ELSE
    Middle 262, t$ + " =" + STR$(Value), 1, 8
    TextAt PANELX + 2 * COLUMN - 12, 282, HEX$(Value \ 16), 3, 9
    TextAt PANELX + 6 * COLUMN - 12, 282, HEX$(Value AND 15), 3, 9
    TextAt 292, 326, "hex " + RIGHT$("0" + HEX$(Value), 2), 1, 8
  END IF
END SUB

SUB TextAt (x, y, t$, size, c)
  ' Writes at any place in any size: each letter is printed in the hidden colour in the corner, and its dots are copied.
  FOR i = 1 TO LEN(t$)
    COLOR HIDDEN: LOCATE 30, 1: PRINT MID$(t$, i, 1);
    xs = x + (i - 1) * 8 * size
    FOR dy = 0 TO 15
      from = -1
      FOR dx = 0 TO 8
        IF dx < 8 THEN dot = (POINT(dx, 464 + dy) = HIDDEN) ELSE dot = 0
        IF dot THEN
          IF from < 0 THEN from = dx
        ELSEIF from >= 0 THEN
          LINE (xs + from * size, y + dy * size)-(xs + dx * size - 1, y + dy * size + size - 1), c, BF
          from = -1
        END IF
      NEXT
    NEXT
  NEXT
END SUB

SUB TryOut
  ' All eight switches to play with.
  FOR i = 0 TO 7: sw(i) = 0: NEXT
  DrawPanel "TRY THE SWITCHES", 1
  Middle 362, "Left and Right choose a switch. Up, Down or Space flips it.", 1, 8
  Middle 386, "Enter counts one on: watch how the ones on the right go off.", 1, 8
  Middle 410, "Can you make 100? And hexadecimal FF?", 1, 9
  Middle 440, "Esc goes back", 1, 9
  SetSwitches 1
END SUB

FUNCTION Value
  FOR i = 0 TO 7: n = n + sw(i) * worth(i): NEXT
  Value = n
END FUNCTION

FUNCTION WaitKey$
  ' Waits for a key or a tap. A tap or a click arrives as the touch of a light pen, and gives "TAP".
  DO
    k$ = INKEY$
    IF PEN(0) THEN tapX = PEN(1): tapY = PEN(2): k$ = "TAP"
  LOOP WHILE k$ = ""
  IF k$ = CHR$(27) THEN esc = 1
  WaitKey$ = k$
END FUNCTION
