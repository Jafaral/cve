include ../../makedefs

# makefile for cved, the CVE Server
SRC=    server.icn group.icn user.icn general.icn \
	commands.icn defaults.icn portHandler.icn  \
	StateHandler.icn fileTransfer.icn logger.u  \
	sessionConn.icn cved.icn cmdhelp.icn sSceneGr.icn \
	CVESceneGraph.icn utilities.icn services.icn \
	AgentHandler.icn

UFILES= server.u group.u user.u general.u \
	commands.u defaults.u portHandler.u \
	StateHandler.u fileTransfer.u logger.u \
	sessionConn.u cved.u cmdhelp.u sSceneGr.u \
	CVESceneGraph.u utilities.u version.u services.u \
	AgentHandler.u

.SUFFIXES: .icn .u

.icn.u:
	$(UC) $(UFLAGS) $<

all: account_admin create_db cved watchdog 

model: 
	cd ../model && make

account_admin: account_admin.icn commands.u ../defaults.icn
	$(UC) account_admin.icn
	$(COPY) account_admin$(EXE) ../../bin

watchdog: watchdog.icn
	$(UC) watchdog.icn
	$(COPY) watchdog$(EXE) ../../bin

create_db: create_db.icn general.u
	$(UC) -G create_db.icn general.u

cved: model $(UFILES)
	$(UC) -B cved.u version.u sSceneGr.u
	$(COPY) cved$(EXE) ../../bin
#	cd service && make

commands.u: ../commands.icn
	$(UC) -c -u ../commands

fileTransfer.u: ../fileTransfer.icn
	$(UC) -c -u ../fileTransfer

logger.u: ../logger.icn
	$(UC) -c -u ../logger

defaults.u: ../defaults.icn
	$(UC) -c -u ../defaults

version.u: ../version.icn
	$(UC) -c -u ../version

utilities.u: ../utilities.icn
	$(UC) -c -u ../utilities
	$(COPY) utilities.u ..

CVESceneGraph.u: ../CVESceneGraph.icn
	$(UC) -c -u ../CVESceneGraph
	$(COPY) CVESceneGraph.u .. # Copy this to the source file location for linking in cved

services.u: ../services.icn
	$(UC) -c -u ../services
	$(COPY) services.u .. # Copy this to the source file location for linking in cved

user.u: user.icn
	$(UC) -c -u user

sessionConn.u: sessionConn.icn
	$(UC) -c -u sessionConn

group.u: group.icn
	$(UC) -c -u group

general.u: general.icn
	$(UC) -c -u general

cmdhelp.u: ../cmdhelp.icn
	$(UC) -c -u ../cmdhelp

server.u: server.icn
	$(UC) -c -u server

cved.u: cved.icn
	$(UC) -c -u cved

portHandler.u: ../portHandler.icn
	$(UC) -c -u ../portHandler

StateHandler.u: StateHandler.icn
	$(UC) -c -u StateHandler

sSceneGr.u: sSceneGr.icn CVESceneGraph.u
	$(UC) -c -u sSceneGr

AgentHandler.u: AgentHandler.icn
	$(UC) -c -u AgentHandler


zip: $(COMMON) $(SVR) makefile
	zip cved.zip $(COMMON) $(SVR) makefile

clean: 
	$(DEL) $(UFILES) cved watchdog create_db account_admin uniclass.dir uniclass.pag ../../bin/cved ../uniclass.dir ../uniclass.pag tmp.log
	cd service && make clean
	cd ../model && make clean	
