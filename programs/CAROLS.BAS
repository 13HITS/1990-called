' Title: Carols
' Kind: Music
' About: Eight old Christmas carols to sing along, on a snowy night.
' Keys: Left and Right choose a carol, Space stops and goes on, Enter starts it again. Esc leaves.
' Touch: Tap the singers to stop or go on. Tap at the left or the right for another carol.

' TO TRY: more SNOW, or another carol. Each line of a carol is a pair of texts:
' its notes as PLAY wants them, and its words. In the words a - parts the
' syllables, a _ holds one for another note, and = is a real hyphen.
DEFINT A-Z
CONST CAROLS = 8
CONST SNOW = 70
CONST GROUND = 146              ' The words begin below this line

DIM SHARED tune$(30), words$(30), lines    ' The carol that is being sung
DIM SHARED from(40), size(40)              ' Where each syllable of a line is
DIM SHARED shown$, column

' How far the notes are sent, and how PLAY is set
DIM SHARED at, place, octave, normal, tempo, inLine
DIM SHARED sent, heard, over#
DIM SHARED noteLine(15), noteWord(15), seconds!(15)
DIM SHARED playing, carol, showing, mouthShuts#

DIM SHARED flakeX!(SNOW), flakeY!(SNOW), fall!(SNOW), under(SNOW)

RANDOMIZE TIMER
SCREEN 13
PEN ON
MixColours
PaintScene
FOR i = 1 TO SNOW
  flakeX!(i) = RND * 319: flakeY!(i) = RND * GROUND
  fall!(i) = .4 + RND * 1.1
  under(i) = POINT(INT(flakeX!(i)), INT(flakeY!(i)))
NEXT
LOCATE 25, 3: COLOR 146
PRINT CHR$(27); CHR$(26); " carol   Space stop/go   Esc leave";

carol = 1
StartCarol

DO
  t# = TIMER
  k$ = INKEY$
  IF PEN(0) THEN                ' A tap at a side is an arrow key, and one between them Space
    k$ = " "
    IF PEN(1) < 80 THEN k$ = CHR$(0) + "K"
    IF PEN(1) >= 240 THEN k$ = CHR$(0) + "M"
  END IF
  SELECT CASE k$
    CASE CHR$(0) + "K": carol = (carol + CAROLS - 2) MOD CAROLS + 1: StartCarol
    CASE CHR$(0) + "M": carol = carol MOD CAROLS + 1: StartCarol
    CASE CHR$(13): StartCarol
    CASE " "
      IF playing THEN
        Quiet
      ELSE
        ' Go on at the start of the line that is on the screen.
        at = showing: place = 1: inLine = 0
        ShowWords at
        playing = 1
      END IF
  END SELECT

  IF playing THEN
    SendNotes
    ' PLAY(0) says how many notes still wait, so this one sounds now:
    now = sent - PLAY(0)
    IF now <> heard THEN heard = now: SingNote now
    IF TIMER > mouthShuts# THEN Mouths 0
    IF TIMER > over# + 1 OR TIMER < over# - 1000 THEN
      carol = carol MOD CAROLS + 1
      StartCarol
    END IF
  END IF

  SnowFalls
  DO: LOOP WHILE TIMER < t# + .045 AND TIMER >= t#
LOOP UNTIL k$ = CHR$(27)

SOUND 100, 0                    ' Silence
SCREEN 0: WIDTH 80
PRINT "Merry Christmas!"
END

Carols:
DATA "Silent Night", "Gruber, 1818"
DATA "T104 O3 L4 G. A8 G | E2. | G. A8 G | E2.", "Si_-lent night, ho_-ly night,"
DATA "O4 D2 D | < B2. | > C2 C | < G2.", "all is calm, all is bright"
DATA "O3 A2 A | > C. < B8 A | G. A8 G | E2.", "round yon Vir_-gin Moth-er and Child."
DATA "O3 A2 A | > C. < B8 A | G. A8 G | E2.", "Ho-ly In-fant, so ten-der and mild,"
DATA "O4 D2 D | F. D8 < B | > C2. | E2.", "sleep in heav-en-ly peace,_"
DATA "O4 C < G E | G. F8 D | C2.", "sleep_ in heav-en-ly peace.", ""

