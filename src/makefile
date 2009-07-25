#
# CVE src makefile
#

include ../makedefs

SRCU= utilities.u SceneGraph.u services.u fileTransfer.u logger.u commands.u portHandler.u cmdhelp.u version.u

all: $(SRCU)

utilities.u: utilities.icn
	$(UC) -c -u utilities

SceneGraph.u: SceneGraph.icn defaults.icn
	$(UC) -c -u SceneGraph

services.u: services.icn
	$(UC) -c -u services

fileTransfer.u: fileTransfer.icn
	$(UC) -c -u fileTransfer

logger.u: logger.icn
	$(UC) -c -u logger

commands.u: commands.icn
	$(UC) -c -u commands

cmdhelp.u: cmdhelp.icn
	$(UC) -c -u cmdhelp

portHandler.u: portHandler.icn
	$(UC) -c -u portHandler

version.u: version.icn
	$(UC) -c -u version

clean:
	$(DEL) $(SRCU) uniclass.*
