local _, P = ...

local function section(page,text,y)
    local label=P:Label(page,text,15,.98,.82,.59)
    label:SetPoint("TOPLEFT",0,-y)
end

local function check(page,text,x,y,width,callback)
    local button=CreateFrame("CheckButton",nil,page,"UICheckButtonTemplate")
    button:SetSize(22,22); button:SetPoint("TOPLEFT",x,-y)
    button:SetHitRectInsets(0,22-width,0,0)
    P:Label(button,text,12):SetPoint("LEFT",button,"RIGHT",2,0)
    button:SetScript("OnClick",callback)
    return button
end

local function layoutControls(page)
    section(page,"Grid layout",0)
    P.layoutPresets={}
    for i,preset in ipairs({{3,3},{1,8},{8,1},{4,2}}) do
        local b=P:QuietButton(page,preset[1].." x "..preset[2],65,function()
            if not P:CanChange() then return end
            P.db.columns=preset[1]; P.db.rows=preset[2]; P.page=1; P:Refresh()
        end)
        b:SetPoint("TOPLEFT",(i-1)*70,-24)
        P.layoutPresets[i]={button=b,columns=preset[1],rows=preset[2]}
    end
    P.lockButton=P:QuietButton(page,"",100,function() P:ToggleMoveLock() end)
    P.lockButton:SetPoint("TOPRIGHT",0,-24)
    P.gridValues={}
    for i,spec in ipairs({{"columns","Columns",1,8,1},{"rows","Rows",1,8,1},{"size","Icon size",20,56,2},{"gap","Spacing",0,16,1}}) do
        local key=spec[1]
        local x=(i-1)*131
        P:Label(page,spec[2],12):SetPoint("TOPLEFT",x,-60)
        local value=P:Label(page,"",13,1,.89,.7); value:SetPoint("TOPLEFT",x+24,-82)
        value:SetWidth(42); P.gridValues[key]=value
        for j,delta in ipairs({-spec[5],spec[5]}) do
            local button=P:QuietButton(page,delta<0 and "-" or "+",23,function()
                if not P:CanChange() then return end
                P.db[key]=math.max(spec[3],math.min(spec[4],P.db[key]+delta)); P:Refresh()
            end)
            button:SetPoint("TOPLEFT",x+(j-1)*67,-77)
        end
    end
    section(page,"Appearance",119)
    P.appearanceButtons={}
    for i,spec in ipairs({{"minimal","Minimal"},{"trim","Saddle Stitch"}}) do
        local b=P:QuietButton(page,spec[2],100,function() P:SetAppearance(spec[1]) end)
        b:SetPoint("TOPLEFT",(i-1)*105,-143); P.appearanceButtons[spec[1]]=b
        b.hint=spec[1]=="trim" and "Fit a stitched leather pouch around the visible items." or "Show only the item icons."
    end
    P.logoCheck=check(page,"Pouch icon",226,144,122,function(c)
        if P:CanChange() then P.db.logo=not P.db.logo; P:Refresh() else c:SetChecked(P.db.logo) end
    end)
    P.highlightCheck=check(page,"Highlight new items",356,144,156,function() P:ToggleNewHighlights() end)
    section(page,"Visible categories",194)
    P.categoryChecks={}
    for i,key in ipairs(P.categories) do
        P.categoryChecks[key]=check(page,P.categoryNames[key],((i-1)%3)*172,219+math.floor((i-1)/3)*26,165,function(c)
            if P:CanChange() then P.db.enabled[key]=not P.db.enabled[key]; P:Refresh() else c:SetChecked(P.db.enabled[key]) end
        end)
    end
    P:Label(page,"Add a missing item with /bagbuffs include ITEMID",11,.76,.69,.58):SetPoint("BOTTOMLEFT",0,0)
end

