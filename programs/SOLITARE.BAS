' Title: Klondike Solitaire
' Kind: Board and cards
' About: The classic card game. Every deal has been tried, and can be won.
' Keys: Arrows move, Enter picks up and puts down, Space sends a card home. U: undo, H: hint, Esc: stop.
' Touch: Tap a card, and then its new place, or drag it there. Tap it twice to send it home.
DEFINT A-Z

' Things to try: the size of the cards, how far they lie apart, and how the computer tries a deal (in NextMove).
CONST CARDW = 64, CARDH = 88    ' The size of a card, in pixels
CONST PIP = 6, PIPX = 13, PIPY = 4                      ' The size of the suits on a card, and how far apart they are
CONST LEFTX = 36, STEPX = 84    ' Where the first column is, and the distance to the next
CONST TOPY = 22, COLUMNY = 122, BOTTOMY = 460
CONST DOWNGAP = 7, UPGAP = 19   ' How much is seen of a covered card that lies face down, and face up
CONST UNDOS = 200               ' How many moves can be taken back

' The piles. Each is a text with one character for a card, and the last one lies on top. The character is the number of
' the card, 0 to 51, plus 64 if it lies face up.
CONST STOCK = 0, WASTE = 1, HOME = 2, FIRSTCOLUMN = 6, UNDOBUTTON = 13, HINTBUTTON = 14
CONST FACEUP = 64

CONST SPADES = 0, HEARTS = 1, CLUBS = 2, DIAMONDS = 3
CONST TRUE = -1, FALSE = 0

' The colours. Their looks are set in SetColours.
CONST SHADOW = 1, PAPER = 2, RED = 3, INK = 4, EDGE = 5, BACK = 6, BACKLIGHT = 7, GOLD = 8, CREAM = 9, GREY = 10

DIM SHARED pile$(0 TO 12)
DIM SHARED past$(1 TO UNDOS), pastCount                 ' How the piles were before each move
DIM SHARED turn                                         ' How many cards you turn at a time: 1 or 3
DIM SHARED moves, started#, shownTime
DIM SHARED font(32 TO 126, 0 TO 15)
DIM SHARED pips(120, 0 TO 7), cardBack(1420)
DIM SHARED block(5400), under(5400)                     ' For cards that move
DIM SHARED tapX, tapY                                   ' Where the screen was touched
DIM SHARED touching                                     ' TRUE until a finger goes up again

SCREEN 12
PEN ON
LoadFont
MakePictures
SetColours
turn = 1
DO
  TitleScreen leaving
  IF leaving THEN EXIT DO
  DO
    NewDeal
    PlayDeal result$
    IF result$ = "won" THEN Celebrate
  LOOP UNTIL result$ = "menu"
LOOP
SCREEN 0: WIDTH 80
PRINT "Thanks for playing."
END

' Plays one deal. The result is "won", "again" for another deal, or "menu".
SUB PlayDeal (result$)
  DrawTable
  at = STOCK                            ' The pile under the cursor
  deep = 1                              ' How many of its cards the cursor takes
  held = -1                             ' The pile whose cards you have picked up
  i = PEN(0)                            ' Forget taps from before the cards were there
  DO
    DrawCursor at, deep
    WaitForKey k$
    DrawPile at
    IF at >= UNDOBUTTON THEN DrawButtons -1
    DrawStatus
    tapped = k$ = "TAP"
    IF tapped OR k$ = "DROP" THEN TouchPile at, deep, held, heldCount, k$
    SELECT CASE k$
      CASE CHR$(0) + "K", CHR$(0) + "M", CHR$(0) + "H", CHR$(0) + "P"
        MoveCursor k$, at, deep, held
      CASE CHR$(13)
        IF held >= 0 THEN
          source = held
          held = -1
          DrawPile source
          IF at = source THEN           ' Twice on the same card: it goes home if it can
            IF heldCount = 1 THEN SendHome source
          ELSEIF at >= UNDOBUTTON THEN
            SOUND 110, 2
          ELSEIF Fits(source, heldCount, at) THEN
            MoveCards source, heldCount, at
            deep = 1
          ELSE
            SOUND 110, 2
            Hello "That card doesn't fit there."
          END IF
        ELSEIF at = STOCK THEN
          TurnCards
        ELSEIF at = UNDOBUTTON THEN
          TakeBack
        ELSEIF at = HINTBUTTON THEN
          GiveHint at, deep
        ELSEIF pile$(at) <> "" THEN
          held = at: heldCount = deep
          SOUND 400, .5
          IF tapped THEN
            Hello "Tap the place where it goes. Tap it again to send it home."
          ELSE
            Hello "Go to another pile and press Enter. Enter here again sends it home."
          END IF
        END IF
      CASE " "
        held = -1
        IF at = STOCK THEN TurnCards ELSE IF at < UNDOBUTTON THEN SendHome at
        deep = 1
      CASE "U", CHR$(8): held = -1: TakeBack: deep = 1
      CASE "H": held = -1: GiveHint at, deep
      CASE CHR$(27)
        Hello "Stop this deal?   Enter: deal again   Esc: menu   Another key: go on"
        k$ = KeyOrTap$
        IF k$ = CHR$(13) THEN result$ = "again": EXIT SUB
        IF k$ = CHR$(27) THEN result$ = "menu": EXIT SUB
        DrawStatus
    END SELECT
    IF at >= FIRSTCOLUMN AND at < UNDOBUTTON THEN            ' The cursor takes no more cards than lie face up
      IF deep > FaceUps(at) THEN deep = FaceUps(at)
      IF deep < 1 THEN deep = 1
    ELSE
      deep = 1
    END IF
    IF held >= 0 THEN MarkCards held, heldCount
    IF AllFaceUp THEN FinishDeal
    ready = LEN(pile$(2)) + LEN(pile$(3)) + LEN(pile$(4)) + LEN(pile$(5))
  LOOP UNTIL ready = 52
  result$ = "won"
