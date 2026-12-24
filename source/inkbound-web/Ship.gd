extends "res://Deck.gd"

const PAPER=Color("fff2ce")
const DARK=Color("101c2b")
const GOLD=Color("ffc34a")
const RED=Color("ab2d25")
const NAMES=["Kodi","Basil","Pippa","Tilly","Sable","Nobody"]
const CLUES=["","Six plates. Five of us. I count portions for a living, Kodi. And somebody keeps leaving the crusts. See the little tooth marks?","The compass put us on a reef at midnight. Someone corrected our course in the margin. The initials are M. V. Yours run to a K, last I checked.","There’s an extra bunk behind my tool rack. Built it myself, judging by the crooked peg. A slate underneath says ‘Wake me for the middle watch.’","I’ve got a red dispatch case snagged below the bow. Get the others to check the deck. I’ll keep tension on the line."]
const LOG="user://inkbound.cfg"
var atlas
var rail_atlas
var port_atlas
var layer=CanvasLayer.new()
var paper=Control.new()
var screen=ColorRect.new()
var large=preload("res://Anton.ttf")
var regular=preload("res://OpenSans.ttf")
var music=AudioStreamPlayer.new()
var mode="intro"
var visited=[]
var badges=[]
var nearby=-1
var assist=true
var told=false
var edit=""
var enemies=[]
var left=0
var cd=0.0
var timer=0.0
var cooldown=0.0
var battle_label
var prompt
var hint
var last_mode=""
var test=false
var issues=0
var save=ConfigFile.new()
var touch=false
var fingers={}
var stick_id=-1
var stick_home=Vector2.ZERO
var stick_at=Vector2.ZERO
var stick=Vector2.ZERO
var pad=Control.new()

func _ready():
 test="--check" in OS.get_cmdline_user_args()
 touch=DisplayServer.is_touchscreen_available()
 atlas=load("res://Cast.webp")
 port_atlas=load("res://Port.webp")
 build()
 join_shapes()
 add_child(layer)
 layer.add_child(screen)
 screen.size=Vector2(1280,720)
 screen.mouse_filter=Control.MOUSE_FILTER_IGNORE
 screen.material=ShaderMaterial.new()
 screen.material.shader=load("res://Print.gdshader")
 layer.add_child(paper)
 paper.size=screen.size
 paper.mouse_filter=Control.MOUSE_FILTER_IGNORE
 layer.add_child(pad)
 pad.mouse_filter=Control.MOUSE_FILTER_IGNORE
 pad.draw.connect(draw_stick)
 pad.hide()
 get_viewport().size_changed.connect(layout)
 layout()
 add_child(music)
 music.stream=load("res://Passage.ogg")
 music.volume_db=-12
 if not test:
  save.load(LOG)
  if save.get_value("game","sound",true):
   music.play()
  assist=save.get_value("game","assist",true)
 follow()
 intro()
 if test:
  verify()

func _exit_tree():
 music.stop()
 music.stream=null

func join_shapes():
 fuse_world([rope,buoy])

# The page is 1280x720. Wider phones get extra scenery at the sides, and
# anything marked with an edge moves out to where a thumb can reach it.
func layout():
 var view=get_viewport().get_visible_rect().size
 paper.position=((view-Vector2(1280,720))/2).floor().max(Vector2.ZERO)
 screen.position=Vector2.ZERO
 screen.size=view
 pad.size=view
 # Text stays sharp while the 3D scene is drawn at about 720 lines.
 get_viewport().scaling_3d_scale=clamp(810.0/max(1.0,get_window().size.y),.4,1.0)
 for node in paper.get_children():
  place(node)
 if stick_id==-1:
  stick_home=Vector2(175,view.y-165)
  stick_at=stick_home
 pad.queue_redraw()

func place(node):
 if node.has_meta("bleed"):
  node.position=-paper.position
  node.size=screen.size
 elif node.has_meta("edge"):
  node.position.x=node.get_meta("home")+node.get_meta("edge")*paper.position.x

