"""Sunwake cast. Blender 5.3, metres, front along -Y. One rig, one mesh per actor."""
import bpy
import math
from math import pi, sin, cos, exp
from mathutils import Vector
from pathlib import Path

out = Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
(out / 'source').mkdir(exist_ok=True)
# name, skin, hair, tunic, trousers, accent, shoulder width, facial width
cast = [
    ('Traveler','d69a76','422534','238992','23344a','ffd990',1,.99),
    ('Aster','e1ac89','4b3228','234f64','182533','42b59e',1.02,1.04),
    ('Pip','e2ad88','8a4024','a43d2b','3f4541','e9ab50',1.0,1.0),
    ('Vesper','dab394','d6d2c9','493470','261f45','71d6db',1.01,1.02),
    ('Bram','c08763','321f21','673a2b','373642','cc6531',1.15,1.10),
    ('Maris','dda37e','a3562c','37675b','2a333e','e2b471',1.09,1.08),
    ('Regent','b77c5a','aeb4bd','283b60','1f2331','b13339',1.04,1.04),
    ('Nessa','af704e','281f25','1c6570','382e32','df5b36',1.03,.99),
    ('Alden','ca8d6a','502d24','8e492f','32483c','dea543',1.10,1.06),
    ('Oren','855238','301d24','394456','302731','ce7231',1.14,1.05),
    ('Scout','77905a','20202a','753736','352b34','d39a46',.99,1.14),
]
leather, edge, gold, deep, linen = '50302a','946043','d59849','261c23','c5b5a1'


def color(hexcode):
    return tuple((int(hexcode[i:i+2],16)/255)**2.2 for i in (0,2,4))


def ring_mesh(rings, dye, bone, shades=None, binds=None, closed=True):
    first, n = len(verts),len(rings[0])
    rgb = color(dye)
    for j,row in enumerate(rings):
        for i,p in enumerate(row):
            x,y,z=p
            if bone.startswith(("thigh","shin")):
                x+=(-1 if bone.endswith("L") else 1)*.031*max(0,1-z/.9)
            if bone=="head":
                x*=1.08
                y*=1.07
                z=1.625+(z-1.625)*1.015
            if bone.startswith(("upper_arm","forearm")):
                x*=.914
            verts.append((x,y,z))
            fabrics.append(dye in (coat,pants,linen,accent))
            shade = shades[j] if shades else 1
            if dye in (pants,coat,linen,leather):
                shade*=1+.047*sin(51*x+22*y+z*17)+.037*sin(73*z-29*x+31*y)
                if dye==coat and .965<z<1.40:
                    shade*=1+.07*sin(z*96+sin(x*10)*4+y*8)*exp(-((z-1.16)/.1)**2)
            colors.append((*[c*shade for c in rgb],1))
            weights.append(binds[j] if binds else bone)
            if j and (i or closed):
                k = first + n*j
                a,b = k+(i-1)%n,k+i
                faces.append((a-n,b-n,b,a))
    if closed:
        faces.append(tuple(first+i for i in reversed(range(n))))
        faces.append(tuple(len(verts)-n+i for i in range(n)))


def loft(dye, rows, bone, n=20, fold=0, modify=None, binds=None):
    rings,shades=[],[]
    for j,row in enumerate(rows):
        z,w,d,x,y = row[:5]
        shades.append(row[5] if len(row)>5 else 1)
        ring=[]
        for i in range(n):
            a = 2*pi*i/n
            f = 1+fold*(sin(a*7+z*5)+.6*cos(a*4-z*12)+.25*sin(a*11+z*34))
            p = Vector((x+w*sin(a)*f,y-d*cos(a)*f,z))
            if modify:
                modify(p,j,a)
            ring.append(p)
        rings.append(ring)
    ring_mesh(rings,dye,bone,shades,binds)


def oval(dye, x,y,z, w,d,h, bone, n=12):
    rows=[]
    for i in range(9):
        a = (i/8-.5)*3.11
        rows.append((z+h*sin(a),w*cos(a),d*cos(a),x,y,.82+.18*sin(a)))
    loft(dye,rows,bone,n)


def cord(dye, pts, radii, bone, n=8):
    pts = [Vector(p) for p in pts]
    rings=[]
    for i,p in enumerate(pts):
        t=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized()
        if not i:
            u=t.orthogonal().normalized()
        v=t.cross(u).normalized()
        u=v.cross(t).normalized()
        r=radii if isinstance(radii,float) else radii[i]
        rings.append([p+r*(cos(j*2*pi/n)*u+sin(j*2*pi/n)*v) for j in range(n)])
    ring_mesh(rings,dye,bone)


