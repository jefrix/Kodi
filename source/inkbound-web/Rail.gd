extends "res://Ship.gd"

const TITLES=["Kodi","Basil","Pippa","Tilly","Sable","Mara"]
const JOBS=["","Dinner service","Tide table","Brake test","The coupler","Tickets"]
const POSTS=[Vector3(0,0,8),Vector3(-4,0,5),Vector3(4,0,5),Vector3(-4,0,-1),Vector3(4,0,-1),Vector3(0,0,-5)]
const NOTES=["","Basil counted twelve passengers by their orders.","Pippa found six minutes hiding between tides.","Tilly rigged a hand brake for Coach Seven.","Sable tied the loose coach to our ship."]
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
 box(Vector3(0,-.6,0),Vector3(15,1,21),"48283c")
 for i in 42:
  box(Vector3(0,-.08,10.25-i*.5),Vector3(15,.16,.48),["995452","af6653","aa6556"][i%3])
 for side in [-1,1]:
  box(Vector3(side*6.85,.01,0),Vector3(.17,.04,21),"ffd069")
  for z in [8,2,-4,-10]:
   var base=Vector3(side*7.2,0,z)
   shape(self,"rod",base+Vector3.UP*2,Vector3(.2,4,.2),"24324b")
   box(base+Vector3.UP*3.8,Vector3(.55,.9,.55),"ffca58")
   shape(self,"cone",base+Vector3.UP*4.45,Vector3(1,.54,1),"183548")
   box(base+Vector3.UP*.4,Vector3(.56,.8,.56),"24324b")
  for z in [-12,-14]:
   box(Vector3(side*13,0,z),Vector3(26,.18,.18),"47344c")
 for j in range(-3,4):
  var p=Vector3(j*8,0,-13)
  for side in [-1,1]:
   shape(train,"rod",p+Vector3(2.45*side,.49,1.33),Vector3(1.4,.5,1.4),"161d36").rotation.x=PI/2
   shape(train,"rod",p+Vector3(2.45*side,.49,1.62),Vector3(.69,.12,.69),"c08948").rotation.x=PI/2
  for part in [[2.4,3.3,"9e2233"],[4.14,.35,"173449"],[1.64,.13,"ffb641"],[3.58,.13,"ffb641"]]:
   shape(train,"box",p+Vector3.UP*part[0],Vector3(7.8,part[1],3.05),"153f54" if j%2 and part[0]==2.4 else part[2])
  for i in 5:
   shape(train,"box",p+Vector3((i-2)*1.45,2.58,1.56),Vector3(1.13,1.32,.1),"ffe296" if i!=2 else "42283c")
   shape(train,"box",p+Vector3((i-2)*1.45,2.88,1.65),Vector3(1.16,.08,.08),"66303c")
 var center=Vector3(0,5.6,-11)
 for pair in [[2.95,"28334a"],[2.7,"ffde92"]]:
  shape(self,"rod",center,Vector3(pair[0],.26,pair[0]),pair[1]).rotation.x=PI/2
  center.z+=.17
 for i in 12:
  var a=i*PI/6
  box(center+Vector3(sin(a),cos(a),0)*1.12,Vector3(.08,.22,.08),"633239").rotation.z=-a
 clock_hand=Node3D.new()
 add_child(clock_hand)
 clock_hand.position=center
 shape(clock_hand,"box",Vector3(0,.45,.06),Vector3(.1,1,.11),"a52923")
 box(center+Vector3(.32,0,.03),Vector3(.7,.12,.12),"212546")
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
 shape(nib,"cone",Vector3(0,.7,0),Vector3(.91,1.47,.91),"ffba41").rotation.z=PI
 shape(nib,"rod",Vector3(0,2.3,0),Vector3(.82,2.14,.82),"172239")
 shape(nib,"rod",Vector3(0,1.6,0),Vector3(.9,.23,.9),"b42c2e")
 nib.rotation.z=-.42
 nib.hide()

func _process(delta):
 super._process(delta)
 clock_hand.rotation.z=clock*.52

func boundary(pos):
 pos.x=clamp(pos.x,-6.48,6.48)
 pos.z=clamp(pos.z,-9.55,9.63)
 var diff=pos-crew[5].position
 if diff.length()<1.12:
  pos=crew[5].position+diff.normalized()*1.12
 return pos

func join_shapes():
 fuse_world(pads,[train])

func title_screen():
 get_tree().change_scene_to_file("res://Ship.tscn")

func intro():
 if not test and get_tree().get_meta("continue_rail",false):
  resume()
  return
 street=save.get_value("voyage","street","witnesses")
 scene(12,"The 6:04 to Yesterday","“Please stop correcting my mistakes. I’m hiding people in them.”\n\nThe letter is in your handwriting. You check the other side. Apparently you’ll also need twelve spoons.",[["Count the spoons",arrival],["Chapter select",title_screen]])

