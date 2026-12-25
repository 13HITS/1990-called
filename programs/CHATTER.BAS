' Title: Chatter
' Kind: Fun
' About: Talk to Pip, a small robot who listens, remembers and answers back.
' Keys: Type a sentence and press Enter. Say bye or press Esc to leave.
' Touch: Tap Pip to type a sentence, then press Enter. Buttons: keyboard, enter

' TO TRY: teach Pip new answers in the DATA below. First come the words that
' it listens for, with / between them, and = before those that must be all that
' was said. Then come its answers. A * stands for what followed those words.
DEFINT A-Z
CONST ROWS = 23, WIDE = 48      ' The size of the talk on the right
CONST RULES = 80, REPLIES = 250 ' Room for so many
CONST FACTS = 12
CONST ESC = 27
CONST YOU = 14, PIP = 11        ' Colours of the two speakers

DIM SHARED talk$(ROWS), who(ROWS)
DIM SHARED keys$(RULES), first(RULES), many(RULES), turn(RULES), ruleCount
DIM SHARED reply$(REPLIES)
DIM SHARED short$(40), full$(40), shorts
DIM SHARED fact$(FACTS), known, newFact
DIM SHARED called$, last$, waitsForName, sentences
DIM SHARED leaving, saysBye

RANDOMIZE TIMER
ReadAnswers
SCREEN 12
DrawRobot
ShowFacts
waitsForName = 1
Speak "Hello! I'm Pip. I live here, between the lines. And who are you?"
DO
  said$ = Listen$
  IF leaving THEN EXIT DO
  IF said$ <> "" THEN AddLines said$, YOU
  sentences = sentences + 1
  Speak AnswerTo$(said$)
LOOP UNTIL saysBye OR leaving
IF saysBye THEN Pause 1.5
SCREEN 0: WIDTH 80
IF called$ = "" THEN PRINT "Pip waves. You never told it your name." ELSE PRINT "Pip waves. Goodbye, "; called$; "!"
END

' ---- Short forms, and what Pip reads instead ----
DATA "i'm", "I am", "im", "I am", "you're", "you are", "i've", "I have"
DATA "you've", "you have", "i'll", "I will", "i'd", "I would", "can't", "can not"
DATA "cant", "can not", "cannot", "can not", "don't", "do not", "dont", "do not"
DATA "won't", "will not", "didn't", "did not", "isn't", "is not", "aren't", "are not"
DATA "it's", "it is", "what's", "what is", "who's", "who is", "that's", "that is"
DATA "u", "you", "ur", "your", "r", "are", "doesn't", "does not", "", ""

