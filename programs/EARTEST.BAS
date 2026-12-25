' Title: Ear Test
' Kind: Music
' About: Which note is higher? Which interval is it? It gets finer and finer.
' Keys: Up and Down choose, Enter answers or starts, Space plays the notes again. Esc goes back.
' Touch: Tap a circle to hear it again. Tap higher or lower in the question, or tap an interval twice.

' TO TRY: more LIVES, longer notes, or other steps in the DATA.
DEFINT A-Z
CONST LIVES = 3                 ' Mistakes until the test ends
CONST RUNGS = 12                ' Steps of the ladder on the right
CONST NOTETIME = .5             ' Seconds that a note lasts
CONST ESC = 27

DIM SHARED cents(RUNGS), gap$(RUNGS), hint$(RUNGS), order(RUNGS)
DIM SHARED known(RUNGS)         ' 1 for the intervals that may be asked
DIM SHARED leaving              ' 1 after Esc
DIM SHARED heartsLeft, good

RANDOMIZE TIMER
SCREEN 12
PEN ON
SetUp
DO
  test = Menu
  IF test = 1 THEN HigherLower
  IF test = 2 THEN NameInterval
LOOP UNTIL test = 0
SOUND 100, 0
SCREEN 0: WIDTH 80
PRINT "Keep listening!"
END

' Higher or lower: how far apart the notes are. 100 cents are a half tone.
Steps:
DATA 400, 300, 200, 150, 100, 75, 50, 35, 25, 18, 12, 8

' The intervals from 1 to 12 half tones, with something to remember them by
Intervals:
DATA "Minor second", "two keys side by side, like a creeping spider"
DATA "Major second", "do, re: the first step of a scale"
DATA "Minor third", "the start of Greensleeves"
DATA "Major third", "'Oh, when' in Oh, When the Saints"
DATA "Fourth", "'Should auld' in Auld Lang Syne"
DATA "Tritone", "half an octave, restless and strange"
DATA "Fifth", "'Twinkle, twinkle' from the first to the second"
DATA "Minor sixth", "the first big jump in The Entertainer"
DATA "Major sixth", "'My Bon-' in My Bonnie Lies over the Ocean"
DATA "Minor seventh", "a whole tone less than an octave"
DATA "Major seventh", "a half tone less than an octave: it wants to go up"
DATA "Octave", "the same note again, only higher"
' In which order they join the test
DATA 12, 7, 4, 1, 5, 2, 3, 11, 9, 8, 10, 6

FUNCTION Again$
  ' A tap on the circles, or on the words "hear again" below, is like Space.
  IF PEN(1) < 460 AND PEN(2) > 90 AND PEN(2) < 250 THEN Again$ = " "
  IF PEN(1) > 264 AND PEN(1) < 460 AND PEN(2) >= 430 THEN Again$ = " "
END FUNCTION

SUB Ask (t$, shade)
  ' The line below the notes.
  LOCATE 24, 5: COLOR shade: PRINT t$; SPACE$(53 - LEN(t$));
END SUB

SUB Big (t$, x, y, size)
  ' Prints small in the corner and copies each dot as a box.
  COLOR 15: LOCATE 1, 1: PRINT t$
  FOR i = 0 TO LEN(t$) * 8 - 1
    FOR j = 0 TO 15
      IF POINT(i, j) > 0 THEN LINE (x + i * size, y + j * size)-(x + i * size + size - 2, y + j * size + size - 2), 9 + j \ 6, BF
    NEXT
  NEXT
  LOCATE 1, 1: PRINT SPACE$(LEN(t$))
END SUB

SUB DrawKeys (first, second)
  ' Two octaves of a piano, with the two notes of the question.
  ClearPanel
  FOR pass = 1 TO 2             ' The white keys, then the black ones on them
    white = 0
    FOR n = 0 TO 24
      black = INSTR("bdgik", CHR$(97 + n MOD 12)) > 0
      x = 54 + white * 26
      shade = 0
      IF n = first THEN shade = 3
      IF n = second THEN shade = 4
      IF pass = 1 AND NOT black THEN
        IF shade = 0 THEN shade = 15
        LINE (x, 264)-(x + 24, 344), shade, BF
      ELSEIF pass = 2 AND black THEN
        LINE (x - 9, 262)-(x + 7, 313), 0, BF
        IF shade > 0 THEN LINE (x - 7, 262)-(x + 5, 311), shade, BF
      END IF
      IF NOT black THEN white = white + 1
    NEXT
  NEXT