local function createItemRow(page,i)
    local row={}
    row.frame=CreateFrame("Frame",nil,page); row.frame:SetSize(514,27)
    row.frame:SetPoint("TOPLEFT",0,-72-(i-1)*28)
    local wash=row.frame:CreateTexture(nil,"BACKGROUND")
    wash:SetAllPoints(); wash:SetTexture("Interface\\Buttons\\WHITE8X8")
    wash:SetVertexColor(.07,.04,.025,i%2==1 and .62 or .32)
    row.icon=CreateFrame("Button",nil,row.frame); row.icon:SetSize(24,24); row.icon:SetPoint("LEFT",1,0)
    row.icon:RegisterForDrag("LeftButton")
    row.art=row.icon:CreateTexture(nil,"ARTWORK"); row.art:SetAllPoints(); row.art:SetTexCoord(.08,.92,.08,.92)
    row.icon:SetScript("OnDragStart",function()
        if row.item and row.visible and P:CanChange() then P.dragItemID=row.item.id; row.art:SetAlpha(.4) end
    end)
    row.icon:SetScript("OnDragStop",function() P:EndItemDrag() end)
    row.icon:SetScript("OnEnter",function(b)
        if not row.item then return end
        GameTooltip:SetOwner(b,"ANCHOR_TOP"); GameTooltip:SetText(row.item.name)
        GameTooltip:AddLine(P.categoryNames[row.item.category],.9,.8,.6)
        if row.visible then GameTooltip:AddLine("Drag to another row to reorder.",.8,.8,.8) end
        GameTooltip:Show()
    end)
    row.icon:SetScript("OnLeave",function() GameTooltip:Hide() end)
    row.label=P:Label(row.frame,"",12); row.label:SetPoint("LEFT",30,0)
    row.label:SetWidth(159); row.label:SetJustifyH("LEFT"); row.label:SetWordWrap(false)
    row.count=P:Label(row.frame,"",11,.89,.77,.59); row.count:SetWidth(37)
    row.count:SetPoint("LEFT",191,0); row.count:SetJustifyH("RIGHT")
    row.up=P:QuietButton(row.frame,"<",22,function() if row.item then P:MoveItem(row.item.id,-1) end end)
    row.up:SetPoint("LEFT",234,0); row.up.hint="Move earlier"
    row.down=P:QuietButton(row.frame,">",22,function() if row.item then P:MoveItem(row.item.id,1) end end)
    row.down:SetPoint("LEFT",258,0); row.down.hint="Move later"
    row.bind=P:QuietButton(row.frame,"Bind key",88,function() P:StartBinding(row.item) end)
    row.bind:SetPoint("LEFT",285,0); row.bind.label:SetWidth(82); row.bind.label:SetWordWrap(false)
    row.favorite=P:QuietButton(row.frame,"Favorite",69,function() if row.item then P:ToggleFavorite(row.item.id) end end)
    row.favorite:SetPoint("LEFT",378,0); row.favorite.hint="Favorites come first when Auto is on."
    row.ignore=P:QuietButton(row.frame,"",62,function()
        if not row.item or not P:CanChange() then return end
        local id=row.item.id
        if not P.db.ignored[id] and not P.db.enabled[row.item.category] then
            P:SelectSettingsTab("layout")
        else
            P.db.ignored[id]=not P.db.ignored[id]; P:Refresh()
        end
    end)
    row.ignore:SetPoint("LEFT",452,0)
    return row
end

