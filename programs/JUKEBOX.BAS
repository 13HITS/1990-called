' Title: Jukebox
' Kind: Music
' About: Eighteen famous old tunes, with lamps that dance to them.
' Keys: Up and Down choose, Enter plays, Space stops, Left and Right change the speed. Esc leaves.
' Touch: Tap a tune to play it, and the record to stop. Buttons: left, right

' TO TRY: add a tune of your own. Put it with the others at the end of this
' file and make TUNES one more. The notes are written as PLAY wants them; the
' bars | are only there to make them easier to read.
DEFINT A-Z
CONST TUNES = 18
CONST BARS = 32                 ' Columns of lights, one for each half tone
CONST BLOCKS = 13               ' How many lights are in a column
CONST LOWEST = 33               ' The note of the first column

DIM SHARED title$(TUNES), maker$(TUNES), music$(TUNES)
DIM SHARED level!(BARS + 1), lit(BARS + 1)
DIM SHARED tubes(3), disc(2)

' What is playing: the text of the tune, how far we are, and how PLAY is set.
DIM SHARED tune$, place, octave, normal, usual, tempo, speed
DIM SHARED sent, heard, pitch(15), seconds!(15), over#
DIM SHARED playing, chosen     ' Numbers of tunes; playing is 0 when it is quiet

FOR i = 1 TO TUNES
  READ title$(i), maker$(i)
  DO
    READ part$
    music$(i) = music$(i) + part$ + " "
  LOOP UNTIL part$ = ""
NEXT

SCREEN 9
PEN ON                          ' A tap or a click arrives as the touch of a light pen
SetColours
DrawBox
LOCATE 2, 43: COLOR 14: PRINT "J U K E B O X"
LOCATE 2, 60: COLOR 9: PRINT "pick a tune"
FOR i = 1 TO TUNES
  ShowRow i
NEXT
LOCATE 23, 43: COLOR 15: PRINT CHR$(24); CHR$(25);
COLOR 11: PRINT " choose   ";
COLOR 15: PRINT "Enter";
COLOR 11: PRINT " play   ";
COLOR 15: PRINT "Space";
COLOR 11: PRINT " stop";
LOCATE 24, 43: COLOR 15: PRINT CHR$(27); CHR$(26);
COLOR 11: PRINT " speed    ";
COLOR 15: PRINT "Esc";
COLOR 11: PRINT " leave";

speed = 100: ShowSpeed
chosen = 1
StartTune chosen

DO
  t# = TIMER
  k$ = UCASE$(INKEY$)
  before = chosen
  IF PEN(0) THEN
    IF PEN(7) < 40 THEN
      k$ = " "
    ELSEIF PEN(6) >= 4 AND PEN(6) < 4 + TUNES THEN
      chosen = PEN(6) - 3: k$ = CHR$(13)
    END IF
  END IF
  SELECT CASE k$
    CASE CHR$(0) + "H": chosen = chosen - 1
    CASE CHR$(0) + "P": chosen = chosen + 1
    CASE CHR$(0) + "K": IF speed > 50 THEN speed = speed - 10: ShowSpeed
    CASE CHR$(0) + "M": IF speed < 200 THEN speed = speed + 10: ShowSpeed
    CASE CHR$(13): StartTune chosen
    CASE " ": IF playing THEN StopTune ELSE StartTune chosen
  END SELECT
  IF chosen < 1 THEN chosen = TUNES
  IF chosen > TUNES THEN chosen = 1
  IF chosen <> before THEN ShowRow before: ShowRow chosen

  IF playing THEN
    SendNotes
    ' PLAY(0) says how many notes still wait, so this one sounds now:
    now = sent - PLAY(0)
    IF now <> heard THEN heard = now: DanceTo now
    IF TIMER > over# OR TIMER < over# - 1000 THEN
      ' The tune is over. Go on with the next one, as a jukebox does.
      before = playing
      coming = playing MOD TUNES + 1
      IF chosen = playing THEN chosen = coming
      StartTune coming
      ShowRow before
    END IF
    turn = (turn + 1) MOD 3
    IF turn = 0 THEN SpinDisc
  END IF
  DrawBars
  DO: LOOP WHILE TIMER < t# + .035 AND TIMER >= t#
LOOP UNTIL k$ = CHR$(27)

SOUND 100, 0                    ' Silence
SCREEN 0: WIDTH 80
PRINT "Thank you for the music!"
END

