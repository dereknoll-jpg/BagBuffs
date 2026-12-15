local P=TEST_NS
COMBAT=false; P:CancelGridDrag(); P:CancelBinding(); P.dragItemID=nil; P.gridMoving=nil
BagBuffsDB={autoSort=false,slots={202,0,201},order={202,0,201},bindings={[201]={key="ALT-H"}},position={x=70,y=-80}}
P:InitializeDB(); BAGS[0]={{201,2},{202,2},{203,1}}; BAGS[1]={}; P:Refresh()
assert(P.db.appearance=="minimal" and not P.bagTrim:IsShown())
assert(not P.db.autoSort and P.db.slots[2]==0 and P.db.bindings[201].key=="ALT-H")
P:SetAppearance("trim"); assert(P.bagTrim:IsShown() and not P.bagTrim.mouseEnabled)
assert(P.db.position.x==70 and P.db.position.y==-80 and P.db.slots[3]==201)
assert(P.settings.width==554 and P.settings.height==432)
P:InitializeDB(); P:Refresh(); assert(P.db.appearance=="trim" and not P.db.autoSort)
-- Every supported grid shape, including 1x8 / 8x1 and size/spacing extremes.
for i=1,64 do DEFS[3000+i]={name="Scroll of Testing "..i,subclass=4}; BAGS[0][i]={3000+i,1} end
P:SetAutoSort(true)
for columns=1,8 do for rows=1,8 do
    P.db.columns=columns; P.db.rows=rows
    P.db.size=({20,32,56})[(columns+rows)%3+1]
    P.db.gap=(columns+rows)%2==0 and 0 or 16
    P.db.scale=columns%2==0 and .5 or 2
    P:Refresh()
    local width=columns*(P.db.size+P.db.gap)-P.db.gap
    local height=rows*(P.db.size+P.db.gap)-P.db.gap
    assert(P.bagTrim.width==width+2*math.ceil((4*P.db.size+3*P.db.gap)*.035))
    assert(P.bagTrim.height==height+math.ceil((2*P.db.size+P.db.gap)*.17)+math.ceil((2*P.db.size+P.db.gap)*.075))
    assert(P.bagTrim.skin=="BagSkin"..columns.."x"..rows)
    assert(P.bagTrim.pouch.texture==P.media..P.bagTrim.skin)
    assert(P.buttons[1].attributes.type1=="item" and not P.buttons[1].attributes.type2)
