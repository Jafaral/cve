#
# makefile for CVE as a web page
#
# "make web" at the top makes index.html, one file that a browser opens from
# a disk or a web server.  It takes a Unicon that was configured with
# --enable-web, and ffmpeg to pack the sounds.
#
include ../../makedefs

PAGE=index.html

# only what the page shows: the model of the University of Idaho with its
# cleaned pictures, and no accounts of a server
TEXTURES=$(addprefix dat/uidaho/textures/, 126.gif 128.gif 211.gif \
	auditorium.gif celing.gif clock.gif exit.gif jeb025floor.gif \
	jeb025wall.gif printer_room_shredder.gif set.gif whiteboard2.gif \
	texture_coord.info)
# the people
FIGURES=$(addprefix dat/3dmodels/, $(notdir $(wildcard ../../dat/3dmodels/*.glb)))
DATA=dat/config.cve dat/commands.info dat/uidaho/model.dat \
	dat/uidaho/roomdat dat/uidaho/edgedat $(TEXTURES) \
	dat/looks/colors.dat dat/looks/surface.glsl dat/looks/sky.glsl \
	dat/looks/wind.glsl dat/looks/frame.glsl \
	dat/looks/sounds dat/looks/uidaho dat/looks/figures.dat \
	$(FIGURES) \
	dat/3dmodels/robot.x dat/textures/smily.gif dat/textures/one.gif \
	dat/textures/two.gif \
	dat/users/guest/guest.avt dat/users/guest/guest.gif

all: $(PAGE)

$(PAGE): cve.html finish head.html body.html
	./finish cve.html $(PAGE) head.html body.html

# unicon packs files by the names that the program opens, so dat is here
cve.html: ../client/nsh.cmd makefile $(addprefix ../../, $(DATA))
	-rm -rf dat
	(cd ../.. && tar cf - $(DATA)) | tar xf -
	cd ../client && make page

finish: finish.icn
	$(UC) -s -u finish

clean:
	-rm -rf $(PAGE) cve.html finish dat