' ---- The tunes: a title, who made it, and the notes up to an empty text ----

DATA "Ode to Joy", "Beethoven, 1824"
DATA "T138 O3 L4 B B > C D | D C < B A | G G A B | B. A8 A2"
DATA "| B B > C D | D C < B A | G G A B | A. G8 G2"
DATA "| A A B G | A B8 > C8 < B G | A B8 > C8 < B A | G A D B2"
DATA "| B > C D | D C < B A | G G A B | A. G8 G2", ""

DATA "For Elise", "Beethoven, 1810"
DATA "T72 O4 L16 E D# | E D# E < B > D C | < A8 P16 C E A | B8 P16 E G# B"
DATA "| > C8 P16 < E > E D# | E D# E < B > D C | < A8 P16 C E A"
DATA "| B8 P16 E > C < B | A4 > E D# | E D# E < B > D C | < A8 P16 C E A"
DATA "| B8 P16 E G# B | > C8 P16 < E > E D# | E D# E < B > D C"
DATA "| < A8 P16 C E A | B8 P16 E > C < B | A8 P16 B > C D"
DATA "| E8. < G > F E | D8. < F > E D | C8. < E > D C | < B8 E E > E < E"
DATA "| > E E > E < D# E D# | E D# E D# E D# | E D# E < B > D C"
DATA "| < A8 P16 C E A | B8 P16 E G# B | > C8 P16 < E > E D#"
DATA "| E D# E < B > D C | < A8 P16 C E A | B8 P16 E > C < B | A4.", ""

DATA "Turkish March", "Mozart, 1784"
DATA "T126 O3 L16 B A G# A | > C8 P8 D C < B > C | E8 P8 F E D# E"
DATA "| B A G# A B A G# A | > C4 < A8 > C8 | < B8 A8 G8 A8 | B8 A8 G8 A8"
DATA "| B8 A8 G8 F#8 | E4 < B A G# A | > C8 P8 D C < B > C | E8 P8 F E D# E"
DATA "| B A G# A B A G# A | > C4 < A8 > C8 | < B8 A8 G8 A8 | B8 A8 G8 A8"
DATA "| B8 A8 G8 F#8 | E4 E8 F8 | G8 G8 A G F E | D4 E8 F8"
DATA "| G8 G8 A G F E | D4 C8 D8 | E8 E8 F E D C | < B4 > C8 D8"
DATA "| E8 E8 F E D C | < B4 B A G# A | > C8 P8 D C < B > C"
DATA "| E8 P8 F E D# E | B A G# A B A G# A | > C4 < A8 B8"
DATA "| > C8 < B8 A8 G#8 | A8 E8 F8 D8 | C4 < B4 | A4 > A8 B8"
DATA "| > C#4 < A8 B8 | > C#8 < B8 A8 G#8 | F#8 G#8 A8 B8 | G#8 E8 A8 B8"
DATA "| > C#4 < A8 B8 | > C#8 < B8 A8 G#8 | F#8 B8 G#8 E8 | A4", ""

DATA "The Entertainer", "Joplin, 1902"
DATA "T76 O5 L16 D E C < A8 B G8 | D E C < A8 B G8 | D E C < A8 B A A-"
DATA "| G8 P8 > G8 D D# | E > C8 < E > C8 < E > C4. C D D#"
DATA "| E C D E8 < B > D8 | C4. < D D# | E > C8 < E > C8 < E > C4.. < A G"
DATA "| F# A > C E8 D C < A | > D4. < D D#"
DATA "| E > C8 < E > C8 < E > C4. C D D# | E C D E8 < B > D8 | C4. C D"
DATA "| E C D E8 C D C | E C D E8 C D C | E C D E8 < B > D8 | C4 P8 > C8", ""

DATA "Minuet in G", "Petzold, 1725"
DATA "T126 O4 L8 D4 < G A B > C | D4 < G4 G4 | > E4 C D E F# | G4 < G4 G4"
DATA "| > C4 D C < B A | B4 > C < B A G | F#4 G A B G | A2."
DATA "| > D4 < G A B > C | D4 < G4 G4 | > E4 C D E F# | G4 < G4 G4"
DATA "| > C4 D C < B A | B4 > C < B A G | A4 B A G F# | G2."
DATA "| > B4 G A B G | A4 D E F# D | G4 E F# G D | C#4 < B > C# < A4"
DATA "| A B > C# D E F# | G4 F#4 E4 | F#4 < A4 > C#4 | D2."
DATA "| D4 < G F# G4 | > E4 < G F# G4 | > D4 C4 < B4 | A G F# G A4"
DATA "| D E F# G A B | > C4 < B4 A4 | B > D < G4 F#4 | G2.", ""

