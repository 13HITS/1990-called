' Title: Echo
' Kind: Music
' About: Four birds on a wire sing a song that grows. Sing it back to them.
' Keys: Each arrow key lets one bird sing. Enter starts. Esc leaves.
' Touch: Tap to start. Then tap the birds to sing their song back to them.

' TO TRY: a longer GOAL, no second chance, other voices in Voice, or paint the
' birds in other colours in SetUp.
DEFINT A-Z
CONST GOAL = 20                 ' A song of so many notes wins the game
CONST CHANCES = 1               ' Mistakes that are forgiven
CONST BIRDS = 4                 ' From left to right: owl, pigeon, robin, wren
CONST BOXWIDE = 112, BOXHIGH = 124      ' The part of the screen for a bird
CONST BOXSIZE = 3476            ' So many INTEGERs keep a picture of it
CONST ESC = 27

DIM SHARED tone!(BIRDS)
DIM SHARED birdX(BIRDS), wireY(BIRDS)   ' Where each one sits
DIM SHARED pose(BOXSIZE * 8)    ' Two pictures of each bird: quiet and singing
DIM SHARED notes(GOAL)          ' The song: numbers of birds from 1 to 4
DIM SHARED singer               ' The bird that sings now, or 0
DIM SHARED leaving              ' 1 when Esc was pressed
DIM SHARED best

RANDOMIZE TIMER
LoadBest
SetUp

DO
  WaitForStart
  IF leaving THEN EXIT DO
  PlayGame
LOOP UNTIL leaving

SOUND 100, 0
SCREEN 0: WIDTH 80
PRINT "Your longest song:"; best
END

SUB BigTitle (t$, x, y)
  ' Prints small in the dark at the bottom and copies each dot as a box.
  COLOR 15: LOCATE 30, 1: PRINT t$;
  FOR i = 0 TO LEN(t$) * 8 - 1
    FOR j = 0 TO 15
      IF POINT(i, 464 + j) = 15 THEN
        LINE (x + i * 4 + 2, y + j * 4 + 2)-(x + i * 4 + 5, y + j * 4 + 5), 8, BF
        LINE (x + i * 4, y + j * 4)-(x + i * 4 + 3, y + j * 4 + 3), 6, BF
      END IF
    NEXT
  NEXT
  LOCATE 30, 1: PRINT SPACE$(LEN(t$));
END SUB

SUB Blob (x, y, wide, high, shade)
  ' A filled oval
  FOR i = -high TO high
    w = wide * SQR(1 - (i / (high + .5)) ^ 2)
    LINE (x - w, y + i)-(x + w, y + i), shade
  NEXT
END SUB

