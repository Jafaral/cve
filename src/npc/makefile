include ../../makedefs

UFILES= vertex.u quest.u npc.u qWizarddlg.u qWizardContentdlg.u questbuilder.u

SRC= vertex.icn quest.icn npc.icn qWizarddlg.icn qWizardContentdlg.icn \
	 questbuilder.icn

exes: vertex questbuilder

vertex: vertex.icn npc.u quest.u
	$(UC) -G vertex npc.u quest.u
	cp vertex ../../bin

questbuilder:  quest.u qWizarddlg.u qWizardContentdlg.u questbuilder.icn
	 $(UC) -G questbuilder quest.u qWizardContentdlg.u qWizarddlg.u

qWizarddlg.u: qWizarddlg.icn quest.u
	$(UC) -c -u qWizarddlg 

qWizardContentdlg.u: qWizardContentdlg.icn quest.u
	$(UC) -c -u qWizardContentdlg

quest.u: quest.icn
	$(UC) -c -u quest

npc.u: npc.icn quest.u
	$(UC) -c -u npc quest.u

clean:
	$(DEL) $(UFILES) uniclass.dir uniclass.pag
