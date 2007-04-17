include ../../makedefs

# makefile for nsh, the NMSU New Science Hall

UFILES= nsh.u nsh-world.u amaker.u avatar.u session.u commands.u voip.u \
	nshdlg.u logger.u fileTransfer.u texture.u portHandler.u \
	ClientSceneGraph.u dispatch.u subwin3d.u CVESceneGraph.u cmdhelp.u \
	utilities.u CourseTabItem.u Moodle.u dehtml.u  ProjectMenubar.u \
	services.u version.u mapimage.u penguin.u dog.u

#../ide/ConfigureOptions

IDE=    ../ide/buffertabset.u ../ide/buffertabitem.u ../ide/classbrowser.u \
	../ide/collaborativeEditableTextList.u ../ide/CProjEditor.u \
	../ide/newCProject.u ../ide/newJProject.u ../ide/newUProject.u \
	../ide/hfiledialog.u ../ide/definitions.u ../ide/IDE.u ../ide/imgs.u \
	../ide/utags.u ../ide/fontdialog.u

MODEL= 	../model/Opening.u ../model/Chair.u ../model/Table.u \
	../model/Room.u ../model/Computer.u \
	../model/Pen.u ../model/Door.u ../model/Book.u ../model/Box.u \
	../model/Obstacle.u ../model/Table.u ../model/Wall.u \
	../model/TiledWall.u ../model/Windowblinds.u  ../model/WhiteBoard.u \
	../model/ToolsUtilities.u ../model/CVEBuilder.u ../model/Ramp.u

SRC= nsh.icn nsh-world.icn avatar.icn session.icn voip.icn nshdlg.icn \
	logger.icn fileTransfer.icn texture.icn portHandler.icn \
	ClientSceneGraph.icn dispatch.icn subwin3d.icn CVESceneGraph.icn \
	cmdhelp.icn utilities.icn CourseTabItem.icn Moodle.icn dehtml.icn \
	ProjectMenubar.icn mapimage.icn ../services.icn penguin.icn dog.icn

exes: model ide nsh.cmd view 

model: 
	cd ../model && make

ide: 
	cd ../ide && make

mapimage.u: mapimage.icn
	$(UC) -c -u mapimage

Moodle.u: nshdlg.icn Moodle.icn
	$(UC) -c -u Moodle

CourseTabItem.u: nshdlg.icn CourseTabItem.icn
	$(UC) -c -u CourseTabItem

textest: textest.u texture.u logger.u commands.u
	$(UC) -G textest

textest.u: textest.icn
	$(UC) -c -u textest.icn

nsh.cmd: $(UFILES) $(MODEL) $(IDE)
	$(UC) -Z -G -o nsh.cmd nsh.u mapimage.u
	$(COPY) nsh.cmd ../../bin

view: view.u logindlg.u amaker.u commands.u logger.u portHandler.u session.u CourseTabItem.u Moodle.u version.u
	$(UC) -G view.u logindlg.u amaker.u commands.u session.u Moodle.u CourseTabItem.u version.u
	-$(COPY) view$(EXE) ../../bin

view.u: view.icn
	$(UC) -c -u view

voip.u: voip.icn
	$(UC) -c -u voip.icn

nshdlg.u: nshdlg.icn Moodle.icn CourseTabItem.icn
	$(UC) -c -u -DNSH nshdlg

IDE.u: IDE.icn
	$(UC) -c -u ../ide/IDE

ProjectMenubar.u: ProjectMenubar.icn 
	$(UC) -c -u ProjectMenubar

cmdhelp.u: ../cmdhelp.icn
	$(UC) -c -u ../cmdhelp

dispatch.u: dispatch.icn
	$(UC) -c -u dispatch

subwin3d.u: subwin3d.icn
	$(UC) -c -u subwin3d

texture.u: texture.icn
	$(UC) -c -u texture

logindlg.u: logindlg.icn
	$(UC) -c -u logindlg

#newuser.u: newuser.icn
#	$(UC) -c -u newuser

commands.u: ../commands.icn
	$(UC) -c -u ../commands

portHandler.u: ../portHandler.icn
	$(UC) -c -u ../portHandler

session.u: session.icn
	$(UC) -c -u session

utilities.u: ../utilities.icn
	$(UC) -c -u ../utilities
	$(COPY) utilities.u ..

CVESceneGraph.u: ../CVESceneGraph.icn
	$(UC) -c -u ../CVESceneGraph
	$(COPY) CVESceneGraph.u .. # Copy this to the source file location for linking in nsh.cmd

services.u: ../services.icn
	$(UC) -c -u ../services
	$(COPY) services.u ..      # Copy this to the source file location for linking in nsh.cmd

avatar.u: avatar.icn
	$(UC) -c -u avatar

MapImage.u: MapImage.icn
	$(UC) -c -u MapImage

nsh-world.u: nsh-world.icn ../defaults.icn 
	$(UC) -c -u nsh-world

nsh.u: nsh.icn
	$(UC) -c -u nsh

dehtml.u: dehtml.icn
	$(UC) -c -u dehtml

dehtml.icn:
	cvs update dehtml.icn

fileTransfer.u: ../fileTransfer.icn
	$(UC) -c -u ../fileTransfer

logger.u: ../logger.icn
	$(UC) -c -u ../logger

ClientSceneGraph.u: ClientSceneGraph.icn CVESceneGraph.u
	$(UC) -c -u ClientSceneGraph

dog.u: dog.icn 
	$(UC) -c -u dog

dog.icn:
	cvs update dog.icn

penguin.u: penguin.icn 
	$(UC) -c -u penguin

penguin.icn:
	cvs update penguin.icn

zip:
	zip view-client.zip $(SRC) makefile view.icn

clean:
	$(DEL) $(UFILES) nsh.cmd uniclass.dir uniclass.pag ../../bin/nsh.cmd ../uniclass.dir ../uniclass.pag view view.u logindlg.u amaker.u portHandler.u Moodle.u CourseTabItem.u  ProjectMenubar.u
	cd ../model && make clean

#amaker.u: amaker.icn
#	$(UC) -c amaker

#amaker.cmd:
#	$(UC) -o amaker.cmd amaker.u
#	$(COPY) amaker.cmd ../../bin

amaker.u: amaker.icn
	unicon -c amaker

version.u: ../version.icn
	$(UC) -c -u ../version