SUB DrawBird (bird, sings)
  ' sings is 1 for the picture with the open beak. Every bird moves its own way.
  x = birdX(bird): w = wireY(bird)
  SELECT CASE bird
    CASE 1                      ' The owl opens its eyes and puffs itself up
      LINE (x - 9, w - 8)-(x - 5, w + 4), 13, BF: LINE (x + 5, w - 8)-(x + 9, w + 4), 13, BF
      FOR i = 0 TO 16           ' Ears
        LINE (x - 25 + i \ 4, w - 92 + i)-(x - 24 + i, w - 92 + i), 9
        LINE (x + 24 - i, w - 92 + i)-(x + 25 - i \ 4, w - 92 + i), 9
      NEXT
      Blob x, w - 44, 29 + sings * 9, 40, 9
      Blob x, w - 32, 18 + sings * 8, 25, 14
      FOR i = -1 TO 1 STEP 2
        IF sings THEN
          Blob x + i * 13, w - 64, 12, 12, 15
          Blob x + i * 12, w - 64, 6, 6, 0
        ELSE
          Blob x + i * 13, w - 64, 11, 11, 14
          LINE (x + i * 13 - 8, w - 62)-(x + i * 13 + 8, w - 61), 0, BF
        END IF
      NEXT
      FOR i = 0 TO 9: LINE (x - 5 + i \ 2, w - 56 + i)-(x + 5 - i \ 2, w - 56 + i), 13: NEXT
      IF sings THEN Blob x, w - 40, 5, 6, 0

    CASE 2                      ' The pigeon bows and blows up its neck
      LINE (x - 4, w - 8)-(x - 1, w + 4), 13, BF: LINE (x + 8, w - 8)-(x + 11, w + 4), 13, BF
      FOR i = 0 TO 11: LINE (x - 10, w - 34 + i)-(x - 48, w - 20 + i - sings * 12), 7: NEXT
      Blob x, w - 26, 32, 19, 10
      IF sings THEN
        Blob x + 24, w - 34, 18, 17, 10
        Blob x + 24, w - 30, 12, 10, 14
        Blob x + 31, w - 48, 11, 10, 10
        LINE (x + 34, w - 51)-(x + 36, w - 49), 0, BF
        Beak x + 41, w - 48, 1, 8
      ELSE
        Blob x + 20, w - 44, 11, 18, 10
        Blob x + 23, w - 62, 11, 10, 10
        LINE (x + 26, w - 65)-(x + 28, w - 63), 0, BF
        Beak x + 33, w - 61, 1, 0
      END IF
      Blob x - 9, w - 28, 21, 11, 7

    CASE 3                      ' The robin hops up and beats its wings
      IF sings THEN
        w = w - 20
        FOR i = 0 TO 20
          LINE (x - 14 + i, w - 30)-(x - 40 + i, w - 66 + i), 11
          LINE (x + 14 - i, w - 30)-(x + 40 - i, w - 66 + i), 11
        NEXT
      END IF
      LINE (x - 5, w - 8)-(x - 2, w + 4), 13, BF: LINE (x + 4, w - 8)-(x + 7, w + 4), 13, BF
      FOR i = 0 TO 9: LINE (x + 14, w - 26 + i)-(x + 42, w - 18 + i), 11: NEXT
      Blob x, w - 27, 25, 21, 11
      Blob x - 8, w - 49, 16, 15, 11
      Blob x - 11, w - 28, 15, 17, 13
      Blob x - 15, w - 45, 9, 8, 13
      LINE (x - 14, w - 55)-(x - 11, w - 52), 0, BF
      Beak x - 23, w - 50, -1, sings * 8

    CASE 4                      ' The wren stretches and throws its tail up
      LINE (x - 5, w - 8)-(x - 3, w + 4), 13, BF: LINE (x + 3, w - 8)-(x + 5, w + 4), 13, BF
      FOR i = 0 TO 7: LINE (x + 8 + i, w - 22)-(x + 26 + i - sings * 12, w - 48 - sings * 12), 7: NEXT
      Blob x, w - 19, 18, 15, 12
      Blob x + 4, w - 20, 11, 8, 7
      IF sings THEN
        Blob x - 6, w - 34, 9, 14, 12
        Blob x - 9, w - 48, 11, 10, 12
        LINE (x - 13, w - 51)-(x - 11, w - 49), 0, BF
        FOR i = 0 TO 4          ' The beak points up to the sky
          LINE (x - 19, w - 48 + i)-(x - 32, w - 58), 13
          LINE (x - 18 + i, w - 54)-(x - 27, w - 66), 13
        NEXT
      ELSE
        Blob x - 10, w - 35, 12, 11, 12
        LINE (x - 15, w - 38)-(x - 13, w - 36), 0, BF
        Beak x - 21, w - 35, -1, 0
      END IF
  END SELECT
  IF sings THEN                 ' A note flies up
    d = 1
    IF bird > 2 THEN d = -1
    Blob x + d * 42, wireY(bird) - 88, 6, 4, 15
    LINE (x + d * 42 + 4, wireY(bird) - 107)-(x + d * 42 + 6, wireY(bird) - 88), 15, BF
    LINE (x + d * 42 + 6, wireY(bird) - 107)-(x + d * 42 + 11, wireY(bird) - 99), 15
    LINE (x + d * 42 + 6, wireY(bird) - 106)-(x + d * 42 + 11, wireY(bird) - 98), 15
  END IF
END SUB

SUB Beak (x, y, d, gap)
  ' d is 1 to the right and -1 to the left, gap is how far it's open.
  FOR i = 0 TO 4
    LINE (x, y - gap \ 3 - i)-(x + d * 12, y - gap \ 2), 13
    LINE (x, y + gap \ 3 + i)-(x + d * 11, y + gap \ 2 + 1), 13
  NEXT
END SUB

