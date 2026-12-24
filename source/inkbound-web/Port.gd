extends "res://Ship.gd"

const STATIONS=[Vector3(0,0,9),Vector3(-5,0,7),Vector3(5,0,6),Vector3(-4,0,1),Vector3(4,0,1),Vector3(0,0,-9)]
const TITLES=["Kodi","Basil","Pippa","Tilly","Sable","Mara"]
const JOBS=["","The bread queue","The runaway map","A sleeping bridge","The submerged stamp","The archive"]
var bridge=Node3D.new()
var bridge_word=""
var step=0
var mark=""
var flight=[]
var saved_mail=0
var wave=0.0
var bird

func build():
 ocean()
 add_child(bridge)
 for land in [Vector3(0,-.7,5.5),Vector3(0,-.7,-9)]:
  box(land,Vector3(16,1.3,land.z+7 if land.z>0 else 9),"714445")
  for i in 16:
   for j in (12 if land.z>0 else 9):
    box(Vector3(i-7.5,-.05,(0 if land.z>0 else -13)+j),Vector3(.989,.1,.989),["dbb988","e8ce9f","d7ae81"][(i*7+j*5)%3])
 for i in 12:
  shape(bridge,"box",Vector3(0,-.07,-.45-i*.35),Vector3(4,.15,.34),"a75532")
 for side in [-1,1]:
  for j in 5:
   shape(bridge,"rod",Vector3(side*1.97,.4,-.5-j),Vector3(.16,.95,.16),"753026")
  shape(bridge,"box",Vector3(side*1.97,.82,-2.5),Vector3(.15,.13,4.25),"e9ab52")
  for j in 5:
   var p=Vector3(side*10,0,9-j*5)
   house(p,3.5+j%3,["d66542","f0bb56","67a68d","e69667","d65a4c"][j])
  for j in 2:
   var p=Vector3(side*6,0,8.9-j*7)
   box(p+Vector3(0,.45,-.7),Vector3(2.5,.9,1.3),"83412e")
   for k in 8:
    var stripe="fff3c2" if k%2 else ("c23228" if side<0 else "16757d")
    box(p+Vector3(k*.36-1.26,2.7,-.65),Vector3(.36,.14,2.2),stripe).rotation.x=.21
    box(p+Vector3(k*.36-1.26,2.33,.38),Vector3(.36,.46,.12),stripe)
    shape(self,"ball",p+Vector3(k*.28-1,1,-.46),Vector3(.29,.32,.29),"f89b29" if j==0 else "90be53")
   for edge in [-1,1]:
    line3(p+Vector3(1.26*edge,0,-1.38),p+Vector3(1.26*edge,2.86,-1.38),.14,"713a26")
   obstacles.append(p+Vector3(0,0,-.7))
  for i in 5:
   var p=Vector3(side*(2.5+i*1.2),.28,-.47)
   box(p,Vector3(.98,.62,.36),"b47b53")
 for i in 5:
  house(Vector3(-12+i*6,0,-15),5+(i%2)*2,"e3ae6b" if i!=2 else "ae4634")
 for side in [-1,1]:
  line3(Vector3(0,6,-12),Vector3(side*9,5,-11),.05,"482f30")
  for i in 8:
   shape(self,"cone",Vector3(side*(i+1),5.54-i*.11,-11.5),Vector3(.65,.85,.13),"ffc853" if i%2 else "0c8389").rotation.z=PI
 for i in 6:
  person(i)
  crew[i].position=STATIONS[i]
  rings[i].position=STATIONS[i]+Vector3.UP*.05
 for child in crew[5].get_children():
  if child.get_child_count()>8:
   child.get_child(-1).hide()
   child.get_child(-2).hide()
 bird=Node3D.new()
 add_child(bird)
 shape(bird,"ball",Vector3.ZERO,Vector3(1.3,1.15,2),"be2824")
 shape(bird,"rod",Vector3(0,.73,.5),Vector3(.37,1.62,.37),"c42b26").rotation.x=.22
 shape(bird,"ball",Vector3(0,1.54,.7),Vector3(.82,.73,.85),"e73324")
 shape(bird,"cone",Vector3(0,1.54,1.52),Vector3(.41,1.36,.44),"311c30").rotation.x=PI/2
 for side in [-1,1]:
  shape(bird,"ball",Vector3(side*.26,1.65,1),Vector3(.13,.13,.14),"f9dc53")
  var wing=Node3D.new()
  bird.add_child(wing)
  for i in 7:
   shape(wing,"box",Vector3(side*(.48+i*.43),0,-i*.21),Vector3(.46,.13,2.6-i*.21),"a82329" if i%2 else "e4422e").rotation.y=-side*.23
 bird.hide()