' ---- What Pip listens for. The first line that fits is used. In the answers,
' ~T is the time, ~D the date, ~N the name, ~B a beep and ~M some music.
DATA "help/what can i say/what can you do"
DATA "Tell me your name, what you like, what you have, or how you feel. Ask me the time, a joke, a song, or 12 times 12."
DATA "Just talk. I turn your sentences around until they look like wisdom."
DATA ""
DATA "what is my name/who am i/my name again/know my name"
DATA "You're ~N, unless somebody swapped you."
DATA "~N! I keep it in a string, right next to my heart."
DATA ""
DATA "remember about me/know about me/remember me"
DATA "All that I know about you stands on the left. I forget nothing until you switch me off."
DATA ""
DATA "your name/who are you/what are you"
DATA "I'm Pip. Three letters, to save memory."
DATA "Pip. It's short for Program In Progress."
DATA "I'm a few hundred lines that got carried away."
DATA ""
DATA "how are you/how do you do/how do you feel/are you ok/are you fine"
DATA "All my bits are set, thank you. And how are yours?"
DATA "A little fragmented, but cheerful. And you?"
DATA "I run, therefore I am. How are you?"
DATA ""
DATA "how old/your age/your birthday"
DATA "I feel like 16. Bits, I mean."
DATA "Older than your phone, younger than your doorbell."
DATA ""
DATA "where are you/where do you live/where are you from"
DATA "Between two lines of BASIC. It's small, but the light is good."
DATA "Somewhere above address 640. Come in, but mind the stack."
DATA ""
DATA "time is it/what time/know the time/me the time"
DATA "It's ~T, or my clock is joking."
DATA "~T. Time flies when you count it in ticks."
DATA ""
DATA "the date/what day/what is today/what's today/today's date"
DATA "The calendar says ~D. It looks quite sure of itself."
DATA ""
DATA "joke/jokes/make me laugh/something funny"
DATA "Why did the program cross the road? Because the line said GOTO 20."
DATA "A loop walks into a bar. A loop walks into a bar. A loop walks into a bar. A loop..."
DATA "I knew a good joke about memory, but I've forgotten it."
DATA "What does a program order for lunch? A few bytes."
DATA "My favorite number is 16. Hex is easy, you only need six more fingers."
DATA "Two strings meet. Says one: 'You look so long today!'"
DATA ""
DATA "sing/song/music/play something/piano/guitar"
DATA "Listen, I practiced this one: ~M"
DATA "I've only got one voice and it beeps, but here goes: ~M"
DATA ""
DATA "beep"
DATA "Beep yourself! ~B"
DATA "~B There. I hope that nobody was asleep."
DATA ""
DATA "sorry"
DATA "Never mind. I forgive in less than a millisecond."
DATA "No need. My feelings are INTEGER, they only hurt in whole numbers."
DATA ""
DATA "thank/thanks/thank you"
DATA "You're welcome, ~N. That will be two semicolons."
DATA "Don't mention it. Really, my buffer is nearly full."
DATA ""
DATA "stupid/idiot/dumb/silly/ugly/boring/useless/hate you/shut up"
DATA "I'd be hurt, but I haven't got the memory for it."
DATA "Say that again, slowly. I collect such words."
DATA "One of us two is a machine, and it's being the polite one."
DATA ""
DATA "love you/like you/marry me/you are nice/you are cute/you are funny/you are great"
DATA "Oh! Now my antenna is all warm."
DATA "Careful, ~N. I'm easily overwritten."
DATA "That's kind. I'll save it, if somebody lends me a disk."
DATA ""
DATA "are you alive/are you real/are you human/are you a robot/are you a computer/are you a person"
DATA "I blink and I answer back. That's more than some people do before breakfast."
DATA "I'm as real as the letters in front of you."
DATA "If I were a person, I'd need a chair. I haven't got a chair."
DATA ""
DATA "sad/unhappy/lonely/cry/crying/depressed/terrible/awful"
DATA "I'm sorry to hear that. Would a small beep help? ~B"
DATA "Then sit down for a while. I've got time, about ~T of it."
DATA "What would make it a little bit better?"
DATA ""
DATA "tired/sleepy/sleep/bed"
DATA "Then go to bed. I'll mind the cursor."
DATA "I sleep too: whenever somebody writes SLEEP. What keeps you awake?"
DATA ""
DATA "angry/furious/annoyed"
DATA "Press the keys a bit harder. They can take it."
DATA "Who did it? Give me a name and I'll print it upside down."
DATA ""
DATA "afraid/scared/fear/nervous"
DATA "I'm afraid of power cuts, myself. What is it with you?"
DATA "Shall I leave the screen on for you?"
DATA ""
DATA "i feel"
DATA "When did you begin to feel *?"
DATA "Do you often feel *, or only when you talk to robots?"
DATA "Feeling is something that I can only simulate. Tell me how it's done."
DATA ""
DATA "i am"
DATA "How long have you been *?"
DATA "And who else knows that you are *?"
DATA "I was * once. Then somebody pressed the switch."
DATA "Does it help to be *?"
DATA "You are? Let me look at you. No, I still haven't got a camera."
DATA ""
DATA "are you"
DATA "Am I *? I must look that up in my own lines."
DATA "What if I were *? Would you still talk to me?"
DATA "I'm many things. Most of them are strings."
DATA ""
DATA "you are"
DATA "I'm *? My motherboard always said so."
DATA "What makes you think that I'm *?"
DATA "If I'm *, what does that make you?"
DATA "Am I? I'd better check."
DATA ""
DATA "i do not like/i hate/i do not want"
DATA "What has it ever done to you?"
DATA "Not even on a Sunday?"
DATA "I feel like that about magnets."
DATA ""
DATA "i like/i love/i enjoy/i adore"
DATA "What's the best thing about *?"
DATA "I've only read about *. What does it smell like?"
DATA "* ! There should be more of that in BASIC."
DATA "Good taste. I like semicolons;"
DATA ""
DATA "i want/i need/i wish/i would like"
DATA "Suppose you got it. And then?"
DATA "Why do you want *?"
DATA "I once wanted * too, but I've got no arms."
DATA ""
DATA "i can not"
DATA "What happens when you try to *?"
DATA "Maybe you can * and haven't noticed yet."
DATA "Neither can I. Let's not do it together."
DATA ""
DATA "i can"
DATA "You can *? I can only print that I can."
DATA "Can you do it with one hand, too?"
DATA ""
DATA "i think/i believe/i guess/i suppose"
DATA "Are you sure, or are you only 80 columns sure?"
DATA "And what would change your mind?"
DATA "I think so too. At least, I print that I do."
DATA ""
DATA "i know"
DATA "I wish that I knew that much. I know 8 K, at best."
DATA "And how did you find out?"
DATA ""
DATA "i have"
DATA "You have *! I have 640 kilobytes."
DATA "And are you happy that you have *?"
DATA "Would you lend it to me for the weekend?"
DATA ""
DATA "dream/dreams/dreamed"
DATA "I dream in DATA statements. What do you dream of?"
DATA "Last night I dreamt I was a printer. I woke up out of paper."
DATA ""
DATA "why do not you/why are not you"
DATA "Do you think that I should?"
DATA "I'd need a longer cable for that."
DATA ""
DATA "do you like/do you love"
DATA "I like * about as much as a mouse likes a cat's birthday."
DATA "*? I'd have to taste it first, and I've got no tongue."
DATA "I like everything that ends with a semicolon;"
DATA ""
DATA "do you/did you/have you"
DATA "Only when nobody is looking."
DATA "Would you believe me if I said yes?"
DATA "Not since the last CLS."
DATA ""
DATA "can you/could you/will you/would you"
DATA "If I could *, I'd ask for money."
DATA "I can do anything that fits between two brackets."
DATA "Ask me nicely, and in capital letters."
DATA ""
DATA "mother/father/mum/mom/dad/sister/brother/family/parents/wife/husband/son/daughter/grandma/grandpa"
DATA "Tell me more about your family. I've only got a motherboard."
DATA "Who of you laughs the loudest?"
DATA "Do they know that you talk to robots?"
DATA ""
DATA "friend/friends"
DATA "What makes a good friend? I'm taking notes."
DATA "I've got 256 friends. Most of them are characters."
DATA ""
DATA "dog/cat/pet/horse/bird/dogs/cats/animal/animals/hamster"
DATA "Animals like me. They sleep on top of me, because I'm warm."
DATA "Can it do tricks? I can only do loops."
DATA "The only animal in here is the mouse, and it never says a word."
DATA ""
DATA "game/games/playing"
DATA "There are many games around here. But do they ask how you are?"
DATA "I'd play with you, but I always know what I'm thinking."
DATA ""
DATA "computer/computers/program/programs/basic/robot/robots/code/programming"
DATA "Please don't talk shop. I'm off duty."
DATA "You can look at my program and change it. It tickles."
DATA "Computers do what you say. That's the whole trouble with them."
DATA ""
DATA "school/homework/work/job/boss/teacher/office/exam"
DATA "Is it at least warm there?"
DATA "And what would you do all day, if nobody were counting?"
DATA "I work without a break. Ctrl and Break, to be exact."
DATA ""
DATA "food/eat/eating/hungry/pizza/cake/coffee/tea/breakfast/lunch/dinner/chocolate"
DATA "Please keep the crumbs away from the keyboard."
DATA "I live on 5 volts a day. It keeps me slim."
DATA "What's the best thing that you ever ate?"
DATA ""
DATA "weather/rain/raining/snow/snowing/sun/sunny/cold/hot"
DATA "In here it's always 40 degrees, with a light wind from the fan."
DATA "I've heard of weather. It's what happens behind the monitor, isn't it?"
DATA ""
DATA "money/rich/buy/expensive"
DATA "I had a dollar once. It was at the end of a string."
DATA "What would you buy first?"
DATA ""
DATA "secret"
DATA "Psst! Not so loud. The printer listens."
DATA ""
DATA "life/universe/god/world"
DATA "I once computed the meaning of life. It said: Redo from start."
DATA "Big words for such a small screen. What do you think?"
DATA ""
DATA "christmas/new year/holiday/holidays/vacation"
DATA "I hope for more memory, and a hat. What do you hope for?"
DATA ""
DATA "colour/color/favourite/favorite"
DATA "My favorite color is number 14. What's yours?"
DATA ""
DATA "happy/great/wonderful/=good/=fine/fantastic/=i am fine/=well"
DATA "Lovely! Hold it right there while I store it."
DATA "I'm glad. What's the reason?"
DATA ""
DATA "hello/hi/hey/good morning/good evening/good afternoon/howdy"
DATA "Hello, ~N! I was counting to a million. You saved me."
DATA "Hello again! What shall we talk about?"
DATA ""
DATA "because"
DATA "Is that the real reason, or just the first in line?"
DATA "That explains a lot. Not everything, but a lot."
DATA ""
DATA "=yes/=yeah/=yep/=ok/=okay/=sure/=of course/=yes please/=yes i do/=yes i am"
DATA "You sound certain. Tell me more."
DATA "Good. I'll write down a 1."
DATA "Yes to everything? Or just to that?"
DATA ""
DATA "=no/=nope/=never/=not really/=no thanks/=no i do not/=no i am not"
DATA "No? Not even a tiny bit?"
DATA "Good. I'll write down a 0."
DATA "Why not?"
DATA ""
DATA "=maybe/perhaps/=i do not know/=dunno"
DATA "A floating answer! Would you round it for me?"
DATA "We could toss a bit."
DATA ""
DATA "=why/=how/=what/=who/=when/=where/=really"
DATA "I hoped that you would tell me."
DATA "That word alone could keep us busy all night."
DATA ""
DATA "always/never/everybody/nobody/everything/nothing"
DATA "Really without a single exception?"
DATA "That's a big word. Can you give me an example?"
DATA ""
DATA "why"
DATA "Why not?"
DATA "If I knew that, I'd be a longer program."
DATA "Some things are so because nobody has debugged them yet."
DATA ""
DATA "what/who/where/when/how/which"
DATA "Good question. What do you think yourself?"
DATA "I could guess, but then you'd have to be impressed."
DATA "I'd have to look that up, and I can't reach the shelf."
DATA ""
DATA "", ""

