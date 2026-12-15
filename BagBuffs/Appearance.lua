local _, P = ...

function P:SetAppearance(style)
    if not self:CanChange() then return end
    self.db.appearance=style=="trim" and "trim" or "minimal"
    self:Refresh()
end

function P:CreateBagTrim()
    local f=CreateFrame("Frame",nil,self.frame)
    self.bagTrim=f; f:EnableMouse(false); f:SetFrameLevel(self.frame:GetFrameLevel())
    f.pouch=f:CreateTexture(nil,"BACKGROUND")
    f.pouch:SetAllPoints(f)
    f.tab=f:CreateTexture(nil,"ARTWORK")
    f.tab:SetTexture(self.media.."BagLeatherTab")
    f:Hide()
end

function P:LayoutAppearance(items)
    local d=self.db; local trim=self.bagTrim
    local minCol,minRow,maxCol,maxRow=d.columns,d.rows,-1,-1
    for slot,item in pairs(items) do
        if item then
            local col,row=(slot-1)%d.columns,math.floor((slot-1)/d.columns)
            minCol=math.min(minCol,col); maxCol=math.max(maxCol,col)
            minRow=math.min(minRow,row); maxRow=math.max(maxRow,row)
        end
    end
    local active=d.appearance=="trim" and maxCol>=0
    trim:SetShown(active)
    self.launcher:ClearAllPoints(); self.anchor:ClearAllPoints(); self.pager:ClearAllPoints()
    if not active then
        self.launcher:SetSize(18,18); self.launcher:SetAlpha(.7)
        self.launcher:SetPoint("BOTTOMRIGHT",self.frame,"TOPRIGHT",0,5)
        self.anchor:SetPoint("BOTTOMLEFT",self.frame,"TOPLEFT",0,4)
        self.anchor:SetWidth(math.max(16,d.columns*(d.size+d.gap)-d.gap-24))
        self.pager:SetPoint("TOPLEFT",self.frame,"BOTTOMLEFT",0,-4)
        return
    end
    local stride=d.size+d.gap
    local x,y=minCol*stride,minRow*stride
    local width=(maxCol-minCol)*stride+d.size
    local height=(maxRow-minRow)*stride+d.size
    local columns,rows=maxCol-minCol+1,maxRow-minRow+1
    -- Use the same seam allowances as the approved four-column, two-row pouch.
    local side=math.ceil((4*d.size+3*d.gap)*.035)
    local top=math.ceil((2*d.size+d.gap)*.17)
    local bottom=math.ceil((2*d.size+d.gap)*.075)
    local skin="BagSkin"..columns.."x"..rows
    if skin~=trim.skin then
        trim.pouch:SetTexture(self.media..skin)
        trim.skin=skin
    end
    trim:ClearAllPoints(); trim:SetPoint("TOPLEFT",self.frame,"TOPLEFT",x-side,top-y)
    trim:SetSize(width+2*side,height+top+bottom)
    trim.tab:ClearAllPoints(); trim.tab:SetPoint("TOP",trim,"BOTTOM",0,8); trim.tab:SetSize(36,36)
    trim.tab:SetAlpha(d.logo and 1 or 0)
    self.launcher:SetSize(24,24); self.launcher:SetAlpha(.95)
    self.launcher:SetPoint("CENTER",trim,"BOTTOM",0,-10)
    self.anchor:SetPoint("BOTTOMLEFT",self.frame,"TOPLEFT",x,top+4-y)
    self.anchor:SetWidth(math.max(16,width-24)); self.anchor:SetShown(not d.locked and width>=64)
    self.pager:SetPoint("TOPLEFT",self.frame,"TOPLEFT",x,-y-height-bottom-(d.logo and 38 or 6))
end