def costume():
    # The neck and chest insert are visible through a shaped V in the shirt.
    loft(skin,[(1.394,.119,.144,0,-.003,.66),(1.50,.145,.123,0,0,.81),
               (1.57,.074,.077,0,.006,.7),(1.66,.059,.071,0,.008,.58),
               (1.73,.071,.072,0,.01,.62)],'spine')
    def collar(p,j,a):
        if j>=14:
            cut=max(0,1-min(a,2*pi-a)/.84)
            p.z-=cut*(.127 if j==15 else .136)
            p.y-=cut*.061
    shirt=[(.934,.224,.165,0,0,.68),(.95,.224,.167,0,0,.99),(1.05,.199,.146,0,0,.74),
           (1.095,.185,.128,0,0,.48),(1.115,.194,.137,0,0,.74),(1.13,.191,.135,0,0,.97),
           (1.151,.177,.128,0,0,.74),(1.18,.181,.131,0,0,.98),(1.24,.177,.127,0,0,.9),
           (1.335,.196,.141,0,-.002,.9),(1.392,.218,.154,0,-.007,1.04),
           (1.457,.236,.147,0,-.005,1.09),(1.504,.252,.119,0,0,1.02),
           (1.538,.211,.103,0,.005,1.03),(1.576,.098,.088,0,0,.81),
           (1.581,.084,.081,0,0,1.2)]
    rows=[(z,w*build,d,x,y,f) for z,w,d,x,y,f in shirt]
    loft(coat,rows,'spine',40,.019,collar,['hips']*3+[{'hips':.55,'spine':.45}]*2+['spine']*11)
    # Recessed chest under a bound V, following the slope of the breast and shoulders.
    if name in ("Traveler","Maris","Bram"):
        panel=[]
        for z,x,y in [(1.422,.001,-.167),(1.455,.025,-.16),(1.501,.049,-.13),
                      (1.54,.065,-.106),(1.575,.073,-.069),(1.608,.054,-.035)]:
            panel.append([(-x,y,z),(0,y-.004,z),(x,y,z)])
        ring_mesh(panel,skin,'spine',[.61,.85,.96,.9,.74,.57],closed=False)
        for side in (0,2):
            cord('a37b39' if name=='Traveler' else edge,[row[side] for row in panel[:-1]],.006,'spine')
    for z,w,d in [(1.074,.2,.144),(1.128,.198,.143)]:
        loft(edge,[(z-.005,w*build,d,0,0),(z+.005,w*build,d,0,0)],'hips')
    loft(leather,[(1.071,.201*build,.143,0,0,.55),(1.087,.204*build,.145,0,0,1),
                  (1.12,.20*build,.144,0,0,.93),(1.13,.196*build,.14,0,0,.6)],'hips',32)
    cord(gold,[(-.036,-.151,1.12),(.036,-.151,1.12),(.036,-.151,1.08),
               (-.036,-.151,1.08),(-.036,-.151,1.12)],.005,'hips')
    cord(edge,[(.043,-.154,1.116),(.061,-.159,1.084),(.068,-.151,1.02),(.085,-.158,.955)],
         [.016,.017,.016,.008],'hips')
    for s in [-1,1]:
        for i in range(3):
            oval(gold,s*(.059+i*.024),-.141+i*.007,1.10,.004,.004,.004,'hips',6)
    if name=="Traveler":
        # Nautical shoulder wrap and brass compass pin.
        loft('b13228',[(1.472,.15,.16,0,0,.62),(1.498,.205,.163,0,0,.9),
             (1.55,.194,.145,0,0,1.16),(1.574,.148,.126,0,0,.68),
             (1.61,.124,.12,0,0,1.18),(1.62,.09,.093,0,0,.75)],'spine',36,.039)
        oval(gold,-.099,-.143,1.511,.036,.015,.037,'spine',16)
        oval('15424c',-.099,-.155,1.511,.025,.007,.026,'spine')
        cord(accent,[(-.11,-.163,1.496),(-.099,-.164,1.51),(-.088,-.163,1.527)],
             [.001,.008,.001],'spine')
        # Saddle leather baldric, fitted around the chest and back.
        for side in (-1,1):
            path=[(.15,.093,1.127),(.088,.121,1.197),(.013,.138,1.286),
                (-.067,.151,1.381),(-.129,.13,1.457),(-.164,.093,1.51),(-.168,.0,1.55)]
            rings=[]
            for x,y,z in path:
                y=side*(y+(.011 if side<0 else .003))
                rings.append([(x+.027*cos(a),y+.01*sin(a),z+.022*cos(a)) for a in [2*pi*j/12 for j in range(12)]])
            ring_mesh(rings,'623732','spine')
            for k in (-1,1):
                cord(edge,[(row[0 if k>0 else 6]) for row in rings],.004,'spine')
        loft('804330',[(.981,.066,.036,.118,.149,.6),(1.,.096,.053,.118,.149),
             (1.085,.091,.059,.118,.149),(1.115,.084,.042,.118,.149)],'hips',18)
        loft('ad5c38',[(1.042,.079,.036,.118,.178),(1.066,.095,.05,.118,.165),
             (1.12,.089,.048,.118,.15)],'hips')
        oval(gold,.118,.219,1.06,.014,.008,.014,'hips')
        for z,w,d in [(.966,.226,.168),(.99,.222,.165)]:
            loft(accent,[(z,w,d,0,0),(z+.009,w,d,0,0)],"hips",40,.019)
        for s in (-1,1):
            cord("ad8037",[(s*.073,-.065,1.571),(s*.143,-.039,1.548),
                             (s*.21,-.016,1.542),(s*.252,.003,1.508)],.004,"spine")
        loft("b58a3e",[(.943,.227,.168,0,0),(.953,.227,.168,0,0)],"hips",40,.019)
    if name in ('Bram','Maris','Nessa','Oren'):
        apron = '53372d' if name in ('Bram','Oren') else 'e4c696'
        for s in [-1,1]:
            cord(apron,[(s*.11,-.151,1.34),(s*.156,-.122,1.484),(s*.17,.01,1.548),
                        (s*.15,.105,1.48)],.022,'spine')
        loft(apron,[(.66,.212,.047,0,-.149),(.71,.212,.051,0,-.149),(.96,.203,.049,0,-.143),
                    (1.063,.168,.034,0,-.112),(1.15,.147,.026,0,-.121),
                    (1.36,.138,.035,0,-.146),(1.435,.131,.033,0,-.15)],'spine',24,.014)
    if name in ("Aster","Regent","Pip","Vesper"):
        for i in range(4):
            oval(gold,0,-(.145 if i==0 else .158),1.19+i*.078,.009,.006,.009,'spine')
    if name in ('Aster','Vesper','Regent','Scout','Pip','Nessa','Alden','Oren'):
        loft(accent,[(1.468,.208,.155,0,0,.57),(1.49,.234,.161,0,0),(1.554,.198,.126,0,0),
                     (1.58,.125,.107,0,0,.74),(1.62,.09,.094,0,0)],'spine',28,.035)
        oval(gold,0,-.167,1.503,.034,.011,.036,'spine')
        oval(coat,0,-.177,1.503,.022,.009,.026,'spine')
    if name in ('Regent',):
        loft(coat,[(.22,.295,.217,0,.025),(.255,.291,.216,0,.025),(.67,.282,.214,0,0),
                   (.97,.252,.184,0,0),(1.07,.18,.141,0,0)],'hips',32,.05)
        loft(accent,[(.24,.305,.223,0,.025),(.269,.302,.222,0,.025)],'hips',32,.046)