func edge(node,side):
 node.set_meta("home",node.position.x)
 node.set_meta("edge",side)
 place(node)
 return node

func draw_stick():
 pad.draw_circle(stick_home,108,Color(DARK,.5))
 pad.draw_arc(stick_home,108,0,TAU,64,Color(PAPER,.75),4,true)
 pad.draw_circle(stick_at,46,Color(GOLD,.95 if stick_id!=-1 else .7))

func button_at(point):
 var nodes=paper.get_children()
 nodes.reverse()
 for node in nodes:
  if node is Button and node.visible and node.get_global_rect().grow(6).has_point(point):
   return node
 return null

func drop_stick():
 stick_id=-1
 stick=Vector2.ZERO
 layout()

# Touches are handled here, one finger at a time, so that one thumb can steer
# while the other presses a button. Mouse and keyboard still work as before.
func _input(event):
 if event is InputEventScreenTouch:
  touch=true
  if event.pressed:
   var b=button_at(event.position)
   if b:
    if b.has_meta("quick"):
     b.pressed.emit()
    else:
     fingers[event.index]=b
     b.modulate=Color(1.3,1.3,1.3)
   elif mode in ["walk","fight"] and stick_id==-1 and event.position.x<screen.size.x*.5:
    stick_id=event.index
    stick_home=event.position.clamp(Vector2(115,230),screen.size-Vector2(115,115))
    move_stick(event.position)
  else:
   if event.index==stick_id:
    drop_stick()
   if fingers.has(event.index):
    var b=fingers[event.index]
    fingers.erase(event.index)
    if is_instance_valid(b) and not b.is_queued_for_deletion():
     b.modulate=Color.WHITE
     if not event.canceled and button_at(event.position)==b:
      b.pressed.emit()
  if is_inside_tree():
   get_viewport().set_input_as_handled()
 elif event is InputEventScreenDrag:
  if event.index==stick_id:
   move_stick(event.position)

func move_stick(point):
 stick=((point-stick_home)/90.0).limit_length(1)
 if stick.length()<.15:
  stick=Vector2.ZERO
 stick_at=stick_home+(point-stick_home).limit_length(90)
 pad.queue_redraw()

func follow():
 var p=crew[0].position
 camera.position=Vector3(p.x*.6,7.3,p.z+9.1)
 camera.look_at(Vector3(p.x*.68,1,p.z-1.55))

func panel(x,y,w,h,c):
 var rect=ColorRect.new()
 rect.color=c
 rect.position=Vector2(x,y)
 rect.size=Vector2(w,h)
 rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
 paper.add_child(rect)
 if w==1280 and h==720:
  rect.set_meta("bleed",true)
  place(rect)
 return rect

func words(s,x,y,w,h,px,c,heading=false):
 var l=Label.new()
 l.add_theme_font_override("font",large if heading else regular)
 l.add_theme_color_override("font_color",c)
 l.add_theme_constant_override("line_spacing",3)
 l.add_theme_font_size_override("font_size",px)
 l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 l.text=s
 l.position=Vector2(x,y)
 l.size=Vector2(w,h)
 l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 l.mouse_filter=Control.MOUSE_FILTER_IGNORE
 paper.add_child(l)
 while l.get_minimum_size().y>h and px>15:
  px-=1
  l.add_theme_font_size_override("font_size",px)
 l.size=Vector2(w,h)
 if test and (l.get_minimum_size().y>h or l.size.x>w):
  issues+=1
  print("Overflow ",s)
 return l

