' Title: Morse Code
' Kind: Learning
' About: Hear and see the letters, send them with a key, then read words.
' Keys: Arrows and Enter. Sending: Left is a dot, Right a dash, or hold Space. Type what you hear. Esc.
' Touch: Tap a letter to hear it. To send, hold a finger down, short or long. To read, tap and type the letter.
DEFINT A-Z
CONST ROUND = 10              ' Letters and words in one round
CONST PASS = 7                ' So many right ones win
CONST PITCH = 650             ' How high the tone is. Try 440 or 900.
CONST LEVELS = 5
CONST HIDDEN = 1              ' A colour that looks like the background
CONST SIGNS$ = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"

DIM SHARED code$(36), learnt(36)              ' The code of every sign, and which ones you have sent
DIM SHARED letters$(LEVELS), words$(LEVELS)
DIM SHARED wpm, tapeX, esc                    ' The speed, the end of the tape's marks, and whether Esc was pressed
DIM SHARED missed$, ahead$, hurry            ' Keys that came while a tone played, and whether one stops the tones

FOR i = 1 TO 36: READ code$(i): NEXT
DATA .-, -..., -.-., -.., ., ..-., --., ...., .., .---, -.-, .-.., --, -., ---, .--., --.-, .-., ..., -, ..-, ...-, .--, -..-, -.--, --..
DATA -----, .----, ..---, ...--, ....-, ....., -...., --..., ---.., ----.
FOR i = 1 TO LEVELS: READ letters$(i), words$(i): NEXT
' The new letters of each level, and words of four letters that are made of these and the ones before.
DATA ETANIM, TEAM NAME TIME MEAT ITEM MINE NINE MAIN
DATA SORDUK, STAR ROAD MOON DARK DRUM NOSE SAND TREE
DATA GWHLBV, WIND BLUE GOLD WAVE LAMB HAND LOVE WALK
DATA FPCJQXYZ, FROG JUMP QUIZ LAZY CLIP FOXY ZERO JAZZ
DATA 1234567890, 1990 2468 7531 3141 5050 9876 1066 8642

RANDOMIZE TIMER
SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
Colours
wpm = 8
choice = 1
DO
  choice = Menu(choice)
  SELECT CASE choice
    CASE 1: Learn
    CASE 2: Practise 0
    CASE 3: Practise 1
  END SELECT
LOOP UNTIL choice = 0
SCREEN 0: WIDTH 80: CLS
LOCATE 12, 28: PRINT "- .... .  . -. -..   The end."
END

SUB Beep1 (secs!, dash)
  ' One dot or dash: the tone, the lamp and a mark on the tape.
  Lamp 1
  Mark dash
  SOUND PITCH, secs! * 18.2
  Rest secs!
  Lamp 0
END SUB

FUNCTION CodeOf$ (c$)
  n = INSTR(SIGNS$, c$)
  IF n > 0 THEN CodeOf$ = code$(n)
END FUNCTION

SUB Colours
  Ink 0, 9, 8, 12: Ink HIDDEN, 9, 8, 12      ' A dark room
  Ink 8, 26, 24, 30: Ink 7, 46, 44, 48
  Ink 14, 63, 50, 14: Ink 6, 22, 15, 6       ' The lamp: on and off
  Ink 3, 58, 54, 44: Ink 5, 20, 14, 10       ' The paper tape and its marks
  Ink 4, 58, 18, 14: Ink 2, 26, 54, 26: Ink 11, 34, 52, 60
END SUB

SUB Disc (x, y, r, c)
  FOR i = -r TO r
    w = SQR(r * r - i * i + r)
    LINE (x - w, y + i)-(x + w, y + i), c
  NEXT
END SUB

SUB DrawCode (x, y, c$, size, c)
  ' Draws dots and dashes around the middle x. A dash is as long as three dots.
  wide = LEN(c$) - 1
  FOR i = 1 TO LEN(c$): wide = wide + 1 - 2 * (MID$(c$, i, 1) = "-"): NEXT
  xs = x - wide * size \ 2
  FOR i = 1 TO LEN(c$)
    IF MID$(c$, i, 1) = "-" THEN n = 3 ELSE n = 1
    LINE (xs, y)-(xs + n * size - 1, y + size - 1), c, BF
    xs = xs + (n + 1) * size
  NEXT