DATA "Jingle Bells", "Pierpont, 1857"
DATA "T200 O3 L4 D B A G | D2.", "Dash-ing through the snow"
DATA "O3 D8 D8 | D B A G | E1", "in a one=horse o-pen sleigh,"
DATA "O3 E > C < B A | F#1", "o'er the fields we go,"
DATA "O4 D D C < A | B1", "laugh-ing all the way!"
DATA "O3 D B A G | D1", "Bells on bob-tail ring,"
DATA "O3 D B A G | E2.", "mak-ing spir-its bright."
DATA "O3 E | E > C < B A | > D D D", "What fun it is to ride and sing"
DATA "O4 D | E D C < A | G1", "a sleigh-ing song to-night!"
DATA "O3 B B B2 | B B B2", "Jin-gle bells, jin-gle bells,"
DATA "O3 B > D < G. A8 | B1", "jin-gle all the way!"
DATA "O4 C C C. C8 | C < B B", "Oh, what fun it is to ride"
DATA "O3 B8 B8 | B A A B | A2 > D2", "in a one=horse o-pen sleigh, hey!"
DATA "O3 B B B2 | B B B2", "Jin-gle bells, jin-gle bells,"
DATA "O3 B > D < G. A8 | B1", "jin-gle all the way!"
DATA "O4 C C C. C8 | C < B B", "Oh, what fun it is to ride"
DATA "O3 B8 B8 | > D D C < A | G1", "in a one=horse o-pen sleigh!", ""

DATA "Deck the Halls", "Welsh tune, 1862"
DATA "T168 O4 L4 C. < B-8 A G | F G A F", "Deck the halls with boughs of hol-ly,"
DATA "O3 G8 A8 B-8 G8 A. G8 | F E F2", "fa la la la la, la la la la!"
DATA "O4 C. < B-8 A G | F G A F", "'Tis the sea-son to be jol-ly,"
DATA "O3 G8 A8 B-8 G8 A. G8 | F E F2", "fa la la la la, la la la la!"
DATA "O3 G. A8 B- G | A. B-8 > C < G", "Don we now our gay ap-par-el,"
DATA "O3 A8 B8 > C D8 E8 F | E D C2", "fa la la, la la la, la la la!"
DATA "O4 C. < B-8 A G | F G A F", "Troll the an-cient Yule-tide car-ol,"
DATA "O4 D8 D8 D8 D8 C. < B-8 | A G F2", "fa la la la la, la la la la!", ""

DATA "Joy to the World", "Mason, 1839"
DATA "T96 O4 L8 D4 C#. < B16 | A4. G | F#4 E4 | D4.", "Joy to the world! The Lord is come;"
DATA "O3 A | B4. B | > C#4. C# | D4.", "let earth re-ceive her King."
DATA "O4 D | D C# < B A | A. G16 F#", "Let ev_-'ry_ heart__"
DATA "O4 D | D C# < B A | A. G16 F#", "pre-pare_ him_ room,__"
DATA "O3 F# | F# F# F# F#16 G16 | A4.", "and heav'n and na-ture_ sing,"
DATA "O3 G16 F#16 | E E E E16 F#16 | G4.", "and_ heav'n and na-ture_ sing,"
DATA "O3 F#16 E16 | D > D4 < B | A. G16 F# G | F#4 E4 | D2"
DATA "and_ heav'n,_ and heav'n_ and_ na-ture sing!", ""

DATA "God Rest Ye Merry, Gentlemen", "old"
DATA "T168 O3 L4 E | E B B A | G F# E", "God rest ye mer-ry, gen-tle-men,"
DATA "O3 D | E F# G A | B2.", "let noth-ing you dis-may."
DATA "O3 E | E B B A | G F# E", "Re-mem-ber Christ our Sav_-iour"
DATA "O3 D | E F# G A | B2.", "was born on Christ-mas Day,"
DATA "O3 B | > C < A B > C | D E < B", "to save us all from Sa-tan's pow'r"
DATA "O3 A | G E F# G | A2", "when we were gone a-stray."
DATA "O3 G A | B2 > C < B | B A G F# | E2", "O_ ti-dings of com_-fort and joy,"
DATA "O3 G8 F#8 E | A2", "com-fort and joy,"
DATA "O3 G A | B > C D E | < B A G F# | E2.", "O_ ti_-dings of com_-fort and joy!", ""

