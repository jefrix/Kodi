extends Node3D

const SKIN=["ffba89","884c39","ffc296","ffb278","a06148","ffc894"]
const HAIR=["71302b","32202b","1b2338","c95323","172035","212841"]
const COAT=["107875","f5e6c6","efaa21","97472a","1d5262","273451"]
const SPOTS=[Vector3(0,0,6),Vector3(-3,0,3),Vector3(3,0,1),Vector3(-3,0,-3),Vector3(3,0,-6),Vector3(0,0,-7)]
var crew=[]
var camera=Camera3D.new()
var rope
var buoy
var rings=[]
var clock=0.0
var obstacles=[]
var materials={}
var water

func paint(hex):
 if not materials.has(hex):
  var mat=StandardMaterial3D.new()
  mat.albedo_color=Color(hex)
  mat.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
  mat.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
  materials[hex]=mat
 return materials[hex]

func shape(parent,kind,pos,dims,hex):
 var obj=MeshInstance3D.new()
 var mesh
 if kind=="ball":
  mesh=SphereMesh.new()
  mesh.radial_segments=16
  mesh.rings=8
 elif kind=="box":
  mesh=BoxMesh.new()
 else:
  mesh=CylinderMesh.new()
  mesh.height=1
  mesh.radial_segments=16
  if kind=="cone":
   mesh.top_radius=0.0
 obj.mesh=mesh
 obj.position=pos
 obj.scale=dims
 obj.material_override=paint(hex)
 parent.add_child(obj)
 return obj

func box(pos,dims,hex):
 return shape(self,"box",pos,dims,hex)

func line3(a,b,r,color):
 var rod=shape(self,"rod",(a+b)/2,Vector3(r,a.distance_to(b),r),color)
 rod.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
 return rod

func person(i):
 var actor=Node3D.new()
 add_child(actor)
 actor.position=SPOTS[i]
 var sk=SKIN[i]
 var hair=HAIR[i]
 var coat=COAT[i]
 for s in [-1,1]:
  var leg=Node3D.new()
  actor.add_child(leg)
  leg.position=Vector3(s*.17,.69,0)
  shape(leg,"rod",Vector3(0,-.23,0),Vector3(.265,.48,.28),"222439")
  shape(leg,"ball",Vector3(0,-.52,.055),Vector3(.32,.33,.49),"3f2624")
 for s in [-1,1]:
  var arm=Node3D.new()
  actor.add_child(arm)
  arm.position=Vector3(s*.35,1.19,0)
  arm.rotation.z=s*.18
  shape(arm,"ball",Vector3(0,-.18,0),Vector3(.32,.57,.34),coat)
  shape(arm,"ball",Vector3(0,-.49,0),Vector3(.24,.31,.25),sk)
 shape(actor,"ball",Vector3(0,.96,0),Vector3(.87,1,.62),coat)
 shape(actor,"rod",Vector3(0,.77,0),Vector3(.84,.13,.66),"49272a")
 shape(actor,"box",Vector3(0,.77,.33),Vector3(.17,.13,.04),"ffbe46")
 shape(actor,"ball",Vector3(0,1.36,0),Vector3(.91,.25,.8),"e43324" if i==0 else "edb953")
 if i==0:
  shape(actor,"box",Vector3(.22,1.12,-.47),Vector3(.24,.75,.08),"df3021").rotation.z=.35
 var head=Node3D.new()
 actor.add_child(head)
 head.position.y=1.86
 head.rotation.x=-.16
 shape(head,"ball",Vector3.ZERO,Vector3(1.09,1.08,1.02),sk)
 shape(head,"ball",Vector3(0,.23,-.09),Vector3(1.22,1.03,1.18),hair)
 for s in [-1,1]:
  shape(head,"ball",Vector3(s*.49,.04,.14),Vector3(.23,.75,.53),hair)
  shape(head,"ball",Vector3(s*.19,-.05,.469),Vector3(.12,.212,.07),"151328")
  shape(head,"ball",Vector3(s*.19,-.008,.501),Vector3(.046,.061,.025),"ffffff")
  shape(head,"box",Vector3(s*.19,.106,.46),Vector3(.19,.037,.04),hair).rotation.z=.1*s
  if i in [2,3]:
   var ring=shape(head,"rod",Vector3(s*.216,.39 if i==3 else -.05,.49),Vector3(.365,.09,.365),"be7528")
   ring.rotation.x=PI/2
   if i==2:
    var rim=TorusMesh.new()
    rim.inner_radius=.415
    rim.outer_radius=.5
    ring.mesh=rim
  if i==4:
   shape(head,"ball",Vector3(s*.49,-.32,-.14),Vector3(.28,1.08,.29),hair)
 shape(head,"ball",Vector3(0,-.23,.45),Vector3(.12,.036,.04),"802728")
 for n in 4:
  shape(head,"ball",Vector3(-.31+n*.19,.33,.39),Vector3(.27,.55 if n==1 else .39,.27),hair).rotation.z=-.55
 if i==1:
  shape(head,"ball",Vector3(0,-.34,.2),Vector3(.95,.47,.63),hair)
  shape(head,"ball",Vector3(0,.48,-.02),Vector3(1.29,.68,1.22),"f6af25")
 if i==0:
  shape(head,"ball",Vector3(0,.42,-.66),Vector3(.62,1.18,.63),hair).rotation.x=.45
  shape(head,"ball",Vector3(0,.67,-.36),Vector3(.45,.33,.43),"e93722")
 if i==5:
  shape(head,"ball",Vector3(0,.1,0),Vector3(1.42,1.55,1.38),coat)
  shape(head,"ball",Vector3(0,0,.45),Vector3(1.08,1.05,.59),"10182a")
 crew.append(actor)
 var halo=MeshInstance3D.new()
 halo.mesh=TorusMesh.new()
 halo.mesh.inner_radius=.72
 halo.mesh.outer_radius=.78
 halo.material_override=paint("ffda68")
 halo.position=SPOTS[i]+Vector3.UP*.055
 add_child(halo)
 rings.append(halo)
 halo.visible=false

