# Words about the train: Grimoire entries and lines. Ran once; running it again would double the lines.
import os
os.chdir(os.path.dirname(os.path.abspath(__file__))); exec(open('words50.py',encoding='utf8').read().split("\nentry(")[0])
entry('train_called',5,55,'The Local Service','Beside the smallest door in the tower there is a signal. It still works.','Whoever built the high shelf left room for a railway, and whoever built the railway left no room for anything else. It carries buttons. The Wizard has asked where the buttons come from, and the driver has asked where the buttons go.','train_called')
entry('train_ridden',5,56,'One Return, Please','The coaches have cushions. Somebody must be the right size for them.','Under the floor there is a cellar nobody stocked, a lake nobody dug, and everything The Wizard ever lost behind the furniture. The Wizard saw all of it from an upholstered seat, waved once, and was eleven minutes late.','train_ridden')
say('skull',[('train_called','A train. At last somebody else in here who runs on smoke.'),('train_ridden','I watched you go into the wall. I have been trying to do that for years.'),('train_ridden','You waved at me from the shelf. I had no way to answer that.')])
say('toad',[('train_ridden','I took the train once. In the Seventies. It was not going anywhere either.'),('train_called','It is late. It was late when I was a tadpole.')])
say('raven',[('train_called','It brings buttons in. I bring buttons in. We do not discuss it.')])