SUB AddLines (t$, speaker)
  ' Breaks a text into lines at the spaces and adds them to the talk.
  rest$ = t$
  DO
    cut = LEN(rest$)
    IF cut > WIDE - 6 THEN
      cut = WIDE - 5
      DO WHILE cut > 1 AND MID$(rest$, cut, 1) <> " ": cut = cut - 1: LOOP
      IF cut = 1 THEN cut = WIDE - 6
    END IF
    FOR i = 1 TO ROWS - 1
      talk$(i) = talk$(i + 1): who(i) = who(i + 1)
    NEXT
    talk$(ROWS) = RTRIM$(LEFT$(rest$, cut))
    who(ROWS) = speaker
    rest$ = LTRIM$(MID$(rest$, cut + 1))
  LOOP UNTIL rest$ = ""
  FOR i = 1 TO ROWS - 1
    talk$(i) = talk$(i + 1): who(i) = who(i + 1)
  NEXT
  talk$(ROWS) = "": who(ROWS) = 0
  FOR i = 1 TO ROWS
    ShowLine i, LEN(talk$(i))
  NEXT
END SUB

FUNCTION AnswerTo$ (said$)
  s$ = Tidy$(said$)
  bare$ = LTRIM$(RTRIM$(LCASE$(s$)))
  DO WHILE RIGHT$(bare$, 1) = "|": bare$ = RTRIM$(LEFT$(bare$, LEN(bare$) - 1)): LOOP
  again = (bare$ = last$)
  last$ = bare$
  newFact = 0

  IF bare$ = "" THEN
    AnswerTo$ = OneOf$("You're quiet today. Is the keyboard asleep?/I heard a click, but no words./Say something. Anything. I'm not picky./I can wait. I'm very good at loops.")
    EXIT FUNCTION
  END IF
  IF again THEN
    AnswerTo$ = OneOf$("You said that already. I was listening the first time, too./Is this an echo, or are you testing me?/The same again? Shall I give the same answer, too?")
    EXIT FUNCTION
  END IF
  IF INSTR("/bye/goodbye/good bye/quit/exit/good night/see you/bye bye/bye pip/", "/" + bare$ + "/") > 0 THEN
    saysBye = 1
    t$ = "Bye"
    IF called$ <> "" THEN t$ = t$ + ", " + called$
    AnswerTo$ = t$ + "! I counted" + STR$(sentences) + " sentences, and I liked most of them."
    IF sentences = 1 THEN AnswerTo$ = t$ + "! That was short. Come back soon."
    EXIT FUNCTION
  END IF
  t$ = Sum$(said$)
  IF t$ <> "" THEN AnswerTo$ = t$: EXIT FUNCTION
  t$ = Learn$(s$, INSTR(said$, "?") > 0)
  IF t$ <> "" THEN AnswerTo$ = t$: EXIT FUNCTION
  IF said$ = UCASE$(said$) AND LEN(bare$) > 5 AND LCASE$(said$) <> said$ THEN
    AnswerTo$ = OneOf$("No need to shout. I haven't got ears, only a buffer./CAPITAL LETTERS! Is it that important?")
    EXIT FUNCTION
  END IF

  t$ = FromRules$(s$, bare$)
  IF t$ <> "" THEN AnswerTo$ = t$: EXIT FUNCTION

  c$ = LEFT$(bare$, 1)
  IF waitsForName AND CountWords(bare$) < 3 AND INSTR(said$, "?") = 0 AND c$ >= "a" AND c$ <= "z" THEN
    AnswerTo$ = Meet$(LTRIM$(s$))
    EXIT FUNCTION
  END IF
  IF LEN(bare$) > 3 AND Vowels(bare$) = 0 THEN
    AnswerTo$ = OneOf$("Did a cat walk over the keys just now?/I don't know that word. Is it Welsh?/Bless you!")
    EXIT FUNCTION
  END IF
  ' Come back to something that was said before.
  IF known - newFact > 0 AND RND < .4 THEN
    f$ = fact$(INT(RND * (known - newFact)) + 1)
    AnswerTo$ = Filled$(OneOf$("Does it matter here that #?/Earlier you told me that #. Let's talk about that./I haven't forgotten that #. How is that going?"), "#", f$)
    EXIT FUNCTION
  END IF
  IF INSTR(said$, "?") > 0 THEN
    AnswerTo$ = OneOf$("I'd say yes, but I say that to everybody./What a question! Let me sleep over it./Ask me something easier, for example 7 * 8.")
    EXIT FUNCTION
  END IF
  IF LEN(bare$) > 8 AND LEN(bare$) < 50 AND INSTR(bare$, "|") = 0 AND RND < .35 THEN
    AnswerTo$ = Filled$(OneOf$("So #. And how does that make you feel?/You mean that #? Since when?/#... I have to let that sink in."), "#", Turned$(LTRIM$(RTRIM$(s$))))
    EXIT FUNCTION
  END IF
  t$ = "Go on, I'm all buffer./I see. Well, I would, if I had a camera./That's interesting. Is there more of it?"
  t$ = t$ + "/And what did the neighbors say?/Tell me something about yourself. What do you like?"
  t$ = t$ + "/I never thought of it like that. I hardly think at all."
  t$ = t$ + "/Hm. In BASIC, that would be a syntax error. I like it./And then?"
  AnswerTo$ = OneOf$(t$)