func house(p,h,c):
 box(p,Vector3(4.8,3,4.65),"78402e")
 box(p+Vector3.UP*h*.5,Vector3(4.7,h,4.6),c)
 for side in [-1,1]:
  box(p+Vector3(side*1.26,h+.44,0),Vector3(2.92,.28,5.1),"a3432d").rotation.z=-side*.45
  for n in [-1,1]:
   box(p+Vector3(side*2.36,2.3,n*1.2),Vector3(.16,1.55,.96),"17616a")
   box(p+Vector3(n*1.32,2.5,2.32),Vector3(.93,1.51,.16),"153c52")
   box(p+Vector3(n*1.32,1.73,2.38),Vector3(1.16,.16,.32),"ffedbc")
 box(p+Vector3(0,1.24,2.36),Vector3(1.36,2.55,.17),"462840")
 box(p+Vector3(0,h-.18,0),Vector3(4.96,.22,4.93),"ffe7bb")

func intro():
 if not test and get_tree().get_meta("continue_port",false):
  resume()
  return
 told=save.get_value("voyage","told",false)
 edit=save.get_value("voyage","rope","supple")
 bridge.hide()
 scene(8,"The Dead Letter Office","At Port Errata a sign reads: ALL VISITORS MUST DECLARE THEIR BAGGAGE. Six suitcases start confessing.\n\nMara’s bag admits it once ate a sock.",[["Go through customs",customs],["Back to chapters",title_screen]])

func join_shapes():
 fuse_world([],[bridge])

func title_screen():
 get_tree().change_scene_to_file("res://Ship.tscn")

func customs():
 scene(7,"One small omission","“Welcome to the Department of Unnecessary People. I’m Ione. We used to be the Department of Unnecessary Paperwork. Someone shortened the name.”\n\nShe weighs Mara’s shadow. “Oh. You’re listed as mail.”",[["Ask Mara what she wants",mara]])

func mara():
 scene(6,"Return to sender","“There were voices in the margin with me. A whole street full. If the post can get me out, it can get them out too.”\n\nBasil takes the market. Pippa follows a street sign that’s trying to sneak away.",[["Find Basil and Pippa",walk]])

func checkpoint():
 save.set_value("port","step",step)
 save.set_value("port","clues",visited.duplicate())
 save.set_value("port","word",bridge_word)
 save.set_value("port","pos",crew[0].position)
 save.set_value("port","mark",mark)
 save.set_value("port","told",told)
 save.set_value("port","rope",edit)
 if not test and save.save(LOG)!=OK:
  words("Save unavailable",25,130,400,40,24,GOLD)

func resume():
 step=save.get_value("port","step",0)
 visited=save.get_value("port","clues",[]).duplicate()
 bridge_word=save.get_value("port","word","")
 mark=save.get_value("port","mark","")
 told=save.get_value("port","told",false)
 edit=save.get_value("port","rope","supple")
 crew[0].position=save.get_value("port","pos",STATIONS[0])
 bridge.visible=step>=2
 follow()
 if step==3:
  attack()
 elif step==4:
  ledger()
 else:
  walk()

