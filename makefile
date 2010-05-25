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
	cd src/common && make
	cd src/model && make
	cd src/ide && make
	cd src/npc && make
	cd src/client && make
	cd src/server && make

makedefs:
	./configure

zip:
	-$(DEL) cve.zip
	zip cve.zip  makefile configure README makedefs.in
	zip cve.zip  src/common/*.icn src/common/makefile src/*/*.icn src/*/makefile
	zip -r cve.zip src/server/service
	zip -r cve.zip dat
	-zip cve.zip  bin/plink.exe bin/nsh$(EXE)
	zip cve.zip bin/start-cved bin/stop-cved

unidoc:
	UniDoc src/*/icn src/*/*.icn

unibook: unidoc
	unibook

clean:
	cd src/common && make clean
	cd src/model && make clean
	cd src/npc && make clean
	cd src/client && make clean
	cd src/ide && make clean
	cd src/server && make clean