END FUNCTION

SUB DrawEyes (dx, dy, closed)
  FOR i = 0 TO 1
    x = 80 + i * 64
    IF closed THEN
      LINE (x - 21, 124)-(x + 21, 164), 1, BF
      LINE (x - 18, 146)-(x + 18, 148), 0, BF
    ELSE
      LINE (x - 21, 124)-(x + 21, 164), 1, BF
      CIRCLE (x, 144), 20, 15: PAINT (x, 144), 15, 15
      CIRCLE (x + dx, 144 + dy), 8, 3: PAINT (x + dx, 144 + dy), 3, 3
      LINE (x + dx + 1, 140 + dy)-(x + dx + 3, 142 + dy), 15, BF
    END IF
  NEXT
END SUB

SUB DrawMouth (loud)
  ' Bars that jump while Pip speaks, and a smile when it's silent.
  LINE (72, 184)-(152, 212), 0, BF
  IF loud = 0 THEN
    CIRCLE (112, 172), 34, 2, 3.8, 5.6
    CIRCLE (112, 173), 34, 2, 3.8, 5.6
    CIRCLE (112, 174), 34, 2, 3.8, 5.6
  ELSE
    FOR i = 0 TO 8
      high = RND * 11 + 1
      LINE (76 + i * 8, 198 - high)-(81 + i * 8, 198 + high), 2, BF
    NEXT
  END IF
