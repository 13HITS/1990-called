' Title: Sorting Race
' Kind: Science
' About: Eight ways to put bars in order, racing side by side.
' Keys: Left/Right order or method, Up/Down speed, Enter a closer look, Space pause, Esc back.
' Touch: Tap a race for a closer look, the order or the speed to change it, and the text below for a pause.
'
' Each method first sorts a copy of the bars out of sight, and notes down every
' compare and every swap. The race then plays all those notes back at once.
'
' Things to try: more bars (BARS, at most 36 fit in a lane), another set of gaps
' in SUB ShellSort, or a method of your own instead of one of the eight.
DEFINT A-Z
CONST BARS = 36
CONST METHODS = 8
CONST MOSTNOTES = 1400
CONST FIRSTINK = 1, INKS = 10   ' Colours of the bars, from short to tall
CONST FRAME = 11, SWAPPED = 12, SOFT = 13, LOOKED = 15

DIM SHARED start(BARS)                  ' The order that everyone begins with
DIM SHARED row(BARS)                    ' What a method is sorting now
DIM SHARED notes(METHODS, MOSTNOTES)    ' a * 100 + b, below 0 for a swap
DIM SHARED noteCount(METHODS), current
DIM SHARED bar(METHODS, BARS)           ' What the lanes show
DIM SHARED at(METHODS), lastA(METHODS), lastB(METHODS)
DIM SHARED looks(METHODS), swaps(METHODS), place(METHODS)
DIM SHARED laneX, laneY, barWide, unit  ' Where bars go: left, bottom, and sizes
DIM SHARED method$(METHODS), text1$(METHODS), text2$(METHODS)
DIM SHARED speed, pause!(5), chosen

FOR i = 1 TO METHODS
  READ method$(i), text1$(i), text2$(i)
NEXT
pause!(1) = .2: pause!(2) = .08: pause!(3) = .03: pause!(4) = .015: pause!(5) = 0
speed = 3
order = 1
chosen = 8
RANDOMIZE TIMER

SCREEN 12
PEN ON                                  ' A tap or a click, as a light pen
MakePalette
DO
  MakeOrder order
  RecordAll
  DO
    Race order, answer$
    IF answer$ = "look" THEN CloseLook chosen
  LOOP WHILE answer$ = "look"
LOOP UNTIL answer$ = "end"
SCREEN 0: WIDTH 80
PRINT "All in order."
END

DATA "Bubble sort"
DATA "Walks along the row and swaps two neighbors that stand the wrong way around."
DATA "After each walk the tallest bar left has bubbled up to its place."
DATA "Cocktail sort"
DATA "A bubble sort that walks to and fro, like a barman who shakes a cocktail."
DATA "Tall bars go right on the way out, and short bars go left on the way back."
DATA "Selection sort"
DATA "Looks for the shortest bar in all that is left, and swaps it into place."
DATA "It compares n(n-1)/2 times whatever the order is, but it hardly ever swaps."
DATA "Insertion sort"
DATA "Takes the next bar and swaps it back until the one before it isn't taller."
DATA "People sort playing cards like this. It is great when little is out of order."
DATA "Shell sort"
DATA "Insertion sort with strides: first bars 13 apart, then 4, then neighbors."
DATA "The long strides bring each bar near its place in a few swaps."
DATA "Comb sort"
DATA "Bubble sort with a comb: it compares bars far apart, then ever closer ones."
DATA "The gap shrinks by a quarter each time. Short bars at the end get home fast."
DATA "Heap sort"
DATA "Makes the row a tree in which each parent is taller than its two children."
DATA "The top is then the tallest: it goes to the end, and the tree is mended."
DATA "Quick sort"
DATA "Picks a bar from the middle, and gets shorter ones left and taller ones right."
DATA "Then it does the same with both parts, and with their parts, until it is done."

