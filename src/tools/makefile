include ../../makedefs

# several commands write the same files: unicon compiles what is out of date
.NOTPARALLEL:

all: gencity delta svnutil retouch mksound narrate mixsound mksyntax mkland people

gencity: gencity.icn svnutil.u
	$(UC) gencity svnutil.u

delta: delta.icn
	$(UC) delta

svnutil: svnutil.icn
	$(UC) -DMAIN svnutil

svnutil.u: svnutil.icn
	$(UC) -c svnutil

retouch: retouch.icn
	$(UC) retouch


wave.u: wave.icn
	$(UC) -c wave

mksound: mksound.icn wave.u
	$(UC) mksound

narrate: narrate.icn wave.u
	$(UC) narrate

mixsound: mixsound.icn wave.u
	$(UC) mixsound

mksyntax: mksyntax.icn
	$(UC) mksyntax

mkland: mkland.icn
	$(UC) mkland

people: people.icn
	$(UC) people