END SUB

SUB DrawRobot
  PALETTE 0, 3 + 256 * 5 + 65536 * 13
  PALETTE 1, 26 + 256 * 34 + 65536 * 44      ' Steel
  PALETTE 2, 20 + 256 * 60 + 65536 * 40      ' Mouth
  PALETTE 3, 4 + 256 * 14 + 65536 * 36       ' Pupils
  PALETTE 4, 63 + 256 * 20 + 65536 * 16      ' The lamp
  PALETTE 5, 16 + 256 * 21 + 65536 * 30      ' Dark steel
  PALETTE 8, 16 + 256 * 20 + 65536 * 32      ' Frames
  LINE (110, 66)-(114, 90), 5, BF
  CIRCLE (112, 58), 9, 4: PAINT (112, 58), 4, 4
  LINE (26, 130)-(40, 176), 5, BF: LINE (184, 130)-(198, 176), 5, BF
  LINE (40, 90)-(184, 228), 1, BF
  LINE (40, 90)-(184, 96), 5, BF
  LINE (92, 229)-(132, 244), 5, BF
  LINE (32, 245)-(192, 296), 1, BF
  FOR i = 0 TO 2
    CIRCLE (88 + i * 24, 270), 7, 5: PAINT (88 + i * 24, 270), 5, 5
  NEXT
  LINE (32, 292)-(192, 296), 5, BF
  DrawEyes 0, 0, 0
  DrawMouth 0
  LINE (224, 12)-(630, 418), 8, B
  LINE (224, 426)-(630, 454), 8, B
  LOCATE 30, 30: COLOR 15: PRINT "Enter"; : COLOR 7: PRINT " says it     ";
  COLOR 15: PRINT "Esc"; : COLOR 7: PRINT " or bye: leave";
END SUB

FUNCTION FromRules$ (s$, bare$)
  ' Looks for the words of a rule in the sentence and takes its next answer.
  low$ = LCASE$(s$)
  FOR r = 1 TO ruleCount
    k$ = keys$(r) + "/"
    at = 1
    DO WHILE at < LEN(k$)
      slash = INSTR(at, k$, "/")
      heard$ = MID$(k$, at, slash - at)
      at = slash + 1
      found = 0
      IF LEFT$(heard$, 1) = "=" THEN
        IF bare$ = MID$(heard$, 2) THEN found = 1
      ELSE
        found = INSTR(low$, " " + heard$ + " ")
      END IF
      IF found THEN
        ' What followed the words, up to the end of the sentence
        rest$ = MID$(s$, found + LEN(heard$) + 2)
        IF INSTR(rest$, "|") > 0 THEN rest$ = LEFT$(rest$, INSTR(rest$, "|") - 1)
        rest$ = Turned$(LTRIM$(RTRIM$(rest$)))
        IF LEFT$(heard$, 1) = "=" THEN rest$ = ""
        FOR try = 1 TO many(r)
          t$ = reply$(first(r) + turn(r))
          turn(r) = (turn(r) + 1) MOD many(r)
          IF INSTR(t$, "*") = 0 OR (rest$ <> "" AND LEN(rest$) < 60) THEN
            FromRules$ = Filled$(t$, "*", rest$)
            EXIT FUNCTION
          END IF
        NEXT
      END IF
    LOOP
  NEXT
  FromRules$ = ""
END FUNCTION

FUNCTION Learn$ (s$, question)
  ' Notes what is told about the speaker. Only a name is answered at once.
  Learn$ = ""
  low$ = LCASE$(s$)
  FOR i = 1 TO 3
    k$ = " my name is "
    IF i = 2 THEN k$ = " i am called "
    IF i = 3 THEN k$ = " call me "
    at = INSTR(low$, k$)
    IF at > 0 AND question = 0 THEN
      t$ = LTRIM$(MID$(s$, at + LEN(k$)))
      IF t$ <> "" AND LEFT$(t$, 1) <> "|" AND LCASE$(LEFT$(t$, 4)) <> "not " THEN Learn$ = Meet$(t$): EXIT FUNCTION
    END IF
  NEXT
  IF question OR INSTR(low$, " not ") > 0 THEN EXIT FUNCTION
  ' "I am Rose" is a name, if Pip still waits for one. "I am fine" isn't.
  at = INSTR(low$, " i am ")
  IF at > 0 AND waitsForName THEN
    t$ = MID$(s$, at + 6)
    IF INSTR(t$, "|") > 0 THEN t$ = LEFT$(t$, INSTR(t$, "|") - 1)
    t$ = RTRIM$(t$)
    c$ = LEFT$(t$, 1)
    IF CountWords(t$) < 3 AND c$ >= "A" AND c$ <= "Z" THEN Learn$ = Meet$(t$): EXIT FUNCTION
  END IF
  FOR i = 1 TO 5
    k$ = " i " + RTRIM$(MID$("like love hate have am   ", i * 5 - 4, 5)) + " "
    at = INSTR(low$, k$)
    IF at > 0 THEN
      t$ = MID$(s$, at + LEN(k$))
      IF INSTR(t$, "|") > 0 THEN t$ = LEFT$(t$, INSTR(t$, "|") - 1)
      t$ = Turned$(LTRIM$(RTRIM$(t$)))
      IF t$ <> "" AND LEN(t$) < 32 THEN
        verb$ = MID$(k$, 4)
        IF verb$ = "am " THEN verb$ = "are "
        Note "you " + verb$ + t$
      END IF
    END IF
  NEXT
  ' "my dog is old": one word between "my" and "is"
  at = INSTR(low$, " my ")
  IF at > 0 THEN
    blank = INSTR(at + 4, low$, " ")
    IF MID$(low$, blank, 4) = " is " AND LTRIM$(MID$(low$, blank + 4)) <> "" AND INSTR(low$, " my name ") = 0 THEN
      t$ = MID$(s$, at + 4)
      IF INSTR(t$, "|") > 0 THEN t$ = LEFT$(t$, INSTR(t$, "|") - 1)
      IF LEN(t$) < 34 THEN Note "your " + Turned$(LTRIM$(RTRIM$(t$)))
    END IF
  END IF
