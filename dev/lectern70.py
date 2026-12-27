# Writes chronicle/chronicle_spread.tscn and props/self_turning_book.tscn as text. May run again, but overwrites hand edits there.
# Then: python dev/bumps.py. The model: bash dev/made36.sh lectern.
import os, math
import re
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
f = lambda v: ('%.6f' % v).rstrip('0').rstrip('.') if abs(v) > 1e-7 else '0'
def box(l, t, r, b): return f'layout_mode = 0\noffset_left = {f(l)}\noffset_top = {f(t)}\noffset_right = {f(r)}\noffset_bottom = {f(b)}\nmouse_filter = 2\n'
def label(name, area, kind, size, align=1, more=''):
    return f'[node name="{name}" type="Label" parent="Pages"]\nunique_name_in_owner = true\n{box(*area)}theme_type_variation = &"{kind}"\ntheme_override_font_sizes/font_size = {size}\nhorizontal_alignment = {align}\n{more}\n'
open('chronicle/chronicle_spread.tscn', 'w', encoding='utf8', newline='\n').write('''[gd_scene format=3]

[ext_resource type="Script" path="res://chronicle/chronicle_spread.gd" id="1_spread"]
[ext_resource type="Script" path="res://chronicle/chronicle_drawing.gd" id="2_drawing"]
[ext_resource type="Theme" path="res://grimoire/page_theme.tres" id="3_theme"]
[ext_resource type="FontFile" path="res://assets/fonts/im_fell_english/IMFellEnglish-Regular.ttf" id="4_font"]

[node name="ChronicleSpread" type="SubViewport"]
disable_3d = true
transparent_bg = true
gui_disable_input = true
size = Vector2i(1536, 1101)
size_2d_override = Vector2i(1024, 734)
size_2d_override_stretch = true
render_target_update_mode = 0
script = ExtResource("1_spread")

[node name="Pages" type="Control" parent="."]
layout_mode = 3
anchors_preset = 0
offset_right = 1024.0
offset_bottom = 734.0
mouse_filter = 2
theme = ExtResource("3_theme")

''' + f'[node name="Drawing" type="Control" parent="Pages"]\nunique_name_in_owner = true\n{box(66, 88, 446, 600)}script = ExtResource("2_drawing")\n\n'
 + label('Heading', (578, 84, 968, 134), 'PageRiddle', 33, 0, 'visible_characters_behavior = 1\n')
 + f'[node name="Text" type="RichTextLabel" parent="Pages"]\nunique_name_in_owner = true\n{box(578, 156, 976, 648)}theme_override_colors/default_color = Color(0.2, 0.1254902, 0.16862746, 1)\ntheme_override_fonts/normal_font = ExtResource("4_font")\ntheme_override_font_sizes/normal_font_size = 37\ntheme_override_constants/line_separation = -2\ntheme_override_constants/strikethrough_alpha = 100\nbbcode_enabled = true\nscroll_active = false\nvisible_characters_behavior = 1\n\n'
 + label('LeftNumber', (66, 656, 446, 696), 'PageNumber', 25) + label('RightNumber', (578, 656, 968, 696), 'PageNumber', 25)
 + label('Refusal', (560, 220, 980, 460), 'PageRiddle', 58, 1, 'vertical_alignment = 1\nvisible = false\n').rstrip('\n') + '\n')