func build():
 ocean()
 ship()

func ocean():
 var env=Environment.new()
 env.background_mode=Environment.BG_COLOR
 env.background_color=Color("89dce6")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("ffeedb")
 env.ambient_light_energy=.52
 env.fog_enabled=true
 env.fog_density=.004
 env.fog_light_color=Color("8bdedc")
 camera.environment=env
 camera.fov=49
 add_child(camera)
 var sun=DirectionalLight3D.new()
 sun.rotation_degrees=Vector3(-52,-28,0)
 sun.shadow_enabled=true
 sun.shadow_opacity=.55
 sun.light_energy=.53
 add_child(sun)
 var sea=MeshInstance3D.new()
 sea.mesh=PlaneMesh.new()
 sea.mesh.size=Vector2(160,160)
 sea.mesh.subdivide_width=150
 sea.mesh.subdivide_depth=150
 var mat=ShaderMaterial.new()
 mat.shader=load("res://Sea.gdshader")
 water=mat
 sea.material_override=mat
 sea.position.y=-1.4
 add_child(sea)
 for i in 23:
  var p=Vector3(sin(i*7.2)*32,-2,-20-i%6*4)
  shape(self,"ball",p,Vector3(5,4+i%5,6),"307678")
  shape(self,"ball",p+Vector3.UP*1.2,Vector3(4.9,3+i%5,5.8),"62ad66")