DATA "Good King Wenceslas", "Neale, 1853"
DATA "T152 O3 L4 G G G A | G G D2", "Good King Wen-ces-las looked out"
DATA "O3 E D E F# | G2 G2", "on the Feast of Ste-phen,"
DATA "O3 G G G A | G G D2", "when the snow lay round a-bout,"
DATA "O3 E D E F# | G2 G2", "deep and crisp and e-ven."
DATA "O4 D C < B A | B A G2", "Bright-ly shone the moon that night,"
DATA "O3 E D E F# | G2 G2", "though the frost was cru-el,"
DATA "O3 D D E F# | G G A2", "when a poor man came in sight,"
DATA "O4 D C < B A | G2 > C2 | < G1", "gath-'ring win-ter fu_-el.", ""

DATA "The First Noel", "England, 1833"
DATA "T112 O3 L4 F#8 E8 | D. E8 F#8 G8 | A2", "The_ first_ No_-el"
DATA "O3 B8 > C#8 | D C# < B | A2", "the_ an-gel did say"
DATA "O3 B8 > C#8 | D C# < B | A B", "was to cer-tain poor shep-herds"
DATA "O4 C# | D < A G | F#2", "in fields as they lay,"
DATA "O3 F#8 E8 | D. E8 F#8 G8 | A2 B8 > C#8", "in_ fields where they_ lay__"
DATA "O4 D C# < B | A2", "keep-ing their sheep,"
DATA "O3 B8 > C#8 | D C# < B | A", "on a cold win-ter's night"
DATA "O3 B > C# | D < A G | F#2", "that was so__ deep."
DATA "O3 F#8 E8 | D. E8 F#8 G8 | A2 > D8 C#8 | < B2 B | A2."
DATA "No_-el,_ No_-el, No_-el, No-el!"
DATA "O4 D C# < B | A B > C# | D < A G | F#2.", "Born is the King_ of Is-ra_-el!", ""

DATA "O Come, All Ye Faithful", "Wade, 1751"
DATA "T120 O3 L4 G | G2 D G | A2 D2", "O come, all ye faith-ful,"
DATA "O3 B A B > C | < B2 A", "joy-ful and tri-um-phant!"
DATA "O3 G | G2 F# E | F# G A B | F#2 E. D8 | D1", "O come ye, O come ye_ to Beth-le_-hem!"
DATA "O4 D2 C < B | > C2 < B2", "Come and be-hold him,"
DATA "O3 A B G A | F#. E8 D", "born the King of an_-gels."
DATA "O3 G | G F# G A | G2 D", "O come, let us a-dore him,"
DATA "O3 B | B A B > C | < B2 A", "O come, let us a-dore him,"
DATA "O3 B | > C < B A G | F#2 G", "O come, let us a-dore him,"
DATA "O4 C | < B2 A. G8 | G1", "Christ_ the_ Lord!", ""

SUB Centre (row, t$)
  LOCATE row, 1: PRINT SPACE$(40);
  LOCATE row, (40 - LEN(t$)) \ 2 + 1: PRINT t$;
END SUB

SUB Fir (x, y, high, lights)
  ' A fir tree with its foot at (x, y), of three parts that get wider.
  LINE (x - 1, y - 4)-(x + 1, y), 136, BF
  part = high \ 3
  FOR p = 0 TO 2
    FOR i = 0 TO part + part \ 3
      yy = y - high - 3 + p * part + i
      wide = i * (p + 3) \ 6
      LINE (x - wide, yy)-(x, yy), 134
      LINE (x, yy)-(x + wide, yy), 135
      IF i > part \ 2 THEN PSET (x - wide, yy), 132
    NEXT
    LINE (x - wide + 1, yy)-(x - wide \ 2, yy), 132
    LINE (x + wide \ 2, yy)-(x + wide - 2, yy), 132
  NEXT
  FOR i = 1 TO lights
    p = INT(RND * (high - 8)) + 6
    wide = (p MOD part) * (p \ part + 3) \ 8
    PSET (x + (RND * 2 - 1) * wide, y - high + p - 3), 124 + i MOD 4
  NEXT
END SUB

