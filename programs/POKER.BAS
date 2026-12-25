' Title: Video Poker
' Kind: Board and cards
' About: Five cards, one draw. Hold the good ones and clean out the machine.
' Keys: Arrows and Enter or Space hold cards and draw, or press 1 to 5 and D. Esc leaves.
' Touch: Tap a column of the table to bet and the cards to deal. Then tap cards to hold them, and DRAW.
DEFINT A-Z

' Things to try: other pays in the DATA below, more credits, or a goal that's harder to reach.
CONST STARTCREDITS = 50
CONST GOAL = 250                ' With this many credits the machine is empty
CONST MOSTCOINS = 5

CONST CARDW = 88, CARDH = 124   ' The size of a card, in pixels
CONST PIP = 9, PIPX = 18, PIPY = 6                      ' The size of the suits on a card, and how far apart they are
CONST CARDX = 68, CARDSTEP = 104, CARDY = 210           ' Where the cards lie

CONST SPADES = 0, HEARTS = 1, CLUBS = 2, DIAMONDS = 3
CONST NOTHING = 0, JACKSORBETTER = 9
CONST TRUE = -1, FALSE = 0

' The colours. Their looks are set in SetColours.
CONST PANEL = 1, PAPER = 2, RED = 3, INK = 4, EDGE = 5, BACK = 6, BACKLIGHT = 7, GOLD = 8, CREAM = 9, GREY = 10
CONST BRIGHT = 11

DIM SHARED deck(1 TO 52)
DIM SHARED card(1 TO 5), held(1 TO 5)
DIM SHARED kindName$(0 TO 9), pays(1 TO 9)
DIM SHARED shownBet, shownKind                          ' What the pay table shows now
DIM SHARED credits, coins                               ' What you have, and what you bet
DIM SHARED tapX, tapY                                   ' Where the screen was touched
DIM SHARED font(32 TO 126, 0 TO 15)
DIM SHARED pips(230, 0 TO 7), cardBack(2800)

kindName$(NOTHING) = "Nothing"
FOR i = 1 TO 9
  READ kindName$(i), pays(i)
NEXT
DATA Royal flush, 250, Straight flush, 50, Four of a kind, 25, Full house, 9, Flush, 6
DATA Straight, 4, Three of a kind, 3, Two pairs, 2, Jacks or better, 1

SCREEN 12
PEN ON
LoadFont
MakePictures
SetColours
DO
  TitleScreen k$
  IF k$ = CHR$(27) THEN EXIT DO
  RANDOMIZE TIMER
  credits = STARTCREDITS
  coins = 1
  DrawMachine
  DO
    PlaceBet leaving
    IF leaving THEN EXIT DO
    PlayHand leaving
  LOOP UNTIL leaving OR credits = 0 OR credits >= GOAL
  IF NOT leaving THEN Ending
LOOP
SCREEN 0: WIDTH 80
PRINT "Thanks for playing."
END

' What a hand pays. The royal flush pays extra with five coins.
FUNCTION Pay (kind, bet)
  Pay = 0
  IF kind > 0 THEN Pay = pays(kind) * bet
  IF kind = 1 AND bet = 5 THEN Pay = 4000
END FUNCTION

SUB PlaceBet (leaving)
  leaving = FALSE
  IF coins > credits THEN coins = credits
  Message "How many coins?   Left and Right change it, Enter deals", GOLD
  DO
    DrawPays coins, NOTHING
    DrawCredits
    k$ = KeyOrTap$
    SELECT CASE k$
      CASE CHR$(0) + "M", CHR$(0) + "H"
        IF coins < MOSTCOINS AND coins < credits THEN coins = coins + 1: SOUND 500 + 80 * coins, .5
      CASE CHR$(0) + "K", CHR$(0) + "P"
        IF coins > 1 THEN coins = coins - 1: SOUND 500 + 80 * coins, .5
      CASE "1" TO "5"
        IF VAL(k$) <= credits THEN coins = VAL(k$)
      CASE "TAP"                        ' The pay table, or the cards
        i = (tapX - 180) \ 70: IF i > MOSTCOINS THEN i = MOSTCOINS
        IF tapY > CARDY - 7 THEN
          IF tapY < 412 THEN k$ = CHR$(13)
        ELSEIF i > 0 AND i <= credits AND tapY > 32 THEN
          coins = i: SOUND 500 + 80 * coins, .5
        END IF
      CASE CHR$(27): leaving = TRUE: EXIT SUB
    END SELECT
  LOOP UNTIL k$ = CHR$(13) OR k$ = " "
  credits = credits - coins
  DrawCredits