func ship():
 box(Vector3(0,-.85,0),Vector3(12,1.6,20),"502631")
 for j in 24:
  for k in 4:
   box(Vector3(-5.75+j*.5,-.066,-7.5+k*5),Vector3(.488,.13,4.98),["b66037","c97a46","c16a3b","d18950"][(j*7+k*3)%4])
 for side in [-1,1]:
  for j in 11:
   var p=Vector3(side*5.93,.51,-10+j*2)
   box(p,Vector3(.2,1.15,.2),"592c2a")
   box(p+Vector3.UP*.56,Vector3(.25,.14,.25),"f4ae39")
  for h in [.36,.92]:
   box(Vector3(side*5.93,h,0),Vector3(.16,.16,20.3),"7f3b29")
  for z in [-8,0,8]:
   line3(Vector3(side*5.93,.95,z),Vector3(0,9,-8.6),.045,"392730")
  for z in [-5,5]:
   var p=Vector3(side*5,.56,z)
   shape(self,"rod",p,Vector3(1.25,1.12,1.25),"89412a")
   for h in [-.36,.36]:
    shape(self,"rod",p+Vector3.UP*h,Vector3(1.29,.12,1.29),"363143")
   obstacles.append(p*Vector3(1,0,1))
 for z in [-10,10]:
  box(Vector3(0,.38,z),Vector3(12,.74,.24),"883a25")
  box(Vector3(0,.79,z),Vector3(12,.12,.31),"fbd27c")
 line3(Vector3(0,0,-8.6),Vector3(0,12,-8.6),.52,"643326")
 line3(Vector3(-6,6,-8.6),Vector3(6,6,-8.6),.22,"643326")
 for n in 11:
  shape(self,"rod",Vector3(n-5,6.32,-8.6),Vector3(.79,1.05,.79),"f5d9aa" if n%3 else "b63128").rotation.z=PI/2
 box(Vector3(-4.56,.76,2.55),Vector3(1.35,.18,3.6),"65342a")
 for z in [1.1,4]:
  box(Vector3(-4.56,.4,z),Vector3(1,.76,.32),"53302b")
 for j in 6:
  var pos=Vector3(-4.85+j%2*.6,.87,1.52+floor(j/2.0)*1.04)
  shape(self,"rod",pos,Vector3(.53,.07,.53),"ffedd2")
  if j!=5:
   shape(self,"ball",pos+Vector3.UP*.06,Vector3(.38,.21,.32),"ed9c27")
 rope=line3(Vector3(4,1,-6),Vector3(5.95,1,-7),.14,"f5be60")
 buoy=box(Vector3(5.3,-1,-6),Vector3(1.1,.65,.76),"ca3522")
 for i in 6:
  person(i)
 crew[5].visible=false

# Joins the plain coloured shapes directly under a node into one mesh.
# Anything that moves, hides or changes colour later must be listed in keep.
func fuse(parent,keep=[]):
 var points=PackedVector3Array()
 var normals=PackedVector3Array()
 var colors=PackedColorArray()
 var indices=PackedInt32Array()
 for node in parent.get_children():
  if not node is MeshInstance3D or not node.visible or node in keep:
   continue
  if not node.material_override is StandardMaterial3D or node.get_child_count()>0:
   continue
  var data=node.mesh.surface_get_arrays(0)
  var start=points.size()
  var xf=node.transform
  points.append_array(xf*data[Mesh.ARRAY_VERTEX])
  normals.append_array(Transform3D(xf.basis.inverse().transposed(),Vector3.ZERO)*data[Mesh.ARRAY_NORMAL])
  var tint=PackedColorArray()
  tint.resize(points.size()-start)
  tint.fill(node.material_override.albedo_color)
  colors.append_array(tint)
  for n in data[Mesh.ARRAY_INDEX]:
   indices.append(n+start)
  parent.remove_child(node)
  node.free()
 if points.is_empty():
  return
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=points
 arrays[Mesh.ARRAY_NORMAL]=normals
 arrays[Mesh.ARRAY_COLOR]=colors
 arrays[Mesh.ARRAY_INDEX]=indices
 var joined=MeshInstance3D.new()
 joined.mesh=ArrayMesh.new()
 joined.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 if not materials.has("fused"):
  var mat=StandardMaterial3D.new()
  mat.vertex_color_use_as_albedo=true
  mat.vertex_color_is_srgb=true
  mat.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
  mat.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
  materials["fused"]=mat
 joined.material_override=materials["fused"]
 parent.add_child(joined)

func fuse_world(keep=[],groups=[]):
 fuse(self,keep+rings)
 for group in groups:
  fuse(group)
 for actor in crew:
  for part in actor.get_children():
   if not part is MeshInstance3D:
    fuse(part)
  fuse(actor)