END SUB

SUB Flush
  ' Forgets the keys and the taps that nobody has read.
  ahead$ = ""
  DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
END SUB

SUB Frame (head$)
  ' What every page has: a heading, the lamp and the tape.
  CLS
  TextAt 20, 10, head$, 3, 14
  Lamp 0
  NewTape
END SUB

FUNCTION GetKey$
  ' The next key: one that came while a tone played, or a new one.
  IF ahead$ = "" THEN
    GetKey$ = INKEY$
  ELSE
    n = 1 - (LEFT$(ahead$, 1) = CHR$(0))     ' Arrows have two characters
    GetKey$ = LEFT$(ahead$, n)
    ahead$ = MID$(ahead$, n + 1)
  END IF
END FUNCTION

SUB Ink (n, r, g, b)
  ' Makes colour n of red, green and blue, each from 0 to 63.
  PALETTE n, 65536 * b + 256& * g + r
END SUB

SUB Lamp (lit)
  IF lit THEN
    Disc 588, 42, 22, 14: Disc 588, 42, 12, 15
  ELSE
    CIRCLE (588, 42), 25, 8: Disc 588, 42, 22, 6
  END IF
END SUB

SUB Learn
  ' All the signs. Move to one, or type it, to hear it.
  Frame "THE CODE"
  Middle 440, "Move with the arrows or type a letter to hear it. Space plays it again.", 1, 11
  Middle 458, "A dash is as long as three dots. Esc goes back.", 1, 7
  FOR i = 1 TO 36: Sign i, 0: NEXT
  now = 1
  DO
    Sign now, 1
    hurry = 1
    PlayText MID$(SIGNS$, now, 1)
    hurry = 0
    DO
      k$ = UCASE$(GetKey$)
      IF PEN(0) THEN k$ = SignTapped$
    LOOP WHILE k$ = "" AND esc = 0
    Sign now, 0
    SELECT CASE k$
      CASE CHR$(0) + "K": now = (now + 34) MOD 36 + 1
      CASE CHR$(0) + "M": now = now MOD 36 + 1
      CASE CHR$(0) + "H": now = (now + 26) MOD 36 + 1
      CASE CHR$(0) + "P": now = (now + 8) MOD 36 + 1
      CASE ELSE: IF INSTR(SIGNS$, k$) > 0 THEN now = INSTR(SIGNS$, k$)
    END SELECT
  LOOP UNTIL k$ = CHR$(27) OR esc
  esc = 0
END SUB

SUB Mark (dash)
  ' Puts a dot or a dash on the tape.
  IF tapeX > 590 THEN NewTape
  IF dash THEN w = 18 ELSE w = 6
  LINE (tapeX, 367)-(tapeX + w - 1, 372), 5, BF
  tapeX = tapeX + w + 6
END SUB

FUNCTION Menu (choice)
  Frame "MORSE CODE"
  FOR i = 1 TO 5                             ' The tape says MORSE
    c$ = CodeOf$(MID$("MORSE", i, 1))
    FOR j = 1 TO LEN(c$): Mark (MID$(c$, j, 1) = "-"): NEXT
    tapeX = tapeX + 12
  NEXT
  Middle 98, "With this code, telegraphs and ships talked for more than a hundred years.", 1, 7
  Middle 420, "Up, Down and Enter choose. Left and Right change the speed. Esc ends.", 1, 11
  now = choice
  IF now = 0 THEN now = 1
  Flush
  DO
    FOR i = 1 TO 3
      y = 96 + i * 46
      LINE (180, y - 6)-(459, y + 38), 0, BF
      IF i = now THEN LINE (180, y - 6)-(459, y + 38), 14, B
      Middle y, RTRIM$(MID$("Learn the codeSend letters  Read letters  ", i * 14 - 13, 14)), 2, 7 - 7 * (i = now)
    NEXT
    LINE (100, 292)-(540, 330), 0, BF
    Middle 296, "<  Speed:" + STR$(wpm) + " words a minute  >", 1, 11
    DO
      k$ = INKEY$
      IF PEN(0) THEN
        IF PEN(2) > 280 AND PEN(2) < 345 THEN
          k$ = CHR$(0) + MID$("KM", 1 - (PEN(1) > 319), 1)     ' Slower or faster
        ELSEIF PEN(2) > 133 AND PEN(2) <= 280 THEN
          now = (PEN(2) - 87) \ 46: k$ = CHR$(13)
          IF now > 3 THEN now = 3
        END IF
      END IF
    LOOP WHILE k$ = ""
    SELECT CASE k$
      CASE CHR$(0) + "H": now = (now + 1) MOD 3 + 1
      CASE CHR$(0) + "P": now = now MOD 3 + 1
      CASE CHR$(0) + "K": IF wpm > 4 THEN wpm = wpm - 1: esc = 0: PlayText "R"
      CASE CHR$(0) + "M": IF wpm < 25 THEN wpm = wpm + 1: esc = 0: PlayText "R"
      CASE CHR$(27): now = 0
    END SELECT
  LOOP UNTIL now = 0 OR k$ = CHR$(13) OR k$ = " "
  esc = 0
  Menu = now