local function itemControls(page)
    P.modeButtons={}
    for i,spec in ipairs({{"auto","Auto",true},{"manual","Manual",false}}) do
        local b=P:QuietButton(page,spec[2],70,function() P:SetAutoSort(spec[3]) end)
        b:SetPoint("TOPLEFT",(i-1)*74,0); P.modeButtons[spec[1]]=b
        b.hint=spec[3] and "Sort incoming items and fill empty slots." or "Keep saved positions. Dragging an item selects Manual."
    end
    P.sortButtons={}
    for i,spec in ipairs({{"type","By type"},{"name","A - Z"}}) do
        local b=P:QuietButton(page,spec[2],70,function() P:SortNow(spec[1]) end)
        b:SetPoint("TOPLEFT",173+(i-1)*74,0); P.sortButtons[spec[1]]=b
        b.hint="Sort now. In Auto, use this order as your bags change."
    end
    local compact=P:QuietButton(page,"Close gaps",96,function() P:CompactLayout() end)
    compact:SetPoint("TOPRIGHT"); compact.hint="Remove empty slots and keep the current order."
    P.hiddenFilter=P:QuietButton(page,"Hidden only",98,function()
        P.hiddenOnly=not P.hiddenOnly; P.listPage=1; P:SyncSettings()
    end)
    P.hiddenFilter:SetPoint("TOPRIGHT",0,-36)
    P.hiddenFilter.hint="Show items hidden individually or by a category filter."
    P:Label(page,"Items in your bags",15,.98,.82,.59):SetPoint("TOPLEFT",0,-40)
    P.itemRows={}; P.listPage=1; P.rowsPerPage=8
    for i=1,P.rowsPerPage do P.itemRows[i]=createItemRow(page,i) end
    P.previousPage=P:QuietButton(page,"<",27,function() P.listPage=P.listPage-1; P:SyncSettings() end)
    P.previousPage:SetPoint("BOTTOMRIGHT",-31,0)
    P.nextPage=P:QuietButton(page,">",27,function() P.listPage=P.listPage+1; P:SyncSettings() end)
    P.nextPage:SetPoint("BOTTOMRIGHT")
    P.listStatus=P:Label(page,"",12,.88,.79,.66); P.listStatus:SetPoint("BOTTOMLEFT",0,6)
    P.emptyList=P:Label(page,"",13); P.emptyList:SetPoint("TOPLEFT",0,-89)
end

function P:SelectSettingsTab(key)
    self.settingsTab=key
    self.layoutPage:SetShown(key=="layout"); self.itemsPage:SetShown(key=="items")
    self:SyncSettings()
end

function P:ToggleSettings()
    if self.settings then
        self.settings:SetShown(not self.settings:IsShown())
        if self.settings:IsShown() then self:SyncSettings() end
        return
    end
    local panel=CreateFrame("Frame","BagBuffsSettings",UIParent,"BackdropTemplate")
    self.settings=panel; panel:SetSize(554,432); panel:SetPoint("CENTER"); panel:SetFrameStrata("DIALOG")
    panel:SetClampedToScreen(true); self:LeatherPanel(panel,"SettingsLeather"); panel:EnableMouse(true)
    panel:SetMovable(true); panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart",function(f) f:StartMoving() end)
    panel:SetScript("OnDragStop",function(f) f:StopMovingOrSizing() end)
    panel:SetScript("OnHide",function(f) f:StopMovingOrSizing(); self:CancelBinding(); self.dragItemID=nil; self:CancelGridDrag(); self:SyncGridEditing() end)
    table.insert(UISpecialFrames,"BagBuffsSettings")
    local art=panel:CreateTexture(nil,"ARTWORK"); art:SetSize(34,34); art:SetPoint("TOPLEFT",20,-20); art:SetTexture(self.media.."AddonIcon")
    self:Label(panel,"BagBuffs",23,.99,.85,.61):SetPoint("TOPLEFT",63,-24)
    self.layoutTab=self:QuietButton(panel,"Layout",80,function() self:SelectSettingsTab("layout") end)
    self.layoutTab:SetPoint("TOPLEFT",214,-24)
    self.itemsTab=self:QuietButton(panel,"Items & Keys",106,function() self:SelectSettingsTab("items") end)
    self.itemsTab:SetPoint("TOPLEFT",299,-24)
    local close=self:QuietButton(panel,"x",25,function() panel:Hide() end); close:SetPoint("TOPRIGHT",-19,-24); close.hint="Close settings"
    local line=panel:CreateTexture(nil,"ARTWORK"); line:SetTexture(self.media.."Rail"); line:SetVertexColor(.95,.72,.45,.7)
    line:SetSize(514,1); line:SetPoint("TOPLEFT",20,-61)
    self.layoutPage=CreateFrame("Frame",nil,panel); self.itemsPage=CreateFrame("Frame",nil,panel)
    for _,page in ipairs({self.layoutPage,self.itemsPage}) do page:SetSize(514,338); page:SetPoint("TOPLEFT",20,-75) end
    layoutControls(self.layoutPage); itemControls(self.itemsPage)
    self:SelectSettingsTab("layout")
