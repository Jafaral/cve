vertex: vertex.icn npc.u
	unicon vertex npc.u quest.u

npc.u: npc.icn quest.u
	unicon -c -u npc quest.u

quest.u: quest.icn
	unicon -c -u quest

clean:
	rm *.u uniclass.*