END SUB

' Moves the cursor. In a column, Up and Down go over the cards that lie face up.
SUB MoveCursor (k$, at, deep, held)
  place = PlaceOf(at)
  SELECT CASE k$
    CASE CHR$(0) + "K", CHR$(0) + "M"
      IF k$ = CHR$(0) + "K" THEN place = (place + 6) MOD 7 ELSE place = (place + 1) MOD 7
      IF at < FIRSTCOLUMN OR at >= UNDOBUTTON THEN at = TopPile(place) ELSE at = FIRSTCOLUMN + place
      deep = 1
    CASE CHR$(0) + "H"
      IF at = HINTBUTTON THEN
        at = UNDOBUTTON
      ELSEIF at >= FIRSTCOLUMN AND at < UNDOBUTTON THEN
        IF deep < FaceUps(at) AND held < 0 THEN
          deep = deep + 1
        ELSE
          at = TopPile(place): deep = 1
          IF at = UNDOBUTTON THEN at = HINTBUTTON
        END IF
      END IF
    CASE CHR$(0) + "P"
      IF at = UNDOBUTTON THEN
        at = HINTBUTTON
      ELSEIF at < FIRSTCOLUMN OR at = HINTBUTTON THEN
        at = FIRSTCOLUMN + place
        IF held < 0 AND FaceUps(at) > 1 THEN deep = FaceUps(at) ELSE deep = 1
      ELSEIF deep > 1 THEN
        deep = deep - 1
      END IF
  END SELECT
END SUB

' A tap goes to a pile and is like Enter there. In a column it takes the card that was touched, and those that lie on it.
SUB TouchPile (at, deep, held, heldCount, k$)
  p = PileAt(tapX, tapY)
  IF k$ = "DROP" AND (held < 0 OR p < HOME OR p >= UNDOBUTTON) THEN EXIT SUB
  at = p
  deep = 1
  IF at >= FIRSTCOLUMN AND at < UNDOBUTTON THEN
    DO WHILE deep < FaceUps(at)
      IF tapY >= CardY(at, LEN(pile$(at)) - deep + 1) THEN EXIT DO
      deep = deep + 1
    LOOP
  END IF
  IF held >= 0 THEN
    IF at >= UNDOBUTTON OR (at < HOME AND at <> held) OR (at = held AND deep <> heldCount) THEN
      DrawPile held                     ' No card can go there, so this is something new
      held = -1
    ELSEIF held >= FIRSTCOLUMN AND NOT Fits(held, heldCount, at) THEN
      FOR i = 1 TO FaceUps(held)        ' Perhaps more or fewer of its cards go there
        IF Fits(held, i, at) THEN heldCount = i: EXIT FOR
      NEXT
    END IF
  END IF
  k$ = CHR$(13)
END SUB

' The pile at a place of the screen, or the nearest one.
FUNCTION PileAt (x, y)
  place = (x - LEFTX + 10) \ STEPX
  IF place > 6 THEN place = 6
  IF y < COLUMNY - 8 THEN
    IF place = 2 AND x < 214 THEN place = 1             ' Three cards of the waste need more room
    p = TopPile(place)
    IF p = UNDOBUTTON AND y > TOPY + 43 THEN p = HINTBUTTON
  ELSE
    p = FIRSTCOLUMN + place
  END IF
  PileAt = p
END FUNCTION

' Which of the seven places from left to right a pile is on, and the other way round for the top row.
FUNCTION PlaceOf (p)
  SELECT CASE p
    CASE STOCK, WASTE: PlaceOf = p
    CASE HOME TO HOME + 3: PlaceOf = p + 1
    CASE UNDOBUTTON, HINTBUTTON: PlaceOf = 2
    CASE ELSE: PlaceOf = p - FIRSTCOLUMN
  END SELECT
END FUNCTION

FUNCTION TopPile (place)
  TopPile = place - 1
  IF place < 2 THEN TopPile = place
  IF place = 2 THEN TopPile = UNDOBUTTON
END FUNCTION

' --- The rules -------------------------------------------------------------------------------------------------------

FUNCTION CardAt (p, i)
  CardAt = ASC(MID$(pile$(p), i, 1)) AND 63
END FUNCTION

' How many cards of a pile lie face up.
FUNCTION FaceUps (p)
  n = 0
  FOR i = LEN(pile$(p)) TO 1 STEP -1
    IF ASC(MID$(pile$(p), i, 1)) < FACEUP THEN EXIT FOR
    n = n + 1
  NEXT
  FaceUps = n
END FUNCTION

FUNCTION AllFaceUp
  AllFaceUp = FALSE
  FOR p = FIRSTCOLUMN TO FIRSTCOLUMN + 6
    IF FaceUps(p) < LEN(pile$(p)) THEN EXIT FUNCTION
  NEXT
  AllFaceUp = TRUE