func boundary(pos):
 pos.x=clamp(pos.x,-7.35,7.35)
 pos.z=clamp(pos.z,-11.6,10.7)
 if step<2:
  pos.z=max(.25,pos.z)
 elif pos.z<.18 and pos.z> -5.18:
  if abs(pos.x)>1.72 and abs(crew[0].position.x)>1.72:
   pos.z=.18 if crew[0].position.z> -2 else -5.18
  else:
   pos.x=clamp(pos.x,-1.72,1.72)
 if pos.distance_to(crew[5].position)<1.12:
  pos=crew[5].position+(pos-crew[5].position).normalized()*1.12
 return pos

func active(i):
 return (step==0 and i in [1,2] and i not in visited) or (step==1 and i in [3,4] and i not in visited) or (step==2 and i==5)

func walk():
 walk_hud("PORT ERRATA",["Find Basil and Pippa in the market","Meet Tilly and Sable at the canal","Cross the bridge and speak to Mara"][step])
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
  badges[i-1].visible=active(i) or (pt.y<570 and pt.y>100 and abs(v.z)<8)
  pin(badges[i-1],pt)
 ask(nearby,"" if nearby==-1 else JOBS[nearby])

func pause_walk():
 scene(8,"Port Errata","Your progress saves at each new lead and before the heron encounter.",[["Resume",walk],["Chapter select",title_screen]])
 mode="pause"

func journal():
 var entries=["","Basil found the address: Crumb Street.","Pippa traced it behind the archive wall.","Tilly can unroll the bridge.","Sable has the missing seal."]
 var notes="Gold rings mark the next people to talk to."
 for i in visited:
  notes+="\n"+entries[i]
 scene(0,"Margin notes",notes,[["Close journal",walk]])

func talk():
 if nearby<1:
  return
 if not active(nearby):
  scene(6 if nearby==5 else nearby,JOBS[nearby],["","“I’m saving the heels for Mara. She says she hates them. She’s a terrible liar.”","“The map has been trying to fold itself into a hat for ten minutes.”","“I’ll mind the bridge. Look for the gold rings.”","“I’m counting doors underwater. I’m up to thirty.”","“Try the archive. I’ll catch up.”"][nearby],[["Keep exploring",walk]])
  return
 match nearby:
  1:
   scene(1,"A hungry street","“The baker’s been sending out thirty loaves each morning. No customers. Just a receipt full of teeth marks. The address is smudged.”\n\nHe dusts the slip with flour.",[["Brush the flour off",bread]])
  2:
   scene(2,"Catch that map","Pippa has pinned the map by its compass rose. “It’s lost a street. Watch the distance between the bakery and the archive when I turn it over.”",[["Turn the map over",map_edit]])
  3:
   var tool="our supple rope" if edit=="supple" else "a new pin made from the snapped line"
   scene(3,"A bridge on a spool","“There’s a winding drum under the quay. I can fix it with "+tool+". The sign says the bridge is CLOSED. I need it to take its job a little less literally.”",[["Read the brass plate",bridge_edit]])
  4:
   scene(4,"Thirty doorbells","“I rang the bells under the canal. Thirty families answered. They’re trapped in the hollow spaces of a rubber stamp.”\n\nSable opens her diving glove. A tiny voice asks if the bread’s arrived.",[["Take the stamp",collect.bind(4)]])
  5:
   scene(6,"Special delivery","Mara stamps the archive door. Thirty letters pour out, each folded around a front door key. The sorting machine unfolds into a red heron. It starts swallowing the mail.",[["Protect the letters",attack]])

func bread():
 scene(1,"","“I need the address in one piece. You get to choose what the flour does.”",[["REVEALS   /   Lift the print",collect.bind(1)],["FEEDS   /   Offer a snack",crumbs]])
 revision("Flour ","HIDES"," the address.")

func crumbs():
 scene(1,"A second helping","The receipt burps and grows a new line of print. CRUMB STREET. Basil looks delighted. “We have just invented a sandwich that tells you where it lives.”",[["Pocket the receipt",collect.bind(1)]])

func map_edit():
 scene(2,"The long way round","Pippa steps over the map. Her left boot comes down three streets away. “Good. The whole street’s behind the archive wall. Bad. My foot’s in a soup pot.”",[["Pull Pippa back",collect.bind(2)]])

