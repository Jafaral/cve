#
# CVE src makefile
#

include ../makedefs

all: utilities.u CVESceneGraph.u services.u fileTransfer.u logger.u commands.u portHandler.u

utilities.u: utilities.icn
	$(UC) -c -u utilities

CVESceneGraph.u: CVESceneGraph.icn defaults.icn
	$(UC) -c -u CVESceneGraph

services.u: services.icn
	$(UC) -c -u services

fileTransfer.u: fileTransfer.icn
	$(UC) -c -u fileTransfer

logger.u: logger.icn
	$(UC) -c -u logger

commands.u: commands.icn
	$(UC) -c -u commands

portHandler.u: portHandler.icn
	$(UC) -c -u portHandler

