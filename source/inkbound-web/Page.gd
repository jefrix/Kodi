extends "res://Ship.gd"

const TITLES=["Kodi","Basil","Pippa","Tilly","Sable","Mara"]
const JOBS=["","Something to sit at","Somewhere to get lost","Something to fix","Something to swim in","The first line"]
const NOTES=["","Basil remembered a table with a soup ring.","Pippa remembered an island she’d never seen.","Tilly remembered a windmill with a squeak.","Sable remembered the sea."]
const POSTS=[Vector3(0,0,8),Vector3(-3.6,0,5),Vector3(4,0,5),Vector3(-3.6,0,-1),Vector3(4,0,-1),Vector3(0,0,-5)]
# The outline of a door, drawn on the page. The last line returns to the first dot.
const OUTLINE=[Vector3(-2.2,0,-1.2),Vector3(-2.2,0,-3.7),Vector3(-2.2,0,-6.3),Vector3(0,0,-7.7),Vector3(2.2,0,-6.3),Vector3(2.2,0,-3.7),Vector3(2.2,0,-1.2)]
const BLANK=Color("efe4c8")
var stage=0
var pen="aboard"
var ticket=""
var route=[]
var punched=0
var inked=false
var bump=0.0
var fresh=0
var pads=[]
var places=[]
var page
var sea
var sails=Node3D.new()
var strokes=Node3D.new()
var mill=Node3D.new()
var wet
var eraser
var door

func build():
 ocean()
 for i in 5:
  var place=Node3D.new()
  add_child(place)
  places.append(place)
 # The hills from the first voyage belong to Pippa’s island now.
 for child in get_children():
  if child is MeshInstance3D:
   if child.material_override==water:
    sea=child
   else:
    child.reparent(places[2])
    if absf(child.position.x-3.6)<6:
     child.position.z-=9
 page=box(Vector3(0,-1.7,-10),Vector3(170,.6,120),"a89d84")
 box(Vector3(0,-.6,0),Vector3(15,1.1,21),"8d8068")
 box(Vector3(0,-.02,0),Vector3(15,.06,21),"b5aa92")
 for i in 20:
  box(Vector3(0,.012,9.6-i),Vector3(15,.012,.07),"5b87a0")
 box(Vector3(-5.9,.02,0),Vector3(.07,.014,21),"b8443c")
 table(places[1])
 island(places[2])
 windmill(places[3])
 shallows(places[4])
 for dot in OUTLINE:
  var pad=shape(self,"rod",dot+Vector3.UP*.04,Vector3(1.1,.07,1.1),"f8b530")
  pads.append(pad)
  pad.hide()
 add_child(strokes)
 wet=box(Vector3.ZERO,Vector3.ONE,"2a3a66")
 wet.hide()
 for i in 6:
  person(i)
  crew[i].position=POSTS[i]
  rings[i].position=POSTS[i]+Vector3.UP*.05
  rings[i].material_override=paint("e08a00")
 for child in crew[5].get_children():
  if child.get_child_count()>8:
   child.get_child(-1).hide()
   child.get_child(-2).hide()
 eraser=Node3D.new()
 add_child(eraser)
 shape(eraser,"box",Vector3.ZERO,Vector3(1.5,1.5,2),"e07f93")
 shape(eraser,"box",Vector3.ZERO,Vector3(1.54,1.54,.9),"3c6c8c")
 eraser.hide()
 door=Node3D.new()
 add_child(door)
 door.position=Vector3(0,0,-8.7)
 for side in [-1,1]:
  shape(door,"box",Vector3(side*1.35,1.9,0),Vector3(.35,3.8,.5),"f0b03c")
 shape(door,"box",Vector3(0,3.9,0),Vector3(3.05,.36,.5),"f0b03c")
 shape(door,"box",Vector3(0,1.9,0),Vector3(2.4,3.7,.22),"b8342c")
 for x in [-.55,.55]:
  for y in [1.05,2.75]:
   shape(door,"box",Vector3(x,y,.13),Vector3(.8,1.3,.08),"8f2723")
 shape(door,"ball",Vector3(.95,1.85,.24),Vector3(.26,.26,.26),"ffd45a")
 door.hide()

