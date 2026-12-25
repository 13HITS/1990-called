' Title: Drums
' Kind: Music
' About: Build a beat from notes and noises, sixteen steps in a circle.
' Keys: Arrows move, Space sets a step, Enter plays or stops, 1 to 6 load a beat, + - tempo. Esc leaves.
' Touch: Tap the steps and the buttons. To load a beat or clear in place of your own, tap twice.

' TO TRY: other notes, or a beat of your own, in the DATA further down.
DEFINT A-Z
CONST STEPS = 16
CONST ROWS = 12                 ' Eight notes, and below them four noises
CONST NOTES = 8
CONST SLICES = 12               ' A step is cut into this many bits of sound
CONST BUTTONS = 10
CONST SILENCE = 32767

DIM SHARED cell(ROWS, STEPS)    ' 1 where something sounds
DIM SHARED label$(ROWS), pitch!(ROWS)
DIM SHARED button$(BUTTONS), buttonAt(BUTTONS)
DIM SHARED row, col             ' The cursor. Row 13 is the row of buttons
DIM SHARED playing, tempo, beat$
DIM SHARED stepTime#            ' How long the step that was sent takes
DIM SHARED slice                ' How many slices of that step are used

RANDOMIZE TIMER
SetUp
LoadBeat 1
playing = 1
ShowButtons
row = 12: col = 1
ShowCursor 15

nextOne = 1                     ' The next step, and when it has to sound
nextTime# = TIMER
waiting = 0                     ' 1 when it was sent and doesn't sound yet
sounding = 0

