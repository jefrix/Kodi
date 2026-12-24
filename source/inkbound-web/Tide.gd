extends "res://Ship.gd"

const TITLES=["Kodi","Basil","Pippa","Tilly","Sable","Mara"]
const JOBS=["","The returns trolley","The last page","The rolling ladder","Story time","The due date"]
const NOTES=["","Basil found fresh toast crumbs in Mabel’s book.","Pippa saw the last page still being written.","Tilly found the sea filed on the top shelves.","Sable met a calf who is halfway through."]
const POSTS=[Vector3(0,0,8),Vector3(-4,0,5),Vector3(4,0,5),Vector3(-4,0,-1),Vector3(4,0,-1),Vector3(0,0,-5)]
const VOLUMES=["d8463a","f2b134","2f8fb0"]
var stage=0
var beacon="reef"
var ticket=""
var nib
var pads=[]
var route=[]
var punched=0
var books=[]
var carrying=false
var bump=0.0
var sand
var sea
var tail

func build():
 ocean()
 camera.environment.background_color=Color("eebc8c")
 camera.environment.fog_light_color=Color("f0c090")
 camera.environment.ambient_light_color=Color("fff0dc")
 for child in get_children():
  if child is MeshInstance3D and child.material_override==water:
   sea=child
 sea.hide()
 sand=box(Vector3(0,-1.7,-10),Vector3(170,.6,120),"b08a5e")
 # What the sea left behind.
 for i in 26:
  var side=i%2*2-1
  var p=Vector3(side*(10+i*5%13),-1.3,9-i*1.25)
  if i%3==0:
   shape(self,"ball",p,Vector3(2.6,1.1,2),"8f6a4c")
  elif i%3==1:
   for n in 3:
    shape(self,"cone",p+Vector3(n*.5-.5,.6,n%2*.4),Vector3(.45,1.7+n*.4,.45),["e8705f","ef9a7a","d9567a"][n]).rotation.z=(1-n)*.3
  else:
   shape(self,"ball",p,Vector3(3.4,.12,2.3),"3f8f9c")
 for side in [-1,1]:
  var hull=Vector3(side*14,-.5,0)
  shape(self,"ball",hull,Vector3(3.2,2.3,7),"8c3f32" if side<0 else "2b6475").rotation.z=side*.35
  shape(self,"rod",hull+Vector3(side*.9,2.6,0),Vector3(.2,5,.2),"5b3428").rotation.z=-side*.35
 # The reading room.
 box(Vector3(0,-.6,0),Vector3(15,1,21),"3a2a35")
 for i in 15:
  for j in 21:
   box(Vector3(i-7,-.06,10-j),Vector3(.985,.12,.985),"24645f" if (i+j)%2 else "c4b08a")
 box(Vector3(0,.012,1.5),Vector3(3.1,.03,14),"a93a38")
 for side in [-1,1]:
  box(Vector3(side*1.4,.03,1.5),Vector3(.12,.03,14),"f2bf55")
  for z in [7,2.6,-1.8]:
   bookcase(Vector3(side*7.3,0,z),side)
  for z in [9.6,4.8,.4,-4.2]:
   var lamp=Vector3(side*6.9,0,z)
   shape(self,"rod",lamp+Vector3.UP*1.2,Vector3(.16,2.4,.16),"8a5a2c")
   shape(self,"ball",lamp+Vector3.UP*2.55,Vector3(.6,.6,.6),"ffe08a")
 # Three returns shelves, one for each runaway volume.
 for i in 3:
  var x=i*4-4
  box(Vector3(x,1.7,-9.7),Vector3(3.3,3.4,.9),"5e3428")
  box(Vector3(x,3.5,-9.6),Vector3(3.6,.25,1.2),"f2bf55")
  for h in 3:
   box(Vector3(x,.35+h*1.05,-9.2),Vector3(3,.1,.3),"8f5535")
   for n in 7:
    box(Vector3(x-1.2+n*.4,.8+h*1.05,-9.2),Vector3(.28,.6+(n*3+h)%3*.1,.24),VOLUMES[i] if (n+h)%3 else "f3e2bd")
  var pad=shape(self,"rod",Vector3(x,.05,-7),Vector3(2.7,.08,2.7),"f8b530")
  pads.append(pad)
  pad.hide()
 # Mabel and her calf, waiting in the last good puddle.
 var home=Vector3(-13,0,-13)
 shape(self,"ball",home+Vector3(0,-1.25,.5),Vector3(21,.3,10),"3f8f9c")
 shape(self,"ball",home+Vector3(0,.9,0),Vector3(13,5.6,6.2),"2f6f9f")
 shape(self,"ball",home+Vector3(.5,-.1,.8),Vector3(11.8,3.7,5.7),"8fb4c2")
 shape(self,"ball",home+Vector3(4.2,1.5,2.35),Vector3(.55,.7,.35),"151328")
 shape(self,"ball",home+Vector3(4.32,1.68,2.52),Vector3(.18,.2,.1),"ffffff")
 shape(self,"ball",Vector3(11,-1.25,-13),Vector3(9,.3,6),"3f8f9c")
 shape(self,"ball",Vector3(11,-.1,-13),Vector3(5.2,2.6,2.8),"4d93bd")
 shape(self,"ball",Vector3(9.4,.25,-11.85),Vector3(.32,.4,.2),"151328")
 shape(self,"ball",Vector3(13.6,.5,-13),Vector3(1.2,.4,2.4),"4d93bd").rotation.z=.6
 tail=Node3D.new()
 add_child(tail)
 tail.position=home+Vector3(-5.6,1.4,0)
 for side in [-1,1]:
  shape(tail,"ball",Vector3(-1.3,1.5,side*1.2),Vector3(1.5,.5,2.7),"2f6f9f").rotation.x=-side*.35
 shape(tail,"ball",Vector3(-.5,.6,0),Vector3(1.7,2.4,1),"2f6f9f").rotation.z=.5
 for i in 6:
  person(i)
  crew[i].position=POSTS[i]
  rings[i].position=POSTS[i]+Vector3.UP*.05
 for child in crew[5].get_children():
  if child.get_child_count()>8:
   child.get_child(-1).hide()
   child.get_child(-2).hide()
 nib=Node3D.new()
 add_child(nib)
 shape(nib,"cone",Vector3(0,.7,0),Vector3(.91,1.47,.91),"ffba41").rotation.z=PI
 shape(nib,"rod",Vector3(0,2.3,0),Vector3(.82,2.14,.82),"172239")
 shape(nib,"rod",Vector3(0,1.6,0),Vector3(.9,.23,.9),"b42c2e")
 nib.rotation.z=-.42
 nib.hide()
 for i in 3:
  var book=Node3D.new()
  add_child(book)
  for side in [-1,1]:
   var wing=Node3D.new()
   book.add_child(wing)
   shape(wing,"box",Vector3(side*.5,-.05,0),Vector3(1,.09,1.35),VOLUMES[i])
   shape(wing,"box",Vector3(side*.47,.05,0),Vector3(.88,.13,1.2),"fff6dc")
  book.hide()
  books.append(book)

