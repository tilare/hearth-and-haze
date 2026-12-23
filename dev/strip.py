import re,sys
# Instanced scenes must take their script from their own file, not from an override here.
for p in ['room/tower_room.tscn','main.tscn']:
    f=(__import__('os').path.dirname(__import__('os').path.dirname(__import__('os').path.abspath(__file__)))+'/')+p; blocks=re.split(r'(?m)^(?=\[)',open(f,encoding='utf8').read()); n=0
    for i,b in enumerate(blocks):
        if b.startswith('[node') and 'instance=' in b.split('\n')[0]:
            new=re.sub(r'(?m)^(script|remark) = .*\n','',b); n+=new!=b; blocks[i]=new
    s=''.join(blocks); open(f,'w',encoding='utf8',newline='\n').write(s); print(p,'overrides removed',n)
# Held items keep their poses and hints in their own scene.
for p in ['props/apothecary_table.tscn','props/pipe_stand.tscn']:
    f=(__import__('os').path.dirname(__import__('os').path.dirname(__import__('os').path.abspath(__file__)))+'/')+p; blocks=re.split(r'(?m)^(?=\[)',open(f,encoding='utf8').read()); n=0
    for i,b in enumerate(blocks):
        if b.startswith('[node') and 'instance=' in b.split('\n')[0] and 'mouth_position' in b:
            print(p,b.split('\n')[0][:60],[l.split(' =')[0] for l in b.split('\n')[1:] if ' = ' in l])
            new=re.sub(r'(?m)^(script|hint|raise_seconds|rest_position|rest_degrees|mouth_position|mouth_degrees) = .*\n','',b); n+=new!=b; blocks[i]=new
    open(f,'w',encoding='utf8',newline='\n').write(''.join(blocks)); print(p,'item overrides removed',n)
