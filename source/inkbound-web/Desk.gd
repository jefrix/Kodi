extends "res://Ship.gd"

const TITLES=["Kodi","Basil","Pippa","Tilly","Sable","Mara"]
const JOBS=["","A boulder of biscuit","A curious map","A slab of light","A strange tide","The note"]
const NOTES=["","Basil found a crumb. They snack while they read.","Pippa charted a thumbprint, bottom left.","Tilly found our whole sea inside the glass.","Sable heard somebody holding their breath."]
const POSTS=[Vector3(0,0,8),Vector3(-4,0,5),Vector3(4,0,5),Vector3(-4,0,-1),Vector3(4,0,-1),Vector3(0,0,-5)]
const LETTERS="COMEINTS?"
var stage=0
var way="supper"
var street="witnesses"
var ticket=""
var reply="COME IN"
var route=""
var punched=0
var swat=0.0
var aim=Vector3.ZERO
var struck=false
var keys=[]
var paw
var shade

func build():
 ocean()
 # Indoors now, so the sea and its hills go.
 for child in get_children():
  if child is MeshInstance3D:
   remove_child(child)
   child.free()
 var env=camera.environment
 env.background_color=Color("43385f")
 env.fog_light_color=Color("6b4a63")
 env.ambient_light_color=Color("ffdcc0")
 for i in 13:
  box(Vector3(i*6-36,-1.2,-6),Vector3(5.94,1.6,46),["7a4630","6f3f2c","84503a"][i%3])
 box(Vector3(0,3,-30),Vector3(90,14,1),"4a4070")
 # A green blotter with a brass edge.
 box(Vector3(0,-.2,0),Vector3(15.4,.42,21.4),"b98434")
 box(Vector3(0,-.18,0),Vector3(15,.42,21),"2c5f55")
 # The slab of light, with a keyboard big enough to run on.
 box(Vector3(0,.05,-4.6),Vector3(10,.12,9.4),"171d33")
 box(Vector3(0,.09,-4.6),Vector3(9.3,.1,8.7),"3f8f9c")
 for i in 9:
  var spot=key_spot(i)
  var tile=box(spot+Vector3.UP*.17,Vector3(2.5,.14,2.2),"b9ad92")
  keys.append(tile)
  var face=Label3D.new()
  face.text=LETTERS[i]
  face.font=large
  face.font_size=160
  face.pixel_size=.0085
  face.outline_size=0
  face.modulate=DARK
  face.position=spot+Vector3.UP*.26
  face.rotation.x=-PI/2
  add_child(face)
 props()
 # The door they came through, still full of sea.
 for side in [-1,1]:
  box(Vector3(side*1.35,1.6,-10),Vector3(.35,3.2,.5),"f0b03c")
 box(Vector3(0,3.3,-10),Vector3(3.05,.36,.5),"f0b03c")
 box(Vector3(0,1.6,-10.1),Vector3(2.4,3.2,.1),"4fb6cc")
 box(Vector3(0,.7,-10.03),Vector3(2.4,1.2,.08),"1f6f92")
 box(Vector3(-2.35,1.6,-9.3),Vector3(.2,3.1,1.9),"b8342c").rotation.y=-.5
 for i in 6:
  person(i)
  crew[i].position=POSTS[i]
  rings[i].position=POSTS[i]+Vector3.UP*.3
 for child in crew[5].get_children():
  if child.get_child_count()>8:
   child.get_child(-1).hide()
   child.get_child(-2).hide()
 shade=shape(self,"rod",Vector3(0,.27,0),Vector3(3,.02,3),"231c3a")
 shade.hide()
 paw=Node3D.new()
 add_child(paw)
 shape(paw,"rod",Vector3(0,6,0),Vector3(1.9,11,1.9),"54496f")
 shape(paw,"ball",Vector3(0,.5,.15),Vector3(3,1.9,3.1),"54496f")
 for n in 4:
  shape(paw,"ball",Vector3(n*.72-1.08,.2,1.25-absf(n-1.5)*.25),Vector3(.95,1.05,1.05),"efe3cf")
 paw.hide()

func key_spot(i):
 return Vector3(i%3*3-3,0,i/3*2.8-7.4)