func table(at):
 var p=Vector3(-7,0,1.2)
 shape(at,"box",p+Vector3.UP*1.02,Vector3(1.5,.16,6.6),"9c5a34")
 for z in [-2.9,2.9]:
  shape(at,"box",p+Vector3(0,.5,z),Vector3(1.1,1,.25),"6f3d28")
 # Seven places for six people.
 for n in 7:
  var z=n*.92-2.76
  shape(at,"rod",p+Vector3(.25,1.13,z),Vector3(.52,.06,.52),"f3ead2")
  shape(at,"ball",p+Vector3(.25,1.17,z),Vector3(.36,.16,.36),"d9772f")
  if n%2==0:
   shape(at,"rod",p+Vector3(-.35,1.35,z+.4),Vector3(.12,.5,.12),"f3ead2")
   shape(at,"ball",p+Vector3(-.35,1.68,z+.4),Vector3(.14,.24,.14),"ffc34a")
 for n in 4:
  shape(at,"box",p+Vector3(-1.1,.55,n*1.7-2.55),Vector3(.7,.14,.7),"b8342c")
  shape(at,"box",p+Vector3(-1.42,1.15,n*1.7-2.55),Vector3(.12,1.3,.7),"8f2723")

func island(at):
 for i in 12:
  var side=i%2*2-1
  var p=Vector3(side*(10.5+i*3%7),-1.3,4-i*2.1)
  shape(at,"ball",p+Vector3.UP*.1,Vector3(5,1.3,4),"5a9a58")
  shape(at,"rod",p+Vector3.UP*1.5,Vector3(.35,2.4,.35),"7a4a2e")
  for n in 3:
   shape(at,"cone",p+Vector3.UP*(2.4+n*.8),Vector3(2.3-n*.5,1.4,2.3-n*.5),["2f7a57","3a8c5f","4da06a"][n])

func windmill(at):
 at.add_child(mill)
 at=mill
 # Small enough that the sails stay in view from the page.
 mill.scale=Vector3.ONE*.6
 mill.position=Vector3(3.6,-.7,-14.5)
 var p=Vector3.ZERO
 shape(at,"ball",p+Vector3.DOWN*.5,Vector3(8,2,7),"6aa65c")
 for n in 5:
  shape(at,"rod",p+Vector3.UP*(.9+n*1.2),Vector3(3.4-n*.35,1.24,3.4-n*.35),"efe3c4" if n%2==0 else "c9503f")
 shape(at,"cone",p+Vector3.UP*7.3,Vector3(2.6,1.9,2.6),"24425c")
 shape(at,"box",p+Vector3(0,1.1,1.62),Vector3(1,1.8,.2),"24425c")
 at.add_child(sails)
 sails.position=p+Vector3(0,5.9,1.55)
 for n in 4:
  var arm=shape(sails,"box",Vector3(cos(n*PI/2),sin(n*PI/2),0)*1.8,Vector3(3.4,.14,.1),"6f3d28")
  arm.rotation.z=n*PI/2
  var cloth=shape(sails,"box",Vector3(cos(n*PI/2+.22),sin(n*PI/2+.22),.05)*2,Vector3(2.5,.8,.06),"fff2ce")
  cloth.rotation.z=n*PI/2
 shape(sails,"ball",Vector3(0,0,.1),Vector3(.5,.5,.4),"ffc34a")

func shallows(at):
 var whale=Vector3(11.5,-1.2,-14)
 shape(at,"ball",whale,Vector3(10,4.6,5),"2f6f9f")
 shape(at,"ball",whale+Vector3(-.4,-.7,.6),Vector3(9.2,3,4.7),"8fb4c2")
 shape(at,"ball",whale+Vector3(-3.1,.6,1.95),Vector3(.45,.55,.3),"151328")
 for n in 4:
  shape(at,"ball",whale+Vector3(-1+n%2*.5,2.9+n*.5,0),Vector3(.5+n*.22,.5,.5+n*.22),"dff4f7")
 shape(at,"ball",Vector3(10.5,-1.1,-3),Vector3(3.2,1.7,1.9),"4d93bd")
 shape(at,"ball",Vector3(9.4,-.8,-2.2),Vector3(.22,.28,.14),"151328")
 for n in 3:
  var p=Vector3([-12,13,15][n],-1.1,[2,3,-7][n])
  shape(at,"ball",p,Vector3(2,1.2,3.6),["c9503f","efb03c","2f8f8a"][n])
  shape(at,"rod",p+Vector3.UP*1.7,Vector3(.13,3.2,.13),"6f3d28")
  shape(at,"cone",p+Vector3(.4,1.9,0),Vector3(1.4,2.3,.14),"fff2ce")