END SUB

SUB DrawScreen (t$)
  CLS
  Big t$, 34, 14, 3
  LINE (0, 74)-(639, 74), 8
  ShowNotes 0
  CIRCLE (150, 165), 58, 15: PAINT (150, 165), 1, 15
  CIRCLE (330, 165), 58, 15: PAINT (330, 165), 2, 15
  LOCATE 15, 17: COLOR 3: PRINT "first"
  LOCATE 15, 39: COLOR 4: PRINT "second"
  LINE (470, 86)-(612, 354), 8, B
  LOCATE 24, 60: COLOR 7: PRINT "Two right in a row"
  LOCATE 25, 60: PRINT "bring you a step on."
  ClearPanel
  heartsLeft = LIVES: good = 0
  ShowScore
END SUB

SUB ClearPanel
  LINE (30, 250)-(454, 354), 0, BF
  LINE (30, 250)-(454, 354), 8, B
END SUB

SUB DrawWaves (f1!, f2!)
  ' The two notes as waves. The nearer they are, the later they part.
  ClearPanel
  FOR x = 34 TO 450
    a! = (x - 34) / 416 * 6.2832 * 6
    y1 = 302 - SIN(a!) * 40
    y2 = 302 - SIN(a! * f2! / f1!) * 40
    IF x > 34 THEN
      LINE (x - 1, old1)-(x, y1), 3
      LINE (x - 1, old2)-(x, y2), 4
    END IF
    old1 = y1: old2 = y2
  NEXT
END SUB

FUNCTION Finished (won, line1$, line2$)
  ' The end of a test. Gives 1 if there shall be another one.
  Finished = 0
  IF leaving THEN leaving = 0: EXIT FUNCTION
  IF won THEN
    PLAY "MB T170 O3 L16 C E G > C E G L4 > C"
    Ask line1$, 14
  ELSE
    PLAY "MB T140 O2 L8 G E L2 C"
    Ask line1$, 12
  END IF
  LOCATE 26, 5: COLOR 7: PRINT line2$; SPACE$(53 - LEN(line2$));
  Foot "Enter", "once more", "Esc", "other test"
  DO
    k$ = INKEY$
    IF PEN(0) THEN              ' On "other test" or anywhere else
      IF PEN(1) > 172 AND PEN(1) < 330 AND PEN(2) >= 430 THEN k$ = CHR$(ESC) ELSE k$ = CHR$(13)
    END IF
  LOOP UNTIL k$ = CHR$(13) OR k$ = CHR$(ESC)
  IF k$ = CHR$(13) THEN Finished = 1
END FUNCTION

SUB Foot (a$, b$, c$, d$)
  LOCATE 29, 5: PRINT SPACE$(53);
  LOCATE 29, 5: COLOR 15: PRINT a$; : COLOR 7: PRINT " "; b$; "    ";
  COLOR 15: PRINT c$; : COLOR 7: PRINT " "; d$;
END SUB

