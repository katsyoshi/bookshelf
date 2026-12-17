"""Generate millimetre cut files. Python 3.10+, shapely 2, ezdxf 1."""
from pathlib import Path
from itertools import combinations
from math import hypot
import xml.etree.ElementTree as ET
import sys
import ezdxf
from shapely import Polygon, Point, box
from shapely.affinity import affine_transform, translate

slot = float(sys.argv[1]) if len(sys.argv)>1 else 2.9
assert 2.5 <= slot <= 3.5
root = Path(__file__).resolve().parent
holes = [(float(c.get('cx'))-5,float(c.get('cy'))+3.5)
         for c in ET.parse(root.parent/'tray.svg').getroot()[0]
         if c.get('r')=='1.1'][:5]
assert len(holes)==5
corners = [(4,20),(76,12),(152,20),(152,89),(133,119),(74,104),(63,90),(4,90)]
base = Polygon(corners).buffer(5,quad_segs=6)
edges = [(corners[0],corners[1]),(corners[1],(123,17)),
         (corners[2],(152,64)),((152,85),corners[4]),
         *zip(corners[4:],corners[5:]+corners[:1])]
walls,slots,parts = [],[],[]
for a,b in edges:
    dx,dy=b[0]-a[0],b[1]-a[1]
    length=hypot(dx,dy)
    u,v=dx/length,dy/length
    w=round(length-5,3)
    def place(p):
        return affine_transform(p,[u,-v,v,u,a[0]+2.5*u,a[1]+2.5*v])
    walls.append(place(box(0,-1.5,w,1.5)))
    part=box(0,0,w,9)
    for x in ([w/2] if w<20 else [w*.24,w*.76]):
        slots.append(place(box(x-4,-slot/2,x+4,slot/2)))
        part=part.union(box(x-4,9,x+4,12))
    parts.append(part)
for group in (walls,slots+[Point(h).buffer(1.1) for h in holes]):
    assert all(base.contains(g) for g in group)
    assert all(a.disjoint(b) for a,b in combinations(group,2))
assert min(base.boundary.distance(s) for s in slots)>2
for p in walls:
    assert p.disjoint(box(123,0,146,28)) and p.disjoint(box(145,64,170,84))
print(base.bounds,[round(p.bounds[2],2) for p in parts])

def export(name,width,height,profiles,drills=()):
    svg=[f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}mm" height="{height}mm" viewBox="0 0 {width} {height}">',
         '<g fill="none" stroke="#ff0000" stroke-width="0.1">']
    d=[0,'SECTION',2,'HEADER',9,'$ACADVER',1,'AC1015',9,'$INSUNITS',70,4,0,'ENDSEC',0,'SECTION',2,'ENTITIES']
    for x,y in drills:
        svg.append(f'<circle cx="{x:.3f}" cy="{y:.3f}" r="1.1"/>')
        d.extend([0,'CIRCLE',100,'AcDbEntity',8,0,62,1,100,'AcDbCircle',10,round(x,3),20,round(height-y,3),40,1.1])
    for p in profiles:
        assert box(0,0,width,height).contains(p)
        pts=[(round(x,3),round(y,3)) for x,y in list(p.exterior.coords)[:-1]]
        assert Polygon(pts).is_valid
        svg.append('<polygon points="'+' '.join(f'{x},{y}' for x,y in pts)+'"/>')
        d.extend([0,'LWPOLYLINE',100,'AcDbEntity',8,0,62,1,100,'AcDbPolyline',90,len(pts),70,1])
        for x,y in pts:
            d.extend([10,x,20,round(height-y,3)])
    (root/(name+'.svg')).write_text('\n'.join(svg+['</g></svg>','']))
    path=root/(name+'.dxf')
    path.write_text('\n'.join(map(str,d+[0,'ENDSEC',0,'EOF',''])))
    doc=ezdxf.readfile(path)
    assert not doc.audit().errors and len(doc.modelspace())==len(profiles)+len(drills)

def both(p):
    return [translate(p,6,-2),affine_transform(p,[-1,0,0,1,324,-2])]
export('base',330,127,[q for p in slots+[base] for q in both(p)],
       [q.coords[0] for h in holes for q in both(Point(h))])
layout=[]
for i,row in enumerate([[0,1,2],[3,4,5],[6,7]]):
    x=4
    for j in row:
        layout.append(translate(parts[j],x,4+16*i))
        x+=parts[j].bounds[2]+4
assert all(a.distance(b)>3.9 for a,b in combinations(layout,2))
export('walls',166,52,layout)
export('test',90,42,[box(x-4,13-w/2,x+4,13+w/2) for x,w in zip([13,29,45,61,77],[2.7,2.8,2.9,3,3.1])]+[box(4,4,86,22),translate(parts[5],4,26)])
view=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 330 127" width="990" height="381">']
for shape,color in [(base,'#f6dfb6')]+[(p,'#925536') for p in walls]+[(p,'#38251e') for p in slots]:
    for q in both(shape):
        view.append('<polygon fill="'+color+'" points="'+' '.join(f'{x:.2f},{y:.2f}' for x,y in q.exterior.coords)+'"/>')
for h in holes:
    for q in both(Point(h)):
        view.append(f'<circle cx="{q.x}" cy="{q.y}" r="1.1" fill="#614536"/>')
for letter,(x,y) in zip('ABCDEFGH',[(41,29),(97,25),(141,45),(131,93),(99,98),(77,89),(36,80),(15,54)]):
    for q in both(Point(x,y)):
        view.append(f'<text x="{q.x}" y="{q.y}" fill="#56301f" font-size="6" text-anchor="middle">{letter}</text>')
(root/'layout.svg').write_text('\n'.join(view+['</svg>','']))