def limbs(s):
    side = '.L' if s<0 else '.R'
    thigh, shin, arm, wrist = [part+side for part in ('thigh','shin','upper_arm','forearm')]
    x=s*.115
    # Full-cut trousers with gathered folds at the knees.
    loft(pants,[(.355,.073,.084,x,0,.57),(.396,.083,.085,x,0,.7),
          (.418,.093,.116,x,0,1),(.442,.106,.13,x,0,1.05),(.46,.096,.118,x,0,.68),
          (.49,.112,.134,x,-.01,1),(.544,.105,.125,x,-.012,.96),(.625,.098,.115,x,.003,.87),
          (.785,.113,.13,x,.003,.98),(.888,.119,.128,s*.097,0,.91),(.932,.104,.109,s*.088,0,.82),(1.034,.084,.085,s*.071,0,.61)],
          thigh,24,.037,binds=[shin]*5+[{shin:.7,thigh:.3},{shin:.35,thigh:.65}]+[thigh]*5)
    foot='foot'+side
    boot='382728'
    loft(boot,[(.045,.073,.145,x,-.058,.54),(.079,.074,.151,x,-.06,1),(.101,.07,.131,x,-.048,.97),
               (.132,.066,.094,x,-.013,1),(.162,.062,.078,x,0,.66),(.184,.07,.085,x,0,1),
               (.209,.068,.078,x,0,.67),(.31,.081,.089,x,.006,1),(.375,.09,.097,x,.006,.83),
               (.4,.091,.096,x,.006,.64)],shin,20,.014,binds=[foot]*3+[{foot:.55,shin:.45}]+[shin]*6)
    for z,w,d,y,h,c in [(.007,.077,.156,-.062,.044,deep),(.165,.073,.089,0,.022,leather),
                        (.316,.087,.097,.005,.02,leather),(.361,.097,.103,.005,.044,leather)]:
        loft(c,[(z,w,d,x,y,.58),(z+h*.78,w*1.02,d*1.02,x,y,1.18),(z+h,w,d,x,y)],foot if z<.1 else shin)
    for z in [.178,.328]:
        oval(gold,x+s*.062,-.061,z,.013,.01,.012,shin)
    shoulder=s*.235*build
    elbow=s*.305*build
    hand=s*.355*build
    w=build
    loft(skin,[(.79,.035,.043,hand,-.025,.81),(.93,.056,.06,hand,0),
               (1.075,.074*w,.078*w,elbow,0),(1.144,.054*w,.061*w,elbow,.005,.8),
               (1.182,.061*w,.066*w,elbow,0,.91),(1.27,.072*w,.083*w,elbow*.94,-.006),
               (1.34,.073*w,.085*w,shoulder*1.12,0,.75),(1.445,.078*w,.091*w,shoulder,0,.48)],
               arm,20,binds=[wrist]*3+[{arm:.45,wrist:.55}]+[arm]*4)
    loft(coat,[(1.343,.085*w,.103*w,shoulder*1.13,0,.61),(1.353,.086*w,.105*w,shoulder*1.13,0),
               (1.38,.079*w,.1*w,shoulder*1.10,0,.86),(1.46,.092*w,.109*w,shoulder,0),
               (1.52,.086*w,.099*w,shoulder*.9,0),(1.549,.048,.06,shoulder*.82,0),
               (1.558,.012,.014,shoulder*.8,0)],arm,24,.025)
    wrap=linen if name=='Traveler' else leather
    loft(wrap,[(.86,.044*w,.053*w,hand,-.014,.7),(.97,.06*w,.067*w,(hand+elbow)/2,-.011,.65),
               (1.111,.071*w,.076*w,elbow,0,.67)],wrist)
    for i in range(7):
        z=.858+i*.035
        a=hand+(elbow-hand)*(.14+.105*i)
        r=(.043+.0044*i)*w
        loft(wrap,[(z,r,.009+r,a,-.013,.52),
            (z+.008,r+.006,r+.013,a,-.013,1.05),(z+.047,r+.006,r+.014,a,-.01,.91)],wrist,16,.021,
            lambda p,j,t: setattr(p,'z',p.z+sin(t+i)*.006))
    loft(skin,[(.721,.021,.034,hand,-.033),(.744,.029,.046,hand,-.027),
               (.805,.035,.051,hand,-.021),(.863,.036,.043,hand,-.012)],wrist)
    for i in range(4):
        y=-.061+i*.021
        # The Traveler faces -Y. The negative-X hand closes around the grip.
        if name == "Traveler" and s < 0:
            cord(skin,[(hand,y,.752),(hand-.008,y,.713),(hand+.022,y,.694),
                       (hand+.060,y,.699),(hand+.073,y,.726),(hand+.064,y,.743)],
                 [.015,.015,.014,.013,.012,.009],wrist)
            continue
        cord(skin,[(hand,y,.754),(hand+s*.008,y,.71),(hand-s*.007,y-.006,.671),
                   (hand-s*.022,y-.012,.661+abs(i-1)*.009)],[.013,.012,.01,.006],wrist)
    cord(skin,[(hand,-.05,.802),(hand-s*.023,-.076,.765),(hand-s*.031,-.076,.728)],[.022,.018,.01],wrist)