SUB MixColours
  ' In SCREEN 13 a colour is mixed from red, green and blue of 0 to 63.
  FOR i = 0 TO 60               ' The sky from above to the horizon
    Tint 16 + i, 2 + i * .5, 3 + i * .4, 15 + i * .55
  NEXT
  FOR i = 0 TO 15               ' Snow on the far and on the near hills
    Tint 90 + i, 40 - i * 1.6, 46 - i * 1.6, 60 - i * 1.3
    Tint 106 + i, 62 - i * 1.4, 63 - i * 1.2, 63 - i * .5
  NEXT
  FOR i = 0 TO 2: Tint 80 + i, 40 + i * 10, 40 + i * 10, 50 + i * 6: NEXT
  Tint 83, 63, 63, 50           ' The big star
  Tint 84, 62, 59, 46           ' The moon
  Tint 85, 54, 51, 40
  Tint 122, 63, 50, 14          ' Windows
  Tint 130, 24, 20, 28          ' Walls
  Tint 131, 33, 28, 34
  Tint 132, 58, 60, 63          ' Snow on roofs and branches
  Tint 133, 24, 13, 6           ' Doors
  Tint 134, 4, 20, 14           ' Firs
  Tint 135, 8, 30, 18
  Tint 136, 20, 11, 5
  Tint 137, 60, 46, 36          ' Faces, coats, hats and a carrot
  Tint 138, 52, 9, 11
  Tint 139, 10, 38, 18
  Tint 140, 16, 24, 54
  Tint 141, 5, 5, 9
  Tint 142, 63, 34, 6
  Tint 143, 63, 63, 60          ' Song books
  Tint 144, 26, 4, 6            ' Open mouths
  Tint 145, 63, 54, 22          ' Words
  Tint 146, 30, 34, 46
  Tint 0, 1, 2, 7
  Twinkle 0
END SUB

SUB Mouths (opened)
  ' The three singers open their mouths with each note.
  FOR i = 0 TO 2
    x = 136 + i * 17: y = 118 + (i MOD 2) * 2
    LINE (x - 1, y)-(x + 1, y + 2), 137, BF
    IF opened THEN LINE (x - 1, y)-(x + 1, y + 2), 144, BF ELSE LINE (x - 1, y + 1)-(x + 1, y + 1), 144
  NEXT
END SUB

FUNCTION NextNote$
  ' Takes one note from the lines of the carol, with all that stands before it.
  part$ = ""
  DO
    IF place > LEN(tune$(at)) THEN
      IF at = lines THEN EXIT DO
      at = at + 1: place = 1: inLine = 0
    END IF
    c$ = MID$(tune$(at), place, 1)
    place = place + 1
    SELECT CASE c$
      CASE ">", "<": part$ = part$ + c$
      CASE "O": part$ = part$ + "O" + LTRIM$(STR$(Number))
      CASE "L": normal = Number: part$ = part$ + "L" + LTRIM$(STR$(normal))
      CASE "T": tempo = Number: part$ = part$ + "T" + LTRIM$(STR$(tempo))
      CASE "A" TO "G"
        start = place - 1
        IF INSTR("#-", MID$(tune$(at), place, 1)) > 0 THEN place = place + 1
        length = Number
        IF length = 0 THEN length = normal
        s! = 240 / tempo / length
        IF MID$(tune$(at), place, 1) = "." THEN s! = s! * 1.5: place = place + 1
        inLine = inLine + 1
        sent = sent + 1
        noteLine(sent MOD 16) = at
        noteWord(sent MOD 16) = inLine
        seconds!(sent MOD 16) = s!
        NextNote$ = part$ + MID$(tune$(at), start, place - start)
        EXIT FUNCTION
    END SELECT
  LOOP
  NextNote$ = ""
END FUNCTION

FUNCTION Number
  ' The number at this place of the notes, or 0 if there isn't one.
  n = 0
  DO WHILE place <= LEN(tune$(at))
    digit = INSTR("0123456789", MID$(tune$(at), place, 1)) - 1
    IF digit < 0 THEN EXIT DO
    n = n * 10 + digit
    place = place + 1
  LOOP
  Number = n
END FUNCTION