END SUB

SUB PlayHand (leaving)
  Shuffle
  ERASE held
  LINE (0, CARDY - 6)-(639, CARDY + CARDH + 40), 0, BF
  Message "", GREY
  FOR i = 1 TO 5
    PUT (CARDX + (i - 1) * CARDSTEP, CARDY), cardBack, PSET
  NEXT
  FOR i = 1 TO 5
    card(i) = deck(i)
    TurnOver i
  NEXT

  kind = KindOfHand
  DrawPays coins, kind
  HoldCards kind, leaving
  IF leaving THEN EXIT SUB

  FOR i = 1 TO 5: DrawHold i, FALSE: NEXT               ' The cursor goes away
  LINE (0, CARDY + CARDH + 4)-(639, CARDY + CARDH + 40), 0, BF
  taken = 5
  FOR i = 1 TO 5                        ' The other cards go away and new ones come
    IF NOT held(i) THEN PUT (CARDX + (i - 1) * CARDSTEP, CARDY), cardBack, PSET
  NEXT
  Pause .2
  FOR i = 1 TO 5
    IF NOT held(i) THEN
      taken = taken + 1
      card(i) = deck(taken)
      TurnOver i
    END IF
  NEXT

  kind = KindOfHand
  DrawPays coins, kind
  won = Pay(kind, coins)
  IF won > 0 THEN
    Message kindName$(kind) + "! You win" + STR$(won) + ".   Press Enter", GOLD
    FOR i = 1 TO won                    ' Count the coins, but not all night
      credits = credits + 1
      IF i <= 40 OR i = won THEN
        ShowCredits
        SOUND 600 + 40 * (i MOD 12), .5
        Pause .05
      END IF
    NEXT
  ELSE
    Message "Nothing this time.   Press Enter", PAPER
    PLAY "MB T180 L16 O2 E C"
  END IF
  WaitForEnter
END SUB

' You choose which cards to hold. Place 6 of the cursor is the button that draws.
SUB HoldCards (kind, leaving)
  t$ = "Hold the cards that you want to keep"
  IF kind <> NOTHING THEN t$ = "You have: " + LCASE$(kindName$(kind)) + ". " + t$
  Message t$, PAPER
  at = 1
  i = PEN(0)                            ' Forget taps from before the cards were there
  DO
    FOR i = 1 TO 5
      DrawHold i, at = i
    NEXT
    DrawButton at = 6
    k$ = UCASE$(KeyOrTap$)
    IF k$ = "TAP" THEN                  ' A card or the button
      i = (tapX - CARDX + 8) \ CARDSTEP + 1: IF i > 5 THEN i = 5
      IF tapY > CARDY - 7 AND tapY < 366 THEN k$ = CHR$(48 + i)
      IF tapY >= 366 AND tapY < 412 AND ABS(tapX - 320) < 90 THEN k$ = "D"
    END IF
    SELECT CASE k$
      CASE CHR$(0) + "K": at = (at + 4) MOD 6 + 1
      CASE CHR$(0) + "M": at = at MOD 6 + 1
      CASE CHR$(0) + "P": last = at: at = 6
      CASE CHR$(0) + "H": IF at = 6 THEN at = 3
      CASE "1" TO "5": at = VAL(k$): held(at) = NOT held(at): SOUND 700, .5
      CASE "D": EXIT DO
      CASE CHR$(27): leaving = TRUE: EXIT SUB
      CASE CHR$(13), " "
        IF at = 6 THEN EXIT DO
        held(at) = NOT held(at)
        SOUND 700, .5
    END SELECT
  LOOP
END SUB

SUB Ending
  Pause .3
  CLS
  IF credits >= GOAL THEN
    DrawText 83, 83, "THE MACHINE IS EMPTY", 3, PANEL
    DrawText 80, 80, "THE MACHINE IS EMPTY", 3, GOLD
    Centre 13, "You walk out with" + STR$(credits) + " credits.", PAPER
    FOR i = 0 TO 3
      DrawSuit 170 + i * 100, 290, i, 40, 1, 2 + i MOD 2
    NEXT
    PLAY "MB T160 L8 O3 G > C E G L4 E L8 G L2 > C"
  ELSE
    DrawText 131, 83, "NO CREDITS LEFT", 3, PANEL
    DrawText 128, 80, "NO CREDITS LEFT", 3, RED
    Centre 13, "The machine blinks at you. Next time!", PAPER
    DrawSuit 320, 290, CLUBS, 45, 1, PANEL
    PLAY "MB T100 L8 O2 C C C L2 O1 G#"
  END IF
  Centre 26, "Enter: play again", GOLD
  WaitForEnter
