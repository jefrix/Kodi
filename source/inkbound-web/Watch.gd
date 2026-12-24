extends "res://Ship.gd"

const TITLES=["Kodi","Basil","Pippa","Tilly","Sable","Mara"]
const JOBS=["","Soup level","Reef chart","Lamp gears","Underwater","The logbook"]
const NOTES=["","Basil can predict each roll.","Pippa charted a safe channel.","Tilly freed the lamp drive.","Sable heard a calf calling."]
const POSTS=[Vector3(0,0,8),Vector3(-4,0,5),Vector3(4,0,5),Vector3(-4,0,-1),Vector3(4,0,-1),Vector3(0,0,-5)]
var stage=0
var street="witnesses"
var ticket=""
var clock_hand
var nib
var pads=[]
var route=[]
var punched=0
var flash
var train=Node3D.new()

func build():
 ocean()
 camera.environment.background_color=Color("47355e")
 camera.environment.fog_light_color=Color("d48477")
 camera.environment.ambient_light_color=Color("ffdae5")
 add_child(train)
 camera.environment.background_color=Color("142546")
 camera.environment.fog_light_color=Color("525d90")
 shape(self,"ball",Vector3(0,-3,-2),Vector3(24,6,39),"225680")
 for side in [-1,1]:
  shape(self,"ball",Vector3(11*side,-1,2),Vector3(12,1.6,4),"37749b").rotation.y=-side*.47
  for i in 10:
   var a=Vector3(side*7,.72,9-i*2)
   shape(self,"rod",a,Vector3(.24,1.8,.24),"482f42")
   shape(self,"ball",a+Vector3.UP,Vector3(.39,.49,.39),"ffd457")
   if i>0:
    line3(a,a+Vector3.BACK*2,.09,"dda363")
 for i in 42:
  box(Vector3(0,-.09,10.25-i*.5),Vector3(14.5,.18,.48),["875349","925e50"][i%2])
 for i in 6:
  shape(self,"rod",Vector3(0,.62+i*1.2,-12),Vector3(4.7-i*.36,1.22,4.7-i*.36),"ffedbf" if i%2 else "ae3030")
 for y in [7.2,9.2]:
  shape(self,"rod",Vector3(0,y,-12),Vector3(4,.3,4),"173048")
 shape(self,"rod",Vector3(0,8.2,-12),Vector3(2.6,2,2.6),"ffce54")
 shape(self,"cone",Vector3(0,10,-12),Vector3(4,1.6,4),"ac342f")
 box(Vector3(0,1.3,-9.8),Vector3(1.6,2.6,.32),"162a44")
 clock_hand=Node3D.new()
 add_child(clock_hand)
 clock_hand.position=Vector3(0,8.2,-12)
 shape(clock_hand,"cone",Vector3(8,0,0),Vector3(2.4,16,2.4),"ffe2a0").rotation.z=PI/2
 for i in 28:
  var pos=Vector3((i%2*2-1)*(10+i%7*2),0,-24+i*1.4)
  shape(self,"cone",pos,Vector3(2,3+i%5,2),"394060")
 for i in 6:
  person(i)
  crew[i].position=POSTS[i]
  rings[i].position=POSTS[i]+Vector3.UP*.05
 for child in crew[5].get_children():
  if child.get_child_count()>8:
   child.get_child(-1).hide()
   child.get_child(-2).hide()
 for x in [-4,0,4]:
  var pad=shape(self,"rod",Vector3(x,.04,-7),Vector3(2.7,.08,2.7),"f8b530")
  pads.append(pad)
  pad.hide()
 nib=Node3D.new()
 add_child(nib)
 for i in 7:
  shape(nib,"ball",Vector3(0,.15,i*.57-1.7),Vector3(1.04,.65,.78),"84dbff" if i%2 else "dffaff")
 nib.hide()

func _process(delta):
 super._process(delta)
 clock_hand.rotation.y=clock*.52

func boundary(pos):
 pos.x=clamp(pos.x,-6.48,6.48)
 pos.z=clamp(pos.z,-9.55,9.63)
 var diff=pos-crew[5].position
 if diff.length()<1.12:
  pos=crew[5].position+diff.normalized()*1.12
 return pos

func join_shapes():
 fuse_world(pads)

func title_screen():
 get_tree().change_scene_to_file("res://Ship.tscn")

func intro():
 if not test and get_tree().get_meta("continue_watch",false):
  resume()
  return
 street=save.get_value("voyage","coach","ship")
 scene(17,"The Night Shift","The lighthouse keeper sticks a slipper out over the rail. A blue whale catches it on the tip of a flipper.\n\n“Thank you, Mabel. Now would you kindly tell me why we’re going backwards?”",[["Bring the ship alongside",arrival],["Chapter select",title_screen]])