end

function P:SyncSettings()
    if not self.settings then return end
    local d=self.db
    self:SelectButton(self.layoutTab,self.settingsTab=="layout"); self:SelectButton(self.itemsTab,self.settingsTab=="items")
    for _,preset in ipairs(self.layoutPresets) do self:SelectButton(preset.button,d.columns==preset.columns and d.rows==preset.rows) end
    for key,b in pairs(self.appearanceButtons) do self:SelectButton(b,d.appearance==key) end
    for key,value in pairs(self.gridValues) do
        value:SetText(d[key]..((key=="size" or key=="gap") and " px" or ""))
    end
    self.lockButton.label:SetText(d.locked and "Unlock grid" or "Lock grid")
    self.logoCheck:SetChecked(d.logo); self.highlightCheck:SetChecked(d.highlightNew)
    for key,c in pairs(self.categoryChecks) do c:SetChecked(d.enabled[key]) end
    for key,b in pairs(self.modeButtons) do self:SelectButton(b,(key=="auto")==d.autoSort) end
    for key,b in pairs(self.sortButtons) do self:SelectButton(b,d.autoSort and d.autoSortBy==key) end
    self:SelectButton(self.hiddenFilter,self.hiddenOnly)
    local items=self:EditorItems()
    if self.hiddenOnly then
        local hidden={}
        for _,item in ipairs(items) do
            if d.ignored[item.id] or not d.enabled[item.category] then hidden[#hidden+1]=item end
        end
        items=hidden
    end
    local pages=math.max(1,math.ceil(#items/self.rowsPerPage))
    self.listPage=math.max(1,math.min(self.listPage,pages))
    self.nextPage:SetShown(self.listPage<pages); self.previousPage:SetShown(self.listPage>1)
    self.emptyList:SetText(self.hiddenOnly and "No hidden items in your bags." or "Discovered items will appear here as you loot them.")
    self.emptyList:SetShown(#items==0)
    for i,row in ipairs(self.itemRows) do
        local item=items[(self.listPage-1)*self.rowsPerPage+i]
        row.item=item; row.frame:SetShown(item~=nil)
        if item then
            local categoryOff=not d.enabled[item.category]
            row.visible=not d.ignored[item.id] and not categoryOff
            row.label:SetText(item.name); row.count:SetText("x"..item.count)
            row.label:SetTextColor(row.visible and .98 or .77,row.visible and .92 or .71,row.visible and .81 or .64)
            row.art:SetTexture(item.icon); row.art:SetAlpha(self.dragItemID==item.id and .4 or 1)
            row.up:SetShown(row.visible); row.down:SetShown(row.visible)
            row.bind.label:SetText(self:BindingLabel(item.id)); row.bind.hint=self:BindingLabel(item.id).." • Click to set a key for "..item.name
            self:SelectButton(row.favorite,d.favorites[item.id])
            row.ignore.label:SetText(d.ignored[item.id] and "Restore" or categoryOff and "Category" or "Hide")
            row.ignore.hint=categoryOff and ("Enable "..self.categoryNames[item.category].." in Layout to show this item.") or nil
        end
    end
    local count=#items..(#items==1 and " item" or " items")
    self.listStatus:SetText(count..(pages>1 and ("   /   Page "..self.listPage.." of "..pages) or ""))
    self:SyncGridEditing()
end
