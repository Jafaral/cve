include makedefs

COMMON= commands.icn

COMMONU= commands.u

GIF=wall2.gif walltest.gif whiteboard.gif

CLIENT=unicron.icn session.icn world.icn cve.icn

OBJ=unicron.u session.u world.u cve.u

SVR=unicrond.icn user.icn

SOBJ=unicrond.u user.u

.SUFFIXES: .icn .u

.icn.u:
	$(UC) $(UFLAGS) $<

all: subdirs

subdirs:
	cd src/model && make
	cd src/ide && make
	cd src/npc && make
	cd src/client && make
	cd src/server && make

zip:
	-$(DEL) view.zip
	zip view.zip  makefile configure README makedefs.in
	zip view.zip  src/*.icn src/makefile src/*/*.icn src/*/makefile
	zip -r view.zip src/server/service
	zip -r view.zip dat
	zip view.zip  bin/plink.exe bin/nsh$(EXE)

clean:
	cd src && make clean
	cd src/model && make clean
	cd src/npc && make clean
	cd src/client && make clean
	cd src/ide && make clean
	cd src/server && make clean