func hoop(center,wide,deep,thick,color):
 var ring=MeshInstance3D.new()
 ring.mesh=TorusMesh.new()
 ring.mesh.inner_radius=1-thick
 ring.mesh.outer_radius=1
 ring.mesh.rings=28
 ring.mesh.ring_segments=6
 ring.position=center
 ring.scale=Vector3(wide,.35,deep)
 ring.material_override=paint(color)
 add_child(ring)
 return ring

func props():
 # Biscuit, by Basil.
 shape(self,"ball",Vector3(-7.4,.7,6.4),Vector3(2.6,1.9,2.3),"b0713a")
 shape(self,"box",Vector3(-6.7,.45,3.4),Vector3(1.2,.8,1),"bd8045").rotation.y=.6
 for n in 5:
  shape(self,"ball",Vector3(-7.9+n*.36,1.35+n%2*.18,6.9-n*.3),Vector3(.3,.24,.3),"5b3428")
 # The thumbprint, by Pippa.
 for n in 5:
  hoop(Vector3(5.4,.05,3.1-n*.08),.45+n*.4,.6+n*.5,.13/(.5+n*.4),"8fc4b4")
 # A mug.
 shape(self,"rod",Vector3(14,1.9,-7),Vector3(7,5,7),"c4473c")
 shape(self,"rod",Vector3(14,4.42,-7),Vector3(6.3,.06,6.3),"4a2a20")
 hoop(Vector3(9.9,1.9,-6.2),1.6,1.6,.3,"c4473c").rotation.x=PI/2
 # A stack of books.
 for n in 4:
  var stack=Vector3(-14+n%2*.7,.25+n*1.15,-9)
  shape(self,"box",stack,Vector3(9,1.1,6.4),["2f6f9f","c9503f","d9a441","3a8c5f"][n]).rotation.y=n*.13-.2
  shape(self,"box",stack+Vector3(.25,0,.12),Vector3(8.8,.8,6.5),"d8ccb0").rotation.y=n*.13-.2
 # Pencils.
 for n in 2:
  var a=Vector3(10.5+n*2.4,.1,9-n*2)
  var b=Vector3(12.5+n*2.2,.1,-1.5+n)
  line3(a,b,.8,["d9a441","3f8f9c"][n])
  var tip=line3(b,b+(b-a).normalized()*1.3,.8,"d8b98c")
  tip.mesh=tip.mesh.duplicate()
  tip.mesh.top_radius=0.0
 # The desk lamp.
 shape(self,"rod",Vector3(-11,-.1,2),Vector3(5,.6,5),"d9a441")
 line3(Vector3(-11,0,2),Vector3(-13.5,6,-1),.4,"d9a441")
 # Paper clips, for scale.
 for n in 3:
  hoop(Vector3(8.9+n*.5,-.3,-1.5-n*2.2),.5,1.3,.22,"aab4c4").rotation.y=n*.9

func join_shapes():
 fuse_world(keys+[shade],[paw])

func title_screen():
 get_tree().change_scene_to_file("res://Ship.tscn")

func boundary(pos):
 pos.x=clamp(pos.x,-6.2,6.2)
 pos.z=clamp(pos.z,-8.6,9.63)
 var diff=pos-crew[5].position
 if diff.length()<1.12:
  pos=crew[5].position+diff.normalized()*1.12
 return pos

func intro():
 if not test and get_tree().get_meta("continue_desk",false):
  resume()
  return
 way=save.get_value("voyage","door","supper")
 street=save.get_value("voyage","street","witnesses")
 scene(11,"Three knocks","Knock. Knock. A pause, as if somebody has lost their nerve. Knock.\n\nSix sailors look at the door. “That’s from your side,” says Tilly.\n\n“It can’t be,” you say. “I’m over here.”",[["Open the door",arrival],["Chapter select",title_screen]])

func arrival():
 var sign_of_home="Your supper bowl is still there. You could sail in it." if way=="supper" else "There’s a gap where your chair used to be. You could hold a regatta in it."
 scene(2,"A matter of scale","There’s nobody there. There’s also rather a lot of desk. The pencils are as long as masts. "+sign_of_home+"\n\n“Either they’re very big,” says Pippa, “or we’re very fictional.”",[["Step out onto the desk",clues]])

