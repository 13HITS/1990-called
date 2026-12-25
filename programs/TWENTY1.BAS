' Title: Twenty-One
' Kind: Board and cards
' About: Blackjack at a table of your own. Break the bank, or go broke.
' Keys: Arrows choose, Enter or Space takes it, or press H, S, D, P. Esc leaves the table.
' Touch: Tap beside your bet for less or more, and on it to deal. Then tap the buttons on the table.
DEFINT A-Z

' Things to try: play for more chips, give the dealer more decks, or let the dealer draw on 17.
CONST STARTCHIPS = 100          ' What you come in with
CONST GOAL = 500                ' With this much you have broken the bank
CONST LEASTBET = 10, MOSTBET = 100
CONST DECKS = 2                 ' How many packs of cards are in the shoe
CONST DEALERSTANDS = 17

' The table, in pixels
CONST CARDW = 72, CARDH = 100   ' The size of a card
CONST PIP = 7, PIPX = 14, PIPY = 5                      ' The size of the suits on a card, and how far apart they are
CONST STEPX = 30                ' How far each card lies to the right of the one before it
CONST SMALLSTEP = 16            ' The same when there's little room
CONST DEALERY = 62, YOURY = 232

CONST SPADES = 0, HEARTS = 1, CLUBS = 2, DIAMONDS = 3
CONST DEALER = 0                ' Hand 0 is the dealer's, 1 is yours, and 2 is your second one after a split
CONST TRUE = -1, FALSE = 0

' The colours. Their looks are set in SetColours.
CONST SHADOW = 1, PAPER = 2, RED = 3, INK = 4, EDGE = 5, BACK = 6, BACKLIGHT = 7, GOLD = 8, CREAM = 9, GREY = 10
CONST BLUE = 11, WOOD = 12

DIM SHARED shoe(1 TO 52 * DECKS), dealt                 ' All cards, and how many were taken
DIM SHARED hand(0 TO 2, 1 TO 21), size(0 TO 2)          ' The cards in each hand, and how many
DIM SHARED bet(1 TO 2)
DIM SHARED chips, hands                                 ' How many chips and how many hands you have
DIM SHARED leaving                                      ' TRUE after Esc
DIM SHARED tapX, tapY                                   ' Where the screen was touched
DIM SHARED hidden                                       ' TRUE while the dealer's second card lies face down
DIM SHARED font(32 TO 126, 0 TO 15)
DIM SHARED pips(200, 0 TO 7), cardBack(1802), under(1802)

SCREEN 12
PEN ON
LoadFont
MakePictures
SetColours
DO
  TitleScreen k$
  IF k$ = CHR$(27) THEN EXIT DO
  RANDOMIZE TIMER
  chips = STARTCHIPS
  dealt = 52 * DECKS                    ' So that it shuffles before the first round
  wanted = LEASTBET
  leaving = FALSE
  DO
    PlaceBet wanted
    IF wanted = 0 THEN EXIT DO
    PlayRound wanted
    IF leaving THEN wanted = 0: EXIT DO
  LOOP UNTIL chips < LEASTBET OR chips >= GOAL
  IF wanted > 0 THEN Ending
LOOP
SCREEN 0: WIDTH 80
PRINT "Thanks for playing."
END

' You say how much you want to bet. It gives 0 if you press Esc.
SUB PlaceBet (wanted)
  DrawTable
  most = MOSTBET
  IF most > chips THEN most = chips - chips MOD LEASTBET
  IF wanted > most THEN wanted = most
  Message "Place your bet", GOLD
  Centre 25, "Up and Down change it, Enter deals", PAPER
  DO
    LINE (236, 246)-(404, 320), SHADOW, BF
    LINE (236, 246)-(404, 320), GOLD, B
    n$ = LTRIM$(STR$(wanted))
    DrawText 320 - LEN(n$) * 16, 250, n$, 4, GOLD
    DrawPile 180, 316, wanted, 40
    k$ = KeyOrTap$
    IF k$ = "TAP" AND tapY > 180 AND tapY < 412 THEN    ' On the bet, or beside it
      k$ = CHR$(13)
      IF tapX < 230 THEN k$ = CHR$(0) + "P"
      IF tapX > 410 THEN k$ = CHR$(0) + "H"
    END IF
    SELECT CASE k$
      CASE CHR$(0) + "H", CHR$(0) + "M": wanted = wanted + 10: SOUND 600, .5
      CASE CHR$(0) + "P", CHR$(0) + "K": wanted = wanted - 10: SOUND 500, .5
      CASE CHR$(27): wanted = 0
    END SELECT
    IF wanted > most THEN wanted = most
    IF wanted < LEASTBET AND wanted > 0 THEN wanted = LEASTBET
    IF wanted = 0 AND k$ <> CHR$(27) THEN wanted = LEASTBET
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR wanted = 0
END SUB