func btn(s,x,y,w,fn,primary=false,h=68,px=26):
 var b=Button.new()
 b.text=s
 b.focus_mode=Control.FOCUS_NONE
 b.position=Vector2(x,y)
 b.size=Vector2(w,h)
 b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
 b.add_theme_font_override("font",regular)
 while px>15 and regular.get_multiline_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w-24:
  px-=1
 b.add_theme_font_size_override("font_size",px)
 for key in ["normal","pressed","hover","focus"]:
  var style=StyleBoxFlat.new()
  style.bg_color=GOLD if primary else DARK
  if key=="hover" or key=="pressed":
   style.bg_color=Color("ffdc88") if primary else Color("31526a")
  style.set_corner_radius_all(9)
  style.content_margin_left=12
  style.content_margin_right=12
  if key=="focus":
   style.draw_center=false
   style.set_border_width_all(2)
   style.border_color=Color.WHITE
  b.add_theme_stylebox_override(key,style)
 for key in ["font_color","font_pressed_color","font_hover_color","font_focus_color"]:
  b.add_theme_color_override(key,DARK if primary else PAPER)
 b.pressed.connect(fn)
 paper.add_child(b)
 if test and b.get_minimum_size().x>w:
  print("Wide ",s)
  issues+=1
 return b

func portrait(i,x,y,size_px):
 var region=AtlasTexture.new()
 if i>=12 and rail_atlas==null:
  rail_atlas=load("res://Rail.webp")
 region.atlas=atlas if i<6 else (port_atlas if i<12 else rail_atlas)
 i=i%6
 var w=region.atlas.get_width()/3.0
 var h=region.atlas.get_height()/2.0
 region.region=Rect2(i%3*w+6,floor(i/3.0)*h+6,w-12,h-12)
 var art=TextureRect.new()
 art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 art.texture=region
 art.size=Vector2.ONE*size_px
 art.position=Vector2(x,y)
 art.mouse_filter=Control.MOUSE_FILTER_IGNORE
 paper.add_child(art)

func clear(next):
 mode=next
 for node in paper.get_children():
  paper.remove_child(node)
  node.queue_free()
 badges.clear()
 screen.visible=mode not in ["walk","fight","intro"]
 for ring in rings:
  ring.visible=false
 pad.visible=touch and mode in ["walk","fight"]
 if mode not in ["walk","fight"]:
  drop_stick()

func sound(b):
 if music.playing:
  music.stop()
 else:
  music.play()
 b.text="Music on" if music.playing else "Music off"
 save.set_value("game","sound",music.playing)
 if not test:
  save.save(LOG)

func settings():
 var b=edge(btn("Music on" if music.playing else "Music off",1100,18,160,func():pass),1)
 b.pressed.connect(sound.bind(b))

func intro():
 clear("intro")
 panel(0,0,1280,720,Color("07152499"))
 panel(67,83,550,550,DARK).rotation=-.026
 portrait(17,78,85,520)
 panel(551,98,700,606,PAPER)
 panel(551,98,700,10,RED)
 words("THE VOYAGE OF KODI   /   CHAPTERS I – VII",590,112,630,40,25,RED,true)
 words("INKBOUND",588,146,632,112,96,DARK,true)
 words("Six sailors. One pen. Somebody at the door.",590,256,632,44,25,DARK)
 var rows=[["I","The Extra Place",enter_story,"game","visited"],["II","Port Errata",enter_port,"port","step"],["III","Yesterday Station",enter_rail,"rail","stage"],["IV","The Night Shift",enter_watch,"watch","stage"],["V","The Overdue Sea",enter_tide,"tide","stage"],["VI","The Blank Page",enter_page,"page","stage"],["VII","Somebody at the Door",enter_desk,"desk","stage"]]
 for j in rows.size():
  var row=rows[j]
  var going=save.has_section_key(row[3],row[4])
  btn(row[0]+("   •   Continue" if going else "")+"\n"+row[1],590+j%2*322,306+j/2*96,632 if j==6 else 310,row[2],j==rows.size()-1,88,25)
 settings()

func enter_rail(continuing=false):
 if not continuing and save.has_section_key("rail","stage"):
  scene(12,"Back to Yesterday","Starting a new journey will replace your Chapter Three checkpoint.",[["Continue from checkpoint",enter_rail.bind(true)],["Restart Chapter Three",switch_rail.bind(false)]])
  return
 switch_rail(continuing)