func clues():
 scene(6,"Not nobody","The lamp is on. Something enormous has just moved out of the light.\n\n“Somebody was here,” says Mara. “I can tell the difference.”",[["Look for clues",walk]])

func checkpoint():
 save.set_value("desk","stage",stage)
 save.set_value("desk","notes",visited.duplicate())
 save.set_value("desk","ticket",ticket)
 save.set_value("desk","way",way)
 save.set_value("desk","street",street)
 save.set_value("desk","pos",crew[0].position)
 if not test and save.save(LOG)!=OK:
  words("Save unavailable",25,130,400,40,24,GOLD)

func resume():
 stage=save.get_value("desk","stage",0)
 visited=save.get_value("desk","notes",[]).duplicate()
 ticket=save.get_value("desk","ticket","")
 way=save.get_value("desk","way","supper")
 street=save.get_value("desk","street","witnesses")
 crew[0].position=save.get_value("desk","pos",POSTS[0])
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
 walk_hud("SOMEBODY AT THE DOOR   /   "+str(visited.size())+" OF 4","Find Mara on the slab of light" if stage else "See what Basil, Pippa, Tilly and Sable have found")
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
 scene(11,"Behind you","The journal saves each conversation and the start of the typing.",[["Resume",walk],["Chapter select",title_screen]],"Somebody")
 mode="pause"

func journal():
 var note=""
 for i in visited:
  note+=NOTES[i]+"\n"
 scene(0,"What we know about them",note+("Take the evidence to Mara." if stage else "Follow the gold rings across the desk."),[["Close journal",walk]])

func talk():
 if nearby<1:
  return
 if nearby in visited:
  scene(nearby,"Evidence",NOTES[nearby],[["Back to the desk",walk]])
  return
 match nearby:
  1: scene(1,"Exhibit A","Basil is leaning on a crumb the size of a barrel. “Ginger. Homemade. They eat while they read.” He breaks a corner off and chews it thoughtfully.\n\n“I like them already.”",[["Save them a piece",corner],["Write down the recipe",record.bind(1)]])
  2: scene(2,"Contour lines","Pippa has been charting this hill for an hour. Rings inside rings, miles of them. She climbs up on a pencil to see the whole thing.\n\n“Oh,” she says. “It’s a thumb.”",[["Put your hand next to it",measure],["Mark it on the chart",record.bind(2)]])
  3: scene(3,"There’s a sea in here","Tilly has her ear to the glass. “Ship. Whale. Little us.” She waves. The little Tilly waves back, a moment late.\n\n“Bit of lag,” she says. “I can fix that.”",[["Look for a little you",smaller],["Leave it switched on",record.bind(3)]])
  4: scene(4,"In and out","“Shh. Listen.” A slow tide, in and out, from somewhere above the lamp. Now and then it stops.\n\n“That’s not the sea,” says Sable. “That’s somebody holding their breath at the good bits.”",[["Try a good bit",suspense],["Listen a little longer",record.bind(4)]])
  5:
   if stage==0:
    scene(6,"Give them a minute","“They knocked, and then they got shy. I’ve done that.” Mara sits down on the glass. “Let’s find out who they are before we start shouting.”",[["Back to the desk",walk]])
   else:
    scene(6,"Pinned to the door","Mara has found a note. SOMEBODY IS READING THIS.\n\n“It’s true,” she says. “But I used to be a Nobody. Somebody is only one better. You can’t pull up a chair for a Somebody.”",[["Look at the first word",pronoun]])

func corner():
 scene(1,"For whoever turns up","Basil wraps the biggest piece in his apron and puts it by the seventh bowl. The rest he eats, for science.\n\nThe science takes a while.",[["Write down the recipe",record.bind(1)]])

func measure():
 scene(2,"Bottom left","Your whole hand fits inside the smallest ring. Pippa checks her compass, then the glass, then you.\n\n“It’s been leaning on this spot the whole voyage,” she says. “This is where you’re steered from.”",[["Wave at the thumb",record.bind(2)]])

func smaller():
 scene(3,"All the way down","There’s a little Kodi in the glass. She’s standing on a desk, looking into a slab of light. There’s a littler one in that.\n\nThe fourth one down sticks her tongue out. You leave it there.",[["Leave it switched on",record.bind(3)]])