end end
assert(P.launcher.width==24 and P.launcher.point[1]=="CENTER" and P.launcher.point[2]==P.bagTrim and P.launcher.point[3]=="BOTTOM")
assert(P.bagTrim.tab.alpha==1)
P.db.logo=false; P:Refresh(); assert(P.bagTrim.tab.alpha==0 and not P.launcher:IsShown())
P.db.logo=true; P:Refresh(); assert(P.bagTrim.tab.alpha==1 and P.launcher:IsShown())
P.db.columns=3; P.db.rows=3; P.db.size=32; P.db.gap=4; P.db.scale=1
BAGS[0]={{201,1},{202,1}}; P:Refresh()
assert(P.bagTrim.width==78 and P.bagTrim.height==50)
P:SetAutoSort(false); P.db.slots={0,0,0,0,0,0,0,201}; P.db.order=P:CopySlots(P.db.slots)
BAGS[0]={{201,1}}; P:Refresh()
assert(P.bagTrim.width==42 and P.bagTrim.height==50 and P.bagTrim.point[4]==31 and P.bagTrim.point[5]==-60)
assert(P.bagTrim.skin=="BagSkin1x1")
assert(P.buttons[8].item.id==201 and P.db.slots[1]==0)
BAGS[0]={}; P:Refresh(); assert(not P.bagTrim:IsShown())
P:SetAutoSort(true); BAGS[0]={{201,1},{202,1},{203,1}}; P:Refresh()
local first=P.buttons[1]; local id=first.item.id; local key=P.db.bindings[201].key
first.scripts.PostClick(first,"RightButton",true); assert(not P.itemMenu or not P.itemMenu:IsShown())
first.scripts.PostClick(first,"RightButton",false); assert(P.itemMenu:IsShown() and P.itemMenu.item.id==id)
P.itemMenu.commands.favorite.scripts.OnClick()
assert(P.db.favorites[id] and not P.itemMenu:IsShown() and P.db.bindings[201].key==key)
-- Binding directly from the menu needs neither an open nor constructed editor.
if P.settings:IsShown() then P:ToggleSettings() end
local panel=P.settings; P.settings=nil; P.bindingPrompt=nil
P:ToggleItemMenu(P.buttons[1].item,P.buttons[1]); local target=P.itemMenu.item.id
P.itemMenu.commands.bind.scripts.OnClick()
assert(P.bindingItem.id==target and P.bindingPrompt:IsShown() and P.bindingPrompt.parent==UIParent)
CTRL=true; P:CaptureBinding("J"); CTRL=false
assert(P.db.bindings[target].key=="CTRL-J" and not P.bindingPrompt:IsShown())
P.settings=panel
P:ToggleItemMenu(P.buttons[1].item,P.buttons[1]); local hidden=P.itemMenu.item.id
P.itemMenu.commands.hide.scripts.OnClick(); assert(P.db.ignored[hidden] and not P.itemMenu:IsShown())
P.db.ignored[hidden]=nil; P:Refresh()
if P.db.locked then P:ToggleMoveLock() end
P.gridEditButtons[1].scripts.OnClick(nil,"RightButton"); assert(P.itemMenu:IsShown())
P:Refresh(); assert(not P.itemMenu:IsShown()) -- Close stale targets after bag refreshes.
P:ToggleItemMenu(P.buttons[1].item,P.buttons[1]); HOVERED_FRAME=nil
P.events.scripts.OnEvent(nil,"GLOBAL_MOUSE_UP","LeftButton"); assert(not P.itemMenu:IsShown())
P:ToggleItemMenu(P.buttons[1].item,P.buttons[1]); P.itemMenu.commands.settings.scripts.OnClick()
assert(P.settings:IsShown() and P.settingsTab=="items")
P:SyncSettings(); assert(P.modeButtons.auto.selected and not P.modeButtons.manual.selected)
assert(P.appearanceButtons.trim.selected and not P.appearanceButtons.minimal.selected)
P:ToggleItemMenu(P.buttons[1].item,P.buttons[1]); COMBAT=true
P.events.scripts.OnEvent(nil,"PLAYER_REGEN_DISABLED"); assert(not P.itemMenu:IsShown())
local fixed=P.buttons[1].attributes.item1
P:SetAppearance("minimal"); P:ToggleItemMenu(P.buttons[1].item,P.buttons[1]); P:Refresh()
assert(P.db.appearance=="trim" and not P.itemMenu:IsShown() and P.buttons[1].attributes.item1==fixed)
COMBAT=false; RunStateDrivers(); P:Refresh(); P:SetAppearance("minimal")
assert(not P.bagTrim:IsShown() and P.appearanceButtons.minimal.selected)
assert(P.launcher.width==18 and P.launcher.point[1]=="BOTTOMRIGHT" and P.launcher.point[2]==P.frame)
-- Hidden view follows bag refreshes, distinguishes category filters and clamps paging.
P:SelectSettingsTab("items"); P.hiddenOnly=false
local firstItem=P.itemRows[1].item
local secondItem=P.itemRows[2].item
assert(firstItem.category~=secondItem.category)
P.db.ignored[firstItem.id]=true; P.db.enabled[secondItem.category]=false; P:Refresh()
P.hiddenFilter.scripts.OnClick()
assert(P.hiddenOnly and P.hiddenFilter.selected and P.listPage==1)
local restore,category
for _,row in ipairs(P.itemRows) do
    if row.item and row.item.id==firstItem.id then restore=row end
    if row.item and row.item.id==secondItem.id then category=row end
end
assert(restore and restore.ignore.label.text=="Restore" and not restore.up:IsShown())
assert(category and category.ignore.label.text=="Category")
category.ignore.scripts.OnClick()
assert(P.settingsTab=="layout" and not P.db.enabled[secondItem.category])
P.categoryChecks[secondItem.category].scripts.OnClick()
P:SelectSettingsTab("items")
assert(P.itemRows[1].item.id==firstItem.id)
P.itemRows[1].ignore.scripts.OnClick()
assert(P.emptyList:IsShown() and not P.db.ignored[firstItem.id])
assert(not P.nextPage:IsShown() and not P.previousPage:IsShown())
P.hiddenFilter.scripts.OnClick()
for i=1,17 do BAGS[0][i]={3000+i,1} end
P:Refresh(); P.nextPage.scripts.OnClick(); P.nextPage.scripts.OnClick()
assert(P.listPage==3 and P.itemRows[1].item and not P.itemRows[2].item)
BAGS[0]={{201,1}}; P:Refresh()
assert(P.listPage==1 and P.itemRows[1].item.id==201 and not P.nextPage:IsShown())
print("PASS compact settings, hidden-item restoration, category filters and page shrink")
print("PASS Minimal default, saved appearance, all 64 trim layouts, sparse/empty grids, fitted Saddle Stitch skins, item menus, direct binding, selected controls and combat stability")