func switch_rail(continuing):
 get_tree().set_meta("continue_rail",continuing)
 get_tree().change_scene_to_file("res://Rail.tscn")

func enter_watch(continuing=false):
 if not continuing and save.has_section_key("watch","stage"):
  scene(17,"Back to the lighthouse","Starting a new journey will replace your Chapter Four checkpoint.",[["Continue from checkpoint",enter_watch.bind(true)],["Restart Chapter Four",switch_watch.bind(false)]])
  return
 switch_watch(continuing)

func switch_watch(continuing):
 get_tree().set_meta("continue_watch",continuing)
 get_tree().change_scene_to_file("res://Watch.tscn")

func enter_story():
 if save.has_section_key("game","visited"):
  scene(0,"Back aboard","Starting a new journey will replace your Chapter One checkpoint.",[["Continue from checkpoint",resume],["Restart Chapter One",start_story]])
  return
 start_story()

func enter_page(continuing=false):
 if not continuing and save.has_section_key("page","stage"):
  scene(14,"Back to the page","Starting a new journey will replace your Chapter Six checkpoint.",[["Continue from checkpoint",enter_page.bind(true)],["Restart Chapter Six",switch_page.bind(false)]],"The pen")
  return
 switch_page(continuing)

func switch_page(continuing):
 get_tree().set_meta("continue_page",continuing)
 get_tree().change_scene_to_file("res://Page.tscn")

func enter_desk(continuing=false):
 if not continuing and save.has_section_key("desk","stage"):
  scene(11,"Back to the door","Starting a new journey will replace your Chapter Seven checkpoint.",[["Continue from checkpoint",enter_desk.bind(true)],["Restart Chapter Seven",switch_desk.bind(false)]])
  return
 switch_desk(continuing)

func switch_desk(continuing):
 get_tree().set_meta("continue_desk",continuing)
 get_tree().change_scene_to_file("res://Desk.tscn")

func enter_tide(continuing=false):
 if not continuing and save.has_section_key("tide","stage"):
  scene(9,"Back to the library","Starting a new journey will replace your Chapter Five checkpoint.",[["Continue from checkpoint",enter_tide.bind(true)],["Restart Chapter Five",switch_tide.bind(false)]],"The library")
  return
 switch_tide(continuing)

func switch_tide(continuing):
 get_tree().set_meta("continue_tide",continuing)
 get_tree().change_scene_to_file("res://Tide.tscn")

func enter_port(continuing=false):
 if not continuing and save.has_section_key("port","step"):
  scene(8,"Return to port","You have a Chapter Two checkpoint. A fresh arrival will replace it.",[["Continue from checkpoint",enter_port.bind(true)],["Restart Chapter Two",switch_port.bind(false)]])
  return
 switch_port(continuing)

func switch_port(continuing):
 get_tree().set_meta("continue_port",continuing)
 get_tree().change_scene_to_file("res://Port.tscn")

func scene(i,title,body,options,who=""):
 clear("story")
 panel(0,0,1280,720,Color("0a101958"))
 panel(51,90,542,542,DARK).rotation=-.023
 portrait(i,61,95,520)
 panel(535,98,725,606,PAPER)
 panel(535,98,12,606,RED)
 words((who if who!="" else NAMES[i] if i<6 else ["Mara Vale","Ione","Port Errata","The archive","The red heron","The crew","Yesterday Station","Conductor Nell","The proofreader","Coach Seven","The last ticket","The night watch"][i-6]).to_upper(),582,108,650,38,26,RED,true)
 words(title,582,146,650,66,46,DARK,true)
 var first=694-options.size()*98
 words(body,582,216,650,first-226,32,DARK)
 for j in options.size():
  btn(options[j][0],582,first+j*98,650,options[j][1],j==0,88,28)
 settings()