SUB HigherLower
  DO
    DrawScreen "HIGHER OR LOWER"
    rung = 1: inRow = 0
    DO
      ShowSteps rung
      f1 = 420 + RND * 380
      up = INT(RND * 2)
      change! = 2 ^ (cents(rung) / 1200)
      IF up THEN f2 = f1 * change! ELSE f2 = f1 / change!
      IF f1 = f2 THEN f2 = f2 + up * 2 - 1
      Ask "Listen...", 11
      Foot CHR$(24) + " " + CHR$(25), "second is higher, lower", "Space", "hear again"
      PlayPair (f1), (f2)
      Ask "Is the second note higher or lower than the first?", 14
      DO
        k$ = INKEY$
        IF PEN(0) THEN
          k$ = Again$
          ' The words of the question are the answers, too.
          IF PEN(2) >= 350 AND PEN(2) < 420 AND PEN(1) < 440 THEN
            IF PEN(1) < 248 THEN k$ = CHR$(0) + "H" ELSE k$ = CHR$(0) + "P"
          END IF
        END IF
        IF k$ = " " THEN PlayPair (f1), (f2)
        IF k$ = CHR$(ESC) THEN leaving = 1
        IF k$ = CHR$(0) + "H" THEN answer = 1: EXIT DO
        IF k$ = CHR$(0) + "P" THEN answer = 0: EXIT DO
      LOOP UNTIL leaving
      IF leaving THEN EXIT DO

      DrawWaves (f1), (f2)
      t$ = "Lower"
      IF up THEN t$ = "Higher"
      t$ = t$ + ":" + STR$(f1) + " and" + STR$(f2) + " hertz."
      IF answer = up THEN
        ' Two right answers in a row lead to a finer step.
        good = good + 1: inRow = inRow + 1
        ShowScore
        Ask "Right! " + t$, 10
        Hold 1.1
        IF inRow = 2 THEN inRow = 0: rung = rung + 1
      ELSE
        heartsLeft = heartsLeft - 1: inRow = 0
        ShowScore
        SOUND 110, 5
        Ask "No. " + t$, 12
        Hold 2
        IF rung > 1 AND heartsLeft > 0 THEN rung = rung - 1
      END IF
      ClearPanel
    LOOP UNTIL heartsLeft = 0 OR rung > RUNGS OR leaving
    IF rung > RUNGS THEN
      t$ = "You heard even the finest step. A golden ear!"
      rung = RUNGS
      ShowSteps RUNGS + 1
      won = 1
    ELSE
      t$ = "The test is over: that was mistake number" + STR$(LIVES) + "."
      won = 0
    END IF
    more$ = "You came to a difference of" + STR$(cents(rung)) + " cents."
  LOOP WHILE Finished(won, t$, more$)
END SUB

SUB Hold (seconds!)
  ' Waits, and notices Esc meanwhile.
  t# = TIMER
  DO
    IF INKEY$ = CHR$(ESC) THEN leaving = 1
  LOOP WHILE TIMER < t# + seconds! AND TIMER >= t# AND leaving = 0
  early = PEN(0)                ' A tap counts as little now as the other keys
END SUB

FUNCTION Menu
  ' Gives the number of the test, or 0 to leave.
  DIM wave(640)
  CLS
  Big "EAR TEST", 128, 60, 6
  COLOR 7
  LOCATE 13, 23: PRINT "How finely can you hear? Two tests:"
  LOCATE 28, 21: COLOR 15: PRINT CHR$(24); CHR$(25); : COLOR 7: PRINT " choose     ";
  COLOR 15: PRINT "Enter"; : COLOR 7: PRINT " start     ";
  COLOR 15: PRINT "Esc"; : COLOR 7: PRINT " leave";
  choice = 1: shown = 0
  FOR x = 0 TO 639: wave(x) = 395: NEXT
  DO
    t# = TIMER
    IF choice <> shown THEN
      FOR i = 1 TO 2
        x1 = 144: y1 = 244 + (i - 1) * 64
        LINE (x1, y1)-(x1 + 352, y1 + 40), 0, BF
        IF i = choice THEN COLOR 15: shade = 14 ELSE COLOR 7: shade = 8
        LINE (x1, y1)-(x1 + 352, y1 + 40), shade, B
        LOCATE 17 + (i - 1) * 4, 24
        IF i = 1 THEN PRINT "Higher or lower: ever finer steps"
        IF i = 2 THEN PRINT "Name the interval: from two notes"
      NEXT
      shown = choice
    END IF
    ' A wave runs along below.
    turn! = turn! + .25
    FOR x = 0 TO 639 STEP 3
      PSET (x, wave(x)), 0
      wave(x) = 395 + SIN(x / 19 - turn!) * 18 * SIN(x / 203.7)
      PSET (x, wave(x)), 9 + choice
    NEXT
    k$ = INKEY$
    IF k$ = CHR$(0) + "H" OR k$ = CHR$(0) + "P" THEN choice = 3 - choice: SOUND 500 + choice * 100, 1
    IF PEN(0) AND PEN(1) > 120 AND PEN(1) < 520 AND PEN(2) > 232 AND PEN(2) < 360 THEN k$ = CHR$(48 + (PEN(2) - 168) \ 64)
    IF k$ = "1" OR k$ = "2" THEN choice = VAL(k$): k$ = CHR$(13)
    DO: LOOP WHILE TIMER < t# + .04 AND TIMER >= t#
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(ESC)
  IF k$ = CHR$(ESC) THEN choice = 0
  Menu = choice