END FUNCTION

' Whether the top cards of one pile may go to another.
FUNCTION Fits (source, count, target)
  Fits = FALSE
  IF source = target OR target < HOME OR LEN(pile$(source)) < count THEN EXIT FUNCTION
  card = CardAt(source, LEN(pile$(source)) - count + 1)
  rank = card MOD 13
  suit = card \ 13
  IF pile$(target) = "" THEN
    ' An ace starts a pile at the top, a king starts an empty column.
    IF target < FIRSTCOLUMN THEN Fits = (rank = 0 AND count = 1) ELSE Fits = (rank = 12)
  ELSE
    onto = CardAt(target, LEN(pile$(target)))
    IF target < FIRSTCOLUMN THEN
      Fits = (count = 1 AND onto \ 13 = suit AND onto MOD 13 = rank - 1)
    ELSE                                ' Red and black in turn, going down
      Fits = ((onto \ 13 + suit) MOD 2 = 1 AND onto MOD 13 = rank + 1)
    END IF
  END IF
END FUNCTION

' The pile at the top where the last card of a pile can go, or 0.
FUNCTION HomeFor (p)
  HomeFor = 0
  IF pile$(p) = "" OR (p >= HOME AND p < FIRSTCOLUMN) THEN EXIT FUNCTION
  FOR target = HOME + 3 TO HOME STEP -1
    IF Fits(p, 1, target) THEN HomeFor = target
  NEXT
END FUNCTION

' Finds a sensible move. It gives source = -1 if it has no idea. idle is how often cards were turned since the last move.
' The computer tries every deal with this before you get it, and gives hints with it.
SUB NextMove (idle, source, count, target)
  FOR source = FIRSTCOLUMN + 6 TO WASTE STEP -1              ' First, send cards home
    IF source >= FIRSTCOLUMN OR source = WASTE THEN
      target = HomeFor(source)
      count = 1
      IF target > 0 THEN EXIT SUB
    END IF
  NEXT
  best = 0                              ' Then, uncover the column with the most hidden cards
  FOR p = FIRSTCOLUMN TO FIRSTCOLUMN + 6
    ups = FaceUps(p)
    hidden = LEN(pile$(p)) - ups
    IF ups > 0 AND hidden > best THEN
      FOR q = FIRSTCOLUMN TO FIRSTCOLUMN + 6
        IF Fits(p, ups, q) THEN best = hidden: source = p: count = ups: target = q
      NEXT
    END IF
  NEXT
  IF best > 0 THEN EXIT SUB
  FOR p = FIRSTCOLUMN TO FIRSTCOLUMN + 6          ' Then, use the card that was turned
    IF Fits(WASTE, 1, p) THEN source = WASTE: count = 1: target = p: EXIT SUB
  NEXT
  source = -1
  IF idle <= (LEN(pile$(STOCK)) + LEN(pile$(WASTE))) \ turn + 2 AND pile$(STOCK) + pile$(WASTE) <> "" THEN source = STOCK
END SUB

' Turns cards from the stock, or turns the whole waste over when the stock is empty.
SUB TurnStock
  IF pile$(STOCK) = "" THEN
    FOR i = LEN(pile$(WASTE)) TO 1 STEP -1
      pile$(STOCK) = pile$(STOCK) + CHR$(CardAt(WASTE, i))
    NEXT
    pile$(WASTE) = ""
  ELSE
    FOR i = 1 TO turn
      n = LEN(pile$(STOCK))
      IF n > 0 THEN
        pile$(WASTE) = pile$(WASTE) + CHR$(CardAt(STOCK, n) + FACEUP)
        pile$(STOCK) = LEFT$(pile$(STOCK), n - 1)
      END IF
    NEXT
  END IF
END SUB

' Moves cards without showing it, and turns over the card that was under them.
SUB PutCards (source, count, target)
  n = LEN(pile$(source))
  pile$(target) = pile$(target) + RIGHT$(pile$(source), count)
  pile$(source) = LEFT$(pile$(source), n - count)
  IF source >= FIRSTCOLUMN AND n > count THEN MID$(pile$(source), n - count, 1) = CHR$(CardAt(source, n - count) + FACEUP)
END SUB

' Shuffles and deals until the computer has found a way to win.
SUB NewDeal
  DIM deck(51)
  CLS
  DrawText 200, 180, "SHUFFLING", 3, SHADOW
  DrawText 197, 177, "SHUFFLING", 3, PAPER
  RANDOMIZE TIMER
  DO
    tries = tries + 1
    Centre 18, "Looking for a deal that can be won:" + STR$(tries), GREY
    SOUND 1000 + 400 * (tries MOD 2), .3
    FOR i = 0 TO 51: deck(i) = i: NEXT
    FOR i = 51 TO 1 STEP -1
      SWAP deck(i), deck(INT(RND * (i + 1)))
    NEXT
    FOR p = 0 TO 12: pile$(p) = "": NEXT
    n = 0
    FOR p = 0 TO 6
      FOR i = 0 TO p
        IF i = p THEN up = FACEUP ELSE up = 0
        pile$(FIRSTCOLUMN + p) = pile$(FIRSTCOLUMN + p) + CHR$(deck(n) + up)
        n = n + 1
      NEXT
    NEXT
    FOR i = n TO 51
      pile$(STOCK) = pile$(STOCK) + CHR$(deck(i))
    NEXT
    deal$ = AllPiles$

    idle = 0
    DO
      NextMove idle, source, count, target
      IF source = STOCK THEN
        TurnStock
        idle = idle + 1
      ELSEIF source > 0 THEN
        PutCards source, count, target
        idle = 0
      END IF
    LOOP UNTIL source < 0
    ready = LEN(pile$(2)) + LEN(pile$(3)) + LEN(pile$(4)) + LEN(pile$(5))
  LOOP UNTIL ready = 52
  SetPiles deal$
  pastCount = 0
  moves = 0
  started# = TIMER