SUB PlayRound (wanted)
  hands = 1
  bet(1) = wanted
  chips = chips - wanted
  size(0) = 0: size(1) = 0: size(2) = 0
  hidden = TRUE
  DrawTable
  IF dealt > 52 * DECKS - 20 THEN Shuffle
  FOR i = 1 TO 2
    DealCard 1
    DealCard DEALER
  NEXT

  IF Total(1) = 21 OR Total(DEALER) = 21 THEN           ' Somebody has twenty-one from the start
    ShowDealer
  ELSE
    h = 1
    DO WHILE h <= hands
      IF size(h) = 1 THEN DealCard h    ' The second hand after a split
      YourTurn h
      IF leaving THEN EXIT SUB
      h = h + 1
    LOOP
    playing = FALSE
    FOR h = 1 TO hands
      IF Total(h) <= 21 THEN playing = TRUE
    NEXT
    ShowDealer
    DO WHILE playing AND Total(DEALER) < DEALERSTANDS
      Pause .5
      DealCard DEALER
    LOOP
  END IF
  Settle
END SUB

' You play one hand: hit, stand, double or split.
SUB YourTurn (h)
  choice = 1
  DO WHILE Total(h) < 21
    i = PEN(0)                          ' Forget taps from before this card
    mayDouble = size(h) = 2 AND chips >= bet(h)
    maySplit = mayDouble AND hands = 1 AND Points(hand(h, 1)) = Points(hand(h, 2))
    IF hands = 1 THEN Message "Your turn", PAPER ELSE Message "Your turn with hand" + STR$(h), PAPER
    done = 0
    DO
      DrawButton 1, "HIT", choice = 1, TRUE
      DrawButton 2, "STAND", choice = 2, TRUE
      DrawButton 3, "DOUBLE", choice = 3, mayDouble
      DrawButton 4, "SPLIT", choice = 4, maySplit
      k$ = UCASE$(KeyOrTap$)
      IF k$ = "TAP" AND tapY > 352 AND tapY < 412 AND tapX > 99 AND tapX < 536 THEN
        done = (tapX - 104) \ 108 + 1: choice = done
      END IF
      SELECT CASE k$
        CASE CHR$(0) + "K": choice = (choice + 2) MOD 4 + 1
        CASE CHR$(0) + "M": choice = choice MOD 4 + 1
        CASE CHR$(13), " ": done = choice
        CASE CHR$(27): leaving = TRUE: EXIT SUB
        CASE "H", "S", "D", "P": done = INSTR("HSDP", k$): choice = done
      END SELECT
      IF (done = 3 AND NOT mayDouble) OR (done = 4 AND NOT maySplit) THEN
        IF done = 3 THEN Message "You can double with two cards, and chips for it", GOLD
        IF done = 4 THEN Message "You can split two cards of the same value once", GOLD
        SOUND 110, 2
        done = 0
      END IF
    LOOP WHILE done = 0
    SELECT CASE done
      CASE 1
        DealCard h
      CASE 2
        EXIT DO
      CASE 3                            ' Twice the bet, one more card, and no more after that
        chips = chips - bet(h)
        bet(h) = bet(h) * 2
        DrawMoney "Bet"
        DealCard h
        EXIT DO
      CASE 4                            ' The second card starts a hand of its own
        chips = chips - bet(1)
        bet(2) = bet(1)
        hands = 2
        choice = 1
        hand(2, 1) = hand(1, 2)
        size(1) = 1: size(2) = 1
        LINE (0, YOURY - 20)-(639, YOURY + CARDH + 26), 0, BF
        DrawHand 1
        DrawHand 2
        DrawMoney "Bet"
        DealCard 1
    END SELECT
  LOOP
  HideButtons
END SUB

' Turns the dealer's hidden card over.
SUB ShowDealer
  HideButtons
  hidden = FALSE
  Message "The dealer's turn", PAPER
  SOUND 400, .5
  DrawHand DEALER
  Pause .4
END SUB