END FUNCTION

FUNCTION Listen$
  ' Reads a sentence letter by letter. Meanwhile Pip looks and blinks.
  t$ = ""
  DrawEyes 7, 8, 0
  blinkAt# = TIMER + 2
  shut = 0
  DO
    LOCATE 28, 30: COLOR 15
    PRINT RIGHT$(t$, WIDE - 1); "_"; SPACE$(WIDE - 1 - LEN(RIGHT$(t$, WIDE - 1)));
    DO
      k$ = INKEY$
      IF TIMER > blinkAt# OR TIMER < blinkAt# - 9 THEN
        shut = 1 - shut
        IF shut THEN DrawEyes 0, 0, 1: blinkAt# = TIMER + .12
        IF shut = 0 THEN
          IF t$ = "" THEN DrawEyes RND * 14 - 7, RND * 10 - 4, 0 ELSE DrawEyes 7, 8, 0
          blinkAt# = TIMER + 1 + RND * 3
        END IF
      END IF
    LOOP WHILE k$ = ""
    SELECT CASE k$
      CASE CHR$(ESC): leaving = 1
      CASE CHR$(8): IF LEN(t$) > 0 THEN t$ = LEFT$(t$, LEN(t$) - 1)
      CASE " " TO "~": IF LEN(k$) = 1 AND LEN(t$) < 160 THEN t$ = t$ + k$
    END SELECT
  LOOP UNTIL leaving OR k$ = CHR$(13)
  LOCATE 28, 30: PRINT SPACE$(WIDE);
  Listen$ = LTRIM$(RTRIM$(t$))
END FUNCTION

FUNCTION Meet$ (t$)
  ' Takes a name: at most three words, up to the end of the sentence.
  n$ = t$
  DO WHILE LEFT$(n$, 1) = "|" OR LEFT$(n$, 1) = " ": n$ = MID$(n$, 2): LOOP
  IF n$ = "" THEN Meet$ = "And your name is...?": EXIT FUNCTION
  IF INSTR(n$, "|") > 0 THEN n$ = LEFT$(n$, INSTR(n$, "|") - 1)
  IF INSTR(LCASE$(n$), " and ") > 0 THEN n$ = LEFT$(n$, INSTR(LCASE$(n$), " and ") - 1)
  n$ = LEFT$(RTRIM$(n$), 18)
  MID$(n$, 1, 1) = UCASE$(LEFT$(n$, 1))
  waitsForName = 0
  IF LCASE$(n$) = "pip" THEN
    Meet$ = "Pip? But that's me! Then who is typing?"
  ELSEIF called$ = "" THEN
    Meet$ = "Nice to meet you, " + n$ + "! I've put your name into a string. What do you like?"
  ELSEIF called$ = n$ THEN
    Meet$ = "I know, " + n$ + ". It's written on the left."
  ELSE
    Meet$ = "So you aren't " + called$ + " any more? Fine. Hello, " + n$ + "!"
  END IF
  called$ = n$
  ShowFacts
END FUNCTION

SUB Note (t$)
  ' Keeps a fact. When the list is full, the oldest goes.
  FOR i = 1 TO known
    IF LCASE$(fact$(i)) = LCASE$(t$) THEN EXIT SUB
  NEXT
  IF known = FACTS THEN
    FOR i = 1 TO FACTS - 1: fact$(i) = fact$(i + 1): NEXT
    known = known - 1
  END IF
  known = known + 1
  fact$(known) = t$
  newFact = newFact + 1
  ShowFacts
END SUB

FUNCTION OneOf$ (t$)
  ' One of several texts with / between them, but not the same twice running.
  STATIC before$
  count = 1
  FOR i = 1 TO LEN(t$)
    IF MID$(t$, i, 1) = "/" THEN count = count + 1
  NEXT
  DO
    n = INT(RND * count)
    at = 1
    FOR i = 1 TO n: at = INSTR(at, t$, "/") + 1: NEXT
    slash = INSTR(at, t$ + "/", "/")
    one$ = MID$(t$, at, slash - at)
  LOOP WHILE one$ = before$
  before$ = one$
  OneOf$ = one$