def portrait():
    bone='head'
    scout=name=='Scout'
    # Ring widths define the jaw, temples and cranium. Carve the sockets and cheekbones
    # directly into the surface so they catch the same key light as the forehead.
    def planes(p,j,a):
        if cos(a)<.25:
            return
        x,z=abs(p.x),p.z
        def bump(cx,cz,w,h):
            return exp(-((x-cx)/w)**2-((z-cz)/h)**2)
        p.y+=.014*bump(.047,1.787,.031,.017)-.009*bump(.045,1.813,.043,.015)
        p.y-=.009*bump(.062,1.756,.032,.019)+.009*bump(.012,1.714,.035,.016)
        p.y-=.012*bump(0,1.77,.017,.046)
    jaw=1.09 if name in ('Bram','Regent','Maris') else .94
    rows=[(1.623,.024,.039,-.052,.54),(1.636,.052,.067,-.037,.74),
          (1.658,.067*jaw,.079,-.026,.92),(1.69,.085*jaw,.093,-.009,.92),
          (1.713,.089,.105,-.001,.93),(1.736,.095,.114,.002,.91),
          (1.752,.101,.119,.004,1),(1.768,.107,.12,.006,1.02),
          (1.784,.109,.121,.007,.79),(1.801,.111,.122,.008,.74),
          (1.815,.11,.121,.009,1.02),(1.836,.108,.12,.009,1.01),
          (1.86,.107,.117,.01,1),(1.886,.101,.109,.011,.96),
          (1.91,.085,.094,.012,.95),(1.929,.059,.072,.012,.98),(1.94,.029,.042,.012,1),
          (1.943,.007,.012,.011,1)]
    loft(skin,[(z,w*face,d,0,y,f) for z,w,d,y,f in rows],bone,48,modify=planes)
    loft(skin,[(1.726,.009,.01,0,-.115,.53),(1.737,.014,.014,0,-.119,.84),
               (1.747,.012,.017,0,-.121,1.11),(1.759,.013,.021,0,-.121,.98),
               (1.796,.01,.012,0,-.112,.97),(1.814,.014,.009,0,-.11)],bone,16)
    lip='925244' if not scout else '403828'
    oval(lip,0,-.111,1.696,.028,.006,.005,bone)
    cord('432a31',[(-.036,-.104,1.7),(-.017,-.114,1.703),(0,-.117,1.701),
                    (.017,-.114,1.703),(.036,-.104,1.7)],[.001,.003,.0025,.003,.001],bone)
    for s in [-1,1]:
        x=.046*s*face
        oval('392126',s*.014,-.129,1.737,.002,.001,.001,bone)
        oval('925345' if not scout else '536333',x,-.091,1.787,.032,.013,.015,bone,20)
        oval('fff2dc',x,-.099,1.784,.029,.013,.014,bone,20)
        oval('241a32',x,-.110,1.784,.013,.004,.014,bone)
        oval('26b6b9' if not scout else 'ffc536',x,-.113,1.783,.010,.003,.011,bone)
        oval('111821',x,-.116,1.788,.006,.002,.009,bone)
        oval('ffffff',x+.005,-.118,1.79,.0036,.001,.0036,bone,8)
        cord('302029',[(x-s*.029,-.111,1.784),(x-s*.008,-.114,1.798),
                        (x+s*.012,-.113,1.799),(x+s*.036,-.094,1.795)],[.001,.003,.0035,.001],bone)
        cord(hair if name!='Vesper' else '342137',[(s*.018,-.121,1.805),(x,-.116,1.814),
                  (s*.071,-.099,1.821),(s*.087,-.071,1.812)],[.003,.006,.004,.001],bone)
        size=.115 if scout else (.008 if name in ('Traveler','Vesper') else .008)
        loft(skin,[(1.717,.008,.009,.102*s*face,.002,.66),(1.749,.021,.017,.11*s*face,.003),
                   (1.78,.019,.021,.116*s*face,0),(1.803,.015,.012,(.12*face+size*.45)*s,.009),
                   (1.823+size*.45,.002,.003,(.118*face+size)*s,.025)],bone,12)
        oval('835043' if not scout else '525933',s*.118*face,-.018,1.768,.011,.004,.024,bone)
        cord(skin,[(s*.107*face,-.019,1.754),(s*.119*face,-.024,1.787),
                   (s*.127*face,-.014,1.798)],[.003,.005,.002],bone)
        if name=='Pip':
            oval(gold,.113*s*face,-.012,1.717,.008,.007,.015,bone)
    if name=='Traveler':
        # Swept crown, uneven fringe, loose temple locks and a short tied tail.
        oval(hair,0,.042,1.842,.139,.143,.142,bone,24)
        for i in range(23):
            a=2*pi*i/23
            x,y=sin(a),-cos(a)
            z=1.712+.131*max(0,-y)+.026*sin(i*7.4)
            tone=['2b2031','422c3c','352338','533443'][i%4]
            cord(tone,[(-.039,.009,1.969),(.099*x-.019,.01+.104*y,1.946),
                 (.125*x,.014+.151*y,1.883),(.142*x+.034,.021+.143*y,z)],
                 [.024,.057,.033,.001],bone,9)
        for i in range(6):
            x=-.111+i*.037
            cord('4c3040' if i%2 else hair,[(-.084,.01,1.922),(x-.026,-.093,1.936),
                 (x+.008,-.141+.4*abs(x),1.87),(x+.033,-.154+.36*abs(x),1.801+.031*sin(i*3.7))],
                 [.02,.042,.031,.001],bone)
        oval(gold,0,.16,1.855,.058,.04,.052,bone)
        for i in range(7):
            x=(i-3)*.022
            cord(hair,[(0,.154,1.85),(x*.71,.208,1.84),(x,.226,1.729),
                 (x+.027,.275,1.627+.041*sin(i*3))],[.025,.041,.032,.001],bone)
    else:
        oval(hair,0,.024,1.861,.119*face,.137,.099,bone,24)
        oval(hair,0,.074,1.797,.108*face,.094,.133,bone,20)
        for i in range(13):
            a=2*pi*i/13
            z=1.76+.081*cos(a)+.014*sin(i*4)
            cord(hair,[(0,.04,1.936),(.078*sin(a),.022-.079*cos(a),1.925),
                    (.106*face*sin(a),.019-.117*cos(a),1.865),
                    (.114*face*sin(a)+.022,.023-.136*cos(a),z)],[.021,.041,.033,.002],bone)
        if name in ('Maris','Pip'):
            for sign in (-1,1):
                cord(hair,[(0,-.117,1.716),(.026*sign,-.121,1.714),(.054*sign,-.109,1.702),
                           (.07*sign,-.099,1.712)],[.006,.012,.009,.002],bone)
        if name=='Aster':
            for sign in (-1,1):
                cord(hair,[(sign*.104,-.032,1.804),(sign*.101,-.043,1.754),
                           (sign*.091,-.049,1.714)],[.015,.012,.004],bone)
        if name in ('Bram','Regent','Vesper','Alden','Oren'):
            loft(hair,[(1.535,.036,.03,0,-.071),(1.6,.079,.071,0,-.061),
                (1.665,.099,.082,0,-.048),(1.69,.094,.065,0,-.04)],bone,28,.05)
            for s in [-1,1]:
                cord(hair,[(0,-.115,1.718),(.033*s,-.116,1.71),(.075*s,-.085,1.657)],
                     [.009,.014,.021],bone)
                cord(hair,[(.099*s,-.026,1.794),(.089*s,-.048,1.692),(.062*s,-.077,1.621)],
                     [.013,.024,.032],bone)
        if name=='Alden':
            loft('e2aa51',[(1.865,.36,.345,0,.01),(1.892,.35,.338,0,.01),(1.943,.156,.176,0,.01),
                (2.024,.137,.156,0,.012),(2.058,.097,.126,0,.017)],bone,32,.024)
            loft(coat,[(1.921,.172,.195,0,.01),(1.956,.156,.174,0,.01)],bone)
        if name=='Nessa':
            loft(accent,[(1.85,.135,.159,0,.021),(1.91,.15,.168,0,.023),
                  (1.986,.127,.133,0,.031),(2.04,.031,.055,.024,.096)],bone,28,.026)
            for sign in (-1,1):
                for j in range(7):
                    oval(hair,sign*(.118+.008*sin(j*4)),.023+j*.006,1.8-j*.046,.037,.047,.052,bone)
        if name=='Oren':
            loft(leather,[(1.846,.151,.165,0,.007),(1.883,.184,.194,0,.007),
                (1.913,.15,.16,0,.007),(1.996,.112,.119,0,.005),(2.02,.06,.067,0,.001)],bone,20)
            oval(gold,0,-.165,1.913,.044,.019,.039,bone)
            oval('ffdf78',0,-.181,1.913,.031,.011,.029,bone)
        if name=='Regent':
            loft(gold,[(1.853,.125,.15,0,.015),(1.863,.132,.154,0,.015),
                (1.896,.128,.15,0,.015),(1.924,.132,.156,0,.015)],bone,32,
                modify=lambda p,j,a: setattr(p,'z',p.z+(.067*cos(a*4)**6 if j==3 else 0)))
            oval(accent,0,-.142,1.89,.018,.011,.031,bone)
        if name=='Vesper':
            loft(coat,[(1.868,.246,.248,0,.019),(1.885,.251,.257,0,.019),
                  (1.912,.15,.159,0,.019),(2.016,.114,.121,-.005,.018),
                  (2.13,.062,.069,-.06,.019),(2.165,.032,.031,-.132,.019),
                  (2.155,.005,.005,-.197,.021)],bone,24,.027)
            loft(gold,[(1.922,.151,.161,0,.018),(1.944,.145,.156,0,.018)],bone)
            oval(accent,0,-.145,1.932,.02,.016,.029,bone)
        if name=='Pip':
            oval(coat,0,.02,1.939,.151,.171,.085,bone)
            loft(accent,[(1.886,.136,.153,0,.016),(1.921,.14,.158,0,.016)],bone)