' Compares the hands and pays.
SUB Settle
  theirs = Total(DEALER)
  FOR h = 1 TO hands
    mine = Total(h)
    natural = mine = 21 AND size(h) = 2 AND hands = 1
    IF mine > 21 THEN
      t$ = "BUST": paid = 0
    ELSEIF natural AND (theirs <> 21 OR size(DEALER) > 2) THEN
      t$ = "BLACKJACK!": paid = bet(h) * 5 \ 2          ' Pays three to two
    ELSEIF theirs = 21 AND size(DEALER) = 2 AND NOT natural THEN
      t$ = "LOSES": paid = 0: first$ = "Blackjack for the dealer. "
    ELSEIF theirs > 21 OR mine > theirs THEN
      t$ = "WINS": paid = bet(h) * 2
    ELSEIF mine = theirs THEN
      t$ = "PUSH": paid = bet(h)
    ELSE
      t$ = "LOSES": paid = 0
    END IF
    chips = chips + paid
    won = won + paid - bet(h)
    x = HandX(h) + 60: IF LEN(t$) > 8 THEN x = x + 40        ' A long sign mustn't cover the total
    LINE (x - LEN(t$) * 8 - 10, YOURY + 34)-(x + LEN(t$) * 8 + 10, YOURY + 70), INK, BF
    LINE (x - LEN(t$) * 8 - 10, YOURY + 34)-(x + LEN(t$) * 8 + 10, YOURY + 70), GOLD, B
    DrawText x - LEN(t$) * 8, YOURY + 36, t$, 2, GOLD
    bet(h) = paid
  NEXT
  DrawMoney "Paid"
  IF won > 0 THEN
    Message "You win" + STR$(won) + " chips.   Press Enter", GOLD
    PLAY "MB T200 L16 O4 C E G > C"
  ELSEIF won < 0 THEN
    Message first$ + "You lose" + STR$(-won) + " chips.   Press Enter", PAPER
    PLAY "MB T160 L16 O2 G E C"
  ELSE
    Message "You get your bet back.   Press Enter", PAPER
    PLAY "MB T160 L16 O3 E E"
  END IF
  bet(1) = 0: bet(2) = 0
  WaitForEnter
END SUB

SUB Ending
  CLS
  IF chips >= GOAL THEN
    DrawText 107, 73, "YOU BROKE THE BANK", 3, SHADOW
    DrawText 104, 70, "YOU BROKE THE BANK", 3, GOLD
    Centre 12, "You leave the table with" + STR$(chips) + " chips.", PAPER
    FOR i = 160 TO 480 STEP 80
      DrawPile i, 330, 280 - ABS(i - 320) \ 2, 60
    NEXT
    PLAY "MB T160 L8 O3 G > C E G L4 E L8 G L2 > C"
  ELSE
    DrawText 179, 73, "OUT OF CHIPS", 3, SHADOW
    DrawText 176, 70, "OUT OF CHIPS", 3, RED
    Centre 12, "The dealer thanks you for your visit.", PAPER
    DrawSuit 320, 270, SPADES, 50, 1, INK
    PLAY "MB T100 L8 O2 C C C L2 O1 G#"
  END IF
  Centre 27, "Enter: back to the entrance", GOLD
  WaitForEnter
END SUB

' --- Cards and points -------------------------------------------------------------------------------------------------

SUB Shuffle
  Message "The dealer shuffles", GREY
  FOR i = 1 TO 52 * DECKS
    shoe(i) = (i - 1) MOD 52
  NEXT
  FOR i = 52 * DECKS TO 2 STEP -1
    SWAP shoe(i), shoe(INT(RND * i) + 1)
  NEXT
  dealt = 0
  FOR i = 1 TO 8
    SOUND 1000 + 300 * (i MOD 2), .3
    Pause .08
  NEXT
  Message "", GREY
END SUB

' Takes a card from the shoe, lets it slide to a hand, and turns it over.
SUB DealCard (h)
  dealt = dealt + 1
  size(h) = size(h) + 1
  hand(h, size(h)) = shoe(dealt)
  x2 = CardX(h, size(h))
  IF h = DEALER THEN y2 = DEALERY ELSE y2 = YOURY
  FOR i = 0 TO 8
    t# = TIMER
    x = 556 + (x2 - 556) * i \ 8
    y = 56 + (y2 - 56) * i \ 8
    GET (x, y)-STEP(CARDW - 1, CARDH - 1), under
    PUT (x, y), cardBack, PSET
    DO: LOOP WHILE TIMER < t# + .018
    PUT (x, y), under, PSET             ' What was there before
  NEXT
  SOUND 1500, .2
  DrawHand h
  Pause .15
END SUB

FUNCTION Points (card)
  p = card MOD 13 + 1
  IF p > 10 THEN p = 10
  Points = p
