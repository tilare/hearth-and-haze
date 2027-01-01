# Takes out the triangles nobody can see: slim.py <file names in out/, without .json> or nothing for all of them.
# Reads out/, writes out_slim/, which build36.gd prefers. How far a surface may move (TOL, in meters) follows from
# how near one gets to it; a change of its direction or painted color counts as well, so stripes and grain stay.
# Needs numpy and meshoptimizer: python -m pip install --target dev/props36/lib numpy meshoptimizer
import sys,os,json,glob
D=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(D,'lib'))
import ctypes as C, numpy as np, meshoptimizer as mo
from meshoptimizer.simplifier import lib
_f=lib.meshopt_simplifyWithAttributes; _p=C.POINTER; _z=C.c_size_t   # the package forgets to say what it takes
_f.argtypes=[_p(C.c_uint),_p(C.c_uint),_z,_p(C.c_float),_z,_z,_p(C.c_float),_z,_p(C.c_float),_z,_p(C.c_ubyte),_z,C.c_float,C.c_uint,_p(C.c_float)]; _f.restype=_z
IN,OUT=os.path.join(D,'out'),os.path.join(D,'out_slim'); os.makedirs(OUT,exist_ok=True)
# by the beginning of the name; the first that fits. Everything else: by its size.
TOL=[('rug',.00028),('hearth_mat',.00028),('villager_',.0022),('folk_',.0022),('beast_',.0022),('wisecap',.00012),('grove_fern',.0011),('grove_vine',.0009),('grove_',.0012),('odd_cap',.00008),('great_tree_leaves',.0022),('great_tree',.0016),('wall_plaster',.0005),('wall_stones',.0011),('hearth',.0008),('arch_stones',.0011),('window_stones',.0008),('balcony_moons',.00008),('balcony_cover',.0010),('balcony_rail',.0012),('terrace_rail',.0014),('balcony_floor',.0006),('terrace_floor',.0008),('balcony_under',.0018),('terrace_under',.0018),('specimen_0_label',0),('specimen_0_glass',0),('specimen_0_liquid',0),('specimen_1_label',0),('specimen_1_glass',0),('specimen_1_liquid',0),('specimen_2_label',0),('specimen_2_glass',0),('specimen_2_liquid',0),('specimen_3_label',0),('specimen_3_glass',0),('specimen_3_liquid',0),('specimen_4_label',0),('specimen_4_glass',0),('specimen_4_liquid',0),('specimen_',.00009),('spec_eye',.00004),('spec_moon_bloom',0),('spec_koi_paper',.00005),('spec_moon_base',.00013),('spec_moon_leaves',.00010),('spec_koi',.00005),('spec_squid',.00011),('spec_mandrake_awake',.00007),('spec_',.00007),('jar_world_lights',0),('jar_world',.00008),('jar_clouds',.00010),('jar_orbits',.00002),('jar_planet_2',.00004),('jar_planet',.00005),('jar_moon',.00003),('jar_sun',.00004),('orb_niche_sky',0),('orb_niche',.0004),('small_bottles',.00004),('wine_bottle',.00006),('potion_flask',.00006),('fishing_rod_',.00010),('rod_holder',.00012),('ivy_out',.003),('window_box',.0019),('mirror_frame',.0004),('hammock_sling',.0012),('hammock_stand',.0005),('armchair_frame',.00045),('armchair_cushion',.00040),('armchair_comforts',.00070),('armchair_little',.0035),('armchair_cords',.00020),('cushion_cords',.00045),('kitchen_',.00055),('orrery',.00012),('sheet_',.0004),('lantern_lens',0),('lantern_cap',.00015),('ceiling_boards',.0014),('dormer_things',.0005),('dormer_inside',.0012),('rocking_chair',.0005),('garden_chair',.00032),('balcony_rug',.0009),('vis_great',.0016),('vis_ash',.0025),('vis_giant',.002),('vis_mort',.0003),('vis_spect',.0002),('vis_lecture',.0009),('vis_office',.0007),('vis_parlor',.0016),('vis_door_field',.003),('vis_door',.0008),('vis_globe',.0008),('vis_tower',.02),('vis_shelf',.0014),('vis_jelly',.0004),('vis_cloud',.006),('vis_mug',.0002),('vis_banner',.0004),('vis_bar',.001),('vis_keg',.002),('jar_foot',.0001),('jar_cork',.0002),('jar_tag',.0001),('lute_body',.00014),('lute_stand',.0003),('telescope_',.00022),('magic_lantern',.0002),('lantern_moth',.00006),('table_lantern',.00022),('tub_duck',.00015),('wand_stick',.00004),('grimoire_',.00008),('clock_face',0),('portrait_oil',0),('portrait',.00035),('clock',.0002),('ladder',.0005),('moon_phases',.0003),('pennant_',.0005),('planet_',.0003),('window_frame',.0005),('window_sill',.0008),('beam_rafter',.0022),('beam_collar',.003),('beam_',.0014),('perch',.0004),('bell_',.0002),('record_crate',.0003),('record_cabinet',.0003),('record_arm',.0001),('record_disc',.00004),('apothecary_table',.0004),('toad_stump',.0006),('toad_cushion',.0004),('toad_hat',.0004),('watering_can',.00012),('litter_',.00022),('lemon_tree',.0010),('planter_',.0014),('fern_',.0009),('herbs_',.0006),('garlic_',.0006),('odd_homework',0),('odd_cabbage',0),('odd_kite',.00005),('odd_',.00010),('keep_cloud',0),('keep_',.00008),('trinket_marble',0),('trinket_shelf',.00016),('trinket_button',.00006),('trinket_',.00004),('bliss_glass',0),('bliss_drink',0),('fizz_glass',0),('fizz_glow',.00004),('fizz_sweets',.00010),('bliss_straw',0),('fizz_',.00007),('mousecup_fizz',.0004),('bliss_',.00003),('club_beam',0),('club_curtain',0),('club_bar_glass',0),('club_bottles',.00006),('door_sill',.00018),('club_bar_glow',.00012),('club_weed',.00020),('club_tray',.00012),('club_joint',.00002),('club_bar',.00017),('club_passage',.00012),('club_hall',.0006),('club_fogger_tin',.00010),('club_fogger_arrow',.00003),('club_fogger_sign',.00003),('club_fogger',.00015),('club_candles',.00004),('club_gallery',.00034),('club_jar_glass',0),('club_jar_earth',.0006),('club_washroom',.00020),('club_jumper',.00006),('club_drapes',.0003),('club_floor',.00015),('club_bulbs',.00022),('club_strings',.00022),('club_ball',.0001),('club_tiles',.0002),('club_',.00012),('mousecup_',.0002),('mouse_dj',.0010),('mouse_',.0006),('house_upstairs',.00006),('lectern',.00022),('quill',.0001),('book_tab',.00004),('ordinary_fish',.00010),('goldfish',.00010),('puddle_minnow',.00005),('moonfish',.00012),('ember_koi',.00009),('frost_char',.00008),('storm_eel',.00006),('mist_ray',.00012),('star_sprat',.00002),('impossible_fish',.00010),('pufferfish',.00008),('hermit_crab_cup',.00005),('hermit_crab',.00005),('aquarium_bed',.00012),('aquarium_weed',.00008),('aquarium_lilies',.00005),('house_',.00012),('hat_and_cloak',.0004),('shelf_glass',0),('shelf_0',.00013),('shelf_5',.00013),('shelf_',.00028),('mantel_books',.0004),('folk_',.0022),('train_',.00003),('cargo_',.00003),('rail_hall',.0006),('rail_cellar',.00028),('rail_grotto',.00028),('rail_lost',.00028),('rail_under',.00030),('rail_ledge',.00025),('rail_book',.0002),('rail_stubs',.0005),('rail_station',.00016),('rail_shelf',.00022),('rail_mantel',.00022),('rail_',.00006),('land_glass',0),('bottle_glass_big',0),('storm_glass',0),('bottle_sea',0),('land_sky',0),('land_ground',.00012),('land_base',.0001),('land_folk',.00004),('land_sheep',.00004),('land_',.00005),('bottle_brig',.00005),('bottle_',.00015),('crystal_bed',.0003),('crystal_',.00004),('storm_',.00012),('curio_shelf',.0003),('tower_wall',.0022),('tower_base',.014),('tower_roof',.004),('tower_eaves',.0015),('tower_frames',.0010),('balcony_under',.002),('watcher_tower',.0035),('watcher_',.0025),('village_houses',.04),('valley_bird',.0010),('valley_',.10),('balloon',.03),('mountain',.6),('pine',0),('tree_',0),('tray_buds',.00009),('pipe_weed_',.0007),('tea_jar',.0003),('keg',.0004),('floor_boards',.0004),('wall_stones',.0004),('chandelier',.0006),('hearth',.0004),('orb_waves',.0004),('passers_by',.004)]
FILES={'room__valley':.05}
# times as coarse as the rule by size (the last old models made new: together they were 0.3 million too many). Above 2 rods, studs and rings become angular: look at them from close up
COARSER=[('aquarium_stand',1.7),('hourglass_frame',.8),('hourglass_pedestal',.8),('stool',1.3),('wardrobe_door',2.6),('wardrobe_',3.6),('star_chart',2),('toad_notice',2),('ring_poster',.5),('doormat',2),('washing_line',2.5),('wind_chime',2),('plant_pot',2),('plant_soil',2),('tapestry_',2.2),('floating_candle',3),('chess_table',2),('chess_',1.7),('king_',2.5)]
STRAIGHT=.13; PAINT=.055; FINE=('ordinary_fish','goldfish','puddle_minnow','moonfish','ember_koi','frost_char','storm_eel','mist_ray','star_sprat','impossible_fish','pufferfish','hermit_crab'); FAR=('village_houses','valley_','mountain','Land')     # FAR: the haze takes half of the paint anyway. FINE: drawn with a thin brush
# a change of the normal, and of the color, that count as much as moving by TOL
def tol(f,name,size):
    for a,t in TOL:
        if name.startswith(a): return t
    k=next((k for a,k in COARSER if name.startswith(a)),1); return FILES.get(f,min(max(size*.0006,.00007),.00045))*k
