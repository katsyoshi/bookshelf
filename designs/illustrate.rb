# frozen_string_literal: true
# SPDX-License-Identifier: MIT
# Orthographic assembly views. Input is the simple SVG subset used by our generators.
Dir.chdir(__dir__)
CORNE = 'corne-cherry-v3'

def sheet(path, width, height, content)
  File.write(path, <<~SVG)
    <svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="#{width*4}" height="#{height*4}" viewBox="0 0 #{width} #{height}">
    <rect width="100%" height="100%" rx="6" fill="#f8f5ee"/>
    <g stroke="#60391e" stroke-width=".45" stroke-linejoin="round">
    #{content.join("\n")}
    </g></svg>
  SVG
end

def shapes(path)
  File.read("#{CORNE}/#{path}.svg").scan(/points="([^"]+)"/).map do |match|
    match.first.split.map { |pair| pair.split(',').map(&:to_f) }
  end
end

def left(path)
  shapes(path).select { |poly| poly.all? { |x,_| x < 165 } }
end

def holes(path)
  File.read("#{CORNE}/#{path}.svg").scan(/cx="([\d.]+)" cy="([\d.]+)"/).map { |p| p.map(&:to_f) }.select { |x,_| x < 165 }
end

def polygons(parts)
  parts.map { |p| %(<polygon points="#{p.map { |xy| xy.join(',') }.join(' ')}"/>) }.join("\n")
end

def draw(kind, gap)
  tabbed = kind == 'tabbed'
  frame = kind == 'frame'
  source = tabbed ? 'tabbed/base' : 'layered/tray'
  slots = left(source)
  base = slots.pop
  mounts = holes('layered/rim')
  walls = tabbed ? left('tabbed/layout')[1,8] : left('layered/rim')
  raise 'Unexpected base geometry' unless holes(source).length == (tabbed ? 5 : 13)
  raise 'Unexpected rim geometry' unless mounts.size == 8 && walls.size == (tabbed ? 8 : 2)

  height = gap.zero? ? 112 : 112 + gap * (tabbed ? 1 : frame ? 2 : 3)
  out = [%(<g transform="translate(62 #{height-94})">)]
  # Define the horizontal sections once, then stack at 0.5 mm intervals.
  layer = lambda do |id, faces, marks, z, thickness, color|
    out << %(<defs><g id="#{id}">#{polygons(faces)}</g></defs>)
    (0...2*thickness).each do |step|
      out << %(<use xlink:href="##{id}" transform="matrix(.95 .22 -.48 .43 0 #{-z-step*0.5})" fill="#ae7141"/>)
    end
    out << %(<g transform="matrix(.95 .22 -.48 .43 0 #{-z-thickness})"><use xlink:href="##{id}" fill="#{color}"/><g fill="#293e40">#{marks}</g></g>)
  end
  dots = ->(points) { points.map { |x,y| %(<circle cx="#{x}" cy="#{y}" r="1.45"/>) }.join }
  layer.call('base',[base],dots.call(holes(source))+polygons(slots),0,3,'#efcf99')
  guides = tabbed ? slots.map { |p| p.transpose.map { |v| v.sum/v.size } } : mounts
  unless gap.zero?
    guides.each do |x,y|
      u = 0.95*x-0.48*y
      v = 0.22*x+0.43*y-3
      out << %(<path d="M#{u} #{v}v-#{height-112+(tabbed ? -3 : 6)}" stroke="#14766b" stroke-width=".8" stroke-dasharray="2 2"/>)
    end
  end
  if tabbed
    panel = shapes('tabbed/walls').first
    depth = panel.map(&:last).minmax
    raise 'Unexpected panel height' unless depth.last-depth.first == 12
    layer.call('tabs',slots,'',gap,3,'#ce9055') unless gap.zero?
    layer.call('walls',walls,'',3+gap,9,'#e3af6e')
  elsif frame
    strip = File.read("#{CORNE}/frame/bars.svg").match(/<rect [^>]*width="([\d.]+)" height="([\d.]+)"/)
    r = (strip[1].to_f/4+0.8)/2
    h = Integer(strip[2])
    posts = mounts.map { |x,y| [[x-r,y-r],[x+r,y-r],[x+r,y+r],[x-r,y+r]] }
    layer.call('posts',posts,dots.call(mounts),3+gap,h,'#5ab4a4')
    layer.call('rim',walls,dots.call(mounts),3+h+2*gap,3,'#edba7c')
  else
    3.times { |i| layer.call("rim#{i}",walls,dots.call(mounts),(3+gap)*(i+1),3,'#edba7c') }
  end
  out << '</g>'
  name = gap.zero? ? 'assembled' : 'exploded'
  sheet("#{CORNE}/#{kind}/#{name}.svg",226,height,out)
end

{'layered'=>36,'frame'=>48,'tabbed'=>60}.each do |kind,gap|
  draw(kind,0)
  draw(kind,gap)
end

# The four bookstand paths are in sheet coordinates. Move their bottom
# corners to the front-left origin of each standing panel.
paths = File.read('bookstand.svg').scan(/ d="([^"]+)"/).flatten
raise 'Expected four bookstand panels' unless paths.size == 4
out = []
[[2,'1 .24 0 1 80.9 165.2',5,260],[0,'.42 -.24 0 1 33.7 208.4',5,155],
 [1,'.42 -.24 0 1 173.7 242',175,155],[3,'1 .24 0 1 26.3 196.4',5,295]].each do |i,m,x,y|
  out << %(<path transform="matrix(#{m}) translate(-#{x} -#{y})" d="#{paths[i]}" fill="#{i < 2 ? '#d9a467' : '#f0cd92'}" stroke-width="2"/>)
end
sheet('bookstand/assembled.svg',272,260,out)