func arrival():
 var who="Postmistress Ione has stamped the letter PAID IN SOUP." if street=="witnesses" else "Nobody the cat has signed the letter in gravy."
 scene(1,"An extra dozen",who+"\n\nBasil puts the spoons in his apron. “I’d like it on record that I asked for a bigger kitchen before we started taking orders from the future.”",[["Follow the rails out to sea",nell]])

func nell():
 scene(13,"Six minutes late","“Nell. Conductor. If you see my passengers, tell them I’ve got their change.”\n\nBehind her, a train pulls in. Twelve voices ask for lunch. Every window is empty. The clock runs backward.",[["Split up on the platform",walk]])

func checkpoint():
 save.set_value("rail","stage",stage)
 save.set_value("rail","notes",visited.duplicate())
 save.set_value("rail","ticket",ticket)
 save.set_value("rail","street",street)
 save.set_value("rail","pos",crew[0].position)
 if not test and save.save(LOG)!=OK:
  words("Save unavailable",25,130,400,40,24,GOLD)

func resume():
 stage=save.get_value("rail","stage",0)
 visited=save.get_value("rail","notes",[]).duplicate()
 ticket=save.get_value("rail","ticket","")
 street=save.get_value("rail","street","witnesses")
 crew[0].position=save.get_value("rail","pos",POSTS[0])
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
 walk_hud("YESTERDAY STATION   /   "+str(visited.size())+" OF 4","Find Mara under the clock" if stage else "Talk to Basil, Pippa, Tilly and Sable along the pier")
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
 scene(12,"On the platform","The journal saves each conversation and the start of the rescue.",[["Resume",walk],["Chapter select",title_screen]])
 mode="pause"

func journal():
 var note=""
 for i in visited:
  note+=NOTES[i]+"\n"
 scene(0,"Station notes",note+("Take the evidence to Mara." if stage else "Follow the gold rings up the pier."),[["Close journal",walk]])

func talk():
 if nearby<1:
  return
 if nearby in visited:
  scene(nearby,"Ready when you are",NOTES[nearby],[["Back to the pier",walk]])
  return
 match nearby:
  1: scene(1,"Lunch rush","“Eleven chowders, one onion sandwich. I slid a bowl under the door and got this back.”\n\nAn empty bowl. Inside it, a tiny thank-you note folded into a boat.",[["Float it in the washbasin",float_note],["Unfold it carefully",read_note]])
  2: scene(2,"The tide is punctual","Pippa marks the wet line on a piling. “Station says 5:58 again. Sea says 6:04. If we go by the tide, we get six minutes to work while the clock starts over.”",[["Set your watch by the water",record.bind(2)]])
  3: scene(3,"The hand brake","Tilly hands you a crank. “Hold this.” She fits a brake around the axle, takes the crank back and turns it. Coach Seven stops. The rest of the train passes straight through it.\n\n“Good. Hated plan B.”",[["Ask about plan B",plan_b],["Chalk the wheel",record.bind(3)]])
  4: scene(4,"A very long knot","Sable surfaces between two sleepers, running a line through a gap in the rails. “Seven’s tied to our anchor now. If it leaves without us, we’re going water-skiing.”",[["Haul the line tight",record.bind(4)]])
  5:
   if stage==0:
    scene(6,"A little help first","“I’ve got the tickets. Can you check in with the other four? We need to know what’s still attached to the train.”",[["Back to the pier",walk]])
   else:
    scene(6,"Mind the spelling","Mara holds twelve tickets against the light. They all say COACH SEVENN. Through the extra N you see a woman eating an onion sandwich. She waves half of it at you.\n\n“Recognize the handwriting?”",[["Look closer",duplicate_letter]])

func float_note():
 scene(1,"A working model","The paper boat sails against the current and docks at the seventh spoon. Basil peers into the basin. “I’m going to need that one back.”",[["Mark Coach Seven",record.bind(1)]])

func read_note():
 scene(1,"Compliments to the cook","THAT WAS LOVELY. PLEASE SEND PEPPER. Beneath it, twelve signatures and a seating chart for Coach Seven.",[["Send pepper",record.bind(1)]])

func plan_b():
 scene(3,"Plan B","“Borrow the anchor.”\n\nSable sneezes under the pier.\n\n“See? Scheduling conflict.”",[["Chalk the wheel",record.bind(3)]])

func record(i):
 if i not in visited:
  visited.append(i)
 if visited.size()==4:
  stage=1
 walk()

func duplicate_letter():
 scene(14,"The proofreader","Your own handwriting, again. A black nib swoops down and strikes out the spare N. Twelve voices go quiet. The clock skips back. Lunch orders start up again.\n\nMara ducks. “We could use a bigger mistake.”",[["Try a new kind of edit",tense]])

func tense():
 scene(0,"Breakthrough   /   Tense","The register reads: COACH SEVEN WAS EMPTY.\n\nLeave the past alone. Write a second sentence. When should the doors open?",[["The doors ARE open.   /   Start at the left seal",choose.bind("are")],["The doors WILL open.   /   Start at the right seal",choose.bind("will")]])

func choose(word):
 ticket=word
 challenge()