def props():
    if name=='Aster':
        cord(linen,[(.31,-.015,.736),(.33,-.145,.725),(.35,-.297,.746)],[.005,.023,.001],'forearm.R')
    elif name=='Bram':
        cord(leather,[(.405,-.305,.73),(.411,.135,.73)],.019,'forearm.R')
        cord('3a3941',[(.32,-.24,.727),(.495,-.24,.727)],.064,'forearm.R',6)
    elif name=='Pip':
        oval('e05227',.316,-.034,.714,.065,.067,.067,'forearm.R')
    elif name=='Maris':
        cord('a4562d',[(-.295,-.114,.73),(-.295,.05,.73)],.069,'forearm.L')
        cord(linen,[(-.295,-.126,.73),(-.295,-.11,.73)],.072,'forearm.L')


def make_actor():
    global verts,faces,colors,weights,fabrics
    fabrics=[]
    verts,faces,colors,weights=[],[],[],[]
    for side in (-1,1):
        limbs(side)
    costume()
    portrait()
    props()
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    for poly in mesh.polygons:
        poly.use_smooth=True
    paint=mesh.color_attributes.new(name='Color',type='FLOAT_COLOR',domain='POINT')
    paint.data.foreach_set('color',[v for c in colors for v in c])
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent=armature
    obj.modifiers.new('Skin','ARMATURE').object=armature
    groups={b.name:obj.vertex_groups.new(name=b.name) for b in armature.data.bones}
    for i,bind in enumerate(weights):
        for key,value in (bind.items() if isinstance(bind,dict) else [(bind,1)]):
            groups[key].add([i],value,'REPLACE')
    coords=mesh.uv_layers.new(name='Weave')
    for loop in mesh.loops:
        x,y,z=verts[loop.vertex_index]
        coords.data[loop.index].uv=(x+y*.68+(2 if fabrics[loop.vertex_index] else 0),z+y*.21)
    mesh.materials.append(finish)
    return obj


