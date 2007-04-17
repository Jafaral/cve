include ../../makedefs

UFILES=IDE.u classbrowser.u templates.u definitions.u utags.u buffertabset.u buffertabitem.u imgs.u newCProject.u newJProject.u newUProject.u CProjEditor.u collaborativeEditableTextList.u ConfigureOptions.u hfiledialog.u fontdialog.u

all: IDE.u classbrowser.u templates.u definitions.u utags.u buffertabset.u buffertabitem.u imgs.u newCProject.u newJProject.u newUProject.u CProjEditor.u collaborativeEditableTextList.u ConfigureOptions.u hfiledialog.u fontdialog.u

IDE.u: IDE.icn
	unicon -c IDE

classbrowser.u: classbrowser.icn
	unicon -c classbrowser

buffertabset.u: buffertabset.icn
	unicon -c buffertabset

buffertabitem.u: buffertabitem.icn
	unicon -c buffertabitem

templates.u: templates.icn
	unicon -c templates

definitions.u: definitions.icn
	unicon -c definitions	

utags.u: utags.icn
	unicon -c utags

imgs.u: imgs.icn
	unicon -c imgs

ConfigureOptions.u: ConfigureOptions.icn
	unicon -c ConfigureOptions

fontdialog.u: fontdialog.icn
	unicon -c fontdialog

newCProject.u: newCProject.icn
	unicon -c newCProject

newJProject.u: newJProject.icn
	unicon -c newJProject

newUProject.u: newUProject.icn
	unicon -c newUProject

CProjEditor.u: CProjEditor.icn
	unicon -c CProjEditor

hfiledialog.u: hfiledialog.icn
	unicon -c hfiledialog

collaborativeEditableTextList.u: collaborativeEditableTextList.icn
	unicon -c collaborativeEditableTextList

collaborativeEditableTextList.icn:
	cvs update collaborativeEditableTextList.icn

clean:
	$(DEL) $(UFILES) uniclass.dir uniclass.pag *~	
