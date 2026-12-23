include ../../makedefs

UFILES=ide.u classbrowser.u templates.u definitions.u utags.u buffertabset.u buffertabitem.u imgs.u cproject.u jproject.u uproject.u projeditor.u cetl.u configoptions.u hfiledialog.u idol.u preproce.u yyerror.u unigram.u unilex.u unix.u unicon.u matchparen.u shelletl.u langabstract.u syntaxetl.u scetl.u

all: ide.u classbrowser.u templates.u definitions.u utags.u buffertabset.u buffertabitem.u imgs.u cproject.u jproject.u uproject.u projeditor.u cetl.u configoptions.u hfiledialog.u idol.u preproce.u yyerror.u unigram.u unilex.u unix.u unicon.u matchparen.u shelletl.u langabstract.u syntaxetl.u scetl.u

UNICONPACKAGE=idol.u preproce.u unicon.u unigram.u unilex.u yyerror.u

ide.u: ide.icn utags.u templates.u definitions.u cetl.u buffertabitem.u buffertabset.u uproject.u cproject.u jproject.u projeditor.u hfiledialog.u classbrowser.u imgs.u shelletl.u langabstract.u syntaxetl.u scetl.u
	$(UC) $(UFLAGS) ide

classbrowser.u: classbrowser.icn imgs.u
	$(UC) $(UFLAGS) classbrowser

buffertabset.u: buffertabset.icn
	$(UC) $(UFLAGS) buffertabset

buffertabitem.u: buffertabitem.icn
	$(UC) $(UFLAGS) buffertabitem

templates.u: templates.icn
	$(UC) $(UFLAGS) templates

definitions.u: definitions.icn
	$(UC) $(UFLAGS) definitions

utags.u: utags.icn
	$(UC) $(UFLAGS) utags

imgs.u: imgs.icn
	$(UC) $(UFLAGS) imgs

matchparen.u: matchparen.icn
	$(UC) $(UFLAGS)  matchparen

configoptions.u: configoptions.icn
	$(UC) $(UFLAGS) configoptions

cproject.u: cproject.icn
	$(UC) $(UFLAGS) cproject

jproject.u: jproject.icn
	$(UC) $(UFLAGS) jproject

uproject.u: uproject.icn
	$(UC) $(UFLAGS) uproject

projeditor.u: projeditor.icn
	$(UC) $(UFLAGS) projeditor

hfiledialog.u: hfiledialog.icn
	$(UC) $(UFLAGS) hfiledialog

shelletl.u: shelletl.icn
	$(UC) $(UFLAGS) shelletl

syntaxetl.u: syntaxetl.icn ytab_h.icn
	$(UC) $(UFLAGS) syntaxetl

scetl.u: scetl.icn syntaxetl.u cetl.u
	$(UC) $(UFLAGS) scetl

cetl.u: cetl.icn $(UNICONPACKAGE)
	$(UC) $(UFLAGS) cetl

langabstract.u: langabstract.icn ytab_h.icn
	$(UC) $(UFLAGS) langabstract

#cetl.icn:
#	cvs update cetl.icn

idol.u: idol.icn ytab_h.icn
	$(UC) $(UFLAGS) idol

preproce.u: preproce.icn
	$(UC) $(UFLAGS) preproce

yyerror.u: yyerror.icn
	$(UC) $(UFLAGS) yyerror

unigram.u: unigram.icn
	$(UC) $(UFLAGS) unigram

unilex.u: unilex.icn ytab_h.icn
	$(UC) $(UFLAGS) unilex

unix.u : unix.icn
	$(UC) $(UFLAGS) unix

unicon.u: unicon.icn
	$(UC) $(UFLAGS) unicon

clean:
	$(DEL) $(UFILES) uniclass.dir uniclass.pag *~