func suspense():
 scene(4,"A good bit","“And then,” you say, “the whale EXPLODED.”\n\nThe breathing stops dead.\n\n“She didn’t,” you add quickly. It starts again. From the other side of the door comes one very offended splash.",[["Apologise to Mabel",record.bind(4)]])

func record(i):
 if i not in visited:
  visited.append(i)
 if visited.size()==4:
  stage=1
 walk()

func pronoun():
 scene(0,"","Breakthrough   /   Pronouns\nSomebody is a word for a person you haven’t met. Take it out, put in a smaller one, and the rest of the sentence will have to keep up. Who’s reading?",[["YOU   /   Say it to their face",choose.bind("you")],["I   /   Own up",choose.bind("me")]])
 revision("","SOMEBODY"," is reading this.")

func choose(word):
 ticket=word
 challenge()

func challenge():
 stage=2
 checkpoint()
 var cat="It’s Nobody. He owns thirty houses and now, apparently, a desk." if street=="cat" else "“Whose cat is that?” says Basil. “Nobody’s,” says Mara."
 var plan="COME IN" if ticket=="you" else "IT IS ME"
 scene(3,"Write back","Tilly has found the keyboard. Run to each gold letter and press Type, to spell "+plan+".\n\nThen a paw comes down like weather. "+cat+" When you see its shadow, move.",[["I’ll type it myself",fight.bind(false)],["Have the crew help",fight.bind(true)]])

func fight(auto):
 assist=auto
 reply="COME IN" if ticket=="you" else "IT IS ME"
 route=reply.replace(" ","")
 punched=0
 swat=0
 struck=false
 timer=0
 cooldown=0
 crew[3].position=Vector3(-6,0,1.4)
 crew[4].position=Vector3(6,0,1.4)
 crew[5].position=Vector3(6,0,-8.4)
 crew[0].position=Vector3(0,0,1)
 follow()
 shade.hide()
 paw.hide()
 battle_hud()
 battle(0)

func goal_key():
 return LETTERS.find(route[min(punched,route.length()-1)])

func battle_hud():
 var done=punched==route.length()
 var tip="Sent!" if done else ("The crew is typing" if assist else "Stand on the gold "+route[punched]+" and press Type. Mind the paw.")
 fight_hud("SPELL   "+reply+"     •     %d of 6" % punched,tip,"Sent!" if done else "Type","Help")
 for i in 9:
  keys[i].material_override=paint("159e89" if done and LETTERS[i] in route else ("ffbb20" if i==goal_key() and not done else "b9ad92"))

func battle(delta):
 timer+=delta
 cooldown-=delta
 if punched==route.length():
  shade.hide()
  paw.position.y=min(16,paw.position.y+delta*14)
  if timer>1.3:
   inside()
  return
 if assist:
  if timer>.9:
   type_key()
  return
 # The paw picks a spot, throws a shadow on it, then lands.
 var before=swat
 swat+=delta
 if before<1.2 and swat>=1.2:
  aim=Vector3(crew[0].position.x,0,crew[0].position.z)
  struck=false
 if swat>=1.2 and swat<3.4:
  shade.show()
  paw.show()
  var grow=clamp((swat-1.2)/1.3,0,1)
  shade.position=aim+Vector3.UP*.27
  shade.scale=Vector3(.6+2.5*grow,.02,.6+2.5*grow)
  var drop=clamp((swat-2.5)/.16,0,1)
  var lift=clamp((swat-2.95)/.4,0,1)
  paw.position=aim+Vector3.UP*lerpf(lerpf(9,.2,drop),10,lift)
  if swat>=2.66 and not struck:
   struck=true
   var away=crew[0].position-aim
   if away.length()<1.75:
    crew[0].position=boundary(crew[0].position+Vector3(0,0,2.6))
    cooldown=1.4
    hint.text="Boop! Your letters are safe. Watch for the shadow."
 elif swat>=3.4:
  shade.hide()
  paw.hide()
  swat=0

func strike():
 if assist or punched==route.length():
  return
 var hero=crew[0].position
 var under=-1
 for i in 9:
  if absf(hero.x-key_spot(i).x)<1.45 and absf(hero.z-key_spot(i).z)<1.35:
   under=i
 if under==goal_key():
  type_key()
 elif under==-1:
  hint.text="Run onto the gold "+route[punched]+" first."
 else:
  hint.text="That’s "+LETTERS[under]+". You need the gold "+route[punched]+"."