func bookcase(p,side):
 box(p+Vector3.UP*1.1,Vector3(.8,2.2,3.4),"5e3428")
 box(p+Vector3.UP*2.25,Vector3(1,.14,3.6),"8f5535")
 for h in 2:
  for n in 8:
   box(p+Vector3(-side*.36,.62+h*.98,n*.4-1.4),Vector3(.24,.6+(n+h)%3*.08,.29),["d8463a","f2b134","2f8fb0","6f9a5b","f3e2bd"][(n*3+h)%5])

func join_shapes():
 fuse_world(pads+[sand],[tail])

func title_screen():
 get_tree().change_scene_to_file("res://Ship.tscn")

func _process(delta):
 super._process(delta)
 tail.rotation.z=sin(clock*1.3)*.16

func boundary(pos):
 pos.x=clamp(pos.x,-6.2,6.2)
 pos.z=clamp(pos.z,-8.2,9.63)
 var diff=pos-crew[5].position
 if diff.length()<1.12:
  pos=crew[5].position+diff.normalized()*1.12
 return pos

# The sea stays out until the last volume is home.
func tide_in(back):
 sea.visible=back
 sand.visible=not back

func intro():
 if not test and get_tree().get_meta("continue_tide",false):
  resume()
  return
 beacon=save.get_value("voyage","beacon","reef")
 tide_in(false)
 scene(1,"Very low tide","At breakfast the ship stops rocking. Basil looks over the rail. The sea has gone out. All of it.\n\nA crab walks past carrying a suitcase. “Don’t look at me,” says Basil. “I only salted the soup.”",[["Climb down to the seabed",arrival],["Chapter select",title_screen]])