DATA "Canon in D", "Pachelbel, c. 1690"
DATA "T84 O4 L4 F# E D C# | < B A B > C# | D C# < B A | G F# G E"
DATA "| L8 D F# A G F# D F# E | D < B > D A G B A G"
DATA "| F# D E > C# D F# A < A | B G A F# D > D D. C#16"
DATA "| L16 A8 F# G A8 F# G A < A B > C# D E F# G"
DATA "| F#8 D E F#8 < F# G A B A G A F# G A"
DATA "| G8 B A G8 F# E F# E D E F# G A B"
DATA "| G8 B A B8 > C# D < A B > C# D E F# G A"
DATA "| L4 F# E D C# | < B A B > C# | D1", ""

DATA "Mountain King", "Grieg, 1875"
DATA "T112 O2 L8 A B > C D E C E4 | D# < B > D#4 D < A# > D4"
DATA "| < A B > C D E C E A | G E C E G2 | E F# G# A B G# B4"
DATA "| > C < G# > C4 < B G# B4 | E F# G# A B G# B4 | > C < G# > C4 < B2"
DATA "| T160 O3 A B > C D E C E4 | D# < B > D#4 D < A# > D4"
DATA "| < A B > C D E C E A | G E C E G2 | E F# G# A B G# B4"
DATA "| > C < G# > C4 < B G# B4 | E F# G# A B G# B4 | > C < G# > C4 < B2"
DATA "| T230 O3 A B > C D E C E4 | D# < B > D#4 D < A# > D4"
DATA "| < A B > C D E C E A | G E C E A2", ""

DATA "William Tell", "Rossini, 1829"
DATA "T150 O3 L16 B B | B8 B B B8 B B | > E8 F#8 G#8 < B B"
DATA "| B8 B B B8 > E G# | F#8 D#8 < B8 B B | B8 B B B8 B B"
DATA "| > E8 F#8 G#8 E G# | B4 P16 A G# F# | E8 G#8 E8 < B B"
DATA "| B8 B B B8 B B | > E8 F#8 G#8 < B B | B8 B B B8 > E G#"
DATA "| F#8 D#8 < B8 B B | B8 B B B8 B B | > E8 F#8 G#8 E G#"
DATA "| B4 P16 A G# F# | E8 G#8 E8 < B B"
DATA "| T172 B8 B B B8 B B | > E8 F#8 G#8 < B B | B8 B B B8 > E G#"
DATA "| F#8 D#8 < B8 B B | B8 B B B8 B B | > E8 F#8 G#8 E G#"
DATA "| B4 P16 A G# F# | E8 G#8 E4", ""

DATA "Can-Can", "Offenbach, 1858"
DATA "T152 O3 L8 C2 | D F E D | G4 G4 | G A E F | D4 D4 | D F E D"
DATA "| C > C < B A | G F E D | > C2 | D F E D | G4 G4 | G A E F | D4 D4"
DATA "| D F E D | C > C < B A | G F E D | T168 C2 | D F E D | G4 G4"
DATA "| G A E F | D4 D4 | D F E D | C > C < B A | G F E D | C4 > C4", ""

DATA "The Blue Danube", "Strauss, 1866"
DATA "T172 O3 L4 C | C E G | G2 > G | G P4 E | E P4 < C | C E G | G2 > G"
DATA "| G P4 F | F P4 << B | B > D A | A2 > A | A P4 F | F P4 << B"
DATA "| B > D A | A2 > A | A P4 E | E P4 < C | C E G | > C2 > C"
DATA "| C P4 < G | G P4 < C | C E G | > C2 > C | C P4 < A | A P4 < D"
DATA "| D F A | A2. | A F# G | > E2. | E C < E | E2 D | A2 G | C2", ""

DATA "Joy of Man's Desiring", "Bach, 1723"
DATA "T108 O3 L8 P8 G A | B > D C C E D D G F# | G D < B G A B > C D E"
DATA "| D C < B A B G F# G A | D F# A > C < B A B G A"
DATA "| B > D C C E D D G F# | G D < B G A B E > D C"
DATA "| < B A G D G F# G G A | B > D C C E D D G F#"
DATA "| G D < B G A B > C D E | D C < B A B G F# G A"
DATA "| D F# A > C < B A B G A | B > D C C E D D G F#"
DATA "| G D < B G A B E > D C | < B A G D G F# G4.", ""