END FUNCTION

SUB NameInterval
  DO
    DrawScreen "NAME THE INTERVAL"
    FOR i = 1 TO RUNGS: known(i) = 0: NEXT
    count = 3: inRow = 0
    FOR i = 1 TO count: known(order(i)) = 1: NEXT
    chosen = order(1)
    DO
      DO
        half = INT(RND * RUNGS) + 1
      LOOP UNTIL known(half) = 1 AND (half <> before OR RND < .2)
      before = half
      first = INT(RND * 12)
      f1! = 261.63 * 2 ^ (first / 12)
      f2! = 261.63 * 2 ^ ((first + half) / 12)
      ShowIntervals chosen
      Ask "Listen...", 11
      Foot CHR$(24) + CHR$(25) + " Enter", "choose and answer", "Space", "hear again"
      PlayPair f1!, f2!
      Ask "Which interval is it? Choose it on the right.", 14
      DO
        k$ = INKEY$
        IF PEN(0) THEN
          k$ = Again$
          IF PEN(1) >= 464 AND PEN(2) >= 90 AND PEN(2) < 330 THEN
            ' The known interval that is nearest. If it was chosen already, that is the answer.
            near = 99
            FOR i = 1 TO RUNGS
              far = ABS(PEN(2) - 120 - (RUNGS - i) * 16)
              IF known(i) AND far < near THEN near = far: found = i
            NEXT
            IF found = chosen THEN k$ = CHR$(13) ELSE chosen = found: ShowIntervals chosen
          END IF
        END IF
        SELECT CASE k$
          CASE CHR$(0) + "H", CHR$(0) + "P"
            IF k$ = CHR$(0) + "H" THEN move = 1 ELSE move = RUNGS - 1
            DO
              chosen = (chosen - 1 + move) MOD RUNGS + 1
            LOOP UNTIL known(chosen)
            ShowIntervals chosen
          CASE " ": PlayPair f1!, f2!
          CASE CHR$(ESC): leaving = 1
        END SELECT
      LOOP UNTIL leaving OR k$ = CHR$(13)
      IF leaving THEN EXIT DO

      DrawKeys first, first + half
      IF chosen = half THEN
        good = good + 1: inRow = inRow + 1
        ShowScore
        Ask "Right! " + gap$(half) + ":", 10
        ShowHint half
        Hold 1.6
        IF inRow = 2 THEN
          ' Two right answers in a row bring a new interval.
          inRow = 0: count = count + 1
          IF count <= RUNGS THEN
            known(order(count)) = 1
            chosen = order(count)
            ShowIntervals chosen
            Ask "New: " + gap$(chosen) + ". Listen to it:", 11
            ShowHint chosen
            DrawKeys 0, chosen
            PlayPair 261.63, 261.63 * 2 ^ (chosen / 12)
            Hold 1
          END IF
        END IF
      ELSE
        heartsLeft = heartsLeft - 1: inRow = 0
        ShowScore
        SOUND 110, 5
        chosen = half
        ShowIntervals chosen
        Ask "No, it was: " + gap$(half) + ".", 12
        ShowHint half
        Hold 1.2
        IF leaving = 0 THEN PlayPair f1!, f2!: Hold 1
      END IF
      ClearPanel
      LOCATE 26, 5: PRINT SPACE$(53);
    LOOP UNTIL heartsLeft = 0 OR count > RUNGS OR leaving
    won = 0
    t$ = "The test is over: that was mistake number" + STR$(LIVES) + "."
    IF count > RUNGS THEN won = 1: count = RUNGS: t$ = "You know them all. A golden ear!"
    more$ = "You had" + STR$(good) + " right, among" + STR$(count) + " intervals."
  LOOP WHILE Finished(won, t$, more$)