# Shared heads-up display for every chapter.
func walk_hud(title,goal):
 clear("walk")
 edge(panel(20,18,700,104,DARK),-1)
 edge(words(title,42,22,660,46,30,GOLD,true),-1)
 edge(words(goal,42,68,660,46,27,PAPER),-1)
 edge(btn("Menu",780,18,140,pause_walk),1)
 edge(btn("Journal",930,18,160,journal),1)
 settings()
 if not touch:
  edge(panel(20,645,640,52,DARK),-1)
  edge(words("WASD / arrows   Move      E   Talk      J   Journal      Esc   Menu",37,650,610,40,19,PAPER),-1)
 prompt=edge(btn("Talk",800,586,460,talk,true,116,30),1)

func fight_hud(title,detail,action,other):
 clear("fight")
 edge(panel(20,18,700,104,DARK),-1)
 battle_label=edge(words(title,42,22,660,46,30,GOLD,true),-1)
 hint=edge(words(detail,42,68,660,46,25,PAPER),-1)
 edge(btn("Assist on" if assist else "Assist off",930,18,160,toggle_assist),1)
 settings()
 edge(btn(other,1040,470,220,breakthrough,false,84,28),1)
 edge(btn(action,1000,568,260,strike,true,134,38),1).set_meta("quick",true)

func add_badge(i,label,lit):
 var badge=words(label,0,0,112,42,25,GOLD if lit else PAPER)
 badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 var back=StyleBoxFlat.new()
 back.bg_color=DARK
 back.set_corner_radius_all(8)
 badge.add_theme_stylebox_override("normal",back)
 badges.append(badge)
 rings[i].visible=lit

func ask(i,job=""):
 prompt.visible=i!=-1
 if i!=-1:
  prompt.text="Talk to "+NAMES[i]+("" if job.is_empty() else "\n"+job)

func badge_spot(i):
 return camera.unproject_position(crew[i].position+Vector3.UP*2.97)-paper.position

func pin(badge,pt):
 badge.position=Vector2(clamp(pt.x-56,10-paper.position.x,1158+paper.position.x),clamp(pt.y,128,560))

func start_story():
 visited=[]
 told=false
 edit=""
 crew[0].position=SPOTS[0]
 crew[5].visible=false
 buoy.position.y=-1
 rope.visible=true
 for foe in enemies:
  foe.queue_free()
 enemies.clear()
 follow()
 scene(0,"One small edit","At your desk, you replace “peacefully” with “recklessly.” A reply appears.\n\n“Would whoever’s doing that please stop? Some of us are trying to sleep.”", [["Turn the page",arrival]])

func arrival():
 scene(2,"A very wet landing","You tumble through the screen into Pippa’s arms. She wrings coffee out of her sleeve.\n\n“Welcome aboard. Did that journal just change the wind?”",[["Tell her you wrote this adventure.",confide.bind(true)],["Ask what she saw before you decide.",confide.bind(false)]])

func confide(value):
 told=value
 scene(2,"A spare chair",("“Then give me fair warning before the next edit. Now come look at breakfast. There’s an empty place at the table.”" if told else "“The sea stood up. Then you fell out of it. Basil’s set an extra plate again. Let’s start with the thing we can count.”"),[["Explore the deck",walk]])

func checkpoint():
 save.set_value("game","visited",visited.duplicate())
 save.set_value("game","told",told)
 save.set_value("game","edit",edit)
 save.set_value("game","assist",assist)
 save.set_value("game","position",crew[0].position)
 if not test and save.save(LOG)!=OK:
  words("Save unavailable",25,130,400,40,24,GOLD)

func resume():
 visited=save.get_value("game","visited",[]).duplicate()
 told=save.get_value("game","told",false)
 edit=save.get_value("game","edit","")
 crew[0].position=save.get_value("game","position",SPOTS[0])
 follow()
 if edit.is_empty():
  walk()
 else:
  recover(edit)

