import re,io,sys
# words for entries and characters, as text
def entry(id,sec,order,title,riddle,text,trigger,needs=()):
    open(f'../codex/entries/{id}.tres','w',encoding='utf8',newline='\n').write(f'''[gd_resource type="Resource" script_class="CodexEntry" format=3]

[ext_resource type="Script" path="res://codex/codex_entry.gd" id="1_nxixx"]

[resource]
script = ExtResource("1_nxixx")
id = &"{id}"
section = {sec}
order = {order}
title = "{title}"
riddle = "{riddle}"
text = "{text}"
trigger = &"{trigger}"
''')
def sight(id,text,reach,needs):
    open(f'../stars/sights/{id}.tres','w',encoding='utf8',newline='\n').write(f'''[gd_resource type="Resource" script_class="SightData" format=3]

[ext_resource type="Script" path="res://stars/sight_data.gd" id="1_57ogf"]

[resource]
script = ExtResource("1_57ogf")
id = &"{id}"
text = "{text}"
place = Vector3(0, -500, 0)
reach = {reach}
needs = Array[StringName]([&"{needs}"])
''')
def say(who,lines,mark=''):
    f=f'../characters/data/{who}.tres'; s=open(f,encoding='utf8').read(); sc=re.search(r'path="res://characters/spoken_line.gd" id="([^"]+)"',s)[1]; new='';ids=[]
    for i,(topic,text,*needs) in enumerate(lines):
        k='Line_%s%s_%d'%(mark,re.sub(r'\W','_',topic),i); assert k not in s; ids.append(f'SubResource("{k}")')
        new+=f'[sub_resource type="Resource" id="{k}"]\nscript = ExtResource("{sc}")\ntopic = &"{topic}"\ntext = "{text}"\n'+(f'needs = Array[StringName]([{", ".join("&"+chr(34)+n+chr(34) for n in needs)}])\n' if needs else '')+'\n'
    a=s.index('\n[resource]\n'); s=s[:a+1]+new+s[a+1:]
    m=re.search(r'(\nlines = Array\[[^\n]*?\]\(\[)([^\n]*)(\]\)\n)',s); assert m,f; s=s[:m.end(2)]+', '+', '.join(ids)+s[m.end(2):]
    open(f,'w',encoding='utf8',newline='\n').write(s)