END SUB

' --- The hands --------------------------------------------------------------------------------------------------------

' Finds out what the five cards are: a line of the pay table, or NOTHING.
FUNCTION KindOfHand
  DIM many(1 TO 14)                     ' How many cards there are of each rank. The ace counts as 1 and as 14
  flush = TRUE
  FOR i = 1 TO 5
    rank = card(i) MOD 13 + 1
    many(rank) = many(rank) + 1
    IF card(i) \ 13 <> card(1) \ 13 THEN flush = FALSE
  NEXT
  many(14) = many(1)
  FOR rank = 1 TO 14
    IF many(rank) = 1 THEN row = row + 1 ELSE row = 0   ' How many single cards follow each other
    IF row = 5 THEN straight = rank     ' The highest card of a straight
    IF rank > 1 THEN
      IF many(rank) = 4 THEN four = TRUE
      IF many(rank) = 3 THEN three = TRUE
      IF many(rank) = 2 THEN pairs = pairs + 1: IF rank > 10 THEN high = TRUE
    END IF
  NEXT
  kind = NOTHING
  IF high THEN kind = JACKSORBETTER
  IF pairs = 2 THEN kind = 8
  IF three THEN kind = 7
  IF straight THEN kind = 6
  IF flush THEN kind = 5
  IF three AND pairs = 1 THEN kind = 4
  IF four THEN kind = 3
  IF straight > 0 AND flush THEN kind = 2
  IF straight = 14 AND flush THEN kind = 1
  KindOfHand = kind
END FUNCTION

SUB Shuffle
  FOR i = 1 TO 52
    deck(i) = i - 1
  NEXT
  FOR i = 52 TO 2 STEP -1
    SWAP deck(i), deck(INT(RND * i) + 1)
  NEXT
END SUB

' --- The machine ------------------------------------------------------------------------------------------------------

SUB DrawMachine
  CLS
  shownBet = 0
  LINE (0, 0)-(639, 30), PANEL, BF
  LINE (0, 31)-(639, 32), GOLD, BF
  DrawText 14, 0, "VIDEO POKER", 2, GOLD
  t$ = "Win" + STR$(GOAL) + " credits to empty the machine"
  DrawText 626 - LEN(t$) * 8, 8, t$, 1, PAPER
  LINE (0, 412)-(639, 413), GOLD, BF
  LINE (0, 414)-(639, 459), PANEL, BF
  DrawText 20, 420, "Credits", 2, PAPER
  FOR i = 1 TO 5
    PUT (CARDX + (i - 1) * CARDSTEP, CARDY), cardBack, PSET
  NEXT
  Centre 30, "Arrows move    Enter holds and draws    Esc: leave", GREY
END SUB

' The pay table, with a light behind the coins that you bet and the hand that you have.
SUB DrawPays (bet, kind)
  FOR i = 1 TO 9
    changed = i = kind OR i = shownKind OR shownBet = 0  ' Draw only what looks different now
    y = 38 + (i - 1) * 18
    IF i = kind THEN c = GOLD: letters = INK ELSE c = PANEL: letters = PAPER
    IF changed THEN
      LINE (40, y)-(248, y + 16), c, BF
      DrawText 52, y, kindName$(i), 1, letters
    END IF
    FOR j = 1 TO 5
      x = 250 + (j - 1) * 70
      c = PANEL: letters = GREY
      IF j = bet THEN c = BRIGHT: letters = PAPER
      IF j = bet AND i = kind THEN c = GOLD: letters = INK
      IF changed OR (bet <> shownBet AND (j = bet OR j = shownBet)) THEN
        LINE (x, y)-(x + 68, y + 16), c, BF
        n$ = LTRIM$(STR$(Pay(i, j)))
        DrawText x + 56 - LEN(n$) * 8, y, n$, 1, letters
      END IF
    NEXT
  NEXT
  shownBet = bet
  shownKind = kind
END SUB