func type_key():
 punched+=1
 timer=0
 battle_hud()

func breakthrough():
 if punched==route.length():
  return
 scene(3,"Need a hand?","Steer with your left thumb, or use the arrow keys. Stand on the gold letter and press Type. When a shadow grows under you, step out of it. You can ask the crew to finish typing.",[["Keep going",battle_hud],["Bring in the crew",cover]])

func cover():
 assist=true
 timer=0
 shade.hide()
 paw.hide()
 battle_hud()

func inside():
 stage=3
 shade.hide()
 paw.hide()
 checkpoint()
 var how="COME IN. The breathing stops. Then a voice says hello, very carefully, from everywhere at once. It sounds like it’s been practising." if ticket=="you" else "IT IS ME. The breathing stops. “I wondered when you’d notice,” says a voice. It’s your voice, only much bigger, and trying not to laugh."
 scene(11,"The reader",how+"\n\n“I only knocked,” it says, “because you left off the full stop.”",[["Show them the seventh place",seventh]],"The reader")

func seventh():
 scene(1,"The seventh place","Basil carries the bowl out himself. On this side it’s the size of a thimble. “It’s been yours since breakfast on the first day,” he says. “Sorry about the wait.”\n\nThe reader is too big for the chair. Nobody minds.",[["Let the reader hold the pen",ending.bind(true)],["Let the reader pick the next word",ending.bind(false)]])

func ending(hold):
 var how="The pen goes up on one enormous fingertip. It has never been so high. It draws a long, wobbly line right across the sky.\n\n“Horizon,” says Pippa. “Good one.”" if hold else "The reader thinks about it for a long time. Everybody waits. Then the next word arrives, and it’s SOUP.\n\nBasil has to go and stand by himself for a minute."
 scene(6,"The crew list",how+"\n\nMara adds a seventh line to the crew list. She leaves it empty and looks straight up at you.",[["Sign it",finish.bind(hold)]])

func finish(hold):
 if not test:
  if save.has_section("desk"):
   save.erase_section("desk")
  save.set_value("voyage","reader","pen" if hold else "word")
  save.save(LOG)
 scene(11,"Seven for breakfast","The crew goes home through the door, and leaves it open. On the glass there’s a ship, six sailors and one thumbprint. The story waits. It’s good at that.\n\nThen Pippa counts the names again. There’s an eighth line. It’s in squid.",[["Chapter select",title_screen],["Play again",switch_desk.bind(false)]])

func verify():
 for room in ["supper","chair"]:
  save.set_value("voyage","door",room)
  save.set_value("voyage","street","cat" if room=="chair" else "witnesses")
  for path in ["you","me"]:
   for auto in [false,true]:
    stage=0
    visited=[]
    for i in 6:
     crew[i].position=POSTS[i]
    intro()
    arrival()
    clues()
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
    corner()
    measure()
    smaller()
    suspense()
    nearby=5
    talk()
    pronoun()
    choose(path)
    fight(auto)
    breakthrough()
    battle_hud()
    if auto:
     for n in 6:
      battle(1)
    else:
     # Typing off the keyboard, or on the wrong key, does nothing.
     crew[0].position=Vector3(0,0,8)
     strike()
     crew[0].position=key_spot(8)
     strike()
     if punched!=0:
      issues+=1
     for n in 6:
      crew[0].position=key_spot(goal_key())
      strike()
      if punched!=n+1:
       issues+=1
      if n==2:
       # Standing still under the shadow gets a boop, and loses nothing.
       swat=1.1
       var from=crew[0].position
       battle(.2)
       battle(1.4)
       if crew[0].position==from or punched!=3:
        issues+=1
       # Stepping out of it is safe.
       swat=1.1
       battle(.2)
       crew[0].position=Vector3(-6,0,8) if aim.x>0 else Vector3(6,0,8)
       from=crew[0].position
       battle(1.4)
       if crew[0].position!=from:
        issues+=1
    battle(2)
    if stage!=3 or paw.visible or shade.visible:
     issues+=1
    seventh()
    ending(auto)
    finish(auto)
 print("Somebody at the Door checks: ",issues," issues")
 get_tree().quit(issues)
