include ../../makedefs

# makefile for cved, the CVE Server
SRC=    server.icn group.icn user.icn general.icn \
	StateHandler.icn  \
	sessionmc.icn sessionConn.icn cved.icn sSceneGr.icn \
	services.icn \
	AgentHandler.icn

UFILES= server.u group.u user.u general.u \
	StateHandler.u \
	sessionmc.u sessionConn.u cved.u sSceneGr.u \
	AgentHandler.u

SHARED=	../SceneGraph.u ../utilities.u ../services.u ../fileTransfer.u ../logger.u ../commands.u ../portHandler.u ../version.u ../cmdhelp.u ../groups.u

MODEL= 	../model/Opening.u ../model/Chair.u ../model/Table.u \
	../model/Room.u ../model/Computer.u ../model/Printer.u \
	../model/Pen.u ../model/Door.u ../model/Book.u ../model/Box.u \
	../model/Obstacle.u ../model/Table.u ../model/Wall.u \
	../model/TiledWall.u ../model/Windowblinds.u  ../model/WhiteBoard.u \
	../model/ToolsUtilities.u ../model/CVEBuilder.u ../model/Ramp.u \
	../model/EchoActor.u ../model/GCActor.u ../model/Elevator.u \
	../model/MarkovActor.u ../model/ScheduleActor.u


.SUFFIXES: .icn .u

.icn.u:
	$(UC) $(UFLAGS) $<

all: account_admin create_db cved watchdog 

$(SHARED): shared

shared:
	cd .. && make

model: 
	cd ../model && make

account_admin: shared account_admin.icn ../defaults.icn
	$(UC) account_admin.icn ../commands.u
	$(COPY) account_admin$(EXE) ../../bin

watchdog: shared watchdog.icn
	$(UC) watchdog.icn ../commands.u ../logger.u
	$(COPY) watchdog$(EXE) ../../bin

create_db: create_db.icn general.u
	$(UC) -G create_db.icn general.u

cved: shared model $(UFILES) $(MODEL)
	$(UC) -o cved $(UFILES) $(MODEL) $(SHARED)
	$(COPY) cved$(EXE) ../../bin
#	cd service && make

user.u: user.icn
	$(UC) -c -u user

sessionConn.u: sessionConn.icn
	$(UC) -c -u sessionConn

group.u: group.icn
	$(UC) -c -u group

general.u: general.icn
	$(UC) -c -u general

server.u: server.icn
	$(UC) -c -u server

cved.u: cved.icn
	$(UC) -c -u cved

StateHandler.u: StateHandler.icn
	$(UC) -c -u StateHandler

sSceneGr.u: sSceneGr.icn ../SceneGraph.u
	IPATH=.. $(UC) -c -u sSceneGr

../SceneGraph.u: ../SceneGraph.icn
	cd .. && make

AgentHandler.u: AgentHandler.icn
	$(UC) -c -u AgentHandler


zip: $(COMMON) $(SVR) makefile
	zip cved.zip $(COMMON) $(SVR) makefile

clean: 
	$(DEL) $(UFILES) cved watchdog create_db account_admin uniclass.dir uniclass.pag ../../bin/cved ../uniclass.dir ../uniclass.pag tmp.log
	cd service && make clean
	cd ../model && make clean	
