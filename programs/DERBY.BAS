' Title: Derby Day
' Kind: Fun
' About: Study the horses, place your bet and cheer them to the finish.
' Keys: Up and Down choose a horse, Left and Right the stake, Space the kind of bet, Enter starts. Esc leaves.
' Touch: Tap a horse, or its odds to win or be in the first two. Arrows change the stake. Buttons: left, right, enter

' TO TRY: another GOAL, other names in the DATA, or a longer race: more PARTS, and COURSE along with them.
DEFINT A-Z
CONST START = 100, GOAL = 1000  ' Your purse at first, and what you need to win
CONST STABLE = 12               ' All horses, and those in a race
CONST RUNNERS = 6
CONST PARTS = 10                ' A race has so many parts with a speed each
CONST COURSE = 6000             ' Its length in dots of the screen
CONST PARTTIME = 2              ' Seconds for a part at the usual speed
CONST TRIALS = 300              ' Races that the bookmaker tries out in his head
CONST SHARE = .92               ' What he pays back of the money, on average
CONST HELP = .7                 ' What the right ground gives a horse, in percent
CONST ESC = 27

TYPE HorseType
  who AS STRING * 14
  strength AS SINGLE            ' Percent quicker or slower than the others
  moody AS SINGLE               ' How much its speed goes up and down
  likesMud AS INTEGER           ' 1 likes mud, -1 likes dry ground, 0 any
  coat AS INTEGER
  form AS STRING * 3            ' Its last three places
END TYPE
DIM SHARED horse(STABLE) AS HorseType
DIM SHARED runner(RUNNERS)        ' Which horses run today
DIM SHARED pays!(RUNNERS, 2)      ' For the win, and for the first two places
DIM SHARED clock!(RUNNERS, PARTS) ' When a horse has done a part of the course
DIM SHARED place(RUNNERS), silk(RUNNERS)
DIM SHARED purse&, stake&, chosen, kind, muddy, race, leaving
DIM SHARED muster(15)           ' Dots of the crowd, moved on step by step

RANDOMIZE TIMER
SCREEN 9, , 1, 0
PEN ON                          ' A tap or a click arrives as the touch of a light pen
SetUp
DO
  purse& = START: race = 0: stake& = 10
  DO
    race = race + 1
    NewRace
    PlaceBet
    IF leaving THEN EXIT DO
    RunRace
    IF leaving THEN EXIT DO
    ShowResult
  LOOP UNTIL purse& < 10 OR purse& >= GOAL OR leaving
  IF leaving THEN EXIT DO
LOOP WHILE AnotherGame
SOUND 100, 0
SCREEN 0: WIDTH 80
PRINT "You leave the racecourse with $"; LTRIM$(STR$(purse&)); "."
END

DATA "Thunderpuff", "Old Biscuit", "Quick Nellie", "Sir Trots", "Midnight Oats", "Late Again"
DATA "Carrot Cake", "Windy Hilda", "Rusty Gate", "Two Left Feet", "Dusty Boots", "Moonpudding"

FUNCTION AnotherGame
  SCREEN 9, , 1, 0
  PALETTE 3, 59
  CLS
  IF purse& >= GOAL THEN
    BigText "YOU WIN!", 128, 40, 6, 14
    LOCATE 14, 17: COLOR 15
    PRINT "$"; LTRIM$(STR$(purse&)); " after race"; STR$(race); "! You buy a horse of your own."
    PLAY "MB T170 O3 L16 C E G > C E G L8 > C < G L2 > C"
  ELSE
    BigText "ALL GONE", 128, 40, 6, 12
    LOCATE 14, 18: COLOR 15
    PRINT "After race"; STR$(race); " you can't pay for another bet. You walk home."
    PLAY "MB T110 O2 L8 G F# F L2 E"
  END IF
  LOCATE 23, 26: COLOR 15: PRINT "Enter"; : COLOR 3: PRINT " new game     ";
  COLOR 15: PRINT "Esc"; : COLOR 3: PRINT " leave";
  x = -40
  early = PEN(0)                ' Forget the taps that came too early
  DO
    t# = TIMER
    LINE (0, 214)-(639, 300), 5, BF
    DrawHorse x, 290, 1.5, x / 14, 6, 12
    PCOPY 1, 0
    x = x + 9
    IF x > 700 THEN x = -60
    k$ = INKEY$
    IF PEN(0) THEN k$ = CHR$(13)
    DO: LOOP WHILE TIMER < t# + .05 AND TIMER >= t#
  LOOP UNTIL k$ = CHR$(13) OR k$ = CHR$(ESC)
  IF k$ = CHR$(ESC) THEN leaving = 1
  AnotherGame = (k$ = CHR$(13))
