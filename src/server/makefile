include ../../makedefs

# makefile for unicrond, the Unicron Server
SRC=    server.icn group.icn user.icn general.icn \
	commands.icn defaults.icn portHandler.icn  \
	StateHandler.icn fileTransfer.icn logger.u  \
	sessionConn.icn unicrond.icn cmdhelp.icn ServerCVESceneGraph.icn \
	CVESceneGraph.icn utilities.icn services.icn \
	AgentHandler.icn

UFILES= server.u group.u user.u general.u \
	commands.u defaults.u portHandler.u \
	StateHandler.u fileTransfer.u logger.u \
	sessionConn.u unicrond.u cmdhelp.u ServerCVESceneGraph.u \
	CVESceneGraph.u utilities.u version.u services.u \
	AgentHandler.u

.SUFFIXES: .icn .u

.icn.u:
	$(UC) $(UFLAGS) $<

all: model account_admin create_db unicrond watchdog 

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

unicrond: $(UFILES)
	$(UC) -B unicrond.u version.u
	$(COPY) unicrond$(EXE) ../../bin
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
	$(COPY) CVESceneGraph.u .. # Copy this to the source file location for linking in unicrond

services.u: ../services.icn
	$(UC) -c -u ../services
	$(COPY) services.u .. # Copy this to the source file location for linking in unicrond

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

unicrond.u: unicrond.icn
	$(UC) -c -u unicrond

portHandler.u: ../portHandler.icn
	$(UC) -c -u ../portHandler

StateHandler.u: StateHandler.icn
	$(UC) -c -u StateHandler

ServerCVESceneGraph.u: ServerCVESceneGraph.icn CVESceneGraph.u
	$(UC) -c -u ServerCVESceneGraph

AgentHandler.u: AgentHandler.icn
	$(UC) -c -u AgentHandler


zip: $(COMMON) $(SVR) makefile
	zip unicrond.zip $(COMMON) $(SVR) makefile

clean: 
	$(DEL) $(UFILES) unicrond watchdog create_db account_admin uniclass.dir uniclass.pag ../../bin/unicrond ../uniclass.dir ../uniclass.pag tmp.log
	cd service && make clean
	cd ../model && make clean	
