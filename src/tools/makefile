all: gencity delta svnutil

gencity: gencity.icn svnutil.u
	unicon gencity svnutil.u

delta: delta.icn
	unicon delta

svnutil: svnutil.icn
	unicon -DMAIN svnutil

svnutil.u: svnutil.icn
	unicon -c svnutil