func arrival():
 var light="The new lighthouse on the reef is keeping watch over a great deal of sand." if beacon=="reef" else "Eleven fishing boats lie on their sides with the lamps still lit. Nobody has left their post."
 scene(9,"Please wipe your feet",light+"\n\nPippa turns the chart over. There’s a building down here. LOW TIDE LENDING LIBRARY. Mabel is parked outside in the last good puddle, looking guilty.",[["Take her card to the desk",desk]],"The library")

func desk():
 scene(14,"The librarian","You know that pen. It chased you around Yesterday Station.\n\n“Weekends,” it writes. It stamps Mabel’s card. “The Complete History of the Sea. One copy. Nine years late. I have recalled it.”",[["Ask for a second opinion",walk]],"The librarian")

func checkpoint():
 save.set_value("tide","stage",stage)
 save.set_value("tide","notes",visited.duplicate())
 save.set_value("tide","ticket",ticket)
 save.set_value("tide","beacon",beacon)
 save.set_value("tide","pos",crew[0].position)
 if not test and save.save(LOG)!=OK:
  words("Save unavailable",25,130,400,40,24,GOLD)

func resume():
 stage=save.get_value("tide","stage",0)
 visited=save.get_value("tide","notes",[]).duplicate()
 ticket=save.get_value("tide","ticket","")
 beacon=save.get_value("tide","beacon","reef")
 crew[0].position=save.get_value("tide","pos",POSTS[0])
 tide_in(stage==3)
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
 walk_hud("THE OVERDUE SEA   /   "+str(visited.size())+" OF 4","Find Mara at the front desk" if stage else "Talk to Basil, Pippa, Tilly and Sable in the library")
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
 scene(9,"Quiet, please","The journal saves each conversation and the start of the book chase.",[["Resume",walk],["Chapter select",title_screen]],"The library")
 mode="pause"

func journal():
 var note=""
 for i in visited:
  note+=NOTES[i]+"\n"
 scene(0,"Library notes",note+("Take the evidence to Mara." if stage else "Follow the gold rings between the shelves."),[["Close journal",walk]])

func talk():
 if nearby<1:
  return
 if nearby in visited:
  scene(nearby,"Shh",NOTES[nearby],[["Back to the shelves",walk]])
  return
 match nearby:
  1: scene(1,"Nine years of pennies","“I offered it soup. It wants exact change.” Basil turns Mabel’s book upside down over the trolley. Crumbs. “Toast. This morning’s. Somebody is still reading this.”",[["Ask whose toast",toast],["Bag the crumbs",record.bind(1)]])
  2: scene(2,"No spoilers","Pippa has skipped to the end. The last page says the sea went out at breakfast. As she watches, a new line appears. PIPPA READS THE LAST PAGE.\n\n“Rude,” she says. “It isn’t finished.”",[["Close it before it says more",record.bind(2)]])
  3: scene(3,"Filed under C","Tilly rolls the ladder along and pulls out a blue book. A wave falls on her. She puts it back. “Found the sea. It’s been filed. Atlantic to Zuider Zee.”\n\nShe wrings out a sock. “Good shelving, though.”",[["Ask what’s under K",letter_k],["Leave the ladder there",record.bind(3)]])
  4: scene(4,"Chapter six","Sable is sitting in the puddle, reading aloud. The calf turns the pages with its nose. “Mabel can’t read. She borrowed it so somebody would do the voices.”",[["Do the voice of the squid",squid],["Mark their place",record.bind(4)]])
  5:
   if stage==0:
    scene(6,"Returned item","“I’ve been sent back to a shelf before. I didn’t care for it.” Mara keeps one hand on the card. “Get everybody’s side of this. Then we argue.”",[["Back to the shelves",walk]])
   else:
    scene(6,"Every word is true","The slip says THE SEA IS DUE BACK. Mara has tried crossing out each word. Each time, the fine goes up a penny.\n\n“It isn’t lying,” she says. “It just stops too soon.”",[["Look at the full stop",conjunction]])

func toast():
 scene(1,"A reliable witness","Basil looks at the calf. The calf looks at the ceiling. There’s jam on its flipper.\n\n“No further questions,” says Basil.",[["Bag the crumbs",record.bind(1)]])