SUB Advance (m)
  ' Plays the next note of a method on the screen
  Bars2 m, lastA(m), lastB(m), 0
  at(m) = at(m) + 1
  note = notes(m, at(m))
  a = ABS(note) \ 100
  b = ABS(note) MOD 100
  IF note < 0 THEN
    SWAP bar(m, a), bar(m, b)
    swaps(m) = swaps(m) + 1
    Bars2 m, a, b, SWAPPED
  ELSE
    looks(m) = looks(m) + 1
    Bars2 m, a, b, LOOKED
  END IF
  lastA(m) = a: lastB(m) = b
END SUB

SUB Bars2 (m, a, b, c)
  IF a > 0 THEN DrawBar m, a, c: DrawBar m, b, c
END SUB

SUB BubbleSort
  last = BARS
  DO
    lastSwap = 0
    FOR i = 1 TO last - 1
      IF Taller(i, i + 1) THEN Exchange i, i + 1: lastSwap = i
    NEXT
    last = lastSwap             ' All after the last swap is in order
  LOOP WHILE last > 1
END SUB

SUB CloseLook (m)
  ' One method on the whole screen, with sound
  DO
    CLS
    laneX = 33: barWide = 16: unit = 7
    laneY = 336
    ResetLane m
    COLOR 14: LOCATE 1, 2: PRINT "SORTING";
    COLOR 15: LOCATE 3, 5: PRINT method$(m);
    COLOR SOFT: PRINT "  ("; LTRIM$(STR$(m)); " of"; STR$(METHODS); ")";
    COLOR SOFT
    LOCATE 26, 2: PRINT text1$(m);
    LOCATE 27, 2: PRINT text2$(m);
    ShowKeys "method", "back to the race"
    FOR i = 1 TO BARS: DrawBar m, i, 0: NEXT
    waiting = 0
    DO
      t# = TIMER
      ShowSpeed waiting
      IF at(m) < noteCount(m) AND NOT waiting THEN
        Advance m
        COLOR 15: LOCATE 23, 5
        PRINT USING "Compared ### times,  swapped ### times."; looks(m); swaps(m);
        IF notes(m, at(m)) < 0 AND speed < 5 THEN SOUND 150 + 25 * bar(m, lastA(m)), .4
        IF at(m) = noteCount(m) THEN
          Bars2 m, lastA(m), lastB(m), 0
          COLOR 14: PRINT "  All in order!";
          PLAY "MB T180 O3 L16 C E G > C"
        END IF
      END IF
      DO
        k$ = INKEY$
        IF PEN(0) THEN
          k$ = " "
          IF PEN(2) < 56 THEN k$ = TopKey$
        END IF
      LOOP UNTIL k$ <> "" OR ABS(TIMER - t#) >= pause!(speed) * 3
      SELECT CASE k$
        CASE CHR$(0) + "K": m = m - 1: IF m = 0 THEN m = METHODS
        CASE CHR$(0) + "M": m = m + 1: IF m > METHODS THEN m = 1
        CASE CHR$(0) + "H": IF speed < 5 THEN speed = speed + 1
        CASE CHR$(0) + "P": IF speed > 1 THEN speed = speed - 1
        CASE " ": IF at(m) = noteCount(m) THEN EXIT DO ELSE waiting = NOT waiting
        CASE CHR$(13), CHR$(27): EXIT SUB
      END SELECT
    LOOP UNTIL k$ = CHR$(0) + "K" OR k$ = CHR$(0) + "M"
  LOOP
END SUB

SUB CocktailSort
  first = 1: last = BARS
  DO
    lastSwap = 0
    FOR i = first TO last - 1
      IF Taller(i, i + 1) THEN Exchange i, i + 1: lastSwap = i
    NEXT
    IF lastSwap = 0 THEN EXIT DO
    last = lastSwap
    lastSwap = 0
    FOR i = last - 1 TO first STEP -1
      IF Taller(i, i + 1) THEN Exchange i, i + 1: lastSwap = i
    NEXT
    first = lastSwap + 1
  LOOP UNTIL lastSwap = 0
END SUB

SUB CombSort
  gap = BARS
  DO
    gap = gap * 10 \ 13
    IF gap < 1 THEN gap = 1
    swapsMade = 0
    FOR i = 1 TO BARS - gap
      IF Taller(i, i + gap) THEN Exchange i, i + gap: swapsMade = swapsMade + 1
    NEXT
  LOOP UNTIL gap = 1 AND swapsMade = 0
END SUB

SUB DrawBar (m, i, c)
  ' Colour 0 stands for the colour that goes with the bar's height
  x = laneX + (i - 1) * barWide
  top = laneY - bar(m, i) * unit
  ink = c
  IF ink = 0 THEN ink = FIRSTINK + (bar(m, i) - 1) * INKS \ BARS
  LINE (x, laneY - BARS * unit)-(x + barWide - 2, top), 0, BF
  LINE (x, top)-(x + barWide - 2, laneY), ink, BF
END SUB

SUB Exchange (a, b)
  SWAP row(a), row(b)
  Remember -(a * 100 + b)
END SUB

SUB HeapSort
  FOR i = BARS \ 2 TO 1 STEP -1
    SiftDown i, BARS
  NEXT
  FOR last = BARS TO 2 STEP -1
    Exchange 1, last
    SiftDown 1, last - 1
  NEXT
END SUB

SUB InsertionSort
  FOR i = 2 TO BARS
    j = i
    DO WHILE j > 1
      IF NOT Taller(j - 1, j) THEN EXIT DO
      Exchange j - 1, j
      j = j - 1
    LOOP
  NEXT
END SUB

SUB MakeOrder (order)
  FOR i = 1 TO BARS: start(i) = i: NEXT
  SELECT CASE order
    CASE 1                      ' Random
      FOR i = BARS TO 2 STEP -1
        SWAP start(i), start(INT(RND * i) + 1)
      NEXT
    CASE 2                      ' Nearly in order: five short hops
      FOR i = 1 TO 5
        j = INT(RND * (BARS - 3)) + 1
        SWAP start(j), start(j + 3)
      NEXT
    CASE 3                      ' Backwards
      FOR i = 1 TO BARS: start(i) = BARS + 1 - i: NEXT
    CASE 4                      ' Only four heights
      FOR i = 1 TO BARS: start(i) = (INT(RND * 4) + 1) * BARS \ 4: NEXT
  END SELECT
END SUB

SUB MakePalette
  ' Red + 256 * green + 65536 * blue, each from 0 to 63
  PALETTE 0, 65536 * 12 + 256 * 2 + 2
  PALETTE FRAME, 65536 * 28 + 256 * 14 + 12
  PALETTE SOFT, 65536 * 52 + 256 * 44 + 38
  FOR i = 0 TO INKS - 1         ' From violet through blue and green to yellow
    f! = i / (INKS - 1)
    red = 28 - 66 * f! + 97 * f! * f!
    green = 12 + 44 * f!
    blue = 44 + 32 * f! - 66 * f! * f!
    IF red < 8 THEN red = 8
    PALETTE FIRSTINK + i, 65536 * blue + 256& * green + red
  NEXT
END SUB

SUB QuickSort (first, last)
  i = first: j = last
  middle = (first + last) \ 2
  DO
    DO WHILE Taller(middle, i): i = i + 1: LOOP
    DO WHILE Taller(j, middle): j = j - 1: LOOP
    IF i <= j THEN
      IF i < j THEN
        Exchange i, j
        IF middle = i THEN      ' The bar that we compare with has moved
          middle = j
        ELSEIF middle = j THEN
          middle = i
        END IF
      END IF
      i = i + 1: j = j - 1
    END IF
  LOOP WHILE i <= j
  IF first < j THEN QuickSort first, j
  IF i < last THEN QuickSort i, last
END SUB

SUB Race (order, answer$)
  CLS
  COLOR 14: LOCATE 1, 2: PRINT "SORTING";
  COLOR SOFT: LOCATE 1, 13: PRINT "Order: ";
  COLOR 15
  SELECT CASE order
    CASE 1: PRINT "random": tip$ = "Anything can be anywhere. The four at the bottom are made for this."
    CASE 2: PRINT "nearly sorted": tip$ = "A few bars are out of place. Watch the insertion sort."
    CASE 3: PRINT "backwards": tip$ = "The worst that can happen to a bubble sort and an insertion sort."
    CASE 4: PRINT "four heights": tip$ = "Many bars are as tall as each other, so there is less to put right."
  END SELECT
  COLOR SOFT: LOCATE 27, 2: PRINT tip$;
  ShowKeys "order", "closer look"
  barWide = 4: unit = 3
  FOR m = 1 TO METHODS
    ResetLane m
    SetLane m
    x = laneX - 8
    LINE (x + 2, laneY - 132)-(x + 156, laneY + 38), FRAME, B
    COLOR 15: LOCATE LaneRow(m), LaneColumn(m): PRINT method$(m);
    FOR i = 1 TO BARS: DrawBar m, i, 0: NEXT
  NEXT

  finished = 0
  steps = 0
  waiting = 0
  DO
    t# = TIMER
    ShowSpeed waiting
    IF finished < METHODS AND NOT waiting THEN
      steps = steps + 1
      rank = finished + 1
      FOR m = 1 TO METHODS
        IF at(m) < noteCount(m) THEN
          SetLane m
          Advance m
          COLOR SOFT: LOCATE LaneRow(m) + 9, LaneColumn(m)
          PRINT USING "Compared ###"; looks(m);
          LOCATE LaneRow(m) + 10, LaneColumn(m)
          PRINT USING "Swapped  ###"; swaps(m);
          IF at(m) = noteCount(m) THEN
            Bars2 m, lastA(m), lastB(m), 0
            finished = finished + 1
            COLOR 14: LOCATE LaneRow(m), LaneColumn(m) + 15
            PRINT MID$("1st2nd3rd4th5th6th7th8th", rank * 3 - 2, 3);
            SOUND 900 - 70 * rank, 1
            IF rank = 1 THEN winner = m: least = steps
            loser = m
          END IF
        END IF
      NEXT
      IF finished = METHODS THEN
        COLOR 14: LOCATE 27, 2: PRINT SPACE$(78);
        LOCATE 27, 2: PRINT method$(winner); " won in"; least; "steps. "; method$(loser);
        PRINT " took"; STR$(steps); ":"; INT(10 * steps / least + .5) / 10; "times as many.";
        COLOR SOFT: LOCATE 28, 2
        PRINT "Space races again with other bars. Enter shows how one of them works.";
      END IF
    END IF

    DO
      k$ = INKEY$
      IF PEN(0) THEN
        IF PEN(2) < 38 THEN
          k$ = TopKey$
        ELSEIF PEN(2) > 406 THEN
          k$ = " "
        ELSE                            ' A lane: a closer look at that one
          chosen = PEN(1) \ 160 + 1
          IF PEN(2) > 220 THEN chosen = chosen + 4
          k$ = CHR$(13)
        END IF
      END IF
    LOOP UNTIL k$ <> "" OR ABS(TIMER - t#) >= pause!(speed)
    answer$ = "again"
    SELECT CASE k$
      CASE CHR$(0) + "K": order = order - 1: IF order = 0 THEN order = 4
      CASE CHR$(0) + "M": order = order + 1: IF order > 4 THEN order = 1
      CASE CHR$(0) + "H": IF speed < 5 THEN speed = speed + 1
      CASE CHR$(0) + "P": IF speed > 1 THEN speed = speed - 1
      CASE CHR$(13): answer$ = "look": EXIT SUB
      CASE CHR$(27): answer$ = "end": EXIT SUB
      CASE " ": IF finished = METHODS THEN EXIT SUB ELSE waiting = NOT waiting
    END SELECT
  LOOP UNTIL k$ = CHR$(0) + "K" OR k$ = CHR$(0) + "M"
END SUB

SUB RecordAll
  FOR current = 1 TO METHODS
    FOR i = 1 TO BARS: row(i) = start(i): NEXT
    noteCount(current) = 0
    SELECT CASE current
      CASE 1: BubbleSort
      CASE 2: CocktailSort
      CASE 3: SelectionSort
      CASE 4: InsertionSort
      CASE 5: ShellSort
      CASE 6: CombSort
      CASE 7: HeapSort
      CASE 8: QuickSort 1, BARS
    END SELECT
  NEXT
END SUB

SUB Remember (note)
  IF noteCount(current) < MOSTNOTES THEN
    noteCount(current) = noteCount(current) + 1
    notes(current, noteCount(current)) = note
  END IF
END SUB

SUB ResetLane (m)
  FOR i = 1 TO BARS: bar(m, i) = start(i): NEXT
  at(m) = 0
  lastA(m) = 0
  looks(m) = 0
  swaps(m) = 0
END SUB

SUB SelectionSort
  FOR i = 1 TO BARS - 1
    shortest = i
    FOR j = i + 1 TO BARS
      IF Taller(shortest, j) THEN shortest = j
    NEXT
    IF shortest <> i THEN Exchange i, shortest
  NEXT
END SUB

SUB SetLane (m)
  ' Two rows of four lanes, each 160 pixels wide
  laneX = ((m - 1) MOD 4) * 160 + 8
  laneY = LaneRow(m) * 16 + 124
END SUB

SUB ShellSort
  gap = 13
  DO WHILE gap > 0
    FOR i = gap + 1 TO BARS
      j = i
      DO WHILE j > gap
        IF NOT Taller(j - gap, j) THEN EXIT DO
        Exchange j - gap, j
        j = j - gap
      LOOP
    NEXT
    gap = gap \ 3               ' 13, 4, 1 and done
  LOOP
END SUB

SUB ShowKeys (across$, enter$)
  COLOR SOFT: LOCATE 30, 2
  PRINT CHR$(27); CHR$(26); " "; across$; "   "; CHR$(24); CHR$(25);
  PRINT " speed   Space pause   Enter "; enter$; "   Esc ";
  IF across$ = "order" THEN PRINT "end";  ELSE PRINT "back";
END SUB

SUB ShowSpeed (waiting)
  COLOR 14: LOCATE 1, 56
  IF waiting THEN PRINT "Paused"; ELSE PRINT "      ";
  COLOR SOFT: LOCATE 1, 68: PRINT "Speed ";
  COLOR 15: PRINT STRING$(speed, 254); STRING$(5 - speed, 250);
END SUB

SUB SiftDown (top, last)
  ' Lets a bar sink until both of its children are shorter
  parent = top
  DO WHILE parent * 2 <= last
    child = parent * 2
    IF child < last THEN
      IF Taller(child + 1, child) THEN child = child + 1
    END IF
    IF NOT Taller(child, parent) THEN EXIT DO
    Exchange parent, child
    parent = child
  LOOP
END SUB

FUNCTION LaneColumn (m)
  LaneColumn = ((m - 1) MOD 4) * 20 + 2
END FUNCTION

FUNCTION LaneRow (m)
  LaneRow = 3 + ((m - 1) \ 4) * 12
END FUNCTION

FUNCTION Taller (a, b)
  IF a = b THEN EXIT FUNCTION
  Remember a * 100 + b
  Taller = row(a) > row(b)
END FUNCTION

FUNCTION TopKey$
  ' The key for a tap at the top: the speed's left or right part, or what comes next
  TopKey$ = CHR$(0) + "M"
  IF PEN(1) > 500 THEN TopKey$ = CHR$(0) + "P"
  IF PEN(1) > 584 THEN TopKey$ = CHR$(0) + "H"
END FUNCTION
