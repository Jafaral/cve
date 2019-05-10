all: gencity delta svnutil

gencity: gencity.icn
	unicon gencity

delta: delta.icn
	unicon delta

svnutil: svnutil.icn
	unicon -DMAIN svnutil

svnutil.u: svnutil.icn
	unicon -c svnutil
