# frozen_string_literal: true
# SPDX-License-Identifier: MIT
# Coordinates in mm. Complex numbers represent x + y*i in SVG coordinates.
slot = Float(ARGV.fetch(0, '2.9'), exception: false)
abort 'Usage: ruby generate.rb [slot width: 2.5..3.5 mm]' unless ARGV.size <= 1 && slot&.between?(2.5, 3.5)

def rectangle(x1, y1, x2, y2)
  [Complex(x2, y1), Complex(x2, y2), Complex(x1, y2), Complex(x1, y1)]
end

# Offset each edge outward by 5 mm. Join convex corners with arcs and
# intersect the offset lines at the concave corner below the little finger.
def outline(vertices)
  points = vertices.each_index.flat_map do |i|
    p = vertices[i]
    a = (p - vertices[i - 1]).arg - Math::PI / 2
    b = (vertices[(i + 1) % vertices.size] - p).arg - Math::PI / 2
    turn = Math.atan2(Math.sin(b - a), Math.cos(b - a))
    if turn.negative?
      [p + Complex.polar(5 / Math.cos(turn / 2), a + turn / 2)]
    else
      steps = [(turn * 12 / Math::PI).round, 1].max
      (0..steps).map { |j| p + Complex.polar(5, a + turn * j / steps) }
    end
  end
  points.reverse.rotate(-1)
end

def both(p)
  [p + 6 - 2i, 324 - p.conj - 2i]
end

def paired(polygons)
  polygons.flat_map { |polygon| polygon.map { |p| both(p) }.transpose }
end

def export(name, width, height, profiles, holes = [])
  svg = [%(<svg xmlns="http://www.w3.org/2000/svg" width="#{width}mm" height="#{height}mm" viewBox="0 0 #{width} #{height}">),
         '<g fill="none" stroke="#ff0000" stroke-width="0.1">']
  dxf = [0,'SECTION',2,'HEADER',9,'$ACADVER',1,'AC1015',9,'$INSUNITS',70,4,0,'ENDSEC',0,'SECTION',2,'ENTITIES']
  holes.each do |p|
    svg << format('<circle cx="%.3f" cy="%.3f" r="1.1"/>', p.real, p.imag)
    dxf.concat [0,'CIRCLE',100,'AcDbEntity',8,0,62,1,100,'AcDbCircle',
                10,p.real.round(3),20,(height-p.imag).round(3),40,1.1]
  end
  profiles.each do |poly|
    pts = poly.map { |p| [p.real.to_f.round(3), p.imag.to_f.round(3)] }
    raise 'Profile outside sheet' unless pts.all? { |x,y| x.between?(0,width) && y.between?(0,height) }
    svg << %(<polygon points="#{pts.map { |pt| pt.join(',') }.join(' ')}"/>)
    dxf.concat [0,'LWPOLYLINE',100,'AcDbEntity',8,0,62,1,100,'AcDbPolyline',90,pts.size,70,1]
    pts.each { |x,y| dxf.concat [10,x,20,(height-y).round(3)] }
  end
  File.write(File.join(__dir__, "#{name}.svg"), (svg << '</g></svg>').join("\n") + "\n")
  File.write(File.join(__dir__, "#{name}.dxf"), (dxf + [0,'ENDSEC',0,'EOF']).join("\n") + "\n")
end

# Reuse the five PCB mounting holes from the left half of the shared tray.
tray = File.read(File.join(__dir__, '../layered/tray.svg'))
pcb_centres = tray.scan(/<circle cx="([\d.]+)" cy="([\d.]+)" r="1\.1"/)
abort 'Expected ten PCB holes in tray.svg' unless pcb_centres.size == 10
holes = pcb_centres.first(5).flat_map { |x,y| both(Complex(x.to_f - 5, y.to_f + 3.5)) }
corners = [4+20i, 76+12i, 152+20i, 152+89i, 133+119i, 74+104i, 63+90i, 4+90i]
base = outline(corners)
edges = (corners + [corners.first]).each_cons(2).to_a
edges[1][1] = 123+17i # USB
edges[2][1] = 152+64i # TRRS
edges[3][0] = 152+85i

walls = []
slots = []
parts = edges.map do |a,b|
  unit = (b-a) / (b-a).abs
  width = ((b-a).abs - 5).round(3)
  place = ->(p) { a + (2.5 + p) * unit }
  walls << rectangle(0,-1.5,width,1.5).map(&place)
  centres = width < 20 ? [width / 2] : [width * 0.24, width * 0.76]
  panel = [Complex(width,9), Complex(width,0), 0i, 9i]
  centres.each do |x|
    slots << rectangle(x-4,-slot/2,x+4,slot/2).map(&place)
    panel.concat [x-4+9i, x-4+12i, x+4+12i, x+4+9i]
  end
  centres.size == 2 ? panel.rotate(1) : panel
end

export('base',330,127,paired(slots + [base]),holes)
layout = []
[[0,1,2],[3,4,5],[6,7]].each_with_index do |row,i|
  offset = Complex(4,4+16*i)
  row.each do |j|
    layout << parts[j].map { |p| p + offset }
    offset += parts[j].first.real + 4
  end
end
export('walls',166,52,layout)
samples = [2.7,2.8,2.9,3.0,3.1].each_with_index.map do |w,i|
  rectangle(9+16*i,13-w/2,17+16*i,13+w/2)
end
export('test',90,42,samples + [rectangle(4,4,86,22), parts[5].map { |p| p+4+26i }])

view = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 330 127" width="990" height="381">']
[[[base],'#f6dfb6'],[walls,'#925536'],[slots,'#38251e']].each do |shapes,color|
  paired(shapes).each do |shape|
    coords = (shape + [shape.first]).map { |p| format('%.2f,%.2f',p.real,p.imag) }
    view << %(<polygon fill="#{color}" points="#{coords.join(' ')}"/>)
  end
end
holes.each do |p|
  view << %(<circle cx="#{p.real}" cy="#{p.imag}" r="1.1" fill="#614536"/>)
end
labels = [41+29i,97+25i,141+45i,131+93i,99+98i,77+89i,36+80i,15+54i]
labels.each_with_index do |point,i|
  both(point).each do |p|
    view << %(<text x="#{p.real.to_f}" y="#{p.imag.to_f}" fill="#56301f" font-size="6" text-anchor="middle">#{('A'.ord+i).chr}</text>)
  end
end
File.write(File.join(__dir__, 'layout.svg'), (view << '</svg>').join("\n") + "\n")