END FUNCTION

' What a hand is worth. An ace counts 11 if that's not too much.
FUNCTION Total (h)
  FOR i = 1 TO size(h)
    p = Points(hand(h, i))
    sum = sum + p
    IF p = 1 THEN aces = TRUE
  NEXT
  IF aces AND sum <= 11 THEN sum = sum + 10
  Total = sum
END FUNCTION

' --- The table --------------------------------------------------------------------------------------------------------

FUNCTION HandX (h)
  HandX = 236
  IF h > 0 AND hands = 2 THEN HandX = 100 + (h - 1) * 270
END FUNCTION

FUNCTION CardX (h, i)
  apart = STEPX
  IF size(h) > 8 OR (h > 0 AND hands = 2) THEN apart = SMALLSTEP
  CardX = HandX(h) + (i - 1) * apart
END FUNCTION

SUB DrawHand (h)
  IF h = DEALER THEN y = DEALERY ELSE y = YOURY
  IF size(h) = 9 AND hands = 1 THEN LINE (HandX(h), y)-(549, y + CARDH), 0, BF  ' The cards move closer together
  FOR i = 1 TO size(h)
    x = CardX(h, i)
    IF h = DEALER AND i = 2 AND hidden THEN PUT (x, y), cardBack, PSET ELSE DrawCard x, y, hand(h, i)
  NEXT
  IF h = DEALER AND hidden THEN EXIT SUB
  LINE (HandX(h) - 54, y + 32)-STEP(43, 36), SHADOW, BF
  n$ = LTRIM$(STR$(Total(h)))
  IF Total(h) > 21 THEN c = RED ELSE c = PAPER
  DrawText HandX(h) - 32 - LEN(n$) * 8, y + 34, n$, 2, c
END SUB

SUB DrawTable
  CLS
  LINE (0, 0)-(639, 34), WOOD, BF
  LINE (0, 35)-(639, 36), GOLD, BF
  LINE (0, 412)-(639, 413), GOLD, BF
  LINE (0, 414)-(639, 463), WOOD, BF
  DrawText 14, 3, "TWENTY-ONE", 2, GOLD
  t$ = "Break the bank:" + STR$(GOAL) + " chips"
  DrawText 624 - LEN(t$) * 8, 10, t$, 1, PAPER
  LINE (550, 52)-(633, 164), SHADOW, BF ' The shoe
  PUT (556, 56), cardBack, PSET
  t$ = "BLACKJACK PAYS 3 TO 2  -  DEALER STANDS ON" + STR$(DEALERSTANDS)
  DrawText 320 - LEN(t$) * 4, 171, t$, 1, BACKLIGHT
  DrawText HandX(DEALER) - 58, DEALERY + 8, "DEALER", 1, GREY
  DrawMoney "Bet"
  Centre 30, "Arrows choose    Enter takes it    Esc: leave the table", GREY
END SUB

' Your chips on the edge of the table, and what lies on the cloth.
SUB DrawMoney (label$)
  LINE (0, 414)-(639, 463), WOOD, BF
  DrawText 14, 422, "Chips", 2, PAPER
  DrawText 104, 422, LTRIM$(STR$(chips)), 2, GOLD
  sum = bet(1)
  IF hands = 2 THEN sum = sum + bet(2)
  IF sum > 0 THEN
    t$ = label$ + STR$(sum)
    DrawText 626 - LEN(t$) * 16, 422, t$, 2, GOLD
  END IF
  x = 214                               ' The chips lie in rows, the big ones first
  left1 = chips
  FOR i = 1 TO 3
    worth = VAL(MID$("100 50  10", i * 4 - 3, 3))
    DO WHILE left1 >= worth AND x < 480
      DrawChip x, 432, worth
      left1 = left1 - worth
      x = x + 11
    LOOP
    x = x + 14
  NEXT
  FOR h = 1 TO hands
    DrawPile HandX(h) - 32, YOURY + CARDH + 14, bet(h), 40
  NEXT
END SUB

' A pile of chips that is worth this much, on a piece of cloth of this height.
SUB DrawPile (x, bottom, amount, cloth)
  LINE (x - 21, bottom - cloth)-(x + 21, bottom + 12), 0, BF
  y = bottom
  rest = amount
  FOR i = 1 TO 3
    worth = VAL(MID$("100 50  10", i * 4 - 3, 3))
    DO WHILE rest >= worth
      DrawChip x, y, worth
      rest = rest - worth
      y = y - 5
    LOOP
  NEXT