END FUNCTION

SUB Middle (y, t$, size, c)
  s$ = LTRIM$(t$)
  TextAt 320 - LEN(s$) * 4 * size, y, s$, size, c
END SUB

SUB NewTape
  LINE (0, 354)-(639, 385), 3, BF
  FOR i = 6 TO 639 STEP 16: LINE (i, 357)-(i + 2, 359), 0, BF: LINE (i, 380)-(i + 2, 382), 0, BF: NEXT
  tapeX = 24
END SUB

FUNCTION NextItem$ (level, n)
  ' A letter in the first half of a round, and a word in the second. They fit the level.
  STATIC old$
  DO
    IF n <= ROUND \ 2 THEN
      from = level                           ' Mostly the new letters, and some of the older ones
      IF RND < .4 THEN from = 1 + INT(RND * level)
      t$ = MID$(letters$(from), 1 + INT(RND * LEN(letters$(from))), 1)
    ELSE
      t$ = MID$(words$(level), 1 + 5 * INT(RND * 8), 4)
    END IF
  LOOP WHILE t$ = old$
  old$ = t$
  NextItem$ = t$
END FUNCTION

SUB PlayText (t$)
  ' Plays letters: one dot between the parts of a letter, and three between letters.
  dot! = 1.2 / wpm
  FOR i = 1 TO LEN(t$)
    c$ = CodeOf$(MID$(t$, i, 1))
    FOR j = 1 TO LEN(c$)
      IF MID$(c$, j, 1) = "-" THEN Beep1 3 * dot!, 1 ELSE Beep1 dot!, 0
      IF esc OR (hurry AND ahead$ <> "") THEN SOUND PITCH, 0: EXIT SUB
      Rest dot!
    NEXT
    Rest 2 * dot!
    tapeX = tapeX + 12
  NEXT
END SUB

SUB Practise (reading)
  ' A round of sending, or of reading when reading is 1.
  level = 1: missed$ = ""
  IF reading THEN Frame "READ" ELSE Frame "SEND"
  FOR n = 1 TO ROUND
    LINE (0, 70)-(560, 90), 0, BF
    TextAt 22, 70, "Level" + STR$(level) + "    " + LTRIM$(STR$(n)) + " of" + STR$(ROUND) + "    " + LTRIM$(STR$(good)) + " right    " + LTRIM$(STR$(wpm)) + " words a minute", 1, 7
    t$ = NextItem$(level, n)
    IF reading THEN ok = ReadItem(t$) ELSE ok = SendItem(t$)
    IF esc THEN esc = 0: EXIT SUB
    IF ok THEN
      good = good + 1: row = row + 1
      IF row MOD 2 = 0 AND level < LEVELS THEN level = level + 1
      IF row MOD 3 = 0 AND wpm < 25 THEN wpm = wpm + 1
    ELSE
      row = 0
      IF level > 1 THEN level = level - 1
      missed$ = missed$ + t$ + " "
    END IF
  NEXT
  Frame "THE RESULT"
  IF good >= PASS THEN
    Middle 100, "GOOD OPERATOR!", 4, 14
  ELSE
    Middle 100, "KEEP LISTENING", 4, 14
  END IF
  Middle 190, STR$(good) + " of" + STR$(ROUND) + " right", 3, 15
  Middle 250, "Level" + STR$(level) + ", at" + STR$(wpm) + " words a minute", 1, 7
  IF missed$ <> "" THEN Middle 290, "Practice these: " + RTRIM$(missed$), 1, 11 ELSE Middle 290, "Not one mistake!", 1, 2
  Middle 420, "Press Enter", 1, 11
  IF good >= PASS THEN PlayText "OK" ELSE PlayText "R"
  esc = 0
  Flush
  DO: k$ = INKEY$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27) OR PEN(0)