func walk():
 var goal="Talk to Basil, Pippa and Tilly    •    %d / 3" % visited.size()
 if visited.size()==3:
  goal="Find Sable at the bow to recover the case"
 walk_hud("THE EXTRA PLACE",goal)
 for i in range(1,5):
  add_badge(i,NAMES[i],i not in visited and (i!=4 or visited.size()==3))
 update_markers()
 checkpoint()

func update_markers():
 nearby=-1
 var best=2.75
 for i in range(1,5):
  var dist=crew[i].position.distance_to(crew[0].position)
  if dist<best:
   best=dist
   nearby=i
  pin(badges[i-1],badge_spot(i))
  badges[i-1].visible=dist<11 or i not in visited
 ask(nearby)

func talk():
 if nearby<1:
  return
 var i=nearby
 if i==4 and visited.size()==3:
  scene(4,"The red case","“The rope’s stiff with salt. I can lift the case if you change that one word. My crew, the Black Lanterns, found this tied to your rudder.”",[["Open the journal",rewrite]])
  return
 if i<4 and i not in visited:
  visited.append(i)
 scene(i,["","Breakfast for six","A borrowed hand","The hidden bunk","Below the bow"][i],CLUES[i],[["Back to the deck",walk]])

func journal():
 var entries=[]
 for i in visited:
  entries.append(["","Basil   /   Six plates. Somebody leaves the crusts.","Pippa   /   A course correction signed M. V.","Tilly   /   A bunk for the middle watch."][i])
 if entries.is_empty():
  entries.append("Look for the gold rings under your crewmates.")
 scene(0,"Field notes","Power   /   Change one adjective.\n\n"+"\n".join(entries),[["Return to deck",walk]])

func revision(prefix,old,suffix):
 var x=582
 var font_px=40
 for part in [prefix,old,suffix]:
  var width=ceil(large.get_string_size(part,HORIZONTAL_ALIGNMENT_LEFT,-1,font_px).x)
  words(part,x,146,width+3,66,font_px,DARK,true)
  if part==old:
   var stroke=panel(x-4,184,1,6,RED)
   stroke.rotation=-.08
   stroke.create_tween().tween_property(stroke,"size:x",width+10,.34)
  x+=width

func rewrite():
 scene(4,"","Pick a new adjective. Sable has one hand on the case and a plan for either answer.",[["SUPPLE   /   Haul it up together",recover.bind("supple")],["BRITTLE   /   Snap the line",recover.bind("brittle")]])
 revision("The rope is ","STIFF",".")

func recover(word):
 edit=word
 rope.visible=word=="supple"
 buoy.position.y=.36
 checkpoint()
 var effect="Sable tugs twice. You haul together. The coil makes a handy trip line." if rope.visible else "The line snaps. Sable catches the case in her net. Tilly pockets the splinters for ammunition."
 scene(4,"Red ink",effect+"\n\nInside the case, a note in red. “That character was unnecessary.” Four ink creatures spill out. Tilly guards the mast. You’ve got the deck.",[["Crew assist   /   Crew fights alongside you",fight.bind(true)],["Manual   /   Move and strike yourself",fight.bind(false)]])
func fight(auto):
 assist=auto
 clear("fight")
 crew[0].position=Vector3(0,0,1)
 for i in 4:
  var foe=Node3D.new()
  add_child(foe)
  foe.position=Vector3(-4.5+i*2.8,0,-5.6+i%2)
  shape(foe,"ball",Vector3.UP*.65,Vector3(1.15,1.3,1.1),"171128")
  for side in [-1,1]:
   shape(foe,"cone",Vector3(.34*side,1.26,0),Vector3(.42,.74,.39),"171128").rotation.z=-side*.42
   shape(foe,"ball",Vector3(.22*side,.77,.5),Vector3(.24,.15,.13),"ff3123")
  enemies.append(foe)
 timer=0
 cd=0
 cooldown=0
 battle_hud()
 follow()