END SUB

SUB DrawChip (x, y, worth)
  SELECT CASE worth
    CASE 100: c = INK
    CASE 50: c = BLUE
    CASE ELSE: c = RED
  END SELECT
  Oval x, y + 5, 18, 7, SHADOW
  FOR i = 4 TO 1 STEP -1                ' Its side, with white marks
    Oval x, y + i, 17, 6, c
    FOR mark = -9 TO 7 STEP 8
      LINE (x + mark, y + i + 5)-STEP(2, 0), PAPER
    NEXT
  NEXT
  Oval x, y, 18, 6, SHADOW
  Oval x, y, 17, 6, PAPER               ' And its top
  Oval x, y, 15, 5, c
  Oval x, y, 9, 3, PAPER
  Oval x, y, 8, 2, c
END SUB

SUB Oval (x, y, across, down, c)
  FOR i = -down TO down
    half = across * SQR(1 - i * i / (down * down + 1))
    LINE (x - half, y + i)-(x + half, y + i), c
  NEXT
END SUB

SUB DrawButton (number, text$, chosen, possible)
  x = 110 + (number - 1) * 108
  c = SHADOW: letters = PAPER
  IF NOT possible THEN letters = BACKLIGHT
  IF chosen THEN c = GOLD: letters = INK
  LINE (x, 374)-STEP(96, 26), c, BF
  LINE (x, 374)-STEP(96, 26), GOLD, B
  DrawText x + 48 - LEN(text$) * 4, 380, text$, 1, letters
END SUB

SUB HideButtons
  LINE (100, 372)-(560, 404), 0, BF
END SUB

SUB TitleScreen (k$)
  CLS
  LINE (0, 0)-(639, 24), WOOD, BF
  LINE (0, 25)-(639, 26), GOLD, BF
  LINE (0, 453)-(639, 454), GOLD, BF
  LINE (0, 455)-(639, 479), WOOD, BF
  DrawText 164, 64, "TWENTY-ONE", 4, SHADOW
  DrawText 160, 60, "TWENTY-ONE", 4, GOLD
  DrawCard 246, 160, 0                  ' An ace and a king
  DrawCard 322, 160, 25
  DrawPile 180, 250, 100 + 50 + 30, 80
  DrawPile 460, 250, 200 + 40, 80
  Centre 19, "Get as near to 21 as you can, but not over it.", PAPER
  Centre 20, "Aces count 1 or 11, and pictures count 10.", PAPER
  Centre 22, "You start with" + STR$(STARTCHIPS) + " chips. With" + STR$(GOAL) + " you break the bank.", PAPER
  Centre 26, "Enter: sit down    Esc: end", GOLD
  DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(27) OR k$ = CHR$(13) OR k$ = " " OR k$ = "TAP"
END SUB

SUB Message (text$, c)
  Centre 13, SPACE$(32 - LEN(text$) \ 2) + text$ + SPACE$(32 - LEN(text$) \ 2), c
END SUB

SUB Centre (row, text$, c)
  COLOR c
  LOCATE row, 41 - LEN(text$) \ 2
  PRINT text$;
END SUB

' Waits for a key or a tap. A tap or a click arrives as the touch of a light pen, and gives "TAP".
FUNCTION KeyOrTap$
  DO
    k$ = INKEY$
    IF PEN(0) THEN tapX = PEN(1): tapY = PEN(2): k$ = "TAP"
  LOOP WHILE k$ = ""
  KeyOrTap$ = k$
END FUNCTION

SUB WaitForEnter
  Pause .4
  DO WHILE INKEY$ <> "": LOOP           ' Forget the keys that were pressed too early
  i = PEN(0)                            ' And the taps
  DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(27) OR k$ = CHR$(13) OR k$ = " " OR k$ = "TAP"
END SUB

SUB Pause (seconds!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + seconds!
END SUB

' Red, green and blue go from 0 to 63. Colour 0 is the background, also behind printed text.
SUB SetColours
  Shade 0, 3, 28, 17
  Shade SHADOW, 1, 18, 11
  Shade PAPER, 62, 62, 59
  Shade RED, 52, 7, 10
  Shade INK, 6, 6, 10
  Shade EDGE, 34, 36, 36
  Shade BACK, 12, 18, 44
  Shade BACKLIGHT, 32, 44, 54
  Shade GOLD, 60, 47, 14
  Shade CREAM, 62, 58, 44
  Shade GREY, 40, 52, 44
  Shade BLUE, 10, 22, 50
  Shade WOOD, 22, 11, 6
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