END SUB

SUB ShowHint (half)
  LOCATE 26, 5: COLOR 7: PRINT hint$(half); SPACE$(53 - LEN(hint$(half)));
END SUB

SUB PlayPair (f1!, f2!)
  SOUND 100, 0
  FOR i = 1 TO 2
    IF leaving THEN EXIT FOR
    ShowNotes i
    IF i = 1 THEN SOUND f1!, NOTETIME * 18.2 ELSE SOUND f2!, NOTETIME * 18.2
    Hold NOTETIME
    ShowNotes 0
    IF i = 1 THEN Hold .12
  NEXT
END SUB

SUB SetUp
  RESTORE Steps
  FOR i = 1 TO RUNGS: READ cents(i): NEXT
  FOR i = 1 TO RUNGS: READ gap$(i), hint$(i): NEXT
  FOR i = 1 TO RUNGS: READ order(i): NEXT
  PALETTE 0, 3 + 256 * 5 + 65536 * 12
  PALETTE 3, 63 + 256 * 50 + 65536 * 16      ' The first note
  PALETTE 4, 20 + 256 * 54 + 65536 * 63      ' The second note
  PALETTE 8, 20 + 256 * 24 + 65536 * 34
  PALETTE 9, 63 + 256 * 44 + 65536 * 16      ' Letters of the title
  PALETTE 10, 32 + 256 * 60 + 65536 * 30
  PALETTE 11, 24 + 256 * 54 + 65536 * 63
END SUB

SUB ShowIntervals (chosen)
  ' The ladder of the intervals: the known ones can be chosen.
  LOCATE 6, 63: COLOR 7: PRINT "Interval"
  FOR i = 1 TO RUNGS
    LOCATE 8 + RUNGS - i, 61
    IF i = chosen THEN
      COLOR 14: PRINT CHR$(16); " ";
    ELSE
      PRINT "  ";
    END IF
    IF known(i) THEN
      IF i <> chosen THEN COLOR 15
      PRINT gap$(i); SPACE$(14 - LEN(gap$(i)));
    ELSE
      COLOR 8: PRINT STRING$(LEN(gap$(i)), "."); SPACE$(14 - LEN(gap$(i)));
    END IF
  NEXT
END SUB

SUB ShowNotes (n)
  ' Lights circle 1 or 2, or none. The colour changes, nothing is drawn.
  PALETTE 1, 16 + 256 * 13 + 65536 * 10
  PALETTE 2, 7 + 256 * 15 + 65536 * 20
  IF n = 1 THEN PALETTE 1, 63 + 256 * 50 + 65536 * 16
  IF n = 2 THEN PALETTE 2, 20 + 256 * 54 + 65536 * 63
END SUB

SUB ShowScore
  LOCATE 3, 59: COLOR 7: PRINT "Right"; : COLOR 15: PRINT good;
  LOCATE 3, 70: COLOR 12
  FOR i = 1 TO LIVES
    IF i > heartsLeft THEN COLOR 8
    PRINT CHR$(3); " ";
  NEXT
END SUB

SUB ShowSteps (rung)
  ' The ladder of the differences.
  LOCATE 6, 63: COLOR 7: PRINT "Difference"
  FOR i = 1 TO RUNGS
    LOCATE 7 + i, 61
    COLOR 8
    IF i < rung THEN COLOR 10
    IF i = rung THEN COLOR 14
    IF i = rung THEN PRINT CHR$(16); " ";  ELSE PRINT "  ";
    PRINT USING "### cents"; cents(i);
    IF i < rung THEN PRINT " "; CHR$(251);  ELSE PRINT "  ";
  NEXT
END SUB