DATA "Greensleeves", "England, 1580"
DATA "T132 O3 L8 A | > C4 D E. F#16 E | D4 < B G. A16 B | > C4 < A A. G#16 A"
DATA "| B4 G# E4 A | > C4 D E. F#16 E | D4 < B G. A16 B"
DATA "| > C. < B16 A G#. F#16 G# | A4. A4. | > G4. G. F#16 E"
DATA "| D4 < B G. A16 B | > C4 < A A. G#16 A | B4 G# E4."
DATA "| > G4. G. F#16 E | D4 < B G. A16 B | > C. < B16 A G#. F#16 G#"
DATA "| A4. A4.", ""

DATA "Oh! Susanna", "Foster, 1848"
DATA "T208 O3 L4 G8 A8 | B > D D. E8 | D < B G. A8 | B B A G | A2. G8 A8"
DATA "| B > D D. E8 | D < B G. A8 | B B A A | G2. G8 A8"
DATA "| B > D D. E8 | D < B G. A8 | B B A G | A2. G8 A8"
DATA "| B > D D. E8 | D < B G. A8 | B B A A | G1 | > C2 C2 | E E2 E"
DATA "| D D < B G | A2. G8 A8 | B > D D. E8 | D < B G. A8 | B B A A | G1", ""

DATA "When the Saints", "America, old"
DATA "T192 O3 L4 P4 G B > C | D1 | P4 < G B > C | D1 | P4 < G B > C"
DATA "| D2 < B2 | G2 B2 | A1 | P4 B B A | G2. G | B2 > D D | D C1"
DATA "| P4 < B > C | D2 < B2 | G2 A2 | G1", ""

DATA "Drunken Sailor", "Sea shanty, old"
DATA "T208 O3 L4 A A8 A8 A A8 A8 | A D F A | G G8 G8 G G8 G8 | G C E G"
DATA "| A A8 A8 A A8 A8 | A B > C D | C < A G E | D2 D2"
DATA "| A2 A. A8 | A D F A | G2 G. G8 | G C E G"
DATA "| A2 A. A8 | A B > C D | C < A G E | D2 D2", ""

DATA "Swan Lake", "Tchaikovsky, 1876"
DATA "T92 O4 L8 F#2 < B > C# D E | F#4. D F#4. D | F#4. < B > D < B G > D"
DATA "| < B2 P8 > E D C# | F#2 < B > C# D E | F#4. D F#4. D"
DATA "| F#4. < B > D < B G > D | < B1", ""

DATA "Cradle Song", "Brahms, 1868"
DATA "T88 O3 L8 E E | G4. E E4 | G2 E G | > C4 < B4. A | A4 G4 D E"
DATA "| F4 D4 D E | F2 D F | B A G4 B4 | > C2 < C C | > C2 < A F"
DATA "| G2 E C | F4 G4 A4 | G2 C C | > C2 < A F | G2 E C | F4 E4 D4"
DATA "| C2", ""

DATA "Auld Lang Syne", "Scotland, 1788"
DATA "T108 O3 L4 C | F. F8 F A | G. F8 G A | F. F8 A > C | D2. D"
DATA "| C. < A8 A F | G. F8 G A | F. D8 D C | F2. > D | C. < A8 A F"
DATA "| G. F8 G > D | C. < A8 A > C | D2. D | C. < A8 A F | G. F8 G A"
DATA "| F. D8 D C | F1", ""

' The corners of the cabinet's edge, from below on the left to below on the right
Edge:
DATA 28, 310, 28, 60, 70, 60, 70, 42, 110, 42, 110, 24
DATA 210, 24, 210, 42, 250, 42, 250, 60, 292, 60, 292, 310, 0, 0

SUB DanceTo (n)
  ' Note n starts to sound: the lights move on by one, its column jumps up.
  FOR i = 0 TO 3
    PALETTE i + 1, tubes((i + n) MOD 4)
  NEXT
  p = pitch(n MOD 16)
  IF p < 0 THEN EXIT SUB        ' A rest
  b = p - LOWEST + 1
  Raise b, 1
  Raise b - 1, .65
  Raise b + 1, .65
  Raise b - 2, .3
  Raise b + 2, .3
  Raise b - 12, .5              ' The octaves below and above
  Raise b + 12, .5
  LINE (56, 306)-(56 + 208! * place / LEN(tune$), 309), 14, BF