func join_shapes():
 fuse_world(pads+[page,wet],places.slice(1)+[mill,sails,door,eraser])

func title_screen():
 get_tree().change_scene_to_file("res://Ship.tscn")

func _process(delta):
 super._process(delta)
 sails.rotation.z=clock*.7

func boundary(pos):
 pos.x=clamp(pos.x,-5.5,6.2)
 pos.z=clamp(pos.z,-8.2,9.63)
 var diff=pos-crew[5].position
 if diff.length()<1.12:
  pos=crew[5].position+diff.normalized()*1.12
 return pos

# Each memory inks its own part of the world onto the page.
func ink_world():
 var seen=0
 for i in range(1,5):
  places[i].visible=i in visited
  places[i].scale=Vector3.ONE
  if i in visited:
   seen+=1
 sea.visible=4 in visited
 page.visible=not sea.visible
 var env=camera.environment
 env.background_color=BLANK.lerp(Color("89dce6"),seen/4.0)
 env.fog_light_color=BLANK.lerp(Color("8bdedc"),seen/4.0)
 if fresh>0:
  places[fresh].scale=Vector3(1,.02,1)
  places[fresh].create_tween().tween_property(places[fresh],"scale",Vector3.ONE,.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
  fresh=0

func intro():
 if not test and get_tree().get_meta("continue_page",false):
  resume()
  return
 pen=save.get_value("voyage","pen","aboard")
 ink_world()
 scene(0,"The page keeps going","You put the pen to Chapter Six. The paper spreads. First the deck goes white, then the sea, then Basil’s soup.\n\n“I was going to eat that,” says Basil.",[["Step onto the page",arrival],["Chapter select",title_screen]])

func arrival():
 var word="“Nothing to correct,” writes the pen. It underlines this twice. It’s nervous." if pen=="aboard" else "A postcard flutters down from the library. “No mistakes so far. This worries me.” It’s signed by the pen."
 scene(14,"No mistakes so far",word+"\n\nIt’s white in every direction. The only marks are blue lines, a red margin and six sets of footprints.",[["Follow the footprints",first_line]],"The pen")

func first_line():
 scene(6,"The first line","“There’s something at the top.” Mara reads it out. A STORY ABOUT KODI. “That’s all there is. I think it’s waiting for you to do something.”\n\n“No pressure,” says Tilly.",[["Ask the crew what they remember",walk]])

func checkpoint():
 save.set_value("page","stage",stage)
 save.set_value("page","notes",visited.duplicate())
 save.set_value("page","ticket",ticket)
 save.set_value("page","pen",pen)
 save.set_value("page","pos",crew[0].position)
 if not test and save.save(LOG)!=OK:
  words("Save unavailable",25,130,400,40,24,GOLD)

func resume():
 stage=save.get_value("page","stage",0)
 visited=save.get_value("page","notes",[]).duplicate()
 ticket=save.get_value("page","ticket","")
 pen=save.get_value("page","pen","aboard")
 crew[0].position=save.get_value("page","pos",POSTS[0])
 ink_world()
 follow()
 if stage==2:
  challenge()
 elif stage==3:
  inside()
 else:
  walk()

func active(i):
 return (i<5 and i not in visited) or (i==5 and visited.size()==4)

func walk():
 ink_world()
 walk_hud("THE BLANK PAGE   /   "+str(visited.size())+" OF 4","Find Mara at the top of the page" if stage else "Ask Basil, Pippa, Tilly and Sable what they remember")
 for i in range(1,6):
  add_badge(i,TITLES[i],active(i))
 update_markers()
 checkpoint()

func update_markers():
 nearby=-1
 var best=2.85
 for i in range(1,6):
  var v=crew[i].position-crew[0].position
  crew[i].rotation.y=atan2(-v.x,-v.z)
  if v.length()<best:
   best=v.length()
   nearby=i
  var pt=badge_spot(i)
  badges[i-1].visible=pt.y>60 and pt.y<590 and abs(v.z)<10
  pin(badges[i-1],pt)
 ask(nearby,"" if nearby==-1 else JOBS[nearby])

func pause_walk():
 scene(0,"Between the lines","The journal saves each conversation and the start of the drawing.",[["Resume",walk],["Chapter select",title_screen]])
 mode="pause"

func journal():
 var note=""
 for i in visited:
  note+=NOTES[i]+"\n"
 scene(0,"Things remembered",note+("Show Mara the page." if stage else "Follow the gold rings across the page."),[["Close journal",walk]])

func talk():
 if nearby<1:
  return
 if nearby in visited:
  scene(nearby,"There it is",NOTES[nearby],[["Back to the page",walk]])
  return
 match nearby:
  1: scene(1,"Something to sit at","“Never start with a blank page. Start with a table.” Basil describes one. Long, scratched, soup ring at the far end.\n\nIt arrives under his elbows. He checks for the soup ring.",[["Count the places",seventh],["Sit down for a minute",record.bind(1)]])
  2: scene(2,"Somewhere to get lost","Pippa draws a coastline with her eyes shut. Hills come up behind it, then trees. She opens one eye.\n\n“I have no idea where that is,” she says. She has never sounded happier.",[["Help her name it",name_it],["Leave it off the chart",record.bind(2)]])
  3: scene(3,"Something to fix","“Can’t think in all this quiet.” Tilly describes a windmill with a squeak in it. It turns up. It squeaks. She listens with her head on one side.\n\n“Perfect. Nobody oil that.”",[["Ask what it grinds",pepper],["Leave the squeak in",record.bind(3)]])
  4: scene(4,"Something to swim in","Sable lies down on the paper and starts doing backstroke. By the third stroke there’s water under her. By the fifth there’s a whale.\n\n“She knew the way,” says Sable.",[["Do the squid for Mabel",encore],["Wave to the calf",record.bind(4)]])
  5:
   if stage==0:
    scene(6,"Better with company","“I’ve been a blank space. It’s not so bad. It fills up faster with company, though.” Mara nods at the others. “Go and ask them.”",[["Back to the page",walk]])
   else:
    scene(6,"One small word","It’s a good page now. It has weather. But the top line hasn’t changed. A STORY ABOUT KODI.\n\n“About,” says Mara. “As if you just stood there while it happened.”",[["Look at the small word",preposition]])

func seventh():
 scene(1,"The extra place","Seven bowls. Six of you.\n\n“That’s for whoever turns up,” says Basil. He has been counting that way since breakfast on the very first morning.",[["Sit down for a minute",record.bind(1)]])

func name_it():
 scene(2,"In ink","You’re still thinking when Pippa writes MISTAKE ISLAND across the bay. In ink. The hills stand up a little straighter.\n\n“It suits them,” she says.",[["Put it on the chart",record.bind(2)]])

func pepper():
 scene(3,"The daily grind","“Pepper,” says Tilly.\n\nFar off, from the direction of Yesterday, twelve voices cheer.",[["Leave the squeak in",record.bind(3)]])

func encore():
 scene(4,"By popular demand","Word has got around. There’s a real squid in the front row. It watches the whole performance with its arms folded. All ten of them.\n\nThen it asks for your autograph.",[["Sign all ten",record.bind(4)]])

func record(i):
 if i not in visited:
  visited.append(i)
  fresh=i
 if visited.size()==4:
  stage=1
 walk()

func preposition():
 scene(0,"","Breakthrough   /   Prepositions\nIt’s a tiny word, and it decides where you stand. You’ve been in this story, under it and halfway up a whale. Where do you belong?",[["BY   /   You hold the pen",choose.bind("by")],["WITH   /   Everybody gets a turn",choose.bind("with")]])
 revision("A story ","ABOUT"," Kodi.")

func choose(word):
 ticket=word
 challenge()

func challenge():
 stage=2
 checkpoint()
 scene(14,"A way in and out","You fell into this story through a screen. It never did have a door. You start sketching one, and a giant eraser rolls out of the margin.\n\nPress Ink on the gold dot, then walk from dot to dot. The eraser can lift your pen. Finished lines stay.",[["I’ll draw it myself",fight.bind(false)],["Have the crew help",fight.bind(true)]],"The pen")

func fight(auto):
 assist=auto
 route=[0,1,2,3,4,5,6,0] if ticket=="by" else [6,5,4,3,2,1,0,6]
 punched=0
 inked=false
 bump=0
 timer=0
 cooldown=0
 crew[3].position=Vector3(-5.3,0,1.2)
 crew[4].position=Vector3(6,0,1.2)
 crew[5].position=Vector3(5.9,0,-3.2)
 crew[0].position=Vector3(0,0,.6)
 follow()
 for line in strokes.get_children():
  strokes.remove_child(line)
  line.queue_free()
 door.hide()
 wet.hide()
 eraser.show()
 battle_hud()
 battle(0)

func battle_hud():
 var tip="Walk to the next gold dot. Watch out for the eraser." if inked else "Stand on the gold dot and press Ink."
 if assist:
  tip="Everybody grab a corner"
 if punched==7:
  tip="Stand back!"
 fight_hud("DOOR   /   %d of 7 lines" % punched,tip,"Done!" if punched==7 else ("Drawing" if inked else "Ink"),"Help")
 var goal=goal_dot()
 for i in 7:
  pads[i].show()
  pads[i].material_override=paint("ffbb20" if i==goal and punched<7 else ("159e89" if i in route.slice(0,punched+1) else "8d83a8"))

func goal_dot():
 return route[min(7,punched+(1 if inked else 0))]

func stretch(line,a,b,wide):
 var way=b-a
 line.position=(a+b)/2+Vector3.UP*.07
 line.scale=Vector3(wide,.05,max(.05,way.length()))
 line.rotation=Vector3(0,atan2(way.x,way.z),0)

func battle(delta):
 timer+=delta
 bump+=delta
 cooldown-=delta
 if punched==7:
  if timer>1.5:
   inside()
  return
 var hero=crew[0].position
 eraser.position=Vector3(5.1*sin(bump*.95),.78,-5.05)
 eraser.rotation.z=-eraser.position.x/.78
 if assist:
  if timer>.8:
   draw_line3()
  return
 if not inked:
  return
 if cooldown<=0 and hero.distance_to(Vector3(eraser.position.x,0,eraser.position.z))<1.3:
  inked=false
  wet.hide()
  cooldown=1
  battle_hud()
  hint.text="Rubbed out! Go back to the gold dot and press Ink."
  return
 stretch(wet,OUTLINE[route[punched]],hero,.2)
 wet.show()
 if hero.distance_to(OUTLINE[route[punched+1]])<.85:
  draw_line3()

func draw_line3():
 var line=shape(strokes,"box",Vector3.ZERO,Vector3.ONE,"2a3a66")
 stretch(line,OUTLINE[route[punched]],OUTLINE[route[punched+1]],.28)
 punched+=1
 timer=0
 if punched==7:
  inked=false
  wet.hide()
  eraser.hide()
  raise_door()
 battle_hud()

func raise_door():
 door.show()
 door.scale=Vector3(1,.02,1)
 door.create_tween().tween_property(door,"scale",Vector3.ONE,.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func strike():
 if punched==7 or assist:
  return
 if inked:
  hint.text="The pen’s down. Walk to the next gold dot."
 elif crew[0].position.distance_to(OUTLINE[route[punched]])<1.5:
  inked=true
  battle_hud()
 else:
  hint.text="Get closer to the gold dot first."

func breakthrough():
 if punched==7:
  return
 scene(3,"Need a hand?","Steer with your left thumb, or use the arrow keys. Stand on the gold dot and press Ink. Then walk to each new gold dot in turn. You can ask the crew to finish it.",[["Keep going",battle_hud],["Bring in the crew",cover]])

func cover():
 assist=true
 inked=false
 wet.hide()
 battle_hud()

func inside():
 stage=3
 for pad in pads:
  pad.hide()
 eraser.hide()
 wet.hide()
 door.show()
 door.scale=Vector3.ONE
 checkpoint()
 var how="You sign the corner. A STORY BY KODI." if ticket=="by" else "A STORY WITH KODI. Six signatures fit along the frame, and one flipper print."
 scene(6,"Eleven minutes",how+" The door swings open.\n\nThere’s your desk. The lamp’s on and the chair is still turning. By the clock, you’ve been gone eleven minutes.\n\n“Same as me,” says Mara.",[["Look back at the page",tidy]])

func tidy():
 scene(11,"Just a door","The eraser rolls up to the doorstep. Everybody holds their breath. It rubs out one word, the one above the frame. EXIT.\n\n“Much better,” says Basil. “Now it’s just a door.”",[["Go home for supper, then come back",ending.bind(true)],["Bring your chair through",ending.bind(false)]])

func ending(home):
 var how="You’re home in time for supper. You ask for seconds, in a tub, and you’re back before the soup’s cold. Basil wants the recipe." if home else "It takes all six of you to get the chair through. Basil puts it at the seventh place. It squeaks. Tilly nods."
 scene(1,"Whoever turns up",how+"\n\nThe door stays open. It lets in a bit of a draft, and nobody minds.",[["Write the last line",finish.bind(home)]])

func finish(home):
 if not test:
  if save.has_section("page"):
   save.erase_section("page")
  save.set_value("voyage","door","supper" if home else "chair")
  save.save(LOG)
 # The missing full stop at the end is deliberate.
 scene(14,"No full stop","You write the last line and leave off the full stop. The pen looks at the gap for a long time. It leaves it alone.\n\nThen somebody knocks on the door. From your side",[["Chapter select",title_screen],["Play again",switch_page.bind(false)]],"The pen")

func verify():
 for owner_of_pen in ["aboard","reader"]:
  save.set_value("voyage","pen",owner_of_pen)
  for path in ["by","with"]:
   for auto in [false,true]:
    stage=0
    visited=[]
    for i in 6:
     crew[i].position=POSTS[i]
    intro()
    arrival()
    first_line()
    walk()
    pause_walk()
    walk()
    for i in [5,2,1,3,4]:
     nearby=i
     talk()
     if i!=5:
      record(i)
      journal()
      walk()
      nearby=i
      talk()
      walk()
     for n in range(1,5):
      if places[n].visible!=(n in visited):
       issues+=1
    if stage!=1 or not sea.visible or page.visible:
     issues+=1
    seventh()
    name_it()
    pepper()
    encore()
    nearby=5
    talk()
    preposition()
    choose(path)
    fight(auto)
    breakthrough()
    battle_hud()
    if auto:
     for n in 7:
      battle(1)
    else:
     # The pen can’t start away from the dot.
     crew[0].position=Vector3(0,0,9)
     strike()
     if inked:
      issues+=1
     for n in 7:
      if not inked:
       crew[0].position=OUTLINE[route[punched]]
       strike()
      if not inked:
       issues+=1
      # The eraser lifts the pen but keeps finished lines.
      if n==3:
       cooldown=0
       crew[0].position=Vector3(eraser.position.x,0,eraser.position.z)
       battle(0)
       if inked or punched!=3 or strokes.get_child_count()!=3:
        issues+=1
       crew[0].position=OUTLINE[route[punched]]
       strike()
      cooldown=9
      crew[0].position=OUTLINE[route[punched+1]]
      battle(0)
    if punched!=7 or strokes.get_child_count()!=7:
     issues+=1
    battle(2)
    if stage!=3 or not door.visible or eraser.visible:
     issues+=1
    tidy()
    ending(auto)
    finish(auto)
 print("Blank Page checks: ",issues," issues")
 get_tree().quit(issues)