SUB DrawScene
  ' The evening sky: before a colour ends, dots of the next one come into it.
  FOR y = 0 TO 383
    level! = 1 + y / 86
    shade = INT(level!)
    dots = 0
    SELECT CASE level! - shade
      CASE IS > .88: dots = &HEEEE: IF y MOD 2 THEN dots = &HBBBB
      CASE IS > .76: dots = &HAAAA: IF y MOD 2 THEN dots = &H5555
      CASE IS > .64: dots = &H8888: IF y MOD 2 THEN dots = &H2222
    END SELECT
    LINE (0, y)-(639, y), shade
    IF dots <> 0 THEN LINE (0, y)-(639, y), shade + 1, , dots
  NEXT
  Blob 320, 340, 58, 58, 6      ' The sun goes down
  FOR x = 0 TO 639              ' Hills
    LINE (x, 357 - 14 * SIN(x / 95) - 6 * SIN(x / 31))-(x, 383), 8
  NEXT
  LINE (0, 384)-(639, 479), 0, BF
  FOR i = 0 TO 1                ' Two poles, and two wires between them
    x = 26 + i * 588
    LINE (x - 5, 196)-(x + 5, 383), 0, BF
    LINE (x - 24, 212)-(x + 24, 218), 0, BF
    LINE (x - 16, 294)-(x + 16, 299), 0, BF
  NEXT
  FOR x = 26 TO 614
    sag! = 1 - ((x - 320) / 294) ^ 2
    LINE (x, 214 + 30 * sag!)-(x, 216 + 30 * sag!), 0
    LINE (x, 296 + 32 * sag!)-(x, 297 + 32 * sag!), 0
  NEXT
END SUB

SUB DrawNotes (done, count)
  ' The song hangs on the lower wire: a bead for each note, white when sung.
  FOR i = 1 TO GOAL
    x = 320 + (i - (GOAL + 1) / 2) * 25
    y = 297 + 32 * (1 - ((x - 320) / 294) ^ 2)
    shade = 8
    IF i <= count THEN shade = 14
    IF i <= done THEN shade = 15
    Blob x, y, 7, 7, shade
  NEXT
END SUB

SUB Flash (bird, seconds!)
  LightUp bird
  Voice bird, seconds!
  Hold seconds!
  LightUp 0
END SUB

SUB Hold (seconds!)
  ' Waits, and notices Esc meanwhile.
  t# = TIMER
  DO
    IF INKEY$ = CHR$(ESC) THEN leaving = 1
  LOOP WHILE TIMER < t# + seconds! AND TIMER >= t# AND leaving = 0
END SUB

SUB LightUp (bird)
  ' Puts the picture of the singing bird over the quiet one, or back.
  IF singer > 0 THEN PUT (birdX(singer) - 56, wireY(singer) - 112), pose((singer - 1) * 2 * BOXSIZE), PSET
  IF bird > 0 THEN PUT (birdX(bird) - 56, wireY(bird) - 112), pose((bird * 2 - 1) * BOXSIZE), PSET
  singer = bird
END SUB

FUNCTION BirdOf (k$)
  ' The keys as they lie side by side: left, down, up and right.
  SELECT CASE UCASE$(k$)
    CASE CHR$(0) + "K", "A": BirdOf = 1
    CASE CHR$(0) + "P", "S": BirdOf = 2
    CASE CHR$(0) + "H", "W": BirdOf = 3
    CASE CHR$(0) + "M", "D": BirdOf = 4
    CASE ELSE: BirdOf = 0
  END SELECT
END FUNCTION