END FUNCTION

SUB BigText (t$, x, y, size, shade)
  ' Prints small in the corner and copies each dot as a box.
  COLOR 15: LOCATE 1, 1: PRINT t$;
  FOR i = 0 TO LEN(t$) * 8 - 1
    FOR j = 0 TO 13
      IF POINT(i, j) = 15 THEN LINE (x + i * size, y + j * size)-(x + i * size + size - 1, y + j * size + size - 1), shade, BF
    NEXT
  NEXT
  LOCATE 1, 1: PRINT SPACE$(LEN(t$));
END SUB

SUB DrawHorse (x, y, size!, turn!, coat, silk)
  ' Draws a horse whose hooves touch y. turn! moves the legs.
  sx! = 2 * size!: sy! = 1.45 * size!
  dark = 0
  IF coat = 0 THEN dark = 8
  LINE (x - 13 * sx!, y - 1)-(x + 11 * sx!, y + size!), 0, BF     ' Shadow
  top! = y - 13 * sy! - SIN(turn! * 2) * sy!
  Leg x + 7 * sx!, top! + 2 * sy!, sx!, sy!, turn! + .9, dark, y
  Leg x - 8 * sx!, top! + 2 * sy!, sx!, sy!, turn! + 3.5, dark, y
  FOR i = 0 TO 2 * size!        ' Tail
    LINE (x - 10 * sx!, top! - 2 * sy! + i)-(x - 17 * sx!, top! + (2 + SIN(turn!) * 2) * sy! + i), dark
  NEXT
  FOR i = -4 * sy! TO 4 * sy!   ' Body: thicker at the breast
    wide! = 11 * SQR(1 - (i / (4.5 * sy!)) ^ 2) * sx!
    LINE (x - wide!, top! + i)-(x + wide!, top! + i), coat
  NEXT
  FOR i = 0 TO 5 * sx!          ' Neck
    LINE (x + 5 * sx! + i, top! - 1 * sy!)-(x + 12 * sx! + i * .7, top! - 10 * sy!), coat
  NEXT
  LINE (x + 4 * sx!, top! - 3 * sy!)-(x + 11 * sx!, top! - 11 * sy!), dark
  LINE (x + 4 * sx! + 1, top! - 3 * sy!)-(x + 11 * sx! + 1, top! - 11 * sy!), dark
  LINE (x + 11 * sx!, top! - 12 * sy!)-(x + 17 * sx!, top! - 8 * sy!), coat, BF
  LINE (x + 17 * sx!, top! - 10.5 * sy!)-(x + 20 * sx!, top! - 7.5 * sy!), coat, BF
  LINE (x + 12 * sx!, top! - 14 * sy!)-(x + 13 * sx!, top! - 12 * sy!), coat, BF
  LINE (x + 14 * sx!, top! - 11 * sy!)-(x + 14.6 * sx!, top! - 10.4 * sy!), dark, BF
  Leg x + 8 * sx!, top! + 2 * sy!, sx!, sy!, turn!, coat, y
  Leg x - 7 * sx!, top! + 2 * sy!, sx!, sy!, turn! + 2.6, coat, y
  ' The jockey
  LINE (x - 1 * sx!, top! - 5.5 * sy!)-(x + 3 * sx!, top! - 1 * sy!), 15, BF
  FOR i = 0 TO 4 * sx!
    LINE (x - 2 * sx! + i, top! - 5 * sy!)-(x + 2 * sx! + i, top! - 11 * sy!), silk
  NEXT
  LINE (x + 4 * sx!, top! - 9 * sy!)-(x + 9 * sx!, top! - 6 * sy!), silk
  LINE (x + 3 * sx!, top! - 13.5 * sy!)-(x + 6 * sx!, top! - 11 * sy!), 7, BF
  LINE (x + 2.5 * sx!, top! - 15.5 * sy!)-(x + 7 * sx!, top! - 13.6 * sy!), silk, BF
END SUB