END SUB

' All piles in one text, to remember them, and back again.
FUNCTION AllPiles$
  FOR p = 0 TO 12
    t$ = t$ + pile$(p) + CHR$(255)
  NEXT
  AllPiles$ = t$
END FUNCTION

SUB SetPiles (t$)
  i = 1
  FOR p = 0 TO 12
    j = INSTR(i, t$, CHR$(255))
    pile$(p) = MID$(t$, i, j - i)
    i = j + 1
  NEXT
END SUB

' --- What you can do -------------------------------------------------------------------------------------------------

SUB Remember
  IF pastCount = UNDOS THEN             ' Forget the oldest
    FOR i = 1 TO UNDOS - 1: past$(i) = past$(i + 1): NEXT
    pastCount = pastCount - 1
  END IF
  pastCount = pastCount + 1
  past$(pastCount) = AllPiles$
  moves = moves + 1
END SUB

SUB TakeBack
  IF pastCount = 0 THEN SOUND 110, 2: EXIT SUB
  SetPiles past$(pastCount)
  pastCount = pastCount - 1
  moves = moves + 1
  SOUND 300, .5
  FOR p = 0 TO 12: DrawPile p: NEXT
END SUB

SUB TurnCards
  IF pile$(STOCK) + pile$(WASTE) = "" THEN SOUND 110, 2: EXIT SUB
  Remember
  again = pile$(STOCK) = ""
  TurnStock
  DrawPile STOCK
  DrawPile WASTE
  IF again THEN SOUND 300, 1: SOUND 250, 1 ELSE SOUND 1200, .3
END SUB

SUB SendHome (p)
  target = HomeFor(p)
  IF target > 0 THEN MoveCards p, 1, target ELSE SOUND 110, 2: Hello "That card can't go home yet."
END SUB

SUB GiveHint (at, deep)
  NextMove 0, source, count, target
  IF source > 0 THEN
    name1$ = CardName$(CardAt(source, LEN(pile$(source)) - count + 1))
    IF target < FIRSTCOLUMN THEN
      Hello "Send the " + name1$ + " home."
    ELSEIF pile$(target) = "" THEN
      Hello "Put the " + name1$ + " in the empty column."
    ELSE
      Hello "Put the " + name1$ + " on the " + CardName$(CardAt(target, LEN(pile$(target)))) + "."
    END IF
    at = source: deep = count
  ELSEIF source = STOCK THEN
    Hello "Turn a card from the stock."
    at = STOCK
  ELSE
    Hello "I have no idea."
  END IF
END SUB

FUNCTION CardName$ (card)
  rank$ = RTRIM$(MID$("ace  2    3    4    5    6    7    8    9    10   jack queenking ", (card MOD 13) * 5 + 1, 5))
  CardName$ = rank$ + " of " + RTRIM$(MID$("spades  hearts  clubs   diamonds", (card \ 13) * 8 + 1, 8))
END FUNCTION

' When every card lies face up, nothing can go wrong any more. The rest goes home by itself.
SUB FinishDeal
  Hello "All cards are open. The rest goes home by itself."
  DO
    moved = FALSE
    FOR p = WASTE TO FIRSTCOLUMN + 6
      target = HomeFor(p)
      IF target > 0 THEN MoveCards p, 1, target: moved = TRUE
    NEXT
    IF NOT moved THEN                   ' Find a card in the stock or the waste
      all$ = pile$(STOCK) + pile$(WASTE)
      FOR i = 1 TO LEN(all$)
        pile$(WASTE) = CHR$((ASC(MID$(all$, i, 1)) AND 63) + FACEUP)
        IF HomeFor(WASTE) > 0 THEN
          pile$(STOCK) = LEFT$(all$, i - 1) + MID$(all$, i + 1)
          DrawPile STOCK
          MoveCards WASTE, 1, HomeFor(WASTE)
          moved = TRUE
          EXIT FOR
        END IF
      NEXT
    END IF
  LOOP WHILE moved
END SUB

' --- The pictures ----------------------------------------------------------------------------------------------------

FUNCTION PileX (p)
  PileX = LEFTX + PlaceOf(p) * STEPX
END FUNCTION

' Where a card lies. Long columns are pushed together so that they fit.
FUNCTION CardX (p, i)
  CardX = PileX(p)
  IF p = WASTE AND turn = 3 THEN        ' The last three cards of the waste lie side by side
    n = LEN(pile$(WASTE))
    first = n - 2
    IF first < 1 THEN first = 1
    IF i > first THEN CardX = PileX(p) + (i - first) * 14
  END IF
END FUNCTION