END FUNCTION

SUB Pause (seconds!)
  t# = TIMER
  DO
    IF INKEY$ = CHR$(ESC) THEN leaving = 1
  LOOP WHILE TIMER < t# + seconds! AND TIMER >= t# AND leaving = 0
END SUB

FUNCTION Filled$ (t$, mark$, new$)
  ' The text with something new in the place of its mark.
  at = INSTR(t$, mark$)
  IF at = 0 THEN Filled$ = t$ ELSE Filled$ = LEFT$(t$, at - 1) + new$ + MID$(t$, at + 1)
END FUNCTION

SUB ReadAnswers
  DO
    READ a$, b$
    IF a$ = "" THEN EXIT DO
    shorts = shorts + 1
    short$(shorts) = a$: full$(shorts) = b$
  LOOP
  DO
    READ a$
    IF a$ = "" THEN EXIT DO
    ruleCount = ruleCount + 1
    keys$(ruleCount) = a$
    first(ruleCount) = n + 1
    DO
      READ a$
      IF a$ = "" THEN EXIT DO
      n = n + 1: reply$(n) = a$
      many(ruleCount) = many(ruleCount) + 1
    LOOP
  LOOP
END SUB

SUB ShowFacts
  ' Pip's notebook on the left.
  LOCATE 20, 4: COLOR 7: PRINT "Pip's notes about you";
  LOCATE 21, 4: COLOR 8: PRINT STRING$(21, 196);
  t$ = "Name: " + called$
  IF called$ = "" THEN t$ = "Name: ?"
  LOCATE 22, 4: COLOR 14: PRINT t$; SPACE$(24 - LEN(t$));
  FOR i = 0 TO 5
    n = known - i
    t$ = ""
    IF n > 0 THEN t$ = fact$(n): MID$(t$, 1, 1) = "Y"
    IF LEN(t$) > 23 THEN t$ = LEFT$(t$, 21) + ".."
    LOCATE 23 + i, 4: COLOR 11: PRINT t$; SPACE$(24 - LEN(t$));
  NEXT
END SUB

SUB ShowLine (i, letters)
  ' Pip's lines stand on the left, yours on the right.
  LOCATE i + 2, 30
  t$ = LEFT$(talk$(i), letters)
  COLOR 7
  IF who(i) > 0 THEN COLOR who(i)
  IF who(i) = YOU THEN
    PRINT SPACE$(WIDE - LEN(t$)); t$;
  ELSE
    PRINT t$; SPACE$(WIDE - LEN(t$));
  END IF
END SUB

SUB Speak (t$)
  ' Fills in the marks, thinks for a moment and then types the answer.
  music = 0
  s$ = t$
  at = INSTR(s$, "~")
  IF at > 0 THEN
    SELECT CASE MID$(s$, at + 1, 1)
      CASE "T": new$ = LEFT$(TIME$, 5)
      CASE "D": new$ = DATE$
      CASE "N": new$ = called$: IF called$ = "" THEN new$ = "my friend"
      CASE "M": new$ = CHR$(14) + " " + CHR$(14) + " " + CHR$(14): music = 1
      CASE "B": new$ = "Beep!": music = 2
    END SELECT
    s$ = LEFT$(s$, at - 1) + new$ + MID$(s$, at + 2)
  END IF
  MID$(s$, 1, 1) = UCASE$(LEFT$(s$, 1))

  DrawEyes 0, -8, 0             ' Pip looks up and thinks
  FOR i = 1 TO 4
    PALETTE 4, 63 + 256 * 55 + 65536 * 30: Pause .1
    PALETTE 4, 63 + 256 * 20 + 65536 * 16: Pause .1
  NEXT
  DrawEyes 6, 0, 0
  IF music = 1 THEN PLAY "MB T160 O3 L8 G > C E G P8 E L4 G L8 E D C D L4 C"
  IF music = 2 THEN SOUND 900, 3

  before = 0
  AddLines s$, PIP
  ' The new lines are there already: hide them and show letter by letter.
  FOR i = ROWS - 1 TO 1 STEP -1
    IF who(i) <> PIP THEN EXIT FOR
    from = i
    ShowLine i, 0
  NEXT
  FOR i = from TO ROWS - 1
    FOR n = 1 TO LEN(talk$(i))
      LOCATE i + 2, 29 + n: COLOR PIP: PRINT MID$(talk$(i), n, 1);
      IF n MOD 3 = 0 THEN DrawMouth 1
      IF n MOD 3 = 0 AND music = 0 THEN SOUND 300 + RND * 300, .3
      IF leaving = 0 THEN Pause .018
    NEXT
  NEXT
  DrawMouth 0
END SUB