func arrival():
 var help="The builders aboard Coach Seven lower a gangplank." if street=="ship" else "A signal flashes from the Second N on the pier. The builders send the lamp plans in Morse."
 scene(6,"One unpaid invoice",help+"\n\nMara reads the brass plate. “Mabel agreed to carry this light for one night. That was nine years ago.”",[["Check the fine print",contract]])

func contract():
 scene(0,"Until relieved","Every morning the log copies yesterday’s last line. MABEL KEEPS WATCH UNTIL RELIEVED.\n\n“Fine,” you say. “We’re her relief.”\n\nThe keeper hands you six pairs of slippers.",[["Put the crew to work",walk]])

func checkpoint():
 save.set_value("watch","stage",stage)
 save.set_value("watch","notes",visited.duplicate())
 save.set_value("watch","ticket",ticket)
 save.set_value("watch","street",street)
 save.set_value("watch","pos",crew[0].position)
 if not test and save.save(LOG)!=OK:
  words("Save unavailable",25,130,400,40,24,GOLD)

func resume():
 stage=save.get_value("watch","stage",0)
 visited=save.get_value("watch","notes",[]).duplicate()
 ticket=save.get_value("watch","ticket","")
 street=save.get_value("watch","street","witnesses")
 crew[0].position=save.get_value("watch","pos",POSTS[0])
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
 walk_hud("THE NIGHT SHIFT   /   "+str(visited.size())+" OF 4","Find Mara at the tower" if stage else "Talk to Basil, Pippa, Tilly and Sable on deck")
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
 scene(17,"On watch","The journal saves each conversation and the start of the rescue.",[["Resume",walk],["Chapter select",title_screen]])
 mode="pause"

func journal():
 var note=""
 for i in visited:
  note+=NOTES[i]+"\n"
 scene(0,"Watch notes",note+("Take the evidence to Mara." if stage else "Follow the gold rings up the deck."),[["Close journal",walk]])

func talk():
 if nearby<1:
  return
 if nearby in visited:
  scene(nearby,"On station",NOTES[nearby],[["Back to the watch",walk]])
  return
 match nearby:
  1: scene(1,"Soup at an angle","Basil has set out three saucers of broth. The first spills left, then the second, then the third. “Four seconds between the tail moving and the deck rolling. I can give you three seconds’ warning.”",[["What happened to the fourth saucer?",snack],["Take the warning",record.bind(1)]])
  2: scene(2,"An island with opinions","Pippa overlays nine years of maps. Every winter Mabel backs up to the same narrow cut in the reef. “She wants to go through. The light keeps turning her around.”",[["Mark the cut",record.bind(2)]])
  3: scene(3,"A spare part","Tilly pulls a teaspoon from the drive gear. The beam swings free. “Someone jammed it pointing out to sea.” The spoon has a bite mark the size of your hand.",[["Give it back to Basil",record.bind(3)]])
  4: scene(4,"Two voices","Sable taps the rail twice. Two knocks come back from beyond the reef. Then a little one, late. “A calf. She’s been trying to teach it that last beat. Listen.”",[["Knock twice and wait",listen_calf],["Signal Pippa",record.bind(4)]])
  5:
   if stage==0:
    scene(6,"Still on duty","“Find the other four first. If we sign for the watch, I want to know we can actually do it.”",[["Back to the deck",walk]])
   else:
    scene(6,"A blank line","Mara signs the log. The ink slides off and lands on her shoe. “It keeps looking for a single name.”\n\nYou try writing KODI. The tower leans toward you. Everyone grabs your belt.",[["Cross that out immediately",tense]])

func snack():
 scene(1,"Quality control","“I was hungry.” He tilts the empty saucer. “Also, I was right. Needs salt.”",[["Pass him the salt",record.bind(1)]])

func listen_calf():
 scene(4,"The third beat","You wait. A tiny knock. You answer it. A fountain of spray lifts Sable clean out of the sea. She lands sitting beside you, laughing. “Again!”",[["One more time",record.bind(4)]])

func record(i):
 if i not in visited:
  visited.append(i)
 if visited.size()==4:
  stage=1
 walk()

func tense():
 scene(0,"Breakthrough   /   Plural","You’ve changed a word before. This time you change who the sentence belongs to. The verb changes under your pen.\n\nWE KEEP WATCH. A second line opens. Who takes the first shift?",[["We take turns. Start with the port lamp.",choose.bind("are")],["We stand together. Start with the starboard lamp.",choose.bind("will")]])

func choose(word):
 ticket=word
 challenge()

func challenge():
 stage=2
 checkpoint()
 scene(17,"Light the channel","Three signal lamps sit at the tower’s feet. Move onto gold and press Light. Waves can push you back, but lit lamps stay lit. Help calls the crew.\n\nBasil shouts, “Soup’s moving!”",[["Light the lamps",fight.bind(false)],["Have the crew help",fight.bind(true)]])