func battle_hud():
 fight_hud("","The crew has your back.","Strike","Rewrite")

func toggle_assist():
 assist=not assist
 battle_hud()

func hit(foe):
 enemies.erase(foe)
 foe.queue_free()
 var flash=panel(0,0,1280,720,Color(1,.87,.48,.28))
 flash.create_tween().tween_property(flash,"modulate:a",0.0,.21).finished.connect(flash.queue_free)

func strike():
 if mode!="fight" or cd>0:
  return
 cd=.42 if edit=="supple" else .24
 var hero=crew[0]
 var ring=MeshInstance3D.new()
 ring.mesh=TorusMesh.new()
 ring.mesh.inner_radius=.88
 ring.mesh.outer_radius=1.
 ring.material_override=paint("ffcd2b")
 ring.position=hero.position+Vector3.UP*.62
 add_child(ring)
 var tween=ring.create_tween()
 tween.tween_property(ring,"scale",Vector3(2.75,.35,2.75),.18)
 tween.finished.connect(ring.queue_free)
 for foe in enemies.duplicate():
  if hero.position.distance_to(foe.position)<2.8:
   hit(foe)
 if enemies.is_empty():
  breakthrough()

func battle(delta):
 timer+=delta
 cd-=delta
 cooldown-=delta
 battle_label.text="INKLINGS   /   %d left     •     No lives to lose" % enemies.size()
 for foe in enemies:
  var dir=crew[0].position-foe.position
  foe.rotation.y=atan2(dir.x,dir.z)
  foe.position+=dir.normalized()*delta*(1.05 if edit=="supple" else 1.55)
  foe.get_child(0).position.y=.67+sin(clock*5+foe.position.x)*.11
  if dir.length()<1.05:
   foe.position-=dir.normalized()*1.6
   if cooldown<=0:
    hint.text="Basil blocks the splash with a frying pan. Try Strike!"
    cooldown=1.5
 if cooldown<=0:
  hint.text="Use Rewrite to change what the ink does." if timer>4 else "The crew has your back."
 if assist and timer>2.2:
  timer=0
  var ally=5-enemies.size()
  var trail=line3(crew[ally].position+Vector3.UP*1.25,enemies.front().position+Vector3.UP*.66,.14,"ffe46b")
  var fade=trail.create_tween()
  fade.tween_property(trail,"scale:x",.001,.28)
  fade.finished.connect(trail.queue_free)
  hint.text=["","Basil ricochets a pan off the rail!","Pippa calls the wind. A sail snaps tight!","Tilly fires a wooden peg!","Sable casts her net!"][ally]
  cooldown=1.65
  hit(enemies.front())
  if enemies.is_empty():
   breakthrough()

func breakthrough():
 scene(0,"","Breakthrough   /   Verbs\nPippa points to the verb. “What if we change what the ink does?” The word comes loose.",[["REVEALS   /   Let the ink draw a face",resolve.bind(true)],["REMEMBERS   /   Give the ink its memory",resolve.bind(false)]])
 revision("The ink ","ERASES"," the sixth sailor.")
 mode="verb"

func resolve(reveal):
 for foe in enemies:
  foe.queue_free()
 enemies.clear()
 crew[5].visible=true
 crew[5].position=Vector3(0,0,-3)
 crew[0].position=Vector3(0,0,1)
 follow()
 var effect="A portrait draws itself on the sail. Tilly recognises the crooked grin before the nose is finished." if reveal else "The ink runs across the chart in a familiar hand. Pippa reads the heading aloud. “M. Vale. Middle watch.”"
 scene(5,"A name in the margin",effect+"\n\nBasil puts the spare plate on the rail. “Mara Vale, if you can hear me, I cut the crusts off.” A hand reaches out of the page.",[["Pull Mara aboard",aftermath]])
 mode="rescue"

