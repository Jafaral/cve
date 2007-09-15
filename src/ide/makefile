include ../../makedefs

UFILES=IDE.u classbrowser.u templates.u definitions.u utags.u buffertabset.u buffertabitem.u imgs.u newCProject.u newJProject.u newUProject.u CProjEditor.u collaborativeEditableTextList.u ConfigureOptions.u hfiledialog.u fontdialog.u idol.u preproce.u ytab_h.u yyerror.u unigram.u unilex.u unix.u unicon.u tree.u matchparen.u

all: IDE.u classbrowser.u templates.u definitions.u utags.u buffertabset.u buffertabitem.u imgs.u newCProject.u newJProject.u newUProject.u CProjEditor.u collaborativeEditableTextList.u ConfigureOptions.u hfiledialog.u fontdialog.u idol.u preproce.u ytab_h.u yyerror.u unigram.u unilex.u unix.u unicon.u tree.u matchparen.u

UNICONPACKAGE=idol.u preproce.u tree.u unicon.u unigram.u unilex.u yyerror.u

collaborativeEditableTextList.u: $(UNICONPACKAGE) $(OBJ)
	$(UC) -o collaborativeEditableTextList $(OBJ)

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

matchparen.u: matchparen.icn
	unicon -c  matchparen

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

idol.u: idol.icn
	unicon -c idol

preproce.u: preproce.icn
	unicon -c preproce

ytab_h.u: ytab_h.icn
	unicon -c ytab_h

yyerror.u: yyerror.icn
	unicon -c yyerror

unigram.u: unigram.icn
	unicon -c unigram

unilex.u: unilex.icn
	unicon -c unilex

unix.u : unix.icn
	unicon -c unix

unicon.u: unicon.icn
	unicon -c unicon

tree.u: tree.icn
	unicon -c tree

clean:
	$(DEL) $(UFILES) uniclass.dir uniclass.pag *~
