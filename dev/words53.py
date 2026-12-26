# Words about the dome over the tub: Grimoire entries and lines. Ran once; running it again would double the lines.
import os
os.chdir(os.path.dirname(os.path.abspath(__file__))); exec(open('words50.py',encoding='utf8').read().split("\nentry(")[0])
entry('tub_dome',5,57,'A Private Climate','On the rim of the tub stands a small ring that has never been anybody\'s size.','The Wizard blew a bubble over the bath and moved in. Rain falls on it, wind goes around it, and smoke has nowhere else to be. After some time neither did The Wizard.','dome_raised')
entry('cloud_released',5,58,'Weather, Homemade','Fill the bubble until the duck disappears. Then let the valley have it.','One evening of smoke went over the railing in a single piece and lay down on the woods. The village reports a warm front, moderate giggling, and no need to get up before noon.','cloud_released')
say('skull',[('cloud_released','A cloud of your own making, sent downhill. Ten out of ten. I withdraw every remark about rings.'),('dome_full','I could not see you in there. I assumed you had finally achieved something.')])
say('toad',[('cloud_released','The valley will be hungry in an hour.'),('dome_raised','You built a greenhouse and put yourself in it. Water regularly.')])
say('raven',[('cloud_released','I flew through your weather. I have been circling the wrong tower since.')])
say('reflection',[('cloud_released','You smell like a decision.')])