func aftermath():
 clear("reunion")
 panel(38,436,1204,268,PAPER)
 words("MARA VALE    /    MIDDLE WATCH",70,444,1075,46,32,RED,true)
 var reply="Pippa hands you the pen. “You wrote us. Want to help us write back?”" if told else "You pass Mara the journal. “There’s something I should tell you about this book.”"
 words("“I was gone for eleven minutes. Who put my bunk behind a cupboard?”\n"+reply,70,492,1140,104,29,DARK)
 btn("Read the last line",70,606,460,final_page,true,86,28)

func final_page():
 scene(0,"Six for breakfast","Everyone signs the journal. The red pen tries to cross out Mara. Six hands hold the page still. For once, the pen runs dry.\n\nOn the back, a new address appears. Port Errata, Department of Unnecessary People.",[["Sail to Port Errata",enter_port],["Title screen",intro]])
 mode="finish"
 save.set_value("voyage","told",told)
 save.set_value("voyage","rope",edit)
 if save.has_section("game"):
  save.erase_section("game")
 save.set_value("game","sound",music.playing)
 if not test:
  save.save(LOG)

func pause_walk():
 scene(0,"Captain’s log","Progress saves when you return to the deck and before combat. Continue resumes at your last checkpoint.",[["Resume",walk],["Title screen",intro]])
 mode="pause"

func _unhandled_key_input(event):
 if not event.pressed or event.echo:
  return
 if mode=="walk":
  match event.keycode:
   KEY_E: talk()
   KEY_J: journal()
   KEY_ESCAPE: pause_walk()
 elif mode=="fight":
  match event.keycode:
   KEY_SPACE: strike()
   KEY_J,KEY_ESCAPE: breakthrough()
 elif mode=="pause":
  walk()

func _process(delta):
 if not screen.visible:
  clock+=delta
  water.set_shader_parameter("tide",clock)
 if mode not in ["walk","fight"]:
  return
 var dir=Vector3(Input.get_axis("ui_left","ui_right")+int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,Input.get_axis("ui_up","ui_down")+int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
 if stick!=Vector2.ZERO:
  dir=Vector3(stick.x,0,stick.y)
 var hero=crew[0]
 var pos=hero.position+dir*min(delta,.05)*5.8
 for center in obstacles+[crew[1].position,crew[2].position,crew[3].position,crew[4].position]:
  var diff=pos-center
  if diff.length()<1.12:
   pos=center+diff.normalized()*1.12
 pos=boundary(pos)
 hero.position=pos
 if dir.length()>0:
  hero.rotation.y=lerp_angle(hero.rotation.y,atan2(dir.x,dir.z),min(1,delta*17))
 for i in 4:
  hero.get_child(i).rotation.x=sin(clock*13)*dir.length()*.61*[-1,1,1,-1][i]
 for i in range(1,5):
  var v=hero.position-crew[i].position
  crew[i].rotation.y=atan2(v.x,v.z)
 follow()
 if mode=="walk":
  update_markers()
 else:
  battle(delta)

func verify():
 for truth in [true,false]:
  start_story()
  arrival()
  confide(truth)
  walk()
  for i in [4,2,1,3,4]:
   crew[0].position=crew[i].position+Vector3.RIGHT*1.5
   update_markers()
   talk()
   if i!=4 or visited.size()<3:
    walk()
  journal()
  rewrite()
  for word in ["supple","brittle"]:
   recover(word)
   for auto in [true,false]:
    fight(auto)
    if auto:
     for n in 4:
      battle(2.3)
    else:
     crew[0].position=enemies[0].position
     strike()
     breakthrough()
    for reveal in [true,false]:
     resolve(reveal)
     aftermath()
     final_page()
 print("Inkbound route and layout issues: ",issues)
 get_tree().quit(issues)


func boundary(pos):
 pos.x=clamp(pos.x,-5.2,5.2)
 pos.z=clamp(pos.z,-7.4,8.9)
 if pos.x< -3.55 and pos.z>.42 and pos.z<4.72:
  pos.x=-3.55
 return pos