SUB MeetBirds
  ' Draws each bird twice and keeps both pictures for LightUp.
  DIM sky(BOXSIZE)
  FOR bird = 1 TO BIRDS
    x = birdX(bird) - 56: y = wireY(bird) - 112
    GET (x, y)-(x + BOXWIDE - 1, y + BOXHIGH - 1), sky
    DrawBird bird, 1
    GET (x, y)-(x + BOXWIDE - 1, y + BOXHIGH - 1), pose((bird * 2 - 1) * BOXSIZE)
    PUT (x, y), sky, PSET
    DrawBird bird, 0
    GET (x, y)-(x + BOXWIDE - 1, y + BOXHIGH - 1), pose((bird - 1) * 2 * BOXSIZE)

    ' Its key hangs below it on two strings.
    x = birdX(bird): y = wireY(bird) + 18
    LINE (x - 10, y - 16)-(x - 10, y), 0: LINE (x + 10, y - 16)-(x + 10, y), 0
    LINE (x - 17, y)-(x + 17, y + 24), 0, BF
    LINE (x - 15, y + 2)-(x + 15, y + 22), 14, B
    FOR i = 0 TO 7              ' An arrow of thin lines
      SELECT CASE bird
        CASE 1: LINE (x - 7 + i, y + 12 - i)-(x - 7 + i, y + 12 + i), 15
        CASE 2: LINE (x - i, y + 18 - i)-(x + i, y + 18 - i), 15
        CASE 3: LINE (x - i, y + 7 + i)-(x + i, y + 7 + i), 15
        CASE 4: LINE (x + 7 - i, y + 12 - i)-(x + 7 - i, y + 12 + i), 15
      END SELECT
    NEXT
  NEXT
END SUB

SUB PlayGame
  count = 0
  chance = CHANCES
  again = 0                     ' 1 when the same song comes once more
  DO
    IF again = 0 THEN count = count + 1: notes(count) = INT(RND * BIRDS) + 1
    again = 0
    ShowNumbers count, chance
    DrawNotes 0, count
    Say "Watch and listen...", 5
    Hold .7
    ' The notes get quicker as the song grows.
    seconds! = .5 - count * .017
    FOR i = 1 TO count
      IF leaving = 0 THEN Flash notes(i), seconds!: Hold .08
    NEXT
    IF leaving THEN EXIT SUB

    Say "Now you!", 15
    IF Repeated(count) THEN
      IF leaving THEN EXIT SUB
      IF count > best THEN best = count: SaveBest
      ShowNumbers count, chance
      IF count = GOAL THEN Win: EXIT SUB
      Say RTRIM$(MID$("Lovely!   Well sung!Just so!  Bravo!    ", (count MOD 4) * 10 + 1, 10)), 6
      Hold .5
    ELSE
      IF leaving THEN EXIT SUB
      IF chance > 0 THEN
        chance = chance - 1
        again = 1
        ShowNumbers count, chance
        Say "Not quite. They sing it once more for you.", 13
        Hold 1.3
      ELSE
        Say "The song breaks off. Notes that you knew:" + STR$(count - 1), 13
        Hold .8
        EXIT SUB
      END IF
    END IF
  LOOP UNTIL leaving
END SUB