def add_bone(arm, name, head, tail, parent=None):
    bone = arm.edit_bones.new(name)
    bone.head = head
    bone.tail = tail
    if parent:
        bone.parent = arm.edit_bones[parent]
        bone.use_connect = False
    return bone


def create_armature():
    global armature
    bpy.ops.object.armature_add(enter_editmode=True, location=(0, 0, 0))
    armature = bpy.context.object
    armature.name = "CharacterRig"
    armature.data.name = "CharacterRigData"
    arm = armature.data
    arm.edit_bones.remove(arm.edit_bones[0])
    add_bone(arm, "root", (0, 0, 0.05), (0, 0, 0.45))
    add_bone(arm,"hips",(0,0,.89),(0,0,1.05),"root")
    add_bone(arm,"spine",(0,0,1.05),(0,0,1.55),"hips")
    add_bone(arm,"head",(0,0,1.58),(0,0,1.94),"spine")
    for side, sign in ((".L",-1),(".R",1)):
        add_bone(arm,"upper_arm"+side,(sign*.215,0,1.464),(sign*.279,0,1.146),"spine")
        add_bone(arm,"forearm"+side,(sign*.279,0,1.146),(sign*.325,0,.802),"upper_arm"+side)
        add_bone(arm,"thigh"+side,(sign*.115,0,.94),(sign*.128,0,.526),"hips")
        add_bone(arm,"shin"+side,(sign*.128,0,.526),(sign*.142,0,.11),"thigh"+side)
        add_bone(arm,"foot"+side,(sign*.115,0,.123),(sign*.115,0,.035),"shin"+side)
    bpy.ops.object.mode_set(mode="OBJECT")
    armature.show_in_front = True
    return armature


def key_action(name, keyframes):
    action = bpy.data.actions.new(name)
    armature.animation_data_create()
    armature.animation_data.action = action
    for frame, poses in keyframes.items():
        for bone_name in armature.pose.bones.keys():
            armature.pose.bones[bone_name].rotation_mode = "XYZ"
            armature.pose.bones[bone_name].rotation_euler = (0, 0, 0)
        for bone_name, rotations in poses.items():
            armature.pose.bones[bone_name].rotation_euler = rotations
        for bone_name in armature.pose.bones.keys():
            bone = armature.pose.bones[bone_name]
            bone.keyframe_insert("rotation_euler", frame=frame, group=bone_name)
    action.use_fake_user = True
    return action