# ---------------- the lectern in the room
t = math.radians(22); c, s = math.cos(t), math.sin(t); TOP = (0, 1.03, 0)
def on(x, y, z): return (x, TOP[1] + c*y - s*z, s*y + c*z)
def T(m, o): return 'Transform3D(' + ', '.join(f(v) for v in [*m, *o]) + ')'      # rows of the basis, then the origin
DESK = T((1,0,0, 0,c,-s, 0,s,c), TOP)
eye, aim = on(0, .585, .20), on(0, .04, .012); d = [b-a for a, b in zip(eye, aim)]; n = math.hypot(*d); z = [-v/n for v in d]; y = (0, z[2], -z[1])
EYE = T((1,0,0, 0,y[1],z[1], 0,y[2],z[2]), eye)
old = open('props/self_turning_book.tscn', encoding='utf8').read()
face = re.search(r'id="7_3u13f"', old)
mats = ''; nodes = ''
def paper(name, turn): return f'[sub_resource type="ShaderMaterial" id="{name}"]\nrender_priority = 0\nshader = ExtResource("shader")\nshader_parameter/turn = {turn}\n\n'
def sheet(name, parent, unique=False): return f'[node name="{name}" type="MeshInstance3D" parent="Visual/Book{parent}"]\n' + ('unique_name_in_owner = true\n' if unique else 'visible = false\n') + f'material_override = SubResource("paper_{name.lower()}")\nmesh = SubResource("sheet")\nextra_cull_margin = 0.25\ngi_mode = 0\n\n'
open('props/self_turning_book.tscn', 'w', encoding='utf8', newline='\n').write(f'''[gd_scene format=3]

[ext_resource type="Script" path="res://props/self_turning_book.gd" id="script"]
[ext_resource type="Script" path="res://chronicle/chronicler.gd" id="chronicler"]
[ext_resource type="Resource" path="res://chronicle/chronicle.tres" id="chronicle"]
[ext_resource type="PackedScene" path="res://chronicle/chronicle_spread.tscn" id="spread"]
[ext_resource type="Shader" path="res://chronicle/chronicle_page.gdshader" id="shader"]
[ext_resource type="ArrayMesh" path="res://assets/models/wizard_props/lectern.res" id="lectern"]
[ext_resource type="Script" path="res://interaction/interactable.gd" id="interactable"]
[ext_resource type="Script" path="res://interaction/lean_in.gd" id="lean"]
[ext_resource type="PackedScene" path="res://trips/trip_face.tscn" id="face"]
[ext_resource type="Script" path="res://room/flicker_light.gd" id="flicker"]
[ext_resource type="AudioStream" path="res://assets/audio/effects/kenney_rpg_audio/book_flip1.ogg" id="flip"]
[ext_resource type="AudioStream" path="res://assets/audio/effects/quill.wav" id="quill"]

[sub_resource type="PlaneMesh" id="sheet"]
size = Vector2(0.2125, 0.304)
subdivide_width = 30
subdivide_depth = 14
center_offset = Vector3(0.10625, 0.06, 0)

{paper('paper_left', 1.0)}{paper('paper_right', 0.0)}{paper('paper_sheet1', 0.0)}{paper('paper_sheet2', 0.0)}{paper('paper_sheet3', 0.0)}[sub_resource type="CylinderShape3D" id="foot"]
height = 0.1
radius = 0.224

[sub_resource type="BoxShape3D" id="desk"]
size = Vector3(0.6, 1.0, 0.42)

[sub_resource type="BoxShape3D" id="reach"]
size = Vector3(0.7, 1.4, 0.58)

[node name="SelfTurningBook" type="Node3D"]
script = ExtResource("script")

[node name="Visual" type="Node3D" parent="."]

[node name="Lectern" type="MeshInstance3D" parent="Visual"]
mesh = ExtResource("lectern")

[node name="Book" type="Node3D" parent="Visual"]
transform = {DESK}

{sheet('Left', '', True)}{sheet('Right', '', True)}[node name="Sheets" type="Node3D" parent="Visual/Book"]
unique_name_in_owner = true

{sheet('Sheet1', '/Sheets')}{sheet('Sheet2', '/Sheets')}{sheet('Sheet3', '/Sheets')}[node name="LanternLight" type="OmniLight3D" parent="Visual"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0.334, 1.163, 0.05)
light_color = Color(1, 0.74, 0.44, 1)
light_energy = 0.24
light_size = 0.03
omni_range = 1.5
script = ExtResource("flicker")
amount = 0.12
sway = 0.004
follows_time = true

[node name="TripFace" parent="Visual" instance=ExtResource("face")]
transform = Transform3D(0.55, 0, 0, 0, 0.55, 0, 0, 0, 0.55, 0, 0.55, 0.092)
part = 4
wakes_at = 0.65

[node name="Chronicler" type="Node" parent="."]
script = ExtResource("chronicler")
chronicle = ExtResource("chronicle")

[node name="SpreadA" parent="." instance=ExtResource("spread")]
unique_name_in_owner = true

[node name="SpreadB" parent="." instance=ExtResource("spread")]
unique_name_in_owner = true

[node name="Timer" type="Timer" parent="."]
unique_name_in_owner = true
one_shot = true

[node name="Body" type="StaticBody3D" parent="."]
collision_mask = 0

[node name="Foot" type="CollisionShape3D" parent="Body"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.05, 0)
shape = SubResource("foot")

[node name="Shape" type="CollisionShape3D" parent="Body"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.62, 0)
shape = SubResource("desk")

[node name="Interactable" type="Area3D" parent="."]
collision_layer = 2
collision_mask = 0
monitoring = false
script = ExtResource("interactable")
id = &"self_turning_book"
prompt = "Read the self-turning book"

[node name="Shape" type="CollisionShape3D" parent="Interactable"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.7, 0)
shape = SubResource("reach")

[node name="LeanIn" type="Node3D" parent="." node_paths=PackedStringArray("interactable")]
transform = {EYE}
script = ExtResource("lean")
interactable = NodePath("../Interactable")
hint = "[{{use_item}}]  Turn the page        [Wheel]  Leaf back and forth        [{{put_away}}]  Step back"
fov = 42.0

[node name="FlipSound" type="AudioStreamPlayer3D" parent="."]
unique_name_in_owner = true
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1.1, 0)
stream = ExtResource("flip")
volume_db = -10.0
unit_size = 2.5
max_polyphony = 3
bus = &"Effects"

[node name="QuillSound" type="AudioStreamPlayer3D" parent="."]
unique_name_in_owner = true
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1.1, 0)
stream = ExtResource("quill")
volume_db = -14.0
unit_size = 1.5
max_db = -8.0
bus = &"Effects"
''')