FUNCTION CardY (p, i)
  IF p < FIRSTCOLUMN THEN
    CardY = TOPY
  ELSE
    ups = FaceUps(p)
    hidden = LEN(pile$(p)) - ups
    gap = UPGAP
    IF ups > 1 THEN
      room = (BOTTOMY - COLUMNY - CARDH - hidden * DOWNGAP) \ (ups - 1)
      IF room < gap THEN gap = room
    END IF
    IF i <= hidden THEN y = (i - 1) * DOWNGAP ELSE y = hidden * DOWNGAP + (i - hidden - 1) * gap
    CardY = COLUMNY + y
  END IF
END FUNCTION

SUB DrawPile (p)
  IF p >= UNDOBUTTON THEN EXIT SUB
  x = PileX(p)
  n = LEN(pile$(p))
  IF p < FIRSTCOLUMN THEN
    LINE (x - 4, TOPY - 4)-(x + CARDW + 3, TOPY + CARDH + 3), 0, BF
    IF p = WASTE THEN LINE (x, TOPY - 4)-(x + CARDW + 31, TOPY + CARDH + 3), 0, BF
    IF n = 0 THEN
      LINE (x, TOPY)-(x + CARDW - 1, TOPY + CARDH - 1), SHADOW, B
      LINE (x + 1, TOPY + 1)-(x + CARDW - 2, TOPY + CARDH - 2), SHADOW, B
      IF p >= HOME THEN DrawText x + CARDW \ 2 - 12, TOPY + 20, "A", 3, SHADOW
      IF p = STOCK THEN CIRCLE (x + CARDW \ 2, TOPY + CARDH \ 2), 18, SHADOW
    ELSEIF p = STOCK THEN
      PUT (x, TOPY), cardBack, PSET
    ELSE
      first = n
      IF p = WASTE AND turn = 3 THEN first = n - 2
      IF first < 1 THEN first = 1
      FOR i = first TO n
        DrawCard CardX(p, i), TOPY, CardAt(p, i)
      NEXT
    END IF
  ELSE
    y = COLUMNY
    IF n > 0 THEN y = CardY(p, n) + CARDH
    LINE (x - 4, COLUMNY - 4)-(x - 1, BOTTOMY + 3), 0, BF               ' Around the cards, where the cursor may be
    LINE (x + CARDW, COLUMNY - 4)-(x + CARDW + 3, BOTTOMY + 3), 0, BF
    LINE (x, COLUMNY - 4)-(x + CARDW, COLUMNY - 1), 0, BF
    LINE (x, y)-(x + CARDW, BOTTOMY + 3), 0, BF
    IF n = 0 THEN LINE (x, COLUMNY)-(x + CARDW - 1, COLUMNY + CARDH - 1), SHADOW, B
    FOR i = 1 TO n
      up = ASC(MID$(pile$(p), i, 1)) >= FACEUP
      y = CardY(p, i)
      IF NOT up THEN
        PUT (x, y), cardBack, PSET
      ELSEIF i < n THEN                 ' Only its top is seen, so there's no need to draw all of it
        CardShape x, y, PAPER
        card = CardAt(p, i)
        IF (card \ 13) MOD 2 THEN c = RED ELSE c = INK
        DrawText x + 4, y + 1, RankName$(card), 1, c
        DrawSuit x + 13 + 8 * LEN(RankName$(card)), y + 9, card \ 13, 5, 1, c
      ELSE
        DrawCard x, y, CardAt(p, i)
      END IF
    NEXT
  END IF
END SUB

' A frame around the cards that the cursor takes.
SUB DrawCursor (at, deep)
  IF at >= UNDOBUTTON THEN DrawButtons at: EXIT SUB
  CardFrame at, deep, GOLD, 3
END SUB

' The cards that you have picked up.
SUB MarkCards (p, count)
  CardFrame p, count, RED, 2
END SUB

SUB CardFrame (p, count, c, size)
  n = LEN(pile$(p))
  IF n = 0 THEN
    x = PileX(p)
    IF p < FIRSTCOLUMN THEN y1 = TOPY ELSE y1 = COLUMNY
    y2 = y1
  ELSE
    x = CardX(p, n)
    y1 = CardY(p, n - count + 1)
    y2 = CardY(p, n)
  END IF
  FOR i = 1 TO size
    LINE (x - i, y1 - i)-(x + CARDW - 1 + i, y2 + CARDH - 1 + i), c, B
  NEXT
END SUB

' Moves cards from one pile to another and shows it.
SUB MoveCards (source, count, target)
  Remember
  n = LEN(pile$(source))
  x1 = CardX(source, n)
  y1 = CardY(source, n - count + 1)
  high = CardY(source, n) + CARDH - y1
  GET (x1, y1)-STEP(CARDW - 1, high - 1), block
  PutCards source, count, target
  x2 = CardX(target, LEN(pile$(target)))
  y2 = CardY(target, LEN(pile$(target)) - count + 1)
  IF y2 + high > 479 THEN y2 = 479 - high
  DrawPile source
  far = (ABS(x2 - x1) + ABS(y2 - y1)) \ 50 + 4
  FOR i = 1 TO far
    t# = TIMER
    x = x1 + (x2 - x1) * i \ far
    y = y1 + (y2 - y1) * i \ far
    GET (x, y)-STEP(CARDW - 1, high - 1), under
    PUT (x, y), block, PSET
    DO: LOOP WHILE TIMER < t# + .016
    PUT (x, y), under, PSET             ' What was there before
  NEXT
  DrawPile target
  IF target < FIRSTCOLUMN THEN SOUND 600 + 50 * LEN(pile$(target)), 1 ELSE SOUND 500, .5
  DrawStatus