def slim(f,say=True):
    head=json.load(open(os.path.join(IN,f+'.json'))); raw=open(os.path.join(IN,f+'.bin'),'rb').read(); o=0; out=[]; H=[]; a0=a1=0
    for name,surfs,*rest in head:
        S=[]
        for s in surfs:
            c,k=int(s[1]),int(s[2]); q=[]
            for w in(3,3,3,4): q.append(np.frombuffer(raw,np.float32,c*w,o).reshape(c,w)); o+=c*w*4
            S.append((s,q,np.frombuffer(raw,np.uint32,k,o))); o+=k*4
        P=np.concatenate([q[0] for _,q,_ in S]) if S else np.zeros((1,3)); size=float(np.linalg.norm(P.max(0)-P.min(0))); t=tol(f,str(name),size); n=sum(len(i) for *_,i in S)//3; a0+=n; T=[]
        for s,(p,nn,g,col),idx in S:
            if t>0 and '/eye_' not in str(s[0]) and n>600 and len(idx)>90:
                if not np.isfinite(p).all(): raise SystemExit('bad points in '+name)
                at=np.ascontiguousarray(np.concatenate([nn,col[:,:3]],1),np.float32); w=np.array([t/STRAIGHT/(2 if str(name).startswith(FAR) else 1)]*3+[t/PAINT/(2.5 if str(name).startswith(FAR) else .07 if str(name).startswith(FINE) else 1)]*3,np.float32); d=np.zeros(len(idx),np.uint32); c0=p.mean(0)
                k=mo.simplify_with_attributes(d,np.ascontiguousarray(idx),np.ascontiguousarray(p-c0,np.float32),at,w,target_index_count=0,target_error=t,options=mo.SIMPLIFY_ERROR_ABSOLUTE)
                if 0<k<len(idx):
                    use,new=np.unique(d[:k],return_inverse=True); idx=new.astype(np.uint32); p,nn,g,col=p[use],nn[use],g[use],col[use]
            T.append([s[0],len(p),len(idx),*s[3:]]); out+=[p.tobytes(),nn.tobytes(),g.tobytes(),col.tobytes(),idx.tobytes()]
        m=sum(q[2] for q in T)//3; a1+=m; H.append([name,T,*rest])
        if say and n>25000: print('  %-34s %8d -> %7d'%(name,n,m))
    assert o==len(raw),(f,o,len(raw))
    json.dump(H,open(os.path.join(OUT,f+'.json'),'w')); open(os.path.join(OUT,f+'.bin'),'wb').write(b''.join(out)); return a0,a1
