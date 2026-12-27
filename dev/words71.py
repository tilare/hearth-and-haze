# What the characters say about a match of chess. Ran once; running it again would double the lines.
import os
os.chdir(os.path.dirname(os.path.abspath(__file__))); exec(open('words50.py',encoding='utf8').read())
say('skull',[('chess_begun','Two wizards, one board. I shall watch. I have the time.'),('chess_queen_taken','There goes the queen. I know the feeling. One moment you have a body.'),
 ('chess_queen_taken','Ambitious. Two points for the capture, minus three for the face you made.'),('chess_check','The king is in danger. He could try being dead already. It helps.'),('chess_promoted','A pawn walks eight steps and becomes somebody. I have not moved in years. Coincidence?'),
 ('chess_mate','Mate. He was a good king. Quiet. Wooden.'),('chess_mate','And that is that. I give the ending seven. The middle was mostly humming.'),('chess_given_up','Lying down is not losing. I have built a career on it.'),('chess_draw','Nobody won. Finally, a game I would have been good at.')])
say('toad',[('chess_begun','Sit straight. The board can tell.'),('chess_queen_taken','I gave mine away once. On purpose. People still write about it.'),('chess_queen_taken','Hm. Bold. Or an accident. From here they look the same.'),
 ('chess_check','I saw that coming nine moves ago. It seemed rude to mention it.'),('chess_mate','I would have done it with a bishop.'),('chess_mate','London, 1851, was louder. So I have been told.'),('chess_given_up','A graceful fall. The hat stays on. Good.'),('chess_draw','Half a point each. Share it wisely.')])
say('raven',[('chess_queen_taken','Shiny one. Is she still needed?'),('chess_mate','Kraa. The small king is out. Can I have him?'),('chess_draw','So nobody eats?')])