def create_animations():
    # Local X swings limbs, local Y twists the torso. Height is in metres.
    def pose(lean=0, twist=0, glance=0, arms=(0, 0), elbows=(-10, -10),
             legs=(0, 0), knees=(0, 0), lift=0, spread=0):
        angles = {"spine": (lean, twist, 0), "head": (3-lean*.65, glance-twist*.6, 0)}
        for i, side in enumerate(("L", "R")):
            angles["upper_arm."+side] = (arms[i], 0, (1-2*i)*spread)
            angles["forearm."+side] = (elbows[i], 0, 0)
            angles["thigh."+side] = (legs[i], 0, 0)
            angles["shin."+side] = (knees[i], 0, 0)
        return {k: tuple(map(math.radians, v)) for k, v in angles.items()}, lift

    def clip(name, frames):
        frames = {f-1: data for f, data in frames.items()}
        action = key_action(name, {f: p for f, (p, _) in frames.items()})
        root = armature.pose.bones["root"]
        for frame, (_, height) in frames.items():
            root.location = (height[0], height[1], 0) if isinstance(height, tuple) else (0, height, 0)
            root.keyframe_insert("location", frame=frame, group="root")
        root.location = (0, 0, 0)
        return action

    rest = pose(3, 4, 1, (5, -5), (-13,-8),spread=2)
    clip("Idle", {1: rest, 28: pose(1, 2, -4, (4, -3), (-14,-10),spread=2), 52: pose(3, -1, -10, (2,-3), (-15,-9),spread=2),
                  78: pose(1, 1, 1, (1,-2), (-12,-8),spread=2), 97: rest})
    # Contact, compression, toe-off, flight and recovery, offset half a cycle.
    # Thigh, knee and sole pitch in degrees. Match foot contacts to the
    # ground using the posed heel and toe so pelvis sway does not lift a planted boot.
    for gait_name, stride, keys in [
        ("Sprint",1,[(-48,19,-7),(-42,36,0),(-24,34,0),(-3,21,0),
                   (19,11,22),(29,32,51),(28,61,71),(21,89,85),
                   (8,110,86),(-17,122,78),(-42,121,61),(-63,108,39),
                   (-72,86,16),(-69,57,-2),(-62,33,-9),(-55,20,-11)]),
        ("Walk", 1, [(-41,19,-8),(-36,33,0),(-19,32,0),(-2,18,0),
                     (15,10,14),(23,27,39),(21,51,60),(15,76,72),
                     (2,95,65),(-17,99,58),(-36,94,42),(-51,82,26),
                     (-58,65,12),(-57,45,0),(-51,28,-9),(-44,18,-12)]),
        ("Stroll", 2, [(-23,7,-9),(-21,14,0),(-17,17,0),(-11,14,0),
                       (-5,10,0),(1,7,0),(7,5,0),(13,4,4),
                       (17,7,14),(16,20,29),(9,35,36),(-3,45,28),
                       (-15,44,17),(-23,34,7),(-27,22,-3),(-26,12,-9)])]:
        armature.animation_data.action = None
        armature.pose.bones["root"].location = (0,0,0)
        bpy.context.view_layer.update()
        running = gait_name != 'Stroll'
        sprint = gait_name == 'Sprint'
        clearance = [.061,.005,.005,.005,.006,.085,.174,.151] if running else [.005]*8
        frames = {}
        for i in range(17):
            phase = pi*i/8
            swing = cos(phase-.28)
            arc = 49 if sprint else 36 if running else 18
            bend = 78 if sprint else 63 if running else 21
            joints, _ = pose((21 if sprint else 11 if running else 3)+1.8*sin(2*phase),-12*swing,4*swing,
                (arc*swing+(23 if running else 8),(23 if running else 8)-arc*swing),(-bend+11*sin(phase),-bend-11*sin(phase)),spread=5)
            joints["hips"] = (0,math.radians(6*cos(phase)),math.radians(3*sin(phase)))
            for offset,side in [(0,'.L'),(8,'.R')]:
                thigh,knee,pitch = keys[(i+offset)%16]
                for joint,degrees in [('thigh',thigh),('shin',knee),('foot',pitch-thigh-knee)]:
                    joints[joint+side]=(math.radians(degrees),0,0)
            for bone in armature.pose.bones:
                bone.rotation_euler = joints.get(bone.name,(0,0,0))
            bpy.context.view_layer.update()
            sole = []
            for side, x in [('.L',-.115),('.R',.115)]:
                foot = armature.pose.bones['foot'+side]
                deform = foot.matrix @ foot.bone.matrix_local.inverted()
                for y in (-.211, .082):
                    sole.append((deform @ Vector((x,y,.007))).z)
            frames[1+i*stride]=(joints,(.023*sin(phase),clearance[i%8]-min(sole)))
        frames[1+16*stride] = frames[1]
        clip(gait_name,frames)
    # Bone suffixes follow mesh X, so the first arm in pose() is the sword arm.
    brace = pose(6, 9, 0, (3, -20), (-51, -34))
    clip("Attack", {1: brace, 8: pose(-5,29,0,(29,-44),(-79,-18),spread=22),
                    13: pose(18,-25,0,(-89,22),(-8,-25)), 18: pose(21,-31,0,(-53,31)),
                    28: brace, 44: brace})
    high = pose(-9,-14,0,(-62,-131),(-32,-31))
    clip("Chop", {1: high, 6: high, 12: pose(28,13,0,(-17,-53)),
                  15: pose(30,14,0,(-15,-48)), 25: high})
    clip("Cast", {1: rest, 5: pose(-9,-15,0,(-33,-44),(-86,-92),spread=16),
                  9: pose(7,17,0,(-80,-107)), 14: rest})
    reach = pose(15, 0, 0, (-50,-47), (-26,-35))
    clip("Fish", {1: reach, 28: pose(24,6,0,(-48,-50)), 38: pose(-4,-5,0,(-62,-69),(-67,-72)), 61: reach})
    launch=pose(17,9,-4,(44,-49),(-48,-52),(-62,16),(58,42),spread=12)
    apex=pose(11,-6,2,(-17,28),(-34,-32),(-29,-57),(59,78),spread=45)
    reach_ground=pose(8,-9,5,(-36,8),(-18,-26),(-18,1),(25,39),spread=39)
    compress=pose(27,-4,0,(29,10),(-42,-30),(-43,-32),(75,68),lift=-.162,spread=17)
    clip("Jump",{1:launch,5:pose(13,8,0,(27,-41),(-35,-54),(-69,11),(67,55),spread=25),10:apex})
    clip("Fall",{1:apex,7:reach_ground,17:pose(6,3,0,(-19,21),(-22,-19),(-12,-21),(33,34),spread=56)})
    clip("Land",{1:reach_ground,3:compress,6:pose(13,0,0,(12,10),(-28,-20),(-22,-18),(37,34),lift=-.042),10:rest})
    clip("Brake",{1:pose(-6,9,0,(-23,11),(-28,-40),(-38,3),(23,32),lift=-.123,spread=19),
                  4:pose(2,4,0,(16,5),(-24,-30),(-32,-8),(41,33),lift=-.064,spread=12),9:rest})
    # One hand keeps purchase as the opposing knee rises.
    hold=pose(6,-7,0,(-134,-42),(-31,-105),(-18,-65),(43,101),spread=-15)
    climb=pose(6,7,0,(-42,-134),(-105,-31),(-65,-18),(101,43),spread=-15)
    clip("Climb",{1:hold,7:pose(2,0,0,(-91,-90),(-70,-66),(-48,-52),(61,94),spread=-15),
                  13:climb,19:pose(2,0,0,(-90,-91),(-66,-70),(-52,-48),(94,61),spread=-15),25:hold})
    clip("Vault",{1:hold,4:pose(31,6,0,(-51,-49),(-47,-48),(-76,12),(87,27)),
                  8:pose(39,-3,0,(-12,16),(-25,-34),(-67,-18),(93,48)),12:rest})
    soar=pose(-4,0,0,(-154,-154),(-19,-19),(-8,9),(46,30),spread=-21)
    clip("Glide",{1:soar,13:pose(-6,1,-5,(-154,-154),(-19,-19),(2,-12),(54,44),spread=-21),
                  25:pose(-3,-2,2,(-154,-154),(-19,-19),(12,-6),(28,56),spread=-21),37:soar})
    paddle = pose(49, 12, 0, (-119,25), legs=(-22,19), spread=26)
    clip("Swim", {1:paddle, 10:pose(47,0,0,(-58,-54),legs=(13,-16),knees=(25,17),spread=56),
                  19:pose(49,-12,0,(25,-119),legs=(19,-22),spread=26),
                  28:pose(47,0,0,(-54,-58),legs=(-16,13),knees=(17,25),spread=56), 37:paddle})
    for job, high, low in [
        ('Ledger',pose(9,0,-8,(-20,-28),(-71,-66)),pose(7,4,2,(-24,-23),(-69,-68))),
        ('Trade',pose(3,-5,0,(-7,-33),(-65,-62)),pose(7,4,-7,(-14,-8),(-62,-59))),
        ('Ritual',pose(-2,-6,-3,(-31,-22),(-66,-78)),pose(5,6,8,(-17,-34),(-68,-61))),
        ('Forge',pose(-5,-13,0,(-16,-62),(-52,-65)),pose(12,9,0,(-27,-23),(-62,-55))),
        ('Serve',pose(4,2,0,(-24,-9),(-72,-65)),pose(7,-4,3,(-15,-22),(-63,-58)))]:
        period=34 if job=='Forge' else 66
        clip(job,{1:high,period//2:low,period+1:high})


finish=bpy.data.materials.new('Dyed linen')
finish.use_nodes=True
bsdf=finish.node_tree.nodes.get('Principled BSDF')
bsdf.inputs['Roughness'].default_value=.76
attr=finish.node_tree.nodes.new('ShaderNodeVertexColor')
attr.layer_name='Color'
finish.node_tree.links.new(attr.outputs['Color'],bsdf.inputs['Base Color'])
create_armature()
actors=[]
for name,skin,hair,coat,pants,accent,build,face in cast:
    actors.append(make_actor())
create_animations()
armature.animation_data.action=bpy.data.actions['Idle']
bpy.context.scene.frame_set(1)
for i,actor in enumerate(actors):
    actor.hide_set(i!=0)
    actor.hide_render=i!=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/'source'/'sunwake_cast.blend'))
for actor in actors:
    actor.hide_set(False)
    actor.hide_render=False
bpy.ops.export_scene.gltf(filepath=str(out/'sunwake_cast.glb'),export_format='GLB',
    export_animations=True,export_skins=True,export_vertex_color='ACTIVE',export_apply=True)