func collect(i):
 if i not in visited:
  visited.append(i)
 if visited.size()==2:
  step=1
  scene(7,"An overdue notice","“Crumb Street was classified as a typo last winter. The archive is across the canal. You’ll need a municipal seal and a functioning bridge.”\n\nIone slips you a screwdriver.",[["Head to the canal",walk]])
 elif visited.size()==4:
  step=2
  bridge.show()
  scene(3,"Open for business","The bridge "+("yawns, stretches and settles" if bridge_word=="sleepy" else "unrolls like a carpet")+" across the canal. Sable presses a stamp into Mara’s palm. Thirty doorbells ring together.",[["Cross the bridge",walk]])
 else:
  walk()

func bridge_edit():
 scene(3,"","Tilly holds the drum steady. “An adjective, Kodi. Something that’ll get this thing to stretch.”",[["FLEXIBLE   /   Bend the planks",bridge_pick.bind("flexible")],["SLEEPY   /   Risk a nap",bridge_pick.bind("sleepy")]])
 revision("The bridge is ","CLOSED",".")

func bridge_pick(word):
 bridge_word=word
 collect(3)
func attack():
 step=3
 checkpoint()
 scene(10,"The red heron","Catch three bundles of mail. Move under a gold seal and press Catch, or let the crew catch them. Missed bundles circle back. Rewrite opens the journal at any time.",[["Crew assist",fight.bind(true)],["Manual catches",fight.bind(false)]])

func fight(auto):
 assist=auto
 crew[0].position=Vector3(0,0,-6.6)
 crew[5].position=Vector3(5.4,0,-10)
 saved_mail=0
 wave=0
 bird.show()
 bird.position=Vector3(0,2,-10)
 follow()
 launch_mail()
 battle_hud()

func launch_mail():
 var bundle=Node3D.new()
 add_child(bundle)
 bundle.position=Vector3([-3.5,2.7,0.0][saved_mail],.75,-11.4)
 shape(bundle,"box",Vector3.ZERO,Vector3(1.38,.92,.14),"fff6c4")
 shape(bundle,"ball",Vector3(0,0,.08),Vector3(.33,.34,.12),"c52b21")
 for side in [-1,1]:
  shape(bundle,"box",Vector3(side*.32,.19,.09),Vector3(.79,.055,.06),"71452c").rotation.z=side*.55
 var goal=MeshInstance3D.new()
 goal.mesh=TorusMesh.new()
 goal.mesh.inner_radius=1.31
 goal.mesh.outer_radius=1.43
 goal.material_override=paint("ffcb24")
 goal.position.y=-.71
 bundle.add_child(goal)
 flight.append(bundle)

func battle_hud():
 fight_hud("","Move into a gold ring and press Catch. Missed mail comes back.","Catch","Rewrite")

func battle(delta):
 wave+=delta
 battle_label.text="MAIL RESCUE     /     %d of 3 bundles safe" % saved_mail
 bird.position.x=sin(clock*1.65)*3.7
 bird.position.y=2.16+sin(clock*4)*.26
 bird.get_child(5).rotation.z=-sin(clock*6)*.47
 bird.get_child(7).rotation.z=sin(clock*6)*.47
 var parcel=flight[0]
 parcel.position.z+=delta*1.43
 if parcel.position.z> -5.45:
  parcel.position.z=-11.4
 if assist and wave>=3.8:
  take_mail(true)

func strike():
 if mode!="fight":
  return
 if crew[0].position.distance_to(flight[0].position)<1.71:
  take_mail(false)
 else:
  hint.text="Get inside the moving gold ring."

func take_mail(helped):
 hint.text=["Sable scoops up the first bundle.","Pippa catches the second in her chart case.","Mara saves the last letter."][saved_mail] if helped else "Caught! Ten more keys safe."
 saved_mail+=1
 wave=0
 flight.pop_back().queue_free()
 if saved_mail==3:
  mark="caught"
  ledger()
 else:
  launch_mail()