SUB PaintScene
  FOR y = 0 TO 120
    LINE (0, y)-(319, y), 16 + y \ 2
  NEXT
  FOR i = 1 TO 70
    PSET (RND * 319, RND * 85), 80 + i MOD 3
  NEXT
  CIRCLE (50, 28), 15, 84: PAINT (50, 28), 84, 84
  CIRCLE (45, 24), 3, 85: PAINT (45, 24), 85, 85
  CIRCLE (55, 33), 4, 85: PAINT (55, 33), 85, 85
  CIRCLE (54, 21), 2, 85
  LINE (257, 14)-(257, 30), 83
  LINE (248, 22)-(266, 22), 83
  LINE (254, 19)-(260, 25), 83
  LINE (260, 19)-(254, 25), 83

  FOR x = 0 TO 319              ' The far hills
    high = 104 - 9 * SIN(x / 38) - 4 * SIN(x / 15 + 1)
    FOR y = high TO GROUND
      shade = (y - high) \ 2
      IF shade > 15 THEN shade = 15
      PSET (x, y), 90 + shade
    NEXT
  NEXT
  Fir 16, 112, 18, 0: Fir 28, 108, 15, 0: Fir 112, 114, 16, 0
  Fir 172, 112, 14, 0: Fir 276, 111, 17, 0: Fir 306, 112, 15, 0

  ' The church: the tower with its spire, then the long house beside it
  LINE (208, 106)-(252, 134), 130, BF
  FOR i = 0 TO 13
    LINE (206, 106 - i)-(255 - i, 106 - i), 132
  NEXT
  LINE (192, 80)-(210, 134), 131, BF
  FOR i = 0 TO 30
    LINE (201 - i \ 3, 49 + i)-(201 + i \ 3, 49 + i), 132
  NEXT
  LINE (201, 42)-(201, 49), 145
  LINE (199, 44)-(203, 44), 145
  CIRCLE (201, 87), 4, 122: PAINT (201, 87), 122, 122
  LINE (198, 97)-(204, 107), 122, BF
  LINE (201, 97)-(201, 107), 131
  LINE (196, 118)-(206, 134), 133, BF
  FOR x = 218 TO 244 STEP 13
    LINE (x - 2, 113)-(x + 2, 125), 122, BF
    PSET (x - 2, 113), 130: PSET (x + 2, 113), 130
    LINE (x, 113)-(x, 125), 130
  NEXT

  ' A cottage
  LINE (62, 112)-(96, 132), 133, BF
  FOR i = 0 TO 12
    LINE (58 + i, 111 - i)-(100 - i, 111 - i), 132
  NEXT
  LINE (85, 92)-(90, 102), 130, BF: LINE (85, 91)-(90, 92), 132, BF
  LINE (67, 117)-(74, 124), 122, BF: LINE (84, 117)-(91, 124), 122, BF
  LINE (70, 117)-(70, 124), 133: LINE (87, 117)-(87, 124), 133

  FOR x = 0 TO 319              ' The hill in front
    high = 131 - 5 * SIN(x / 45 + 2) - 2 * SIN(x / 13)
    FOR y = high TO GROUND
      shade = (y - high) \ 2
      IF shade > 15 THEN shade = 15
      PSET (x, y), 106 + shade
    NEXT
  NEXT
  Fir 24, 143, 46, 16
  Fir 120, 134, 24, 7
  Fir 296, 144, 52, 18

  ' The singers
  FOR i = 0 TO 2
    x = 136 + i * 17: y = 116 + (i MOD 2) * 2
    FOR j = 0 TO 17
      LINE (x - 3 - j \ 4, y + 5 + j)-(x + 3 + j \ 4, y + 5 + j), 138 + i
    NEXT
    CIRCLE (x, y), 5, 137: PAINT (x, y), 137, 137
    LINE (x - 5, y - 4)-(x + 5, y - 3), 132, BF
    LINE (x - 3, y - 8)-(x + 3, y - 4), 138 + (i + 1) MOD 3, BF
    PSET (x - 2, y - 1), 141: PSET (x + 2, y - 1), 141
    LINE (x - 4, y + 9)-(x + 4, y + 13), 143, BF
    LINE (x, y + 9)-(x, y + 13), 141
  NEXT
  LINE (0, GROUND + 1)-(319, GROUND + 1), 145
  Mouths 0

  ' The snowman
  SnowBall 268, 135, 10
  SnowBall 268, 123, 7
  LINE (260, 117)-(276, 118), 141, BF: LINE (263, 109)-(273, 117), 141, BF
  PSET (265, 121), 141: PSET (271, 121), 141
  LINE (268, 124)-(272, 125), 142
  FOR y = 132 TO 140 STEP 4: PSET (268, y), 141: NEXT
END SUB

SUB Quiet
  SOUND 100, 0                  ' A length of 0 empties the queue of notes
  playing = 0
  Mouths 0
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