func letter_k():
 scene(3,"Under K","A thin red book. KODI, SEE ALSO: TROUBLE. The rest of the pages are blank.\n\n“Lots of room in it,” says Tilly, and slides it back.",[["Leave the ladder there",record.bind(3)]])

func squid():
 scene(4,"All ten arms","You do the squid. The calf laughs so hard that the puddle loses an inch. Mabel asks for it again. Sable says yours is better than hers. She doesn’t sound happy about it.",[["Mark their place",record.bind(4)]])

func record(i):
 if i not in visited:
  visited.append(i)
 if visited.size()==4:
  stage=1
 walk()

func conjunction():
 scene(0,"","Breakthrough   /   Conjunctions\nEvery word is true, so leave them all in. Rub out the full stop. The sentence isn’t over until you say so. What comes next?",[["UNLESS   /   …it’s still being read",choose.bind("unless")],["UNTIL   /   …everyone’s had a turn",choose.bind("until")]])
 revision("The sea is due back",".","")

func choose(word):
 ticket=word
 challenge()

func challenge():
 stage=2
 checkpoint()
 var how="The pen rings the closing bell." if ticket=="unless" else "The pen says the queue starts tomorrow."
 scene(14,"Three loose volumes",how+" Three volumes of the sea bolt off the shelves.\n\nGrab a book, carry it to the gold circle and shelve it. The pen can knock it out of your hands. Shelved books stay put.",[["I’ll catch them myself",fight.bind(false)],["Have the crew help",fight.bind(true)]],"The librarian")

func fight(auto):
 assist=auto
 route=[0,1,2] if ticket=="unless" else [2,1,0]
 punched=0
 carrying=false
 crew[3].position=Vector3(-6,0,1)
 crew[4].position=Vector3(6,0,1)
 crew[5].position=Vector3(5.9,0,-3.2)
 crew[0].position=Vector3(0,0,-1)
 follow()
 timer=0
 cooldown=0
 bump=0
 nib.show()
 for book in books:
  book.show()
 battle_hud()
 battle(0)

func battle_hud():
 var tip="Crew shelving for you" if assist else ("Carry it to the gold circle. Dodge the pen." if carrying else "Get close to the "+["red","yellow","blue"][route[punched]]+" book and press Grab.")
 fight_hud("BOOK   "+str(punched+1)+" / 3     •     "+["RED, LEFT","YELLOW, CENTER","BLUE, RIGHT"][route[punched]],tip,"Shelve" if carrying else "Grab","Help")
 for i in 3:
  pads[i].show()
  pads[i].material_override=paint("ffbb20" if i==route[punched] else ("159e89" if i in route.slice(0,punched) else "635779"))

func flat(node):
 return Vector3(node.position.x,0,node.position.z)

func battle(delta):
 timer+=delta
 bump+=delta
 cooldown-=delta
 nib.position=Vector3(5*sin(bump*1.15),.18,-4.6)
 for i in 3:
  var book=books[i]
  var flap=sin(clock*9+i)*.5
  if i in route.slice(0,punched):
   book.position=pads[i].position+Vector3(0,3.75,-2.6)
   flap=.05
  elif i==route[punched] and carrying:
   book.position=crew[0].position+Vector3.UP*3
   flap=.12
  elif i==route[punched]:
   book.position=Vector3(3.6*sin(bump*.8+i*2),1.35+sin(clock*3)*.2,-.6+2*sin(bump*1.1+i))
  else:
   # Later books wait their turn, circling out of reach.
   book.position=Vector3(5.2*sin(bump*.6+i*2.2),4.3+sin(clock*2+i)*.2,-5.6+cos(bump*.6+i))
  book.get_child(0).rotation.z=-flap
  book.get_child(1).rotation.z=flap
 if assist:
  if timer>1.6:
   shelve()
  return
 if carrying and cooldown<=0 and crew[0].position.distance_to(flat(nib))<1:
  carrying=false
  cooldown=1.1
  crew[0].position.z=-2.6
  battle_hud()
  hint.text="Knocked loose! Grab it again. Shelved books stay put."

func strike():
 if carrying:
  if crew[0].position.distance_to(flat(pads[route[punched]]))<1.6:
   shelve()
  else:
   hint.text="Carry it onto the gold circle first."
 elif crew[0].position.distance_to(flat(books[route[punched]]))<1.9:
  carrying=true
  battle_hud()
 else:
  hint.text="Get closer to the "+["red","yellow","blue"][route[punched]]+" book first."