func breakthrough():
 scene(10,"","The red heron follows its job description. Pippa’s finger lands on the verb. Change the job, or go back to catching letters.",[["DELIVERS   /   Give the heron a route",redirect],["Keep catching",battle_hud]])
 revision("The heron ","EATS"," mail.")

func redirect():
 mark="delivered"
 ledger()

func ledger():
 step=4
 bird.hide()
 for item in flight:
  item.queue_free()
 flight.clear()
 checkpoint()
 var how="The heron posts the keys through the archive door in alphabetical order." if mark=="delivered" else "Thirty keys click into their locks. The heron folds itself into a very embarrassed envelope."
 scene(9,"The missing objection",how+"\n\nThe families are still trapped. Inside the ledger is a single line. Ione has tried replacing every word. Each one grows back.",[["Read the ruling",ruling]])

func ruling():
 var cue="Pippa nudges you. “You wrote this world. What’s the smallest edit you ever made?”" if told else "Mara taps the end of the line. “Whoever wrote this sounds awfully sure of themselves.”"
 scene(6,"","Breakthrough   /   Punctuation\n"+cue,[["?   /   Ask for evidence",decision.bind(true)],["!   /   Make it an order",decision.bind(false)]])
 revision("Nobody lives here",".","")

func decision(question):
 if question:
  scene(7,"The right of reply","“Nobody lives here?”\n\nThirty households shout back. A woman on the third floor insists she’s lived here since Tuesday, which was forty-seven years ago. The department must now hear every objection.",[["Call the street as witnesses",street.bind(true)]])
 else:
  scene(6,"Nobody lives here!","A cat steps out of a mailbox. Its collar reads NOBODY. The cat now owns thirty houses.\n\nBasil kneels. “Your Honour, would you consider taking tenants?”",[["Offer the cat a loaf",street.bind(false)],["Try the question mark",ruling]])

func street(question):
 var reply="Ione drags her desk out into the road and takes testimony over soup. Crumb Street elects her its first postmistress." if question else "Nobody signs thirty leases with one inky paw. The rent is a warm windowsill and one piece of toast a week."
 scene(11,"Crumb Street",reply+"\n\nThe houses unfold around you. A boy brings Mara the crusts of thirty loaves. She passes them to Basil. “For the soup,” she says.",[["Stay for supper",supper.bind(question)]])

func supper(question):
 var extra="At sunset a paper bird delivers a final envelope." if mark=="delivered" else "At sunset Mara spots a note tucked inside the last bundle."
 if not test:
  save.erase_section("port")
  save.set_value("voyage","street","witnesses" if question else "cat")
  save.save(LOG)
 scene(11,"Postmarked tomorrow",extra+"\n\nInside, in Kodi’s handwriting: “Please stop correcting my mistakes. I’m hiding people in them.”\n\nThe return address is Yesterday.",[["Catch the train to Yesterday",enter_rail],["Chapter select",title_screen]])

func replay():
 get_tree().set_meta("continue_port",false)
 get_tree().reload_current_scene()

func verify():
 for order in [[1,2,3,4],[2,1,4,3]]:
  for word in ["flexible","sleepy"]:
   step=0
   visited=[]
   intro()
   customs()
   mara()
   walk()
   for i in order:
    nearby=i
    talk()
    match i:
     1:
      bread()
      crumbs()
      collect(1)
     2:
      map_edit()
      collect(2)
     3:
      bridge_edit()
      bridge_pick(word)
     4:
      collect(4)
    walk()
    journal()
   if step!=2 or not bridge.visible:
    issues+=1
   nearby=5
   talk()
   for path in ["manual","assist","edit"]:
    attack()
    fight(path=="assist")
    if path=="edit":
     breakthrough()
     redirect()
    else:
     for n in 3:
      if path=="manual":
       crew[0].position=flight[0].position-Vector3.UP*.75
       strike()
      else:
       battle(4)
    if step!=4 or flight.size()!=0:
     issues+=1
    ruling()
    for question in [true,false]:
     decision(question)
     street(question)
     supper(question)
 print("Port Errata checks: ",issues," issues")
 get_tree().quit(issues)