# The painted models of props33/ (tray, Moon Caps, hourglass) have a format of their own: slim.py 33
TOL33={'tray':.00015,'tray_things':.00010,'ashtray':.00015,'hourglass_cradle':.00015,'hourglass_foot':.0002}
def slim33():
    I=os.path.join(D,'..','props33','out')
    for n,t in TOL33.items():
        head=json.load(open(os.path.join(I,n+'.json'))); raw=open(os.path.join(I,n+'.bin'),'rb').read(); o=0; H=[]; out=[]; a=b=0
        for name,c,k,*_ in head:
            q=[]
            for w in(3,3,4,2): q.append(np.frombuffer(raw,np.float32,c*w,o).reshape(c,w)); o+=c*w*4
            idx=np.frombuffer(raw,np.uint32,k,o); o+=k*4; p,nn,col,uv=q; a+=k//3; d=np.zeros(k,np.uint32)
            m=mo.simplify_with_attributes(d,np.ascontiguousarray(idx),np.ascontiguousarray(p),np.ascontiguousarray(np.concatenate([nn,col],1),np.float32),np.array([t/STRAIGHT]*3+[t/PAINT]*4,np.float32),target_index_count=0,target_error=t,options=mo.SIMPLIFY_ERROR_ABSOLUTE)
            use,new=np.unique(d[:m],return_inverse=True); b+=m//3; H.append([name,len(use),int(m)]); out+=[v[use].tobytes() for v in q]+[new.astype(np.uint32).tobytes()]
        json.dump(H,open(os.path.join(OUT,'33_'+n+'.json'),'w')); open(os.path.join(OUT,'33_'+n+'.bin'),'wb').write(b''.join(out)); print('  %-20s %7d -> %7d'%(n,a,b))
if __name__=='__main__' and sys.argv[1:]==['33']: slim33()
elif __name__=='__main__':
    n=sys.argv[1:] or [os.path.basename(x)[:-5] for x in glob.glob(os.path.join(IN,'*.json')) if not os.path.basename(x).startswith('place')]; A=B=0
    for f in n: a,b=slim(f); A+=a; B+=b
    print('SLIM %d -> %d'%(A,B))
