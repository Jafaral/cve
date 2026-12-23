all: gencity delta svnutil retouch mksound narrate mixsound

gencity: gencity.icn svnutil.u
	unicon gencity svnutil.u

delta: delta.icn
	unicon delta

svnutil: svnutil.icn
	unicon -DMAIN svnutil

svnutil.u: svnutil.icn
	unicon -c svnutil

retouch: retouch.icn
	unicon retouch


wave.u: wave.icn
	unicon -c wave

mksound: mksound.icn wave.u
	unicon mksound

narrate: narrate.icn wave.u
	unicon narrate

mixsound: mixsound.icn wave.u
	unicon mixsound