END SUB

SUB DrawBars
  ' Every column falls a little. Only the lights that change are drawn.
  FOR b = 1 TO BARS
    IF level!(b) > 0 THEN level!(b) = level!(b) - .035
    IF level!(b) < 0 THEN level!(b) = 0
    want = level!(b) * BLOCKS
    IF want <> lit(b) THEN
      x = 49 + b * 7 - 7
      FOR i = lit(b) + 1 TO want
        c = 10
        IF i > BLOCKS * .5 THEN c = 14
        IF i > BLOCKS * .8 THEN c = 12
        LINE (x, 300 - i * 7)-(x + 5, 304 - i * 7), c, BF
      NEXT
      FOR i = want + 1 TO lit(b)
        LINE (x, 300 - i * 7)-(x + 5, 304 - i * 7), 0, BF
      NEXT
      lit(b) = want
    END IF
  NEXT
END SUB

SUB DrawBox
  ' The cabinet, built in steps like a tower
  LINE (100, 14)-(220, 60), 8, BF
  LINE (60, 32)-(260, 60), 8, BF
  LINE (18, 50)-(302, 318), 8, BF
  LINE (8, 319)-(312, 334), 9, BF
  LINE (8, 334)-(312, 338), 8, BF

  ' A row of lamps runs along its edge. They have four colours in turn, which
  ' change places later on.
  RESTORE Edge
  READ x, y
  DO
    READ toX, toY
    IF toX = 0 THEN EXIT DO
    LINE (x, y)-(toX, toY), 9
    DO UNTIL x = toX AND y = toY
      IF done MOD 14 = 0 THEN
        LINE (x - 5, y - 2)-(x + 5, y + 2), lamp MOD 4 + 1, BF
        LINE (x - 3, y - 4)-(x + 3, y + 4), lamp MOD 4 + 1, BF
        lamp = lamp + 1
      END IF
      done = done + 1
      x = x + SGN(toX - x): y = y + SGN(toY - y)
    LOOP
  LOOP

  ' The record. Its sectors have three colours, and SpinDisc moves them on.
  CIRCLE (160, 106), 66, 15
  FOR a! = 0 TO 6.283 STEP .0045
    c = INT(a! * 24 / 6.2833) MOD 3 + 5
    LINE (160, 106)-(160 + COS(a!) * 63, 106 - SIN(a!) * 63 * .73), c
  NEXT
  FOR r = 28 TO 60 STEP 8
    CIRCLE (160, 106), r, 0
  NEXT
  CIRCLE (160, 106), 20, 12: PAINT (160, 106), 12, 12
  CIRCLE (160, 106), 3, 0: PAINT (160, 106), 0, 0

  LINE (44, 161)-(276, 201), 0, BF
  LINE (44, 161)-(276, 201), 9, B
  LINE (44, 206)-(276, 313), 0, BF
  LINE (44, 206)-(276, 313), 9, B
END SUB

FUNCTION NextNote$
  ' Takes one note from the tune, with all that stands before it, and works
  ' out its pitch and how long it lasts.
  part$ = ""
  DO WHILE place <= LEN(tune$)
    c$ = MID$(tune$, place, 1)
    place = place + 1
    SELECT CASE c$
      CASE " ", "|"
      CASE ">": octave = octave + 1: part$ = part$ + ">"
      CASE "<": octave = octave - 1: part$ = part$ + "<"
      CASE "O": octave = Number: part$ = part$ + "O" + LTRIM$(STR$(octave))
      CASE "L": normal = Number: part$ = part$ + "L" + LTRIM$(STR$(normal))
      CASE "T": usual = Number: part$ = part$ + TempoText$
      CASE "A" TO "G", "P"
        from = place - 1
        p = -1
        IF c$ <> "P" THEN
          p = VAL(MID$("09110002040507", (ASC(c$) - 65) * 2 + 1, 2)) + octave * 12
        END IF
        IF MID$(tune$, place, 1) = "#" THEN p = p + 1: place = place + 1
        IF MID$(tune$, place, 1) = "-" THEN p = p - 1: place = place + 1
        l = Number
        IF l = 0 THEN l = normal
        s! = 240 / tempo / l
        more! = s! / 2
        DO WHILE MID$(tune$, place, 1) = "."
          s! = s! + more!: more! = more! / 2
          place = place + 1
        LOOP
        sent = sent + 1
        pitch(sent MOD 16) = p
        seconds!(sent MOD 16) = s!
        NextNote$ = part$ + MID$(tune$, from, place - from)
        EXIT FUNCTION
    END SELECT
  LOOP
  NextNote$ = ""
