# gtk-slider.py <3|4> <out.png> <index to hold>...    (started by gtk-slider.sh)
# GTK sliders with the pressed look. Order of the sliders: 0 plain, 1 marks below, 2 marks above, 3 inverted,
# 4 right-to-left, 5 no fill, 6 disabled, 7 at rest, 8 vertical, 9 vertical inverted, 10 vertical at rest.
# GTK 3 gets a real press event, so only one slider can be held at a time; GTK 4 gets the CSS state.
import sys, gi
V,out=sys.argv[1:3]; HOLD=[int(i) for i in sys.argv[3:]]; gi.require_version('Gtk',V+'.0'); from gi.repository import Gtk,Gdk,GLib
if V=='3': Gtk.init([])
else: Gtk.init()
box=Gtk.Grid(column_spacing=24,row_spacing=10); box.set_property('margin-start',20); box.set_property('margin-end',20); box.set_property('margin-top',16); box.set_property('margin-bottom',16)
held=[]
def scale(o,marks,state):
    s=Gtk.Scale.new_with_range(o,0,100,1); s.set_value(55); s.set_draw_value(False)
    if o==Gtk.Orientation.HORIZONTAL: s.set_size_request(190,-1)
    else: s.set_size_request(-1,120)
    if marks:
        for i in range(0,101,10): s.add_mark(i,marks,None)
    if state==1: held.append(s)
    if state==2: s.set_sensitive(False)
    return s
P=Gtk.PositionType; HO,VE=Gtk.Orientation.HORIZONTAL,Gtk.Orientation.VERTICAL
every=[]
def put(o,marks,c,r,h=1,inverted=False,rtl=False,fill=True,on=True):
    s=scale(o,marks,0 if on else 2); s.set_inverted(inverted); s.set_has_origin(fill)
    if rtl: s.set_direction(Gtk.TextDirection.RTL)
    box.attach(s,c,r,1,h); every.append(s)
for c,m in enumerate((None,P.BOTTOM,P.TOP)): put(HO,m,c,0)                     # 0 1 2
put(HO,None,0,1,inverted=True); put(HO,None,1,1,rtl=True); put(HO,None,2,1,fill=False)   # 3 4 5
put(HO,None,0,2,on=False); put(HO,P.BOTTOM,1,2)                                # 6 7 (7 stays at rest)
put(VE,None,3,0,3); put(VE,None,4,0,3,inverted=True); put(VE,None,5,0,3)       # 8 9 10 (10 stays at rest)
held[:]=[every[i] for i in HOLD]
def kids(w):
    c=w.get_first_child()
    while c: yield c; c=c.get_next_sibling()
def find(w,name):
    if w.get_css_name()==name: return w
    for k in kids(w):
        f=find(k,name)
        if f: return f
if V=='3':
    win=Gtk.Window(); win.add(box); win.show_all()
    def press(*a):
        for s in held:
            r=s.get_range_rect(); lo,hi=s.get_slider_range(); mid=(lo+hi)/2; v=s.get_orientation()==Gtk.Orientation.VERTICAL; al=s.get_allocation()
            x,y=((r.x+r.width/2),mid) if v else (mid,r.y+r.height/2)
            # the range listens on its own input-only window, not on the window of its parent
            px,py=al.x+x,al.y+y
            kids=[c for c in s.get_window().get_children() if c.is_visible() and 0<=px-c.get_position()[0]<c.get_width() and 0<=py-c.get_position()[1]<c.get_height()]
            print('event windows',len(kids))
            for c in kids:
                e=Gdk.Event.new(Gdk.EventType.BUTTON_PRESS); g=e.button; g.window=c; g.send_event=True; g.x=al.x+x-c.get_position()[0]; g.y=al.y+y-c.get_position()[1]; g.button=1; g.time=1
                e.set_device(Gdk.Display.get_default().get_default_seat().get_pointer()); Gtk.main_do_event(e)
            print('active',bool(s.get_state_flags()&Gtk.StateFlags.ACTIVE),s.get_value())
        GLib.timeout_add(260,shot)          # the CSS transition of the theme
    def shot():
        import cairo
        a=win.get_allocation(); sf=cairo.ImageSurface(cairo.FORMAT_ARGB32,a.width*3,a.height*3); sf.set_device_scale(3,3); win.draw(cairo.Context(sf)); sf.write_to_png(out); Gtk.main_quit()
    win.connect_after('map-event',lambda *a:GLib.idle_add(press) and False); Gtk.main()
else:
    loop=GLib.MainLoop(); win=Gtk.Window(); win.set_child(box); win.set_decorated(False)
    def ready():
        if not win.get_width(): return True
        for s in held: find(s,'slider').set_state_flags(Gtk.StateFlags.ACTIVE,False)
        GLib.timeout_add(260,shot); return False
    def shot():
        p=Gtk.WidgetPaintable.new(win); sn=Gtk.Snapshot(); sn.scale(3,3); p.snapshot(sn,win.get_width(),win.get_height())
        win.get_native().get_renderer().render_texture(sn.to_node(),None).save_to_png(out); loop.quit()
    win.connect('map',lambda *a:GLib.timeout_add(10,ready)); win.present(); loop.run()