SUB ShowWords (n)
  ' Shows line n in grey and the next one below it, and finds the syllables.
  showing = n
  shown$ = ""
  many = 0: fresh = 1
  FOR i = 1 TO LEN(words$(n))
    c$ = MID$(words$(n), i, 1)
    SELECT CASE c$
      CASE "-": fresh = 1
      CASE " ": fresh = 1: shown$ = shown$ + " "
      CASE "=": fresh = 1: shown$ = shown$ + "-"
      CASE "_"
        many = many + 1
        from(many) = from(many - 1): size(many) = size(many - 1)
      CASE ELSE
        shown$ = shown$ + c$
        IF fresh THEN many = many + 1: from(many) = LEN(shown$): size(many) = 0
        fresh = 0
        size(many) = size(many) + 1
    END SELECT
  NEXT
  column = (40 - LEN(shown$)) \ 2 + 1
  COLOR 15: Centre 22, shown$

  coming$ = ""
  IF n < lines THEN coming$ = words$(n + 1)
  plain$ = ""
  FOR i = 1 TO LEN(coming$)
    c$ = MID$(coming$, i, 1)
    IF c$ = "=" THEN plain$ = plain$ + "-"
    IF INSTR("-_=", c$) = 0 THEN plain$ = plain$ + c$
  NEXT
  COLOR 146: Centre 23, plain$
END SUB

SUB SingNote (n)
  k = n MOD 16
  IF noteLine(k) <> showing THEN ShowWords noteLine(k)
  w = noteWord(k)
  LOCATE 22, column + from(w) - 1: COLOR 145
  PRINT MID$(shown$, from(w), size(w));
  Twinkle n
  Mouths 1
  mouthShuts# = TIMER + seconds!(k) * .7
END SUB

SUB SnowBall (x, y, r)
  FOR i = -r TO r
    wide = SQR(r * r - i * i) * 1.2
    LINE (x - wide, y + i)-(x + wide, y + i), 112
    IF wide > 1 THEN LINE (x - wide + 2, y + i)-(x + wide - 1, y + i), 106
  NEXT
END SUB

SUB SnowFalls
  ' First put back what was behind the flakes, then draw them anew.
  FOR i = SNOW TO 1 STEP -1
    PSET (INT(flakeX!(i)), INT(flakeY!(i))), under(i)
  NEXT
  FOR i = 1 TO SNOW
    flakeY!(i) = flakeY!(i) + fall!(i)
    flakeX!(i) = flakeX!(i) + RND * 1.2 - .5
    IF flakeY!(i) >= GROUND THEN flakeY!(i) = 0: flakeX!(i) = RND * 319
    IF flakeX!(i) < 0 THEN flakeX!(i) = 319
    IF flakeX!(i) >= 320 THEN flakeX!(i) = 0
    under(i) = POINT(INT(flakeX!(i)), INT(flakeY!(i)))
    PSET (INT(flakeX!(i)), INT(flakeY!(i))), 15
  NEXT
END SUB

SUB StartCarol
  Quiet
  RESTORE Carols
  FOR i = 1 TO carol
    READ title$, maker$
    lines = 0
    DO
      READ part$
      IF part$ = "" THEN EXIT DO
      lines = lines + 1
      tune$(lines) = part$
      READ words$(lines)
    LOOP
  NEXT
  COLOR 145: Centre 20, title$ + " (" + maker$ + ")"
  at = 1: place = 1: inLine = 0
  sent = 0: heard = 0: over# = 0
  ShowWords 1
  playing = 1
END SUB

SUB Tint (shade, r, g, b)
  PALETTE shade, r + 256 * g + 65536 * b
END SUB

SUB Twinkle (n)
  ' The lights in the trees change places, and the windows flicker.
  FOR i = 0 TO 3
    SELECT CASE (i + n) MOD 4
      CASE 0: Tint 124 + i, 63, 16, 14
      CASE 1: Tint 124 + i, 63, 58, 16
      CASE 2: Tint 124 + i, 20, 58, 24
      CASE 3: Tint 124 + i, 24, 42, 63
    END SELECT
  NEXT
  Tint 122, 63, 50 + (n MOD 3) * 4, 14 + (n MOD 3) * 5
  Tint 83, 45 + (n MOD 2) * 18, 45 + (n MOD 2) * 18, 40 + (n MOD 2) * 10
END SUB
