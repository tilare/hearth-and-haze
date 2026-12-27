# Words about gestures and dances: Grimoire entries and lines. Ran once; running it again would double the lines.
import os
os.chdir(os.path.dirname(os.path.abspath(__file__))); exec(open('words50.py',encoding='utf8').read().split("\nentry(")[0])
entry('danced',5,59,'Movement Without Destination','The floor has been walked on for years. It wonders whether that is all.','The Wizard danced. Nobody had asked. The candles kept time, the rug kept quiet, and the robe arrived everywhere half a beat late.','danced')
entry('every_dance',5,60,'The Complete Repertoire','Eight ways to move without getting anywhere. The Wizard knows some of them.','The Wizard has danced every dance there is, including the one with the cauldron, for which no cauldron was available. The knees have asked for a meeting.','every_dance')
say('skull',[('danced','I would join you. I am missing the relevant parts.'),('danced','Your hat has better rhythm than you do.'),('emote:applaud','Finally. I shall be here all century.'),('emote:bow','No need to get up. I certainly will not.')])
say('toad',[('danced','I danced once. The village still does not speak of it.'),('emote:bow','Lower.')])
say('raven',[('danced','Is it an injury or an invitation?')])
say('reflection',[('danced','I have to do all of that too, you know. Backwards.'),('emote:wave','I waved first.'),('emote:point','Rude. And now I am doing it as well.')])