func challenge():
 stage=2
 checkpoint()
 var how="Tilly braces the open doors with her wrench. Stamp left, middle, right." if ticket=="are" else "Pippa counts down to the next turn of the tide. Stamp right, middle, left."
 scene(16,"Three brass seals",how+"\n\nMove to the gold circle and press Stamp. The pen can bump you off a seal. You keep every stamp. Help pauses the game.",[["I’ll do the stamping",fight.bind(false)],["Let the crew cover me",fight.bind(true)]])

func fight(auto):
 assist=auto
 route=[0,1,2] if ticket=="are" else [2,1,0]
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
 fight_hud("STAMP   "+str(punched+1)+" / 3     •     "+["LEFT","CENTER","RIGHT"][route[punched]],"Crew stamping for you" if assist else "Stand on gold and press Stamp. Dodge the pen.","Stamp","Help")
 flash=hint
 for i in 3:
  pads[i].show()
  pads[i].material_override=paint("ffbb20" if i==route[punched] else ("159e89" if i in route.slice(0,punched) else "635779"))

func battle(delta):
 timer+=delta
 cooldown-=delta
 nib.position=Vector3(5.6*sin(timer*1.32),.18,-7)
 if assist:
  if timer>1.6:
   stamp()
  return
 if cooldown<=0 and crew[0].position.distance_to(nib.position)<.74:
  crew[0].position.z=-5.35
  cooldown=1.1
  flash.text="Ink on your boots! Try again. Stamps stay safe."
 elif cooldown<=0 and crew[0].position.distance_to(pads[route[punched]].position)<1.45:
  flash.text="Press Stamp now!"

func strike():
 if crew[0].position.distance_to(pads[route[punched]].position)<1.45:
  stamp()
 else:
  flash.text="Get closer to the gold seal first."

func stamp():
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
 scene(3,"Need a hand?","Steer with your left thumb, or use the arrow keys. Get inside the gold circle, then press Stamp. You can ask the crew to finish the remaining seals for you.",[["Keep going",battle_hud],["Bring in the crew",cover]])

func cover():
 assist=true
 battle_hud()

func inside():
 stage=3
 checkpoint()
 var first="Tilly pulls her wrench free." if ticket=="are" else "On Pippa’s count, every door slides open."
 scene(15,"The thirteenth seat",first+" The passengers pass twelve empty bowls out in a row. Then a thirteenth.\n\nYou climb aboard. In your seat there’s a damp coat, a pen and a bowl with all the onions picked out.",[["Try the coat on",coat]])

func coat():
 scene(13,"Lost property","“You asked me to keep that till yesterday,” Nell says. “You were getting ink everywhere.”\n\nIn the pocket is a ticket for each passenger. Their destination is a blank patch of sea. There used to be an island there.",[["Ask the passengers where they want to go",vote]])

func vote():
 scene(15,"A show of spoons","“We build lighthouses,” says the woman with the sandwich. “We can start again anywhere with a good view.”\n\nThey vote to stay together. The pen is already scratching out their destination. You have one spare letter.",[["Give them a temporary address",shelter]])

func shelter():
 scene(0,"One extra N","You write COACH SEVENN twelve times. At the second N, the seats unfold into bunks and the windows fill with stars. The proofreader skates right past.\n\nOh. That’s why you wrote the letter.",[["Write it now",letter]])

func letter():
 scene(6,"Postmarked tomorrow","“Please stop correcting my mistakes. I’m hiding people in them.”\n\nMara reads over your shoulder. “Put the spoons on there. I tried eating chowder with a ticket once.”\n\nNell slips it into the outbound bag.",[["Make the coach a permanent home",ending.bind(true)],["Offer them passage with the crew",ending.bind(false)]])

func ending(stay):
 var result="Tilly bolts the coach to the pier. By supper it has a striped awning, a front step and a small sign: THE SECOND N. Nell becomes its first paying guest." if stay else "Sable reels in the coach. Tilly fits it with pontoons. By supper the new neighbors have built us a reading lamp you can see from two islands away."
 scene(12,"Room for twelve",result+"\n\nBasil hands you the onion sandwich. “She said you’d be hungry.”",[["Take the night watch",finish.bind(stay)]])

func finish(stay):
 if not test:
  if save.has_section("rail"):
   save.erase_section("rail")
  save.set_value("voyage","coach","pier" if stay else "ship")
  save.save(LOG)
 scene(17,"A light off the bow","At midnight a beam sweeps across the deck. Pippa unfolds the chart. “There’s your missing island.”\n\nThe island rolls over in its sleep. A lighthouse keeper steps out in slippers and starts tightening the straps.",[["Take the night shift",enter_watch],["Chapter select",title_screen]])

func verify():
 for path in ["are","will"]:
  for auto in [false,true]:
   stage=0
   visited=[]
   crew[5].position=POSTS[5]
   intro()
   arrival()
   nell()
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
   duplicate_letter()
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
   coat()
   vote()
   shelter()
   letter()
   ending(auto)
   finish(auto)
 print("Yesterday Station checks: ",issues," issues")
 get_tree().quit(issues)