func shelve():
 punched+=1
 timer=0
 carrying=false
 if punched==3:
  nib.hide()
  for pad in pads:
   pad.hide()
  for book in books:
   book.hide()
  inside()
 else:
  battle_hud()

func breakthrough():
 scene(3,"Need a hand?","Steer with your left thumb, or use the arrow keys. Get near the book and press Grab. Carry it to the gold circle and press Shelve. You can ask the crew to finish the rest.",[["Keep going",battle_hud],["Bring in the crew",cover]])

func cover():
 assist=true
 battle_hud()

func inside():
 stage=3
 checkpoint()
 var how="UNLESS IT’S STILL BEING READ. The calf puts up a jammy flipper." if ticket=="unless" else "UNTIL EVERYONE’S HAD A TURN. Behind you a queue forms. The crab puts down its suitcase."
 scene(14,"No mistakes found",how+"\n\nThe pen goes over the sentence twice, looking for something to strike out. It can’t find anything. It seems a little lost.",[["Ask why it corrects everything",letter]],"The librarian")

func letter():
 scene(14,"The letter from Yesterday","The pen opens a drawer. Inside is your letter. “Please stop correcting my mistakes. I’m hiding people in them.”\n\n“Nobody ever wrote back before,” it writes, very small. “I thought I was helping.”",[["Pull up a chair",flood]],"The librarian")

func flood():
 tide_in(true)
 scene(3,"One volume at a time","Tilly opens the Atlantic. The water comes back politely, a chapter at a time. The ship lifts off the sand. Mabel gets her card stamped and cries a little, which helps.\n\nThat leaves the pen.",[["Ask it to come aboard as a proofreader",ending.bind(true)],["Give it a library card of its own",ending.bind(false)]])

func ending(aboard):
 var how="It finds four reefs that Pippa spelled perfectly and put in the wrong place. She’s furious. Then she’s thrilled. Then she makes it a tiny hammock." if aboard else "It has looked after every book here and never once read one. It starts the first page standing up. Around dusk Basil brings it a chair, and later some soup."
 scene(11,"Renewed",how+"\n\nMabel’s card has a new date on it. DUE: WHEN FINISHED.",[["Turn the card over",finish.bind(aboard)]])

func finish(aboard):
 if not test:
  if save.has_section("tide"):
   save.erase_section("tide")
  save.set_value("voyage","pen","aboard" if aboard else "reader")
  save.save(LOG)
 scene(6,"Also overdue","There’s a second card stuck to Mabel’s.\n\nBorrower: Kodi. Book: Chapter Six.\nCondition: blank.\n\nMara hands you a pen. It’s already warm.",[["Chapter select",title_screen],["Play again",switch_tide.bind(false)]])

func verify():
 for light in ["reef","boats"]:
  save.set_value("voyage","beacon",light)
  for path in ["unless","until"]:
   for auto in [false,true]:
    stage=0
    visited=[]
    for i in 6:
     crew[i].position=POSTS[i]
    intro()
    arrival()
    desk()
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
    if stage!=1:
     issues+=1
    toast()
    letter_k()
    squid()
    nearby=5
    talk()
    conjunction()
    choose(path)
    if sea.visible or not sand.visible:
     issues+=1
    fight(auto)
    breakthrough()
    battle_hud()
    for n in 3:
     if auto:
      battle(2)
     else:
      # Grabbing from across the room must fail.
      crew[0].position=Vector3(0,0,9)
      strike()
      if carrying:
       issues+=1
      crew[0].position=flat(books[route[punched]])
      strike()
      if not carrying:
       issues+=1
      # The pen knocks the book loose once, and progress is kept.
      if n==1:
       cooldown=0
       battle(0)
       crew[0].position=flat(nib)
       battle(0)
       if carrying or punched!=1:
        issues+=1
       battle(0)
       crew[0].position=flat(books[route[punched]])
       strike()
      crew[0].position=flat(pads[route[punched]])
      strike()
    if stage!=3 or nib.visible or books[0].visible:
     issues+=1
    letter()
    flood()
    if not sea.visible or sand.visible:
     issues+=1
    ending(auto)
    finish(auto)
 print("Overdue Sea checks: ",issues," issues")
 get_tree().quit(issues)