DO
  k$ = UCASE$(INKEY$)
  IF PEN(0) THEN k$ = Touched$
  IF k$ <> "" THEN
    ShowCursor 0
    IF row > ROWS THEN last = BUTTONS ELSE last = STEPS
    SELECT CASE k$
      CASE CHR$(0) + "H": GoUp
      CASE CHR$(0) + "P": GoDown
      CASE CHR$(0) + "K": IF col > 1 THEN col = col - 1 ELSE col = last
      CASE CHR$(0) + "M": IF col < last THEN col = col + 1 ELSE col = 1
      CASE " ": IF row > ROWS THEN k$ = Pushed$(col) ELSE Toggle
      CASE CHR$(13): IF row > ROWS THEN k$ = Pushed$(col) ELSE k$ = "P"
    END SELECT

    ' These letters do the same as the buttons.
    SELECT CASE k$
      CASE "P"
        playing = 1 - playing
        IF sounding > 0 THEN ShowStep sounding, 0
        sounding = 0: waiting = 0
        nextOne = 1: nextTime# = TIMER
        SOUND 100, 0            ' A length of 0 means silence at once
        ShowButtons
      CASE "-", "_": IF tempo > 60 THEN tempo = tempo - 4: ShowState
      CASE "+", "=": IF tempo < 200 THEN tempo = tempo + 4: ShowState
      CASE "1", "2", "3", "4", "5", "6": LoadBeat VAL(k$)
      CASE "C": ClearAll
    END SELECT
    ShowCursor 15
  END IF

  IF playing THEN
    now# = TIMER
    IF ABS(now# - nextTime#) > 2 THEN nextTime# = now#
    IF waiting = 0 AND now# > nextTime# - .04 THEN
      ' Send a step a little before its time, so that there is never a gap.
      IF now# > nextTime# THEN nextTime# = now#
      SendStep nextOne
      waiting = 1
    END IF
    IF waiting = 1 AND now# >= nextTime# THEN
      IF sounding > 0 THEN ShowStep sounding, 0
      sounding = nextOne
      ShowStep sounding, 1
      nextOne = nextOne MOD STEPS + 1
      nextTime# = nextTime# + stepTime#
      waiting = 0
    END IF
  END IF
LOOP UNTIL k$ = CHR$(27)

SOUND 100, 0
SCREEN 0: WIDTH 80
PRINT "Keep the beat!"
END

' ---- The colours of the rows, then of the empty steps: red, green, blue ----
Colours:
DATA 63,28,55, 63,20,30, 63,32,10, 63,48,8, 44,58,12, 12,55,25, 10,52,55, 24,38,63
DATA 60,60,38, 54,40,63, 38,58,63, 63,42,34, 12,13,21, 18,19,30

' ---- The notes, as half tones above or below the A of 440 hertz ----
Tones:
DATA "High C", 3, "A", 0, "G", -2, "E", -5, "D", -7, "C", -9, "Low A", -12, "Low G", -14

' ---- Ready-made beats: a name, the tempo, and then rows up to an empty text.
' Rows 01 to 08 are the notes from high to low, 09 is the hat, 10 the clap,
' 11 the snare and 12 the kick. An x is a step that sounds.
Beats:
DATA "Night Drive", 120
DATA "02.......x.......x", "03.....x.......x..", "04..x.......x....."
DATA "06......x.......x.", "07x..x....x..x....", "09..x...x...x...x."
DATA "11....x.......x...", "12x...x...x...x...", ""

DATA "Big Room Rock", 104
DATA "03..............x.", "05........x..x....", "06x..x..x........."
DATA "09x.x.x.x.x.x.x.x.", "11....x.......x..x", "12x......xx.x.....", ""

DATA "Music Box", 92
DATA "01x.......x.......", "02..x.......x.....", "03....x...x...x.x."
DATA "04..x...x.....x...", "05......x...x.....", "06x...x...x...x...", ""

DATA "Carnival", 112
DATA "02x.......x.......", "03......x.......x.", "04...x.......x...."
DATA "09.x..x..x.x.x..x.", "10x..x..x...x.x...", "12x..xx..xx..xx..x", ""

DATA "Broken Robot", 140
DATA "01...x............", "06......x...x.....", "08x...........x..."
DATA "09x.x.x.x.x.x.x.x.", "10...............x", "11....x..x.x..x..x"
DATA "12x.x.......xx....", ""

DATA "Starship", 132
DATA "01...x...x.......x", "02...........x....", "03..x...x...x...x."
DATA "04.x...x...x...x..", "06x...x...x...x...", "09....x.......x..."
DATA "12x.......x.......", ""

FUNCTION CellX (c)
  ' The left side of a step. There is a wider gap after every fourth one.
  CellX = 84 + (c - 1) * 32 + ((c - 1) \ 4) * 6
END FUNCTION

SUB ClearAll
  FOR r = 1 TO ROWS
    FOR c = 1 TO STEPS
      IF cell(r, c) THEN cell(r, c) = 0: DrawCell r, c, 0
    NEXT
  NEXT
  beat$ = "Your own beat"
  ShowState
END SUB

SUB DrawCell (r, c, lit)
  ' lit is 1 while this step sounds.
  x = CellX(c): y = 40 + (r - 1) * 32
  IF cell(r, c) THEN
    IF lit THEN shade = 15 ELSE shade = r
  ELSE
    IF lit THEN shade = 0 ELSE shade = 13 + (c - 1) \ 4 MOD 2
  END IF
  LINE (x + 2, y + 2)-(x + 28, y + 28), shade, BF
END SUB

SUB GoDown
  IF row > ROWS THEN EXIT SUB
  row = row + 1
  IF row > ROWS THEN
    ' From the steps to the button below.
    x = CellX(col) + 15
    col = 1
    FOR i = 2 TO BUTTONS
      IF (buttonAt(i) - 1) * 8 <= x THEN col = i
    NEXT
  END IF
END SUB

SUB GoUp
  IF row = 1 THEN EXIT SUB
  IF row > ROWS THEN
    ' From a button to the step above.
    x = (buttonAt(col) - 1) * 8 + LEN(button$(col)) * 4
    col = 1
    FOR i = 2 TO STEPS
      IF CellX(i) <= x THEN col = i
    NEXT
  END IF
  row = row - 1
END SUB

SUB LoadBeat (n)
  FOR r = 1 TO ROWS
    FOR c = 1 TO STEPS
      cell(r, c) = 0
    NEXT
  NEXT
  RESTORE Beats
  FOR i = 1 TO n
    READ beat$, tempo
    DO
      READ part$
      IF i = n AND part$ <> "" THEN
        r = VAL(LEFT$(part$, 2))
        FOR c = 1 TO STEPS
          IF MID$(part$, c + 2, 1) = "x" THEN cell(r, c) = 1
        NEXT
      END IF
    LOOP UNTIL part$ = ""
  NEXT
  FOR r = 1 TO ROWS
    FOR c = 1 TO STEPS
      DrawCell r, c, 0
    NEXT
  NEXT
  ShowState
END SUB

SUB Noise (r)
  ' A noise is made of very short sounds: falling ones for the kick, wild ones
  ' for the snare and the clap, a high one for the hat.
  SELECT CASE r
    CASE 9: Sing 6500 + RND * 2500, 1
    CASE 10: Sing 1000 + RND * 800, 1: Sing 1800 + RND * 1500, 1
    CASE 11: FOR i = 1 TO 3: Sing 300 + RND * 2500, 1: NEXT
    CASE 12: Sing 170, 1: Sing 110, 1: Sing 60, 1
  END SELECT
END SUB

FUNCTION Pushed$ (b)
  ' The key that does the same as button b.
  Pushed$ = MID$("P-+123456C", b, 1)
END FUNCTION

SUB SendStep (c)
  ' The loudspeaker of a PC knows only one sound at a time. So the noises of a
  ' step come first, one by one, and its notes take turns in what is left.
  slice = 0
  stepTime# = 15 / tempo        ' Four steps in a beat
  FOR r = NOTES + 1 TO ROWS
    IF cell(r, c) THEN Noise r
  NEXT
  many = 0
  FOR r = 1 TO NOTES
    many = many + cell(r, c)
  NEXT
  IF many > 0 THEN
    size = 2                    ' How long a turn is
    IF many = 1 THEN size = SLICES - 1 - slice
    DO
      FOR r = NOTES TO 1 STEP -1
        IF cell(r, c) = 1 AND slice + size <= SLICES THEN Sing pitch!(r), size
      NEXT
    LOOP UNTIL slice + size > SLICES
  END IF
  IF slice < SLICES THEN Sing SILENCE, SLICES - slice
END SUB

SUB SetUp
  SCREEN 12
  PEN ON
  RESTORE Colours
  FOR i = 1 TO 14
    READ red, green, blue
    PALETTE i, red + 256 * green + 65536 * blue
  NEXT
  PALETTE 0, 3 + 256 * 4 + 65536 * 10
  RESTORE Tones
  FOR i = 1 TO NOTES
    READ label$(i), half
    pitch!(i) = 440 * 2 ^ (half / 12)
  NEXT
  label$(9) = "Hat": label$(10) = "Clap": label$(11) = "Snare": label$(12) = "Kick"
  FOR i = 1 TO ROWS
    COLOR i
    LOCATE i * 2 + 2, 10 - LEN(label$(i)): PRINT label$(i);
  NEXT

  button$(1) = "Play": button$(2) = "Slower": button$(3) = "Faster"
  FOR i = 4 TO 9: button$(i) = LTRIM$(STR$(i - 3)): NEXT
  button$(10) = "Clear"
  at = 13
  FOR i = 1 TO BUTTONS
    buttonAt(i) = at
    at = at + LEN(button$(i)) + 3
    IF i = 3 OR i = 9 THEN at = at + 1
  NEXT

  LOCATE 1, 12: COLOR 15: PRINT "D R U M S"
  LOCATE 30, 12: COLOR 15: PRINT "Arrows";
  COLOR 8: PRINT " move   ";
  COLOR 15: PRINT "Space";
  COLOR 8: PRINT " sets a step   ";
  COLOR 15: PRINT "Enter";
  COLOR 8: PRINT " plays or stops   ";
  COLOR 15: PRINT "Esc";
  COLOR 8: PRINT " leaves";
END SUB

SUB ShowButtons
  button$(1) = "Play"
  IF playing THEN button$(1) = "Stop"
  FOR i = 1 TO BUTTONS
    COLOR 9
    IF i > 3 AND i < 10 THEN COLOR 5
    LOCATE 28, buttonAt(i): PRINT button$(i);
    x = (buttonAt(i) - 1) * 8
    LINE (x - 6, 429)-(x + LEN(button$(i)) * 8 + 5, 450), 14, B
  NEXT
END SUB

SUB ShowCursor (shade)
  IF row <= ROWS THEN
    x = CellX(col): y = 40 + (row - 1) * 32
    LINE (x, y)-(x + 30, y + 30), shade, B
    LINE (x + 1, y + 1)-(x + 29, y + 29), shade, B
  ELSE
    x = (buttonAt(col) - 1) * 8 - 6
    wide = LEN(button$(col)) * 8 + 11
    IF shade = 0 THEN shown = 14 ELSE shown = shade
    LINE (x, 429)-(x + wide, 450), shown, B
    LINE (x - 1, 428)-(x + wide + 1, 451), shade, B
  END IF
END SUB

SUB ShowState
  LOCATE 1, 30: COLOR 10: PRINT beat$; SPACE$(20 - LEN(beat$));
  LOCATE 1, 61: COLOR 4: PRINT USING "### beats/minute"; tempo;
END SUB

SUB ShowStep (c, lit)
  FOR r = 1 TO ROWS
    DrawCell r, c, lit
  NEXT
  IF lit THEN shade = 15 ELSE shade = 0
  LINE (CellX(c) + 2, 33)-(CellX(c) + 28, 36), shade, BF
END SUB

SUB Sing (p!, many)
  ' Sends one sound that takes this many slices of the step.
  SOUND p!, many * stepTime# / SLICES * 18.2
  slice = slice + many
END SUB

SUB Toggle
  cell(row, col) = 1 - cell(row, col)
  DrawCell row, col, 0
  IF playing = 0 AND cell(row, col) = 1 THEN
    stepTime# = 15 / tempo
    IF row > NOTES THEN Noise row ELSE Sing pitch!(row), SLICES
  END IF
  IF beat$ <> "Your own beat" THEN beat$ = "Your own beat": ShowState
END SUB

FUNCTION Touched$
  ' Puts the cursor where a finger was, and gives the key that does the rest.
  x = PEN(1): y = PEN(2)
  IF y < 30 OR y > 463 THEN EXIT FUNCTION
  ShowCursor 0
  before = row * 100 + col
  row = (y - 40) \ 32 + 1
  IF row <= ROWS THEN
    col = 1
    FOR i = 2 TO STEPS
      IF CellX(i) <= x THEN col = i
    NEXT
    Touched$ = " "
  ELSE
    row = ROWS + 1: col = 1
    FOR i = 2 TO BUTTONS
      IF (buttonAt(i) - 1) * 8 - 12 <= x THEN col = i
    NEXT
    ' A beat of your own doesn't go away by mistake: that takes a second tap.
    IF col < 4 OR beat$ <> "Your own beat" OR before = row * 100 + col THEN Touched$ = " " ELSE Touched$ = "?"
  END IF
END FUNCTION