func fight(auto):
 assist=auto
 route=[0,1,2] if ticket=="are" else [2,0,1]
 punched=0
 crew[5].position=Vector3(5.85,0,-5)
 crew[0].position=Vector3(0,0,-5)
 follow()
 timer=0
 cooldown=0
 nib.show()
 battle_hud()
 battle(0)

func battle_hud():
 fight_hud("LAMP   "+str(punched+1)+" / 3     •     "+["LEFT","CENTER","RIGHT"][route[punched]],"Crew lighting the channel" if assist else "Stand on gold and press Light. Dodge the wave.","Light","Help")
 flash=hint
 for i in 3:
  pads[i].show()
  pads[i].material_override=paint("ffbb20" if i==route[punched] else ("159e89" if i in route.slice(0,punched) else "635779"))

func battle(delta):
 timer+=delta
 cooldown-=delta
 nib.position=Vector3(5.6*sin(timer*1.1),.18,-7)
 if assist:
  if timer>1.6:
   light()
  return
 if cooldown<=0 and crew[0].position.distance_to(nib.position)<.74:
  crew[0].position.z=-5.35
  cooldown=1.1
  flash.text="Wave! Your lit lamps stay on."
 elif cooldown<=0 and crew[0].position.distance_to(pads[route[punched]].position)<1.45:
  flash.text="Press Light now!"

func strike():
 if crew[0].position.distance_to(pads[route[punched]].position)<1.45:
  light()
 else:
  flash.text="Get closer to the gold lamp first."

func light():
 punched+=1
 timer=0
 if punched==3:
  nib.hide()
  for pad in pads:
   pad.hide()
  inside()
 else:
  battle_hud()

func breakthrough():
 scene(3,"Need a hand?","Steer with your left thumb, or use the arrow keys. Get inside the gold circle, then press Light. You can ask the crew to finish the remaining lamps for you.",[["Keep going",battle_hud],["Bring in the crew",cover]])

func cover():
 assist=true
 battle_hud()

func inside():
 stage=3
 checkpoint()
 var how="Basil calls the roll. Tilly cranks the lens. Pippa takes the next turn without missing a beat." if ticket=="are" else "All six of you lean into the crank. For once the beam turns faster than the sea."
 scene(17,"Off duty",how+" Mabel slips through the cut. A calf comes alongside, wearing a tiny lighthouse made of seaweed.\n\nThe keeper removes his glasses. “Oh, she’s been playing work.”",[["Give them the night off",relief]])

func relief():
 scene(2,"A light still needed","Two fishing boats come round the point. Pippa steers them clear. “The reef’s still here. Who’s keeping watch tomorrow?”\n\nThe builders signal an offer. The crew has one too.",[["Build a permanent light on the reef",ending.bind(true)],["Start a rotating watch among the boats",ending.bind(false)]])

func ending(stay):
 var how="By morning the tower stands on stone. Tilly fits the door with a brass knocker low enough for a calf. It gets considerable use." if stay else "Each boat takes a lamp and a page of the log. At dawn, your replacement arrives with hot bread. Basil immediately volunteers for tomorrow."
 scene(11,"The first day off",how+"\n\nMabel swims out past the headland. An hour later she comes back, just because she can.",[["Return the slippers",finish.bind(stay)]])

func finish(stay):
 if not test:
  if save.has_section("watch"):
   save.erase_section("watch")
  save.set_value("voyage","beacon","reef" if stay else "boats")
  save.save(LOG)
 scene(6,"Lost and found","The keeper counts thirteen slippers. Inside the extra one is a library card.\n\nBorrower: Mabel.\nBook: The Complete History of the Sea.\nOverdue: one ocean.",[["Take the card to the library",enter_tide],["Chapter select",title_screen]])

func verify():
 for path in ["are","will"]:
  for auto in [false,true]:
   stage=0
   visited=[]
   crew[5].position=POSTS[5]
   intro()
   arrival()
   contract()
   walk()
   for i in [5,2,1,3,4]:
    nearby=i
    talk()
    if i!=5:
     record(i)
     journal()
     walk()
   if stage!=1:
    issues+=1
   nearby=5
   talk()
   snack()
   listen_calf()
   tense()
   choose(path)
   fight(auto)
   breakthrough()
   battle_hud()
   for n in 3:
    if auto:
     battle(2)
    else:
     crew[0].position=pads[route[punched]].position
     strike()
   if stage!=3 or nib.visible:
    issues+=1
   relief()
   ending(auto)
   finish(auto)
 print("Night Shift checks: ",issues," issues")
 get_tree().quit(issues)