END SUB

FUNCTION ReadItem (t$)
  ' Plays t$ and lets you type what you heard.
  LINE (0, 100)-(639, 353), 0, BF
  LINE (0, 400)-(639, 463), 0, BF
  IF LEN(t$) = 1 THEN h$ = "Which letter is it?" ELSE h$ = "Which word is it?"
  IF INSTR("0123456789", LEFT$(t$, 1)) > 0 THEN h$ = "Which number is it?"
  Middle 110, h$, 1, 7
  Middle 410, "Type it. Space plays it again. Esc goes back.", 1, 11
  NewTape
  Rest .4
  Flush
  PlayText t$
  IF esc THEN EXIT FUNCTION
  shown$ = "*"
  DO
    IF u$ <> shown$ THEN
      LINE (0, 150)-(639, 262), 0, BF
      IF LEN(u$) < LEN(t$) THEN Middle 150, u$ + "_", 7, 15 ELSE Middle 150, u$, 7, 15
      shown$ = u$
    END IF
    IF LEN(u$) = LEN(t$) THEN EXIT DO
    ' While INPUT$ waits, a tap opens a phone's keyboard.
    IF ahead$ = "" THEN k$ = UCASE$(INPUT$(1)) ELSE k$ = UCASE$(GetKey$)
    SELECT CASE k$
      CASE CHR$(27): esc = 1: EXIT FUNCTION
      CASE " ": NewTape: PlayText t$: IF esc THEN EXIT FUNCTION
      CASE CHR$(8): IF u$ <> "" THEN u$ = LEFT$(u$, LEN(u$) - 1)
      CASE "A" TO "Z", "0" TO "9": IF LEN(k$) = 1 THEN u$ = u$ + k$
    END SELECT
  LOOP
  IF u$ = t$ THEN
    LINE (0, 150)-(639, 262), 0, BF
    Middle 150, t$, 7, 2
    Middle 290, "Right!", 2, 2
    Rest 1
    ReadItem = -1
  ELSE
    ShowRight t$, "It was " + t$ + ", not " + u$ + ". Look at the tape, and listen again:"
  END IF
END FUNCTION

SUB Rest (secs!)
  ' Waits. Esc sets esc, and other keys are kept for GetKey$.
  start# = TIMER
  DO
    k$ = INKEY$
    IF hurry THEN IF PEN(0) THEN k$ = SignTapped$
    IF k$ = CHR$(27) THEN esc = 1 ELSE ahead$ = ahead$ + k$
  LOOP UNTIL TIMER >= start# + secs! OR TIMER < start# OR (hurry AND ahead$ <> "")
END SUB

