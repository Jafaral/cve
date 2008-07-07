include ../../makedefs

UFILES=ide.u classbrowser.u templates.u definitions.u utags.u buffertabset.u buffertabitem.u imgs.u cproject.u jproject.u uproject.u projeditor.u cetl.u configoptions.u hfiledialog.u fontdialog.u idol.u preproce.u ytab_h.u yyerror.u unigram.u unilex.u unix.u unicon.u tree.u matchparen.u shelletl.u langabstract.u syntaxetl.u scetl.u

all: ide.u classbrowser.u templates.u definitions.u utags.u buffertabset.u buffertabitem.u imgs.u cproject.u jproject.u uproject.u projeditor.u cetl.u configoptions.u hfiledialog.u fontdialog.u idol.u preproce.u ytab_h.u yyerror.u unigram.u unilex.u unix.u unicon.u tree.u matchparen.u shelletl.u langabstract.u syntaxetl.u scetl.u

UNICONPACKAGE=idol.u preproce.u tree.u unicon.u unigram.u unilex.u yyerror.u

ide.u: ide.icn utags.u templates.u definitions.u cetl.u buffertabitem.u buffertabset.u uproject.u cproject.u jproject.u projeditor.u hfiledialog.u tree.u classbrowser.u imgs.u shelletl.u langabstract.u syntaxetl.u scetl.u
	unicon -c ide

classbrowser.u: classbrowser.icn imgs.u tree.u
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

configoptions.u: configoptions.icn
	unicon -c configoptions

fontdialog.u: fontdialog.icn
	unicon -c fontdialog

cproject.u: cproject.icn
	unicon -c cproject

jproject.u: jproject.icn
	unicon -c jproject

uproject.u: uproject.icn
	unicon -c uproject

projeditor.u: projeditor.icn
	unicon -c projeditor

hfiledialog.u: hfiledialog.icn
	unicon -c hfiledialog

shelletl.u: shelletl.icn
	unicon -c shelletl

syntaxetl.u: syntaxetl.icn
	unicon -c syntaxetl

scetl.u: scetl.icn syntaxetl.u cetl.u
	unicon -c scetl

cetl.u: cetl.icn $(UNICONPACKAGE)
	unicon -c cetl

langabstract.u: langabstract.icn
	unicon -c langabstract

#cetl.icn:
#	cvs update cetl.icn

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