SUB DrawTrack (seen&)
  ' The course as it looks from seen&, which is the left side of the picture.
  w& = seen& + 1600             ' Never below 0, so that MOD works
  LINE (0, 28)-(639, 118), 1, BF
  FOR x = 0 TO 639 STEP 4                     ' Far hills move slowly
    a! = (x + w& * .15) / 90
    LINE (x, 104 - SIN(a!) * 9 - SIN(a! * 2.3) * 5)-(x + 3, 140), 4, BF
  NEXT
  shift = (w& \ 2) MOD 130                    ' Trees move at half the speed
  FOR x = -shift TO 639 STEP 130
    LINE (x + 46, 112)-(x + 51, 138), 5, BF
    FOR i = -18 TO 18 STEP 2
      wide = SQR(400 - i * i)
      LINE (x + 49 - wide * 1.3, 98 + i)-(x + 49 + wide * 1.3, 99 + i), 5, BF
    NEXT
  NEXT
  FOR i = 0 TO 1                              ' A stand at each end
    x = i * (COURSE - 100) - 200 - seen&
    IF x < 640 AND x > -560 THEN
      LINE (x, 52)-(x + 540, 138), 8, BF
      LINE (x - 10, 44)-(x + 550, 52), 12, BF
      x1 = x + 8: IF x1 < 0 THEN x1 = 0
      x2 = x + 532: IF x2 > 639 THEN x2 = 639
      IF x2 > x1 THEN
        FOR r = 0 TO 9
          dots = muster((x1 + w& + r * 5) MOD 16)
          LINE (x1, 60 + r * 8)-(x2, 60 + r * 8), 9 + r MOD 6, , dots
          LINE (x1, 61 + r * 8)-(x2, 61 + r * 8), 9 + r MOD 6, , dots
          LINE (x1, 62 + r * 8)-(x2, 62 + r * 8), 7, , dots
        NEXT
      END IF
    END IF
  NEXT
  FOR x = -(w& MOD 160) TO 639 STEP 160    ' The track, light and dark
    LINE (x, 139)-(x + 79, 321), 2, BF
    LINE (x + 80, 139)-(x + 159, 321), 3, BF
  NEXT
  FOR x = -(w& MOD 80) TO 639 STEP 80      ' The rail
    LINE (x, 136)-(x + 2, 150), 15, BF
  NEXT
  LINE (0, 134)-(639, 137), 15, BF
  x = COURSE - seen&                          ' The finish
  IF x < 640 THEN
    FOR y = 144 TO 320 STEP 8
      LINE (x, y)-(x + 4, y + 3), 15, BF: LINE (x + 5, y)-(x + 9, y + 3), 0, BF
      LINE (x, y + 4)-(x + 4, y + 7), 0, BF: LINE (x + 5, y + 4)-(x + 9, y + 7), 15, BF
    NEXT
    LINE (x + 2, 60)-(x + 6, 144), 15, BF
    CIRCLE (x + 4, 54), 13, 12: PAINT (x + 4, 54), 12, 12
  END IF
END SUB

SUB GoCourse
  ' Gives each horse a new speed in each part, and adds up the times. The
  ' bookmaker uses the same SUB for his trials, so his odds mean something.
  FOR i = 1 TO RUNNERS
    h = runner(i)
    usual! = horse(h).strength + horse(h).likesMud * muddy * HELP
    clock!(i, 0) = 0
    FOR p = 1 TO PARTS
      luck! = (RND + RND + RND - 1.5) * 2 * horse(h).moody
      clock!(i, p) = clock!(i, p - 1) + PARTTIME / (1 + (usual! + luck!) / 100)
    NEXT
  NEXT
  FOR i = 1 TO RUNNERS
    place(i) = 1
    FOR j = 1 TO RUNNERS
      IF clock!(j, PARTS) < clock!(i, PARTS) THEN place(i) = place(i) + 1
    NEXT
  NEXT
END SUB

SUB Leg (x!, y!, sx!, sy!, a!, shade, ground)
  ' Two bones. The lower one folds back while the leg swings forward.
  swing! = SIN(a!) * .9
  fold! = COS(a!)
  IF fold! < 0 THEN fold! = 0
  kneeX! = x! + SIN(swing!) * 5 * sx!: kneeY! = y! + COS(swing!) * 5 * sy!
  footX! = kneeX! + SIN(swing! - fold! * 1.3) * 6 * sx!
  footY! = kneeY! + COS(swing! - fold! * 1.3) * 6 * sy!
  IF footY! > ground THEN footY! = ground
  FOR i = 0 TO sx! * 1.2
    LINE (x! + i, y!)-(kneeX! + i, kneeY!), shade
    IF i < sx! THEN LINE (kneeX! + i, kneeY!)-(footX! + i, footY!), shade
  NEXT