FUNCTION SendItem (t$)
  ' You send t$, one letter after the other. Every mistake shows at once.
  LINE (0, 100)-(639, 353), 0, BF
  LINE (0, 400)-(639, 463), 0, BF
  Middle 410, "Left is a dot, Right is a dash. Or hold Space, short or long.", 1, 11
  Middle 430, "Esc goes back", 1, 11
  Middle 104, "Send this:", 1, 7
  NewTape
  Flush
  dot! = 1.2 / wpm
  FOR i = 1 TO LEN(t$)
    spot = INSTR(SIGNS$, MID$(t$, i, 1))
    want$ = code$(spot)
    LINE (0, 130)-(639, 320), 0, BF
    FOR j = 1 TO LEN(t$)
      IF j < i THEN c = 2 ELSE IF j = i THEN c = 15 ELSE c = 8
      TextAt 320 - LEN(t$) * 28 + (j - 1) * 56, 130, MID$(t$, j, 1), 7, c
    NEXT
    ' The code stands under a letter until you have sent it once.
    IF learnt(spot) = 0 THEN DrawCode 320, 260, want$, 12, 8
    got$ = ""
    DO
      e$ = SendKey$
      IF esc THEN EXIT FUNCTION
      got$ = got$ + e$
      LINE (0, 290)-(639, 301), 0, BF
      DrawCode 320, 290, got$, 12, 14
    LOOP UNTIL got$ = want$ OR got$ <> LEFT$(want$, LEN(got$))
    tapeX = tapeX + 12
    IF got$ <> want$ THEN
      learnt(spot) = 0
      h$ = MID$(t$, i, 1) + " goes like this:"
      FOR j = 1 TO 36
        IF code$(j) = got$ THEN h$ = "That was " + MID$(SIGNS$, j, 1) + ". This is " + MID$(t$, i, 1) + ":"
      NEXT
      ShowRight MID$(t$, i, 1), h$
      EXIT FUNCTION
    END IF
    learnt(spot) = 1
    Rest .25
  NEXT
  Middle 324, "Right!", 1, 2
  Rest .7
  SendItem = -1
END FUNCTION

FUNCTION SendKey$
  ' Waits for one dot or dash. INP(&H60) tells which key went down or up last: 57 is Space. A finger is as good.
  dot! = 1.2 / wpm
  DO
    k$ = GetKey$
    IF INP(&H60) = 57 OR PEN(0) THEN
      start# = TIMER
      Lamp 1
      SOUND PITCH, 90
      DO: k$ = INKEY$: LOOP UNTIL (INP(&H60) <> 57 AND PEN(3) = 0) OR TIMER > start# + 3 OR TIMER < start#
      SOUND PITCH, 0
      Lamp 0
      long1 = (TIMER - start# > 2 * dot!)
      Mark (long1)
      Flush
      EXIT DO
    END IF
    SELECT CASE k$
      CASE CHR$(0) + "K", " ": long1 = 0: Beep1 dot!, 0: EXIT DO
      CASE CHR$(0) + "M": long1 = -1: Beep1 3 * dot!, 1: EXIT DO
      CASE CHR$(27): esc = 1: EXIT DO
    END SELECT
  LOOP
  IF long1 THEN SendKey$ = "-" ELSE SendKey$ = "."
END FUNCTION

SUB ShowRight (t$, head$)
  ' After a mistake: the right signs with their code, to see and to hear.
  LINE (0, 100)-(639, 353), 0, BF
  LINE (0, 400)-(639, 463), 0, BF
  Middle 110, head$, 1, 4
  FOR i = 1 TO LEN(t$)
    x = 320 + (i * 2 - LEN(t$) - 1) * 70
    TextAt x - 24, 150, MID$(t$, i, 1), 6, 15
    DrawCode x, 270, CodeOf$(MID$(t$, i, 1)), 8, 14
  NEXT
  NewTape
  Rest .5
  PlayText t$
  Middle 410, "Press Enter", 1, 11
  Flush
  DO
    k$ = INKEY$
    IF k$ = CHR$(27) THEN esc = 1
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR esc OR PEN(0)
END SUB

SUB Sign (n, lit)
  ' A letter or a figure on the page of all signs.
  x = 52 + ((n - 1) MOD 9) * 67: y = 78 + ((n - 1) \ 9) * 67
  LINE (x - 31, y)-(x + 31, y + 60), 0, BF
  IF lit THEN LINE (x - 31, y)-(x + 31, y + 60), 14, B: c = 15 ELSE c = 7
  TextAt x - 8, y + 6, MID$(SIGNS$, n, 1), 2, c
  IF lit THEN c = 14 ELSE c = 11
  DrawCode x, y + 45, code$(n), 3, c
END SUB

FUNCTION SignTapped$
  ' The sign that was tapped on the page of all signs. Elsewhere it's Space, which plays the last one again.
  SignTapped$ = " "
  IF PEN(2) > 74 AND PEN(2) < 346 THEN
    col = (PEN(1) - 18) \ 67: row = (PEN(2) - 76) \ 67
    IF col > 8 THEN col = 8
    IF row > 3 THEN row = 3
    SignTapped$ = MID$(SIGNS$, row * 9 + col + 1, 1)
  END IF
END FUNCTION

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
