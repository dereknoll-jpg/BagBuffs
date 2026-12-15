local P=TEST_NS
COMBAT=false; RunStateDrivers(); P:CancelBinding(); P:CancelGridDrag()
-- Old globals are deliberately irrelevant; no loader or import is required.
BagBuffsLegacyReady=nil; BagBuffsSatchelReady=nil
SatchelSenseDB={columns=8}; PocketBuffsDB={columns=7}; BagBuffsDB=nil
P:InitializeDB(); assert(P.db.columns==3 and P.db~=SatchelSenseDB and P.db~=PocketBuffsDB)
local saved={columns=3,rows=3,size=40,gap=5,scale=.8,locked=true,logo=true,
    position={x=111,y=-222},autoSort=false,autoSortBy="name",highlightNew=false,appearance="trim",
    sortMode="manual",slots={202,0,201,203},order={202,0,201,203},
    favorites={[201]=true},ignored={[204]=true},included={[999]=true},enabled={food=false},
    bindings={[201]={key="CTRL-H",weapon=false},[41]={key="ALT-O",weapon=true}}}
BagBuffsDB=saved; P:InitializeDB()
assert(P.db==saved and P.db.size==40 and P.db.scale==.8 and P.db.position.y==-222)
assert(not P.db.autoSort and not P.db.highlightNew and P.db.appearance=="trim")
assert(P.db.slots[2]==0 and P.db.slots[3]==201 and not P.db.enabled.food)
assert(P.db.favorites[201] and P.db.ignored[204] and P.db.included[999])
BAGS[0]={{201,2},{202,2},{203,2}}; BAGS[1]={}; P:Refresh()
assert(GetBindingAction("CTRL-H",true)=="CLICK BagBuffsUseItem201:LeftButton")
assert(GetBindingAction("ALT-O",true)=="CLICK BagBuffsUseItem41:LeftButton")
-- In-memory key aliases cost no addon entries and keep older native keys usable.
BASE_BINDINGS.F6="CLICK SatchelSenseButton3:LeftButton"
assert(SatchelSenseButton3.attributes.item1=="item:201" and PocketBuffsButton3.attributes.item1=="item:201")
assert(GetBindingAction("F6",false)=="CLICK SatchelSenseButton3:LeftButton")
COMBAT=true; P:UpdateVisuals(); assert(SatchelSenseButton3.attributes.item1=="item:201"); COMBAT=false
P.db.position.x=333; P:InitializeDB(); P:Refresh()
assert(P.db==saved and P.db.position.x==333 and P.db.bindings[201].key=="CTRL-H")
assert(SatchelSenseDB.columns==8 and PocketBuffsDB.columns==7)
print("PASS standalone startup without loaders, no retired-profile import, current settings identity, saved slots, item keys and internal native key aliases")