END SUB

SUB NewRace
  ' Draws six horses, looks at the weather and works out the odds.
  FOR i = 1 TO RUNNERS
    DO
      runner(i) = INT(RND * STABLE) + 1
      again = 0
      FOR j = 1 TO i - 1
        IF runner(j) = runner(i) THEN again = 1
      NEXT
    LOOP WHILE again
  NEXT
  weather = INT(RND * 2) * 2 - 1
  muddy = 0                     ' The bookmaker doesn't look out of the window!
  DIM wins(RUNNERS, 2)
  FOR t = 1 TO TRIALS
    GoCourse
    FOR i = 1 TO RUNNERS
      IF place(i) = 1 THEN wins(i, 1) = wins(i, 1) + 1
      IF place(i) <= 2 THEN wins(i, 2) = wins(i, 2) + 1
    NEXT
  NEXT
  FOR i = 1 TO RUNNERS
    FOR k = 1 TO 2
      pays!(i, k) = INT(SHARE * TRIALS / (wins(i, k) + 1) * 10) / 10
      IF pays!(i, k) > 50 THEN pays!(i, k) = 50
      IF pays!(i, k) < 1.1 THEN pays!(i, k) = 1.1
    NEXT
  NEXT
  muddy = weather
  END SUB

SUB PlaceBet
  SCREEN 9, , 1, 0
  CLS
  PALETTE 3, 59
  BigText "DERBY DAY", 24, 10, 4, 14
  LOCATE 2, 60: COLOR 3: PRINT "Race"; : COLOR 15: PRINT race
  LOCATE 3, 60: COLOR 3: PRINT "Purse "; : COLOR 14: PRINT "$"; LTRIM$(STR$(purse&))
  LOCATE 4, 60: COLOR 3: PRINT "Goal  "; : COLOR 15: PRINT "$"; LTRIM$(STR$(GOAL))
  COLOR 3
  LOCATE 7, 6: PRINT "Horse"
  LOCATE 7, 24: PRINT "Last places"
  LOCATE 7, 39: PRINT "Likes"
  LOCATE 7, 50: PRINT "To win"
  LOCATE 7, 61: PRINT "In first two"
  LINE (32, 100)-(610, 100), 8
  COLOR 3
  LOCATE 16, 6
  IF muddy = 1 THEN PRINT "It has rained all night: the ground is muddy." ELSE PRINT "The sun is shining: the ground is dry and hard."
  LOCATE 17, 6: PRINT "The bookmaker never looks at the weather. You should."
  LOCATE 25, 6
  Hint CHR$(24) + CHR$(25), "horse  ": Hint CHR$(27) + CHR$(26), "stake  "
  Hint "Space", "win or first two  ": Hint "Enter", "start  ": Hint "Esc", "leave"
  IF chosen = 0 THEN chosen = 1: kind = 1
  IF stake& > purse& THEN stake& = purse& - purse& MOD 10
  changed = 1
  x = -60
  DO
    t# = TIMER
    IF changed THEN ShowBets
    changed = 0
    ' A horse for good luck gallops by.
    LINE (0, 272)-(639, 326), 5, BF
    DrawHorse x, 322, 1.1, x / 12, horse(runner(chosen)).coat, silk(chosen)
    x = x + 7
    IF x > 700 THEN x = -60
    PCOPY 1, 0
    DO
      k$ = INKEY$
      IF PEN(0) OR PEN(3) THEN                  ' A finger on a horse, or on what it pays
        i = PEN(8) - 8
        IF i >= 0 AND i <= RUNNERS + 1 THEN
          IF i = 0 THEN i = 1
          IF i > RUNNERS THEN i = RUNNERS
          chosen = i: changed = 1
          IF PEN(9) >= 47 THEN kind = 1 - (PEN(9) >= 60)
        END IF
      END IF
      IF k$ <> "" THEN
        changed = 1
        SELECT CASE k$
          CASE CHR$(0) + "H": chosen = (chosen + RUNNERS - 2) MOD RUNNERS + 1
          CASE CHR$(0) + "P": chosen = chosen MOD RUNNERS + 1
          CASE CHR$(0) + "K": IF stake& > 10 THEN stake& = stake& - 10
          CASE CHR$(0) + "M": IF stake& + 10 <= purse& THEN stake& = stake& + 10
          CASE " ": kind = 3 - kind
          CASE CHR$(ESC): leaving = 1
          CASE CHR$(13): EXIT DO
        END SELECT
      END IF
    LOOP WHILE TIMER < t# + .05 AND TIMER >= t# AND leaving = 0
  LOOP UNTIL k$ = CHR$(13) OR leaving
  purse& = purse& - stake&