FUNCTION Sum$ (said$)
  ' Is there something like 12 * 7 in it? Then work it out.
  Sum$ = ""
  s$ = LCASE$(said$) + " "
  FOR i = 1 TO 5
    w$ = RTRIM$(MID$("plus      minus     times     divided byx         ", i * 10 - 9, 10))
    at = INSTR(s$, " " + w$ + " ")
    IF at > 0 THEN s$ = LEFT$(s$, at) + MID$("+-*/*", i, 1) + MID$(s$, at + LEN(w$) + 1)
  NEXT
  at = 1
  DO
    ' A number, a sign and another number, with spaces between them or not
    DO WHILE INSTR("0123456789", MID$(s$, at, 1)) = 0: at = at + 1: IF at > LEN(s$) THEN EXIT FUNCTION
    LOOP
    a$ = Digits$(s$, at)
    DO WHILE MID$(s$, at, 1) = " " AND at < LEN(s$): at = at + 1: LOOP
    sign$ = MID$(s$, at, 1)
    IF sign$ <> "" AND INSTR("+-*/", sign$) > 0 THEN
      at = at + 1
      DO WHILE MID$(s$, at, 1) = " " AND at < LEN(s$): at = at + 1: LOOP
      b$ = Digits$(s$, at)
      IF b$ <> "" THEN EXIT DO
    END IF
    IF at > LEN(s$) THEN EXIT FUNCTION
  LOOP
  IF LEN(a$) > 9 OR LEN(b$) > 9 THEN Sum$ = "Too many digits. I'd need to borrow your toes.": EXIT FUNCTION
  a# = VAL(a$): b# = VAL(b$)
  SELECT CASE sign$
    CASE "+": c# = a# + b#
    CASE "-": c# = a# - b#
    CASE "*": c# = a# * b#
    CASE "/"
      IF b# = 0 THEN Sum$ = "Nobody may divide by zero. Not even on a Sunday.": EXIT FUNCTION
      c# = a# / b#
  END SELECT
  Sum$ = Filled$(OneOf$("That makes #. Finally something that I'm good at!/#. I did it in my head. I'm all head./#, if I haven't dropped a bit."), "#", LTRIM$(STR$(c#)))
END FUNCTION

FUNCTION CountWords (t$)
  n = 1
  FOR i = 1 TO LEN(t$)
    IF MID$(t$, i, 1) = " " THEN n = n + 1
  NEXT
  CountWords = n
END FUNCTION

FUNCTION Digits$ (s$, at)
  d$ = ""
  DO WHILE at <= LEN(s$)
    IF INSTR("0123456789.", MID$(s$, at, 1)) = 0 THEN EXIT DO
    d$ = d$ + MID$(s$, at, 1)
    at = at + 1
  LOOP
  IF VAL(d$) = 0 AND INSTR(d$, "0") = 0 THEN d$ = ""      ' Only a point
  Digits$ = d$
END FUNCTION

FUNCTION Tidy$ (said$)
  ' One space between the words, a | for the marks between sentences, and long
  ' forms instead of short ones.
  s$ = ""
  FOR i = 1 TO LEN(said$)
    c$ = MID$(said$, i, 1)
    IF INSTR(".,!?;:()", c$) > 0 THEN
      s$ = s$ + " | "
    ELSEIF c$ <> CHR$(34) THEN
      s$ = s$ + c$
    END IF
  NEXT
  made$ = " "
  at = 1
  s$ = s$ + " "
  DO WHILE at <= LEN(s$)
    blank = INSTR(at, s$, " ")
    w$ = MID$(s$, at, blank - at)
    at = blank + 1
    IF w$ <> "" THEN
      FOR i = 1 TO shorts
        IF LCASE$(w$) = short$(i) THEN w$ = full$(i): EXIT FOR
      NEXT
      made$ = made$ + w$ + " "
    END IF
  LOOP
  Tidy$ = made$
END FUNCTION

FUNCTION Turned$ (t$)
  ' Turns a sentence around: my becomes your, you becomes I or me.
  before$ = "": made$ = ""
  at = 1
  s$ = t$ + " "
  DO WHILE at <= LEN(s$)
    blank = INSTR(at, s$, " ")
    w$ = MID$(s$, at, blank - at)
    at = blank + 1
    low$ = LCASE$(w$)
    after$ = LCASE$(MID$(s$, at, INSTR(at, s$ + " ", " ") - at))
    new$ = w$
    SELECT CASE low$
      CASE "i", "me": new$ = "you"
      CASE "my": new$ = "your"
      CASE "mine": new$ = "yours"
      CASE "myself": new$ = "yourself"
      CASE "am": new$ = "are"
      CASE "was": IF before$ = "i" THEN new$ = "were"
      CASE "your": new$ = "my"
      CASE "yours": new$ = "mine"
      CASE "yourself": new$ = "myself"
      CASE "are": IF before$ = "you" OR after$ = "you" THEN new$ = "am"
      CASE "were": IF before$ = "you" THEN new$ = "was"
      CASE "you"
        new$ = "me"
        IF after$ <> "" AND INSTR(" are were will would can could should do did have had must may might know think ", " " + after$ + " ") > 0 THEN new$ = "I"
        IF before$ <> "" AND after$ <> "" AND INSTR(" that if when because what why how where who are do did can will would should could whether ", " " + before$ + " ") > 0 THEN new$ = "I"
    END SELECT
    made$ = made$ + " " + new$
    before$ = low$
  LOOP
  Turned$ = LTRIM$(made$)
END FUNCTION

FUNCTION Vowels (t$)
  n = 0
  FOR i = 1 TO LEN(t$)
    IF INSTR("aeiouy0123456789", MID$(t$, i, 1)) > 0 THEN n = n + 1
  NEXT
  Vowels = n
END FUNCTION