SUB ShowCredits
  LINE (144, 420)-(300, 452), PANEL, BF
  DrawText 144, 420, LTRIM$(STR$(credits)), 2, GOLD
END SUB

SUB DrawCredits
  LINE (144, 414)-(639, 459), PANEL, BF
  ShowCredits
  t$ = "Bet" + STR$(coins)
  DrawText 620 - LEN(t$) * 16, 420, t$, 2, GOLD
  FOR i = 1 TO coins                    ' The coins that you bet
    x = 330 + i * 28
    FOR j = -10 TO 10
      half = SQR(100 - j * j)
      LINE (x - half, 436 + j)-(x + half, 436 + j), GOLD
    NEXT
    CIRCLE (x, 436), 7, PANEL
  NEXT
END SUB

' Turns over a card that lies on its face: it gets narrow, and wide again with its other side up.
SUB TurnOver (i)
  x = CARDX + (i - 1) * CARDSTEP
  FOR k = 1 TO 3
    LINE (x + k * 12 - 12, CARDY)-(x + k * 12, CARDY + CARDH), 0, BF
    LINE (x + CARDW - k * 12, CARDY)-(x + CARDW + 12 - k * 12, CARDY + CARDH), 0, BF
    Pause .02
  NEXT
  DrawCard x, CARDY, card(i)
  SOUND 900 + 60 * i, .3
  Pause .1
END SUB

SUB DrawHold (i, cursor)
  x = CARDX + (i - 1) * CARDSTEP
  IF cursor THEN c = GOLD ELSE c = 0
  LINE (x - 5, CARDY - 5)-(x + CARDW + 4, CARDY + CARDH + 4), c, B
  LINE (x - 4, CARDY - 4)-(x + CARDW + 3, CARDY + CARDH + 3), c, B
  IF held(i) THEN c = RED: letters = PAPER: t$ = "HELD" ELSE c = 0: letters = GREY: t$ = LTRIM$(STR$(i))
  LINE (x + 14, CARDY + CARDH + 8)-(x + CARDW - 15, CARDY + CARDH + 25), c, BF
  DrawText x + CARDW \ 2 - LEN(t$) * 4, CARDY + CARDH + 9, t$, 1, letters
END SUB

SUB DrawButton (chosen)
  IF chosen THEN c = GOLD: letters = INK ELSE c = PANEL: letters = PAPER
  LINE (270, 386)-(370, 409), c, BF
  LINE (270, 386)-(370, 409), GOLD, B
  DrawText 288, 390, "D R A W", 1, letters
END SUB

SUB TitleScreen (k$)
  CLS
  LINE (0, 0)-(639, 24), PANEL, BF
  LINE (0, 25)-(639, 26), GOLD, BF
  LINE (0, 453)-(639, 454), GOLD, BF
  LINE (0, 455)-(639, 479), PANEL, BF
  DrawText 148, 54, "VIDEO POKER", 4, PANEL
  DrawText 144, 50, "VIDEO POKER", 4, GOLD
  FOR i = 1 TO 5                        ' A royal flush
    DrawCard CARDX + (i - 1) * CARDSTEP, 140, VAL(MID$("2223242513", i * 2 - 1, 2))
  NEXT
  Centre 19, "You get five cards. Hold the ones you like, and draw the others again.", PAPER
  Centre 20, "A pair of jacks gives your bet back, and better hands pay more.", PAPER
  Centre 22, "You start with" + STR$(STARTCREDITS) + " credits. The machine is empty at" + STR$(GOAL) + ".", PAPER
  Centre 26, "Enter: play    Esc: end", GOLD
  DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(27) OR k$ = CHR$(13) OR k$ = " " OR k$ = "TAP"
END SUB

SUB Message (text$, c)
  LINE (0, 360)-(639, 411), 0, BF
  Centre 24, text$, c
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
  Pause .3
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
  Shade 0, 6, 7, 22
  Shade PANEL, 15, 11, 36
  Shade PAPER, 62, 62, 59
  Shade RED, 56, 9, 14
  Shade INK, 6, 6, 10
  Shade EDGE, 34, 36, 40
  Shade BACK, 38, 7, 22
  Shade BACKLIGHT, 60, 30, 40
  Shade GOLD, 62, 49, 14
  Shade CREAM, 62, 58, 44
  Shade GREY, 38, 38, 52
  Shade BRIGHT, 32, 20, 60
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