END SUB

SUB Hint (keyName$, what$)
  COLOR 15: PRINT keyName$; " "; : COLOR 3: PRINT what$;
END SUB

SUB PhotoFinish (one, two)
  ' The first two on the line, large and in grey.
  ' One flash of the camera, no more: quick flashes can make people ill.
  LINE (0, 0)-(639, 349), 7, BF: PCOPY 1, 0: SOUND 3000, 1
  t# = TIMER: DO: LOOP WHILE TIMER < t# + .1 AND TIMER >= t#
  CLS
  PALETTE 4, 7                  ' Light grey
  LINE (20, 34)-(619, 300), 4, BF
  gap! = (clock!(two, PARTS) - clock!(one, PARTS)) * COURSE / PARTS / PARTTIME
  high = one: low = two: IF one > two THEN high = two: low = one
  x1 = 430 - 100: x2 = x1 - gap! * 2.5 - 3
  IF high = two THEN SWAP x1, x2
  DrawHorse x1, 170, 2.5, .6, horse(runner(high)).coat, silk(high)
  DrawHorse x2, 290, 2.5, 2.2, horse(runner(low)).coat, silk(low)
  LINE (430, 34)-(431, 300), 12, BF
  LINE (0, 34)-(19, 300), 0, BF
  LINE (20, 34)-(619, 300), 15, B
  LOCATE 2, 28: COLOR 14: PRINT "P H O T O   F I N I S H"
  LOCATE 23, 14: COLOR 15
  PRINT RTRIM$(horse(runner(one)).who); " beats "; RTRIM$(horse(runner(two)).who); " by a nose!"
  LOCATE 25, 34: COLOR 14: PRINT "Press Enter";
  PCOPY 1, 0
  early = PEN(0)                ' Forget the taps during the race
  DO: k$ = INKEY$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(ESC) OR PEN(0)
  PALETTE 4, 42
  IF k$ = CHR$(ESC) THEN leaving = 1
END SUB