END SUB

SUB DrawTable
  CLS
  FOR p = 0 TO 12: DrawPile p: NEXT
  DrawButtons -1
  shownTime = -1
  DrawStatus
END SUB

' The buttons for undo and hint. The one under the cursor is lit.
SUB DrawButtons (at)
  x = LEFTX + 2 * STEPX + 14
  FOR i = 0 TO 1
    IF at = UNDOBUTTON + i THEN c = GOLD: letters = INK ELSE c = SHADOW: letters = PAPER
    LINE (x, TOPY + 14 + i * 34)-STEP(48, 24), c, BF
    DrawText x + 9, TOPY + 19 + i * 34, MID$("UNDOHINT", i * 4 + 1, 4), 1, letters
  NEXT
END SUB

SUB DrawStatus
  COLOR GREY
  LOCATE 1, 5: PRINT "KLONDIKE SOLITAIRE";
  LOCATE 1, 60: PRINT "Moves"; moves; " ";
  ShowTime
  LOCATE 30, 3: PRINT "Arrows move    Enter picks up, puts down    Space sends home    Esc stops     ";
END SUB

SUB ShowTime
  passed# = TIMER - started#
  IF passed# < 0 THEN passed# = passed# + 86400         ' It's past midnight, and TIMER started again
  minutes = INT(passed# / 60) MOD 1000
  seconds = INT(passed#) MOD 60
  IF seconds = shownTime THEN EXIT SUB
  shownTime = seconds
  COLOR GREY
  LOCATE 1, 72
  PRINT LTRIM$(STR$(minutes)); ":"; RIGHT$("0" + LTRIM$(STR$(seconds)), 2); " ";
END SUB

' A message in the bottom line, instead of the keys.
SUB Hello (text$)
  COLOR GOLD
  LOCATE 30, 3: PRINT text$; SPACE$(77 - LEN(text$));
END SUB

' Waits for a key or a tap while the clock goes on. A finger that goes to another pile before it goes up gives "DROP".
SUB WaitForKey (k$)
  DO
    k$ = UCASE$(INKEY$)
    IF PEN(0) THEN
      tapX = PEN(1): tapY = PEN(2): k$ = "TAP"
      touching = TRUE
    ELSEIF touching AND PEN(3) = 0 THEN
      touching = FALSE
      IF PileAt(PEN(4), PEN(5)) <> PileAt(tapX, tapY) THEN tapX = PEN(4): tapY = PEN(5): k$ = "DROP"
    END IF
    IF k$ = "" THEN ShowTime
  LOOP WHILE k$ = ""
END SUB

' Waits for a key or a tap. A tap or a click arrives as the touch of a light pen, and gives "TAP".
FUNCTION KeyOrTap$
  DO
    k$ = INKEY$
    IF PEN(0) THEN tapX = PEN(1): tapY = PEN(2): k$ = "TAP"
  LOOP WHILE k$ = ""
  KeyOrTap$ = k$
END FUNCTION

' All cards fly out from the middle and make a wreath. Any key shows it at once.
SUB Celebrate
  CLS
  PLAY "MB T180 L16 O3 G > C E G E L8 G L16 E G L4 > C"
  FOR i = 0 TO 51
    card = (i MOD 4) * 13 + 12 - i \ 4  ' The kings first
    angle! = i * 6.2832 / 52
    x2 = 320 - CARDW \ 2 + 250 * SIN(angle!)
    y2 = 240 - CARDH \ 2 - 180 * COS(angle!)
    IF INKEY$ <> "" OR PEN(0) THEN atOnce = TRUE
    IF NOT atOnce THEN
      FOR j = 0 TO 5
        t# = TIMER
        x = 288 + (x2 - 288) * j \ 6
        y = 196 + (y2 - 196) * j \ 6
        GET (x, y)-STEP(CARDW - 1, CARDH - 1), under
        PUT (x, y), cardBack, PSET
        DO: LOOP WHILE TIMER < t# + .015
        PUT (x, y), under, PSET
      NEXT
      SOUND 400 + 12 * i, .3
    END IF
    DrawCard x2, y2, card
  NEXT
  LINE (150, 172)-(489, 308), SHADOW, BF
  LINE (150, 172)-(489, 308), GOLD, B
  DrawText 224, 180, "YOU WIN!", 3, GOLD
  t$ = "All cards are home, after" + STR$(moves) + " moves."
  DrawText 320 - LEN(t$) * 4, 238, t$, 1, PAPER
  t$ = "Enter: another deal"
  DrawText 320 - LEN(t$) * 4, 278, t$, 1, GOLD
  DO WHILE INKEY$ <> "": LOOP           ' Forget the keys that were pressed too early
  i = PEN(0)                            ' And the taps
  DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(27) OR k$ = CHR$(13) OR k$ = " " OR k$ = "TAP"
END SUB

SUB TitleScreen (leaving)
  CLS
  DrawText 132, 44, "KLONDIKE", 6, SHADOW
  DrawText 128, 40, "KLONDIKE", 6, PAPER
  FOR i = 0 TO 6                        ' A run of cards, from a king down
    card = 12 - i + 13 * (i MOD 4)
    DrawCard 128 + i * 53, 160 + ABS(i - 3) * 6, card
  NEXT
  Centre 19, "Bring all cards home to the top, by suit, from ace to king.", PAPER
  Centre 20, "In the columns they go down, red and black in turn.", PAPER
  Centre 28, "Up and Down choose, Enter deals, Esc ends", GREY
  DO
    DrawChoice 340, "Turn one card", turn = 1
    DrawChoice 388, "Turn three cards", turn = 3
    k$ = KeyOrTap$
    IF k$ = "TAP" AND tapY > 334 AND tapY < 432 AND tapX >= 170 AND tapX <= 470 THEN
      IF tapY < 383 THEN turn = 1 ELSE turn = 3
      k$ = CHR$(13)
    END IF
    IF k$ = CHR$(0) + "H" OR k$ = CHR$(0) + "P" THEN turn = 4 - turn: SOUND 500, .5
    leaving = k$ = CHR$(27)
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR leaving
END SUB

SUB DrawChoice (y, text$, chosen)
  c = SHADOW: letters = GREY
  IF chosen THEN c = GOLD: letters = INK
  LINE (170, y)-(470, y + 38), c, BF
  DrawText 320 - LEN(text$) * 8, y + 3, text$, 2, letters
END SUB

SUB Centre (row, text$, c)
  COLOR c
  LOCATE row, 41 - LEN(text$) \ 2
  PRINT text$;
END SUB

' Red, green and blue go from 0 to 63. Colour 0 is the background, also behind printed text.
SUB SetColours
  Shade 0, 6, 25, 34
  Shade SHADOW, 3, 16, 23
  Shade PAPER, 62, 62, 59
  Shade RED, 52, 7, 10
  Shade INK, 6, 6, 10
  Shade EDGE, 34, 36, 38
  Shade BACK, 48, 17, 12
  Shade BACKLIGHT, 60, 42, 26
  Shade GOLD, 63, 50, 12
  Shade CREAM, 62, 58, 44
  Shade GREY, 42, 52, 56
END SUB

' --- The cards -------------------------------------------------------------------------------------------------------

SUB DrawCard (x, y, card)
  suit = card \ 13
  rank = card MOD 13 + 1
  IF suit MOD 2 THEN c = RED ELSE c = INK
  CardShape x, y, PAPER
  DrawCorner x + 3, y + 3, card, 1, c
  DrawCorner x + CARDW - 4, y + CARDH - 4, card, -1, c
  cx = x + CARDW \ 2
  cy = y + CARDH \ 2
  SELECT CASE rank
    CASE 1
      DrawSuit cx, cy, suit, PIP * 2, 1, c
    CASE 2 TO 10                        ' The letters are left, middle and right, the digits go from 0 at the top to C
      places$ = MID$("M0MC      M0M6MC    L0R0LCRC  L0R0M6LCRCL0R0L6R6LCRC", (rank - 2) * 10 + 1, 10)
      IF rank > 5 THEN places$ = "L0R0L6R6LCRC"
      IF rank = 7 OR rank = 8 THEN places$ = places$ + "M3"
      IF rank = 8 THEN places$ = places$ + "M9"
      IF rank > 8 THEN places$ = "L0R0L4R4L8R8LCRC"
      IF rank = 9 THEN places$ = places$ + "M6"
      IF rank = 10 THEN places$ = places$ + "M2MA"
      places$ = RTRIM$(places$)
      FOR i = 1 TO LEN(places$) STEP 2
        column = INSTR("LMR", MID$(places$, i, 1)) - 2
        row = VAL("&H" + MID$(places$, i + 1, 1)) - 6
        IF row > 0 THEN which = suit + 4 ELSE which = suit
        PUT (cx + column * PIPX - PIP, cy + row * PIPY - PIP), pips(0, which), PSET
      NEXT
    CASE ELSE                           ' A jack, queen or king: a big letter in a frame
      wide = PIPX + PIP + 1
      high = 6 * PIPY + PIP
      LINE (cx - wide, cy - high)-(cx + wide, cy + high), CREAM, BF
      LINE (cx - wide, cy - high)-(cx + wide, cy + high), c, B
      LINE (cx - wide + 2, cy - high + 2)-(cx + wide - 2, cy + high - 2), GOLD, B
      size = CARDW \ 24
      letter$ = MID$("JQK", rank - 10, 1)
      DrawText cx - 4 * size + 2, cy - 7 * size + 2, letter$, size, GOLD
      DrawText cx - 4 * size, cy - 7 * size, letter$, size, c
      IF rank > 11 THEN                 ' A crown with three points
        FOR i = -4 * size TO 4 * size
          LINE (cx + i, cy - 7 * size)-(cx + i, cy - 8 * size - ABS(ABS(i) - 2 * size)), GOLD
        NEXT
        LINE (cx - 4 * size, cy - 7 * size)-(cx + 4 * size, cy - 7 * size), c
      END IF
      DrawSuit cx, cy + 6 * size + PIP + 3, suit, PIP - 2, 1, c
  END SELECT
END SUB

FUNCTION RankName$ (card)
  RankName$ = RTRIM$(MID$("A 2 3 4 5 6 7 8 9 10J Q K ", (card MOD 13) * 2 + 1, 2))
END FUNCTION

' The rank and a small suit in a corner. In the corner at the bottom right everything is upside down: up is -1 there.
SUB DrawCorner (x, y, card, up, c)
  mark$ = RankName$(card)
  FOR i = 1 TO LEN(mark$)
    FOR row = 2 TO 12
      bits = font(ASC(MID$(mark$, i, 1)), row)
      px = x + (i - 1) * 6 * up
      DO WHILE bits > 0
        IF bits AND 128 THEN PSET (px, y + (row - 2) * up), c
        bits = (bits AND 127) * 2
        px = px + up
      LOOP
    NEXT
  NEXT
  DrawSuit x + 4 * up, y + 17 * up, card \ 13, 4, up, c
END SUB

' Draws a suit, line by line. up is 1, or -1 for upside down. The numbers say how wide it is at each height.
SUB DrawSuit (x, y, suit, size, up, c)
  FOR i = -size TO size
    v! = i / size                       ' -1 at the top, 1 at the bottom
    py = y + i * up
    SELECT CASE suit
      CASE DIAMONDS
        Span x, py, size, 0, .8 * (1 - ABS(v!)), c
      CASE HEARTS, SPADES
        IF suit = HEARTS THEN u! = v! ELSE u! = 1 - (v! + 1) * 1.2      ' A spade is a heart upside down, on a foot
        IF u! >= -1 THEN
          IF u! < -.3 THEN
            half! = SQR(.28 - (u! + .48) ^ 2)
            Span x, py, size, -.48, half!, c
            Span x, py, size, .48, half!, c
          ELSE
            Span x, py, size, 0, ((1 - u!) / 1.3) ^ .85, c
          END IF
        END IF
      CASE CLUBS
        IF ABS(v! + .52) < .47 THEN Span x, py, size, 0, SQR(.2209 - (v! + .52) ^ 2), c
        IF ABS(v! - .2) < .47 THEN
          half! = SQR(.2209 - (v! - .2) ^ 2)
          Span x, py, size, -.5, half!, c
          Span x, py, size, .5, half!, c
          Span x, py, size, 0, .3, c
        END IF
    END SELECT
    IF suit MOD 2 = 0 AND v! > .1 THEN Span x, py, size, 0, .08 + .45 * (v! - .1) ^ 2, c
  NEXT
END SUB

SUB Span (x, y, size, middle!, half!, c)
  LINE (x + (middle! - half!) * size, y)-(x + (middle! + half!) * size, y), c
END SUB

' A card without anything on it, with round corners.
SUB CardShape (x, y, c)
  LINE (x + 2, y)-(x + CARDW - 3, y + CARDH - 1), EDGE, BF
  LINE (x, y + 2)-(x + CARDW - 1, y + CARDH - 3), EDGE, BF
  LINE (x + 1, y + 1)-(x + CARDW - 2, y + CARDH - 2), EDGE, B
  LINE (x + 2, y + 1)-(x + CARDW - 3, y + CARDH - 2), c, BF
  LINE (x + 1, y + 2)-(x + CARDW - 2, y + CARDH - 3), c, BF
END SUB

' Draws the pips and the back of the cards once, and keeps their pictures.
SUB MakePictures
  FOR i = 0 TO 7
    LINE (0, 0)-(2 * PIP, 2 * PIP), PAPER, BF
    IF i MOD 2 THEN c = RED ELSE c = INK
    IF i < 4 THEN up = 1 ELSE up = -1
    DrawSuit PIP, PIP, i MOD 4, PIP, up, c
    GET (0, 0)-(2 * PIP, 2 * PIP), pips(0, i)
  NEXT
  CLS
  CardShape 0, 0, PAPER
  FOR y = 4 TO CARDH - 5
    FOR x = 4 TO CARDW - 5
      IF (x + y) MOD 8 = 0 OR (x - y + 800) MOD 8 = 0 THEN c = BACKLIGHT ELSE c = BACK
      PSET (x, y), c
    NEXT
  NEXT
  GET (0, 0)-(CARDW - 1, CARDH - 1), cardBack
  CLS
END SUB

SUB Shade (c, r, g, b)
  PALETTE c, 65536 * b + 256 * g + r
END SUB

' Prints every letter once and remembers which dots it has. All colours are black until SetColours, so nobody sees it.
SUB LoadFont
  FOR i = 0 TO 15: PALETTE i, 0: NEXT
  COLOR 15
  FOR letter = 32 TO 126
    LOCATE 1, 1: PRINT CHR$(letter);
    FOR row = 0 TO 15
      bits = 0
      FOR column = 0 TO 7
        bits = bits * 2
        IF POINT(column, row) > 0 THEN bits = bits + 1
      NEXT
      font(letter, row) = bits
    NEXT
  NEXT
  CLS
END SUB

' Draws a text at any place and in any size. Unlike PRINT, it leaves what is behind it.
SUB DrawText (x, y, text$, size, c)
  FOR i = 1 TO LEN(text$)
    FOR row = 0 TO 15
      bits = font(ASC(MID$(text$, i, 1)), row)
      px = x + (i - 1) * 8 * size
      DO WHILE bits > 0
        IF bits AND 128 THEN LINE (px, y + row * size)-STEP(size - 1, size - 1), c, BF
        bits = (bits AND 127) * 2
        px = px + size
      LOOP
    NEXT
  NEXT
END SUB