END FUNCTION

FUNCTION Number
  ' The number at this place of the tune, or 0 if there isn't one.
  n = 0
  DO WHILE INSTR("0123456789", MID$(tune$, place, 1)) > 0 AND place <= LEN(tune$)
    n = n * 10 + VAL(MID$(tune$, place, 1))
    place = place + 1
  LOOP
  Number = n
END FUNCTION

SUB Raise (b, how!)
  IF b < 1 OR b > BARS THEN EXIT SUB
  IF level!(b) < how! THEN level!(b) = how!
END SUB

SUB SendNotes
  ' Keep two notes waiting: enough to have no gaps, few enough to stop at once.
  DO WHILE PLAY(0) < 2
    n$ = NextNote$
    IF n$ = "" THEN EXIT DO
    IF over# < TIMER THEN over# = TIMER
    PLAY "MB" + n$
    over# = over# + seconds!(sent MOD 16)
  LOOP
END SUB

SUB SetColours
  ' Numbers from 0 to 63: 1, 2 and 4 are blue, green and red, and 8, 16 and 32
  ' are a dim blue, green and red that you can add to them.
  PALETTE 0, 8                  ' The room: night blue
  PALETTE 8, 32                 ' The box: dark red wood
  PALETTE 9, 38                 ' Its edges: brass
  PALETTE 10, 18
  PALETTE 11, 59
  PALETTE 12, 36
  PALETTE 14, 54
  tubes(0) = 36: tubes(1) = 38: tubes(2) = 54: tubes(3) = 45
  disc(0) = 0: disc(1) = 56: disc(2) = 0
  FOR i = 0 TO 3: PALETTE i + 1, tubes(i): NEXT
  FOR i = 0 TO 2: PALETTE i + 5, disc(i): NEXT
END SUB

SUB ShowRow (i)
  LOCATE i + 3, 41
  IF i = playing THEN
    COLOR 14: PRINT CHR$(14);
  ELSE
    PRINT " ";
  END IF
  IF i = chosen THEN COLOR 15: PRINT CHR$(16);  ELSE COLOR 11: PRINT " ";
  PRINT title$(i);
  IF i = chosen THEN COLOR 14 ELSE COLOR 9
  LOCATE i + 3, 80 - LEN(maker$(i)): PRINT maker$(i);
END SUB

SUB ShowSpeed
  LOCATE 24, 71: COLOR 14: PRINT USING "###%"; speed;
  IF playing THEN PLAY "MB" + TempoText$    ' It counts from the next note on
END SUB

SUB SpinDisc STATIC
  turn = (turn + 1) MOD 3
  FOR i = 0 TO 2
    PALETTE i + 5, disc((i + turn) MOD 3)
  NEXT
END SUB

FUNCTION TempoText$
  ' The tempo of the tune at the speed that was chosen, as PLAY wants it.
  tempo = usual * CLNG(speed) \ 100
  IF tempo > 255 THEN tempo = 255
  IF tempo < 32 THEN tempo = 32
  TempoText$ = "T" + LTRIM$(STR$(tempo))
END FUNCTION

SUB StartTune (i)
  StopTune
  tune$ = music$(i)
  place = 1: octave = 4: normal = 4: usual = 120: tempo = 120
  sent = 0: heard = 0: over# = 0
  playing = i
  ShowRow i
  LOCATE 13, 7: COLOR 15
  PRINT Centred$(title$(i), 28)
  LOCATE 14, 7: COLOR 9
  PRINT Centred$(maker$(i), 28);
  LINE (56, 306)-(264, 309), 0, BF
  LINE (44, 161)-(276, 201), 9, B
END SUB

SUB StopTune
  SOUND 100, 0                  ' A length of 0 empties the queue of notes
  old = playing
  playing = 0
  IF old > 0 THEN ShowRow old
END SUB

FUNCTION Centred$ (t$, wide)
  gap = (wide - LEN(t$)) \ 2
  Centred$ = SPACE$(gap) + t$ + SPACE$(wide - LEN(t$) - gap)
END FUNCTION