FUNCTION Repeated (count)
  ' The player's turn. Gives 1 if all the notes were right.
  DO: LOOP UNTIL INKEY$ = ""    ' Forget what was pressed too early
  early = PEN(0)
  done = 0
  good = 1
  DO
    k$ = INKEY$
    IF k$ = CHR$(ESC) THEN leaving = 1: EXIT DO
    bird = BirdOf(k$)
    ' A tap on a bird or on its key. The nearest one sings.
    IF PEN(0) AND PEN(2) > 80 AND PEN(2) < 330 THEN
      bird = (PEN(1) + 64) \ 128
      IF bird < 1 THEN bird = 1
      IF bird > BIRDS THEN bird = BIRDS
    END IF
    IF bird > 0 THEN
      SOUND 100, 0              ' Cut off the note before
      LightUp 0
      IF bird = notes(done + 1) THEN
        done = done + 1
        LightUp bird
        Voice bird, .28
        quiet# = TIMER + .28
        DrawNotes done, count
      ELSE
        ' A croak, and the right bird shows itself.
        SOUND 90, 4: SOUND 75, 5
        good = 0
        FOR i = 1 TO 3
          LightUp notes(done + 1): Hold .2
          LightUp 0: Hold .12
        NEXT
      END IF
    END IF
    IF singer > 0 AND (TIMER > quiet# OR TIMER < quiet# - 9) THEN LightUp 0
  LOOP UNTIL good = 0 OR (done = count AND singer = 0)
  Repeated = good
END FUNCTION

SUB Say (t$, shade)
  LOCATE 26, 1: PRINT SPACE$(80);
  LOCATE 26, (80 - LEN(t$)) \ 2 + 1: COLOR shade: PRINT t$;
END SUB

SUB SetUp
  SCREEN 12
  PEN ON
  FOR i = 0 TO 14
    READ r, g, b
    PALETTE i, r + 256 * g + 65536 * b
  NEXT
  ' Red, green and blue from 0 to 63: the dark, five colours of the evening
  ' sky, the sun, wings, hills, the owl, the pigeon, the robin, the wren,
  ' beaks and feet, and a soft light.
  DATA 7,4,14, 15,9,30, 30,14,40, 46,21,42, 58,32,38, 63,46,36, 63,57,42
  DATA 36,31,42, 15,8,22, 26,16,26, 47,46,54, 36,19,12, 62,57,48
  DATA 58,33,12, 44,38,46
  DrawScene
  BigTitle "ECHO", 256, 24
  FOR i = 1 TO BIRDS
    READ tone!(i)               ' Its note in hertz: the owl has the lowest
    birdX(i) = 128 * i
    wireY(i) = 214 + 30 * (1 - ((birdX(i) - 320) / 294) ^ 2)
  NEXT
  DATA 196, 261.63, 329.63, 392
  MeetBirds
  DrawNotes 0, 0
  ShowNumbers 0, CHANCES
  LOCATE 30, 18: COLOR 15: PRINT "Arrow keys"; : COLOR 14: PRINT " the birds     ";
  COLOR 15: PRINT "Enter"; : COLOR 14: PRINT " start     ";
  COLOR 15: PRINT "Esc"; : COLOR 14: PRINT " leave";
END SUB

SUB ShowNumbers (count, chance)
  LOCATE 29, 7
  COLOR 14: PRINT "Notes in this song"; : COLOR 15: PRINT USING "###"; count;
  COLOR 14: PRINT "    Your best"; : COLOR 15: PRINT USING "###"; best;
  COLOR 14: PRINT "    Second chances"; : COLOR 15: PRINT USING "##"; chance;
  COLOR 14: PRINT "    Goal"; : COLOR 15: PRINT USING "###"; GOAL;
END SUB

SUB Voice (bird, seconds!)
  ' Each bird has its own way to sing its note.
  t! = seconds! * 18.2          ' SOUND counts in ticks of the clock
  f! = tone!(bird)
  SELECT CASE bird
    CASE 1                      ' Hooo: it falls a little at the end
      SOUND f!, t! * .75: SOUND f! * .95, t! * .25
    CASE 2                      ' Coo-coo: the note twice
      SOUND f!, t! * .4: SOUND 32767, t! * .1: SOUND f!, t! * .5
    CASE 3                      ' It slides up to its note
      SOUND f! * .9, t! * .1: SOUND f! * .95, t! * .1: SOUND f!, t! * .8
    CASE 4                      ' A trill
      FOR i = 1 TO 4
        SOUND f!, t! * .15: SOUND f! * 1.122, t! * .1
      NEXT
  END SELECT
END SUB

SUB WaitForStart
  ' The birds stir one after another, without a sound, until Enter.
  t$ = "Press Enter to play"
  LOCATE 27, (80 - LEN(t$)) \ 2 + 1: COLOR 6: PRINT t$;
  DO: LOOP UNTIL INKEY$ = ""
  early = PEN(0)
  bird = 0
  change# = TIMER
  DO
    k$ = INKEY$
    IF PEN(0) THEN k$ = " "
    IF k$ = CHR$(ESC) THEN leaving = 1
    IF TIMER > change# OR TIMER < change# - 9 THEN
      bird = bird MOD BIRDS + 1
      LightUp bird
      change# = TIMER + .6
    END IF
  LOOP UNTIL leaving OR k$ = CHR$(13) OR k$ = " "
  LightUp 0
  LOCATE 27, 1: PRINT SPACE$(80);
END SUB

SUB Win
  Say "All" + STR$(GOAL) + " notes! The birds bow to you.", 6
  PLAY "MB T160 O3 L16 C E G > C < G > C E G L4 > C"
  FOR i = 1 TO 24
    LightUp i MOD BIRDS + 1
    Hold .12
  NEXT
  LightUp 0
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "ECHO.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "ECHO.DAT" FOR INPUT AS #1
  IF NOT EOF(1) THEN INPUT #1, best
  CLOSE #1
END SUB

SUB SaveBest
  OPEN "ECHO.DAT" FOR OUTPUT AS #1
  PRINT #1, best
  CLOSE #1
END SUB