SUB RunRace
  GoCourse
  DIM at!(RUNNERS)
  SCREEN 9, , 1, 0
  CLS
  IF muddy = 1 THEN PALETTE 2, 48: PALETTE 3, 56 ELSE PALETTE 2, 2: PALETTE 3, 34
  PLAY "MB T180 O3 L8 G L16 > C E L8 G G L16 E C L8 E C L4 < G"
  begin# = TIMER + 2.2
  news# = 0
  say$ = "They are at the start..."
  DO
    t# = TIMER
    IF t# < begin# - 9 THEN begin# = t#         ' Midnight
    now! = t# - begin#
    IF now! < 0 THEN now! = 0
    done = 0: lead = 1
    FOR i = 1 TO RUNNERS
      ' In which part is it, and how far in there?
      p = 1
      DO WHILE p < PARTS AND now! > clock!(i, p): p = p + 1: LOOP
      within! = (now! - clock!(i, p - 1)) / (clock!(i, p) - clock!(i, p - 1))
      at!(i) = (p - 1 + within!) * COURSE / PARTS
      IF at!(i) >= COURSE + 260 THEN done = done + 1
      IF at!(i) > at!(lead) THEN lead = i
    NEXT
    ' The first nose is at 440, but the camera waits at the start and the finish.
    seen& = at!(lead) - 440
    IF seen& < -120 THEN seen& = -120
    IF seen& > COURSE - 440 THEN seen& = COURSE - 440
    DrawTrack seen&
    FOR i = 1 TO RUNNERS
      x = at!(i) - seen& - 40   ' The nose is 40 dots before the middle
      IF x > -60 AND x < 700 THEN DrawHorse x, 176 + (i - 1) * 28, 1, at!(i) / 24 + i, horse(runner(i)).coat, silk(i)
    NEXT

    ' What the speaker says, and a small map of the race
    IF now! > 0 AND (t# > news# + 1.7 OR t# < news#) THEN
      news# = t#
      second = 0
      FOR i = 1 TO RUNNERS
        IF i <> lead THEN IF second = 0 THEN second = i ELSE IF at!(i) > at!(second) THEN second = i
      NEXT
      a$ = RTRIM$(horse(runner(lead)).who): b$ = RTRIM$(horse(runner(second)).who)
      IF at!(lead) < COURSE THEN
        gap! = at!(lead) - at!(second)
        IF gap! < 25 THEN
          say$ = a$ + " and " + b$ + " side by side!"
        ELSEIF at!(lead) > COURSE * .8 THEN
          say$ = "The last stretch! " + a$ + " before " + b$
        ELSE
          say$ = a$ + " leads, then " + b$
        END IF
      END IF
    END IF
    LOCATE 1, 3: COLOR 15: PRINT say$; SPACE$(60 - LEN(say$));
    LINE (0, 14)-(639, 27), 0, BF
    LINE (16, 20)-(624, 21), 8, BF
    FOR i = 1 TO RUNNERS
      x = 16 + at!(i) / COURSE * 590
      IF x > 616 THEN x = 616
      LINE (x, 16)-(x + 7, 25), silk(i), BF
    NEXT
    LINE (0, 322)-(639, 349), 0, BF
    LOCATE 25, 3: COLOR 7: PRINT "Your bet:";
    COLOR silk(chosen): PRINT " "; CHR$(219); " "; horse(runner(chosen)).who;
    COLOR 7: PRINT BetName$; "   $"; LTRIM$(STR$(stake&));
    PCOPY 1, 0

    IF now! > 0 AND PLAY(0) = 0 THEN            ' Hooves
      SOUND 70, .3: SOUND 32767, .8: SOUND 90, .3: SOUND 32767, .8
    END IF
    IF INKEY$ = CHR$(ESC) THEN leaving = 1
    DO: LOOP WHILE TIMER < t# + .05 AND TIMER >= t#
  LOOP UNTIL done >= 3 OR leaving
END SUB

FUNCTION BetName$
  BetName$ = "to win"
  IF kind = 2 THEN BetName$ = "in the first two"
END FUNCTION

SUB SetUp
  FOR i = 1 TO STABLE
    READ t$
    horse(i).who = t$
    horse(i).strength = RND * 3 - 1.5
    horse(i).moody = 3 + RND * 4
    horse(i).likesMud = INT(RND * 3) - 1
    horse(i).coat = VAL(MID$("060015060015", (i MOD 6) * 2 + 1, 2))      ' Brown, black, white
    ' Its last races went more or less as its strength lets one expect.
    FOR j = 1 TO 3
      p = 3.5 - horse(i).strength * 1.2 + (RND + RND - 1) * 2.5
      IF p < 1 THEN p = 1
      IF p > RUNNERS THEN p = RUNNERS
      MID$(t$, j, 1) = CHR$(48 + p)
    NEXT
    horse(i).form = t$
  NEXT
  FOR i = 1 TO RUNNERS: silk(i) = 8 + i: NEXT
  ' Colours from 0 to 63: 1, 2, 4 are blue, green and red, and 8, 16 and 32 a
  ' little more of each.
  PALETTE 1, 43: PALETTE 4, 42: PALETTE 5, 16
  PALETTE 6, 20: PALETTE 7, 46: PALETTE 8, 56
  PALETTE 9, 25: PALETTE 10, 18: PALETTE 11, 27
  PALETTE 12, 36: PALETTE 13, 45: PALETTE 14, 54
  ' The crowd is a dotted line: 16 bits, turned by one place for each step.
  bits& = &HC631&
  FOR i = 0 TO 15
    IF bits& > 32767 THEN muster(i) = bits& - 65536 ELSE muster(i) = bits&
    bits& = (bits& * 2) MOD 65536 + bits& \ 32768
  NEXT
END SUB

SUB ShowBets
  FOR i = 1 TO RUNNERS
    h = runner(i)
    LOCATE 8 + i, 3
    IF i = chosen THEN COLOR 14: PRINT CHR$(16);  ELSE PRINT " ";
    COLOR silk(i): PRINT CHR$(219); CHR$(219); " ";
    IF i = chosen THEN COLOR 15 ELSE COLOR 3
    PRINT horse(h).who;
    FOR j = 1 TO 3
      LOCATE 8 + i, 24 + j * 3: PRINT MID$(horse(h).form, j, 1);
    NEXT
    LOCATE 8 + i, 39
    IF horse(h).likesMud = 1 THEN PRINT "mud";
    IF horse(h).likesMud = 0 THEN PRINT "all";
    IF horse(h).likesMud = -1 THEN PRINT "dry";
    IF i = chosen AND kind = 1 THEN COLOR 14 ELSE COLOR 3
    LOCATE 8 + i, 50: PRINT USING "##.# x"; pays!(i, 1);
    IF i = chosen AND kind = 2 THEN COLOR 14 ELSE COLOR 3
    LOCATE 8 + i, 63: PRINT USING "##.# x"; pays!(i, 2);
  NEXT
  LOCATE 19, 1: PRINT SPACE$(80);
  LOCATE 19, 6: COLOR 15
  PRINT "You bet $"; LTRIM$(STR$(stake&)); " on "; RTRIM$(horse(runner(chosen)).who); " "; BetName$; ".";
  COLOR 3: PRINT " That would pay $"; LTRIM$(STR$(INT(stake& * pays!(chosen, kind)))); ".";
END SUB

SUB ShowResult
  DIM order(RUNNERS)
  FOR i = 1 TO RUNNERS
    IF order(place(i)) > 0 THEN place(i) = place(i) + 1
    order(place(i)) = i
    h = runner(i)
    horse(h).form = MID$(horse(h).form, 2) + CHR$(48 + place(i))
  NEXT
  gap! = (clock!(order(2), PARTS) - clock!(order(1), PARTS)) * COURSE / PARTS / PARTTIME
  IF gap! < 12 THEN PhotoFinish order(1), order(2)
  IF leaving THEN EXIT SUB

  won& = 0
  IF place(chosen) <= kind THEN won& = INT(stake& * pays!(chosen, kind))
  purse& = purse& + won&
  PALETTE 3, 59
  CLS
  BigText "RESULT", 24, 10, 4, 14
  FOR p = 1 TO RUNNERS
    i = order(p)
    LOCATE 7 + p, 6: COLOR 15: PRINT USING "#. "; p;
    COLOR silk(i): PRINT CHR$(219); CHR$(219); " ";
    IF i = chosen THEN COLOR 14 ELSE COLOR 3
    PRINT horse(runner(i)).who;
    IF p > 1 THEN
      ' A horse is about 70 dots long.
      behind! = (clock!(i, PARTS) - clock!(order(1), PARTS)) * COURSE / PARTS / PARTTIME / 70
      LOCATE 7 + p, 32: PRINT USING "##.# lengths behind"; behind!;
    END IF
  NEXT
  LOCATE 16, 6
  IF won& > 0 THEN
    COLOR 10: PRINT "Your horse did it! You get $"; LTRIM$(STR$(won&)); "."
    PLAY "MB T190 O3 L16 G > C E G L4 > C"
  ELSE
    COLOR 12: PRINT RTRIM$(horse(runner(chosen)).who); " didn't make it. Your $"; LTRIM$(STR$(stake&)); " is gone."
    PLAY "MB T140 O2 L8 E- D L4 C"
  END IF
  LOCATE 18, 6: COLOR 3: PRINT "Your purse: "; : COLOR 14: PRINT "$"; LTRIM$(STR$(purse&));
  COLOR 3: PRINT "    Goal: $"; LTRIM$(STR$(GOAL))
  bar& = purse&: IF bar& > GOAL THEN bar& = GOAL
  LINE (40, 260)-(600, 272), 8, BF
  LINE (40, 260)-(40 + 560! * bar& / GOAL, 272), 14, BF
  LOCATE 24, 6: Hint "Enter", "go on   ": Hint "Esc", "leave"
  PCOPY 1, 0
  early = PEN(0)                ' Forget the taps that came too early
  DO: k$ = INKEY$: LOOP UNTIL k$ = CHR$(13) OR k$ = CHR$(ESC) OR PEN(0)
  IF k$ = CHR$(ESC) THEN leaving = 1
END SUB
