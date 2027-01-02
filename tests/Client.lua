-- Lua 5.1. An isolated 18414 client per test, including post-hooks and chat filters.
return function()
    local c={frames={},hooks={},sent={},logs={},filters={},time=5,loaded={},checks=0,
        build=18414,kind="none",area="비취 숲",leader=true,party=2,role={},units={},who={},
        slots={},joins={},subscriptions={},clock=0,whoQueries={},events={},options={},clicks={},guild={}}
    local E=setmetatable({},{__index=_G})
    E._G=E
    c.g=E
    function c:check(ok,label)
        self.checks=self.checks+1
        if not ok then error(label or ("check "..self.checks),2) end
    end
    function c:load(root,name)
        local path=root.."/"..name.."/"
        local ns={}
        for file in io.lines(path..name..".toc") do
            file=file:match("^%s*(%S+%.lua)%s*$")
            if file then
                local f=assert(io.open(path..file,"rb"))
                local source=f:read("*a"):gsub("^\239\187\191","")
                f:close()
                local chunk=assert(loadstring(source,"@"..file))
                setfenv(chunk,E)
                chunk(name,ns)
            end
        end
        self.loaded[name]=true
        return ns
    end
    local function noop() end
    local o={}
    for name in ("SetWidth SetHeight SetSize SetMovable EnableMouse RegisterForDrag RegisterForClicks SetClampedToScreen StartMoving StopMovingOrSizing SetAllPoints SetTexture SetTextColor SetJustifyH SetJustifyV SetOwner AddLine SetFrameStrata SetBackdrop SetBackdropColor SetBackdropBorderColor SetFont SetNormalFontObject SetDisabledFontObject SetHighlightFontObject SetHighlightTexture SetNormalTexture SetPushedTexture SetVertexColor SetWordWrap SetNonSpaceWrap SetAutoFocus SetMultiLine SetFontObject SetFocus ClearFocus HighlightText SetMaxLetters SetTextInsets SetAlpha SetFrameLevel EnableMouseWheel SetScrollChild SetVerticalScroll SetMaxLines SetSpacing SetStatusBarTexture SetGradientAlpha SetBlendMode SetStatusBarColor SetMinMaxValues SetValue"):gmatch("%S+") do o[name]=noop end
    function o:SetPoint(...) self.point={...} end
    function o:GetPoint() return unpack(self.point or {}) end
    function o:ClearAllPoints() self.point=nil end
    function o:SetScale(s) self.scale=s end
    function o:GetScale() return self.scale or 1 end
    function o:GetWidth() return c.width or 1280 end
    function o:GetHeight() return c.height or 720 end
    function o:GetStringHeight() return 15 end
    function o:GetTextHeight() return 15 end
    function o:GetName() return self.name end
    function o:GetID() return self.id end
    function o:SetID(id) self.id=id end
    function o:SetAlpha(value) self.alpha81=value end
    function o:Hide() self.shown=false;if not self.hidden then self.hidden=true;if self.OnHide then self:OnHide() end end end
    function o:Show() self.shown=true;if self.hidden then self.hidden=false;if self.OnShow then self:OnShow() end end end
    function o:IsShown() return not self.hidden end
    function o:IsVisible() return not self.hidden and (not self.parent or self.parent:IsVisible()) end
    function o:SetFontString(v) self.font=v end
    function o:GetFontString() return self.font end
    function o:SetText(v) self.text=v end
    function o:GetText() return self.text end
    function o:SetFormattedText(fmt,...) self:SetText(fmt:format(...)) end
    function o:Enable() self.off=false end
    function o:Disable() self.off=true end
    function o:SetEnabled(x) self.off=not x end
    function o:RegisterEvent(e) self.events[e]=true end
    function o:UnregisterEvent(e) self.events[e]=nil end
    function o:IsEventRegistered(e) return self.events[e] end
    function o:SetScript(s,fn) self[s]=fn end
    function o:GetScript(s) return self[s] end
    function o:SetParent(p) self.parent=p end
    function o:SetBackdrop() end
    function o:GetFrameLevel() return 1 end
    function o:SetTexCoord(...) self.texCoord={...} end
    function o:HookScript(s,fn)
        local old=self[s]
        self[s]=function(...) if old then old(...) end;fn(...) end
    end
    function o:CreateFontString() return E.CreateFrame("FontString",nil,self) end
    function o:CreateTexture() return E.CreateFrame("Texture",nil,self) end
    function o:AddMessage(s) table.insert(c.logs,{self.id or 0,s}) end
    local function protected(f)
        for _,s in ipairs(c.secure) do
            local x=s
            while x do if x==f then return true end;x=x.parent end
            if s.point and s.point[2]==f then return true end
        end
    end
    c.secure={}
    for _,m in ipairs({"SetPoint","ClearAllPoints","SetSize","SetHeight","SetWidth","SetScale","Show","Hide","SetFrameLevel","SetFrameStrata","StartMoving","EnableMouse","SetParent"}) do
        local old=o[m]
        o[m]=function(self,...)
            assert(not (c.lock and self~=E.UIParent and protected(self)),"blocked in combat: "..m.." "..tostring(self.name))
            return old(self,...)
        end
    end
    function o:GetLeft() return self.left or 100 end
    function o:GetBottom() return self.bottom or 200 end
    function E.CreateFrame(t,n,p,template)
        local f=setmetatable({events={},parent=p,name=n,kind=t}, {__index=o})
        if template and template:find("Secure") then table.insert(c.secure,f) end
        if n then E[n]=f end
        table.insert(c.frames,f)
        return f
    end
    function c:event(name,...)
        for _,f in ipairs(self.frames) do if f.events[name] and f.OnEvent then f:OnEvent(name,...) end end
    end
    function c:step(seconds)
        for i=1,math.ceil(seconds) do
            local dt=math.min(1,seconds-i+1)
            self.time=self.time+dt
            for _,f in ipairs(self.frames) do if f.OnUpdate and f:IsVisible() then f:OnUpdate(dt) end end
        end
    end
    function c:button(name)
        for _,v in ipairs(self.frames) do
            if v.kind=="Button" and (v.caption or v.text)==name and v:IsVisible() and v.OnClick then return v end
        end
    end
    function c:click(name)
        local v=assert(self:button(name),"no visible button "..name)
        if not v.off then v:OnClick("LeftButton") end
    end
    function c:has(str)
        for _,v in ipairs(self.frames) do
            if v:IsVisible() and (v.text or ""):find(str,1,true) then return true end
        end
    end
    function c:logged(str,tab)
        for _,v in ipairs(self.logs) do if (not tab or tab==v[1]) and v[2]:find(str,1,true) then return true end end
    end
    function c:filter(e,...)
        local a={...}
        for _,fn in ipairs(self.filters[e] or {}) do
            local out={fn(E.ChatFrame1,e,unpack(a,1,12))}
            if out[1] then return nil end
            if out[2]~=nil then for i=1,12 do a[i]=out[i+1] end end
        end
        return unpack(a,1,12)
    end
    function c:msg(e,m,name,guid,line,slot,channel,zone)
        self.line=(self.line or 0)+1
        self:event("CHAT_MSG_"..e,m,name or "나","",channel and slot..". "..channel or "","","",
            zone or 0,slot or 0,channel or "",0,line or self.line,guid or self.units.player.guid)
    end
    function c:menu(...)
        self.options={}
        for _,s in ipairs({...}) do table.insert(self.options,s);table.insert(self.options,"gossip") end
        E.GossipFrame:Show()
        E.GossipFrameOptionsUpdate(unpack(self.options))
        self:event("GOSSIP_SHOW")
    end
    function c:send(expected)
        local x=self.sent[#self.sent]
        self:check(x and x[1]==expected and x[2]=="SAY","expected "..expected.." got "..(x and x[1] or "nil"))
    end
    function E.hooksecurefunc(key,fn)
        assert(type(E[key])=="function",key)
        c.hooks[key]=(c.hooks[key] or 0)+1
        local old=E[key]
        E[key]=function(...) local out={old(...)};fn(...);return unpack(out) end
    end
    function E.ChatFrame_AddMessageEventFilter(e,fn)
        c.filters[e]=c.filters[e] or {}
        table.insert(c.filters[e],fn)
    end
    E.UIParent=E.CreateFrame("Frame")
    E.GameTooltip=E.CreateFrame("GameTooltip")
    E.SlashCmdList={}
    E.UISpecialFrames={}
    E.NUM_CHAT_WINDOWS=3
    E.MAX_WOW_CHAT_CHANNELS=10
    E.ChatTypeInfo={}
    for i=1,3 do
        local f=E.CreateFrame("Frame","ChatFrame"..i)
        f.id=i;f.channelList={};f.zoneChannelList={}
        f:RegisterEvent("CHAT_MSG_CHANNEL"); f:RegisterEvent("CHAT_MSG_GUILD")
    end
    E.DEFAULT_CHAT_FRAME=E.ChatFrame1
    E.FriendsFrame=E.CreateFrame("Frame")
    E.FriendsFrame:Hide()
    E.FriendsFrame:RegisterEvent("WHO_LIST_UPDATE")
    E.ChatEdit_UpdateHeader=noop;E.ChatEdit_ParseText=noop;E.GuildRoster=noop
    E.GossipFrame=E.CreateFrame("Frame")
    E.GossipFrame:Hide()
    -- FrameXML 5.4.8: closing hides the panel, OnHide calls CloseGossip, and the
    -- client reports GOSSIP_CLOSED again before the first event reaches addons.
    E.GossipFrame:RegisterEvent("GOSSIP_CLOSED")
    E.GossipFrame:SetScript("OnEvent",function(f) f:Hide() end)
    function E.CloseGossip() c:event("GOSSIP_CLOSED") end
    E.GossipFrame:SetScript("OnHide",function() E.CloseGossip() end)
    c.quests=0
    function E.GetNumGossipAvailableQuests() return c.quests end
    function E.GetNumGossipActiveQuests() return 0 end
    function E.HideUIPanel(f) f:Hide() end
    E.GossipGreetingText=E.GossipFrame:CreateFontString()
    E.GossipFrameNpcNameText=E.GossipFrame:CreateFontString()
    E.NUMGOSSIPBUTTONS=32
    for i=1,32 do E.CreateFrame("Button","GossipTitleButton"..i,E.GossipFrame) end
    function E.GossipResize(b) b.resized=(b.resized or 0)+1 end
    function E.GetGossipOptions() if c.failMenu then error("not ready") end;return unpack(c.options) end
    function E.GetGossipText() return c.greeting or "Party management" end
    -- Recorded in the real 18414 client: this event comes before the post-hooks.
    function E.SelectGossipOption(i) table.insert(c.clicks,i);c:event("GOSSIP_CONFIRM_CANCEL");if c.closeInside then c:event("GOSSIP_CLOSED") end end
    function E.GossipFrameOptionsUpdate(...)
        E.GossipGreetingText:SetText(E.GetGossipText())
        local a={...}
        local q=E.GossipTitleButton1
        q.type="Available";q:SetID(1);q:SetText("Attack")
        E.GossipFrame.buttonIndex=3
        for i=1,#a,2 do
            local b=E["GossipTitleButton"..E.GossipFrame.buttonIndex]
            b.type="Gossip";b:SetID((i+1)/2);b:SetText(a[i]);b:Show()
            E.GossipFrame.buttonIndex=E.GossipFrame.buttonIndex+1
        end
    end
    -- Secure buttons: attributes may not change while the fight lock is on, and a click runs
    -- the prepared macro against the simulated target.
    c.bindings={};c.actions81={}
    function E.InCombatLockdown() return c.lock end
    function o:SetAttribute(k,v)
        assert(not c.lock,"protected change in combat: "..tostring(self.name))
        self.attr=self.attr or {};self.attr[k]=v
    end
    function o:GetAttribute(k) return self.attr and self.attr[k] end
    function o:EnableKeyboard() end
    function E.SetOverrideBindingClick(_,_,key,name) assert(not c.lock);c.bindings[key]=name end
    function E.ClearOverrideBindings() assert(not c.lock);c.bindings={} end
    function E.GetBindingAction(key) return c.actions81[key] or "" end
    function E.IsAltKeyDown() return false end
    function E.IsControlKeyDown() return c.ctrl end
    function E.IsShiftKeyDown() return false end
    function E.UnitLevel(u) return c.units[u] and c.units[u].level or 90 end
    function E.UnitIsVisible(u) return c.units[u]~=nil end
    function E.GetSpellInfo(id) return "주문"..id end
    function E.UnitAura(u,name) return c.units[u] and c.units[u].aura and c.units[u].aura[name] end
    function c:macro(text)
        for line in (text or ""):gmatch("[^\n]+") do
            local say,name=line:match("^/s (.+)$"),line:match("^/target (.+)$")
            local exact=line:match("^/targetexact (.+)$")
            if line=="/stopmacro [combat]" then
                if self.units.player.combat or self.lock then return end
            elseif exact then
                self.units.target=nil
                for key,unit in pairs(self.units) do
                    if key:match("^party%d+$") and unit.name==exact and not unit.offline then self.units.target=unit;break end
                end
                self:event("PLAYER_TARGET_CHANGED")
            elseif say then E.SendChatMessage(say,"SAY")
            elseif name then self.last=self.units.target;self.units.target=assert(self.units[name],line);self:event("PLAYER_TARGET_CHANGED")
            elseif line=="/targetlasttarget" then self.units.target=self.before
            elseif line=="/cleartarget" then self.units.target=nil
            else
                local a,b=line:match("^/click %[@target,exists%] (%S+); (%S+)$")
                local f=assert(E[self.units.target and a or b],"macro "..line)
                self:macro(f.attr.macrotext)
            end
        end
    end
    function c:press(name,which)
        local b=assert(E[name]);self.before=self.units.target
        which=which or "LeftButton"
        if b.PreClick then b:PreClick(which) end
        if which=="LeftButton" and b.attr.type1=="macro" then self:macro(b.attr.macrotext1) end
        if b.PostClick then b:PostClick(which) end
    end
    function E.GetBuildInfo() return "5.4.8",tostring(c.build),"",50400 end
    function E.SendChatMessage(s,k,l,n)
        if c.raise then error("transport down") end
        -- Record the actual target of a SAY macro before it restores selection.
        if k=="SAY" then
            c.said=c.said or {}
            table.insert(c.said,{s,c.units.target and c.units.target.name})
        end
        table.insert(c.sent,{s,k,l,n})
    end
    function E.GetTime() return c.time end
    function E.date(fmt) return os.date("!"..fmt,math.floor(c.time)) end
    function E.IsAddOnLoaded(n) return c.loaded[n] end
    function E.IsInRaid() return c.raid or false end
    E.LE_PARTY_CATEGORY_HOME=1
    E.LE_PARTY_CATEGORY_INSTANCE=2
    function E.IsInGroup(which)
        return c.party>0 and (not which or (which==1 and (not c.instance or c.overlap)) or (which==2 and c.instance)) or false
    end
    function E.GetNumSubgroupMembers() return c.party end
    function E.GetNumGroupMembers() return c.party==0 and 0 or c.party+1 end
    function E.IsInInstance() return c.kind~="none",c.kind end
    function E.GetInstanceInfo() return "우트가드 성채",c.kind,1,"일반",5,nil,nil,c.map or 574 end
    function E.UnitIsGroupLeader(u) return c.leader and u=="player" end
    function c:unit(u,n,id,role,class)
        self.units[u]={name=n,guid=("0x%016X"):format(id),role=role or "DAMAGER",hp=100,mp=100,
            class=class or "WARRIOR",power=0}
        return self.units[u]
    end
    c:unit("player","나",100,"TANK")
    c:unit("party1","치유봇",400000001,"HEALER","PRIEST")
    c:unit("party2","마법봇",400000002,"DAMAGER","MAGE")
    -- A raid exposes the same players through raidN unit tokens. Individual
    -- fixtures may still supply explicit raid units, or remove a party member.
    setmetatable(c.units,{__index=function(t,key)
        local i=c.raid and type(key)=="string" and tonumber(key:match("^raid(%d+)$"))
        if i and i>=1 and i<=c.party+1 then
            return rawget(t,i==1 and "player" or ("party"..(i-1)))
        end
    end})
    local function unit(u) return c.units[u] or {} end
    function E.UnitName(u) return unit(u).name end
    function E.UnitGUID(u) return unit(u).guid end
    function E.UnitClass(u) return unit(u).class,unit(u).class end
    function E.UnitExists(u) return c.units[u]~=nil end
    function E.UnitIsDead(u) return unit(u).dead end
    function E.UnitClassification(u) return unit(u).class2 or "normal" end
    function E.UnitIsDeadOrGhost(u) return unit(u).dead end
    function E.UnitIsConnected(u) return not unit(u).offline end
    function E.UnitCanAttack(_,u) return unit(u).enemy end
    function E.UnitIsPlayer(u) return not unit(u).npc end
    function E.UnitHealthMax(u) return unit(u).hpMax or 100 end
    function E.UnitHealth(u) return unit(u).hp end
    function E.UnitPowerMax(u) return unit(u).mpMax or 100 end
    function E.UnitPower(u) return unit(u).mp end
    function E.UnitPowerType(u) return unit(u).power end
    function E.UnitGroupRolesAssigned(u) return unit(u).role or "NONE" end
    function E.UnitAffectingCombat(u) return unit(u).combat end
    function E.UnitIsUnit(a,b) return a==b or (unit(a).guid~=nil and unit(a).guid==unit(b).guid) end
    -- 장소 대화가 읽는 클라이언트 함수
    function E.GetSubZoneText() return c.sub or "" end
    function E.UnitRace(u) return "오크","Orc" end
    function E.SetMapToCurrentZone() end
    function E.GetPlayerMapPosition() return .5,.5 end
    function E.UnitOnTaxi() return c.taxi end
    function E.UnitPlayerControlled(u) return c.units[u] and not c.units[u].npc end
    function E.GetNumQuestLogEntries() return 0 end
    function E.GetRealZoneText() return c.area end
    function E.GetLocale() return "koKR" end
    function E.UnitFactionGroup() return "Horde" end
    function E.UnitIsAFK() return c.afk end
    function E.IsInGuild() return #c.guild>0 end
    function E.GetNumGuildMembers() return #c.guild end
    function E.GetGuildRosterInfo(i) return c.guild[i],nil,nil,90,"전사","",nil,nil,true end
    function E.ChatFrame_MessageEventHandler(f,ev,m,n) f:AddMessage(ev.." "..n.." "..m) end
    function E.SetWhoToUI(x) c.whoUI=x end
    function E.GetNumWhoResults() return #c.who,#c.who end
    function E.GetWhoInfo(i) return c.who[i],"",90,"오크","전사",c.area end
    function E.SendWho(s) table.insert(c.whoQueries,s) end
    function E.GetChannelName(k)
        for i,n in pairs(c.slots) do if i==k or n==k then return i,n,0 end end
        return 0
    end
    function E.GetChannelList()
        local a={}
        for i,n in pairs(c.slots) do a[#a+1]=i;a[#a+1]=n end
        return unpack(a)
    end
    function E.LeaveChannelByName(name)
        for slot,title in pairs(c.slots) do
            if tonumber(name)==slot or name==title then c.slots[slot]=nil end
        end
    end
    function E.JoinPermanentChannel(n,p,id,new)
        assert(p==nil and id==1 and new==1,"unexpected channel flags")
        table.insert(c.joins,n)
        if c.reject then return nil end
        return 0,n
    end
    function E.ChatFrame_AddChannel(f,n)
        table.insert(c.subscriptions,n)
        if c.blocked then return end
        table.insert(f.channelList,n)
        table.insert(f.zoneChannelList,0)
    end
    -- KOR은 직접 만든 이름의 채널이다. 기본 채널(c.slots)과 따로 두고, 지역을 옮겨도 남는다.
    do
        local function ours(n) return type(n)=="string" and n:upper()=="KOR" end
        local real={}
        c.korAt=9;c.korJoins=0;c.korTab=0
        local wrap={
            GetChannelName=function(f) return function(k)
                if c.korIn and (k==c.korAt or ours(k)) then return c.korAt,c.korName or "KOR",0 end
                return f(k)
            end end,
            JoinPermanentChannel=function(f) return function(n,p,id,voice)
                if not ours(n) then return f(n,p,id,voice) end
                assert(p==nil and id==1 and voice==1,"KOR flags")
                c.korJoins=c.korJoins+1
                if c.korReject=="name" then return nil end
                if c.korReject=="silent" then return 0,n end
                if c.korReject=="password" then c:event("CHANNEL_PASSWORD_REQUEST",n);return 0,n end
                if c.korReject then c:event("CHAT_MSG_CHANNEL_NOTICE",c.korReject,"","","","","",0,0,"KOR");return 0,n end
                c.korIn=true
                c:event("CHAT_MSG_CHANNEL_NOTICE","YOU_JOINED","","",c.korAt..". KOR","","",0,c.korAt,"KOR")
                return 0,n
            end end,
            LeaveChannelByName=function(f) return function(n)
                if not c.korIn or not (ours(n) or tonumber(n)==c.korAt) then return f and f(n) end
                c.korIn=nil
                for i=1,3 do local w=E["ChatFrame"..i];for k,v in pairs(w.channelList or {}) do if ours(v) then w.channelList[k]=nil;w.zoneChannelList[k]=nil end end end
                c:event("CHAT_MSG_CHANNEL_NOTICE","YOU_LEFT","","",c.korAt..". KOR","","",0,c.korAt,"KOR")
            end end,
            ChatFrame_AddChannel=function(f) return function(w,n)
                if not ours(n) then return f(w,n) end
                c.korTab=c.korTab+1
                local i=1;while w.channelList[i] do i=i+1 end
                w.channelList[i]=n;w.zoneChannelList[i]=0
            end end}
        E.ChatFrame_RemoveChannel=E.ChatFrame_RemoveChannel or function(w,n) for k,v in pairs(w.channelList) do if v:upper()==n:upper() then w.channelList[k]=nil;w.zoneChannelList[k]=nil end end end
        for k,w in pairs(wrap) do real[k]=w(rawget(E,k) or function() end);rawset(E,k,nil) end
        local hook=E.hooksecurefunc
        E.hooksecurefunc=function(...) c.hooking=true;hook(...);c.hooking=nil end
        setmetatable(E,{__index=function(_,k) if real[k]~=nil then return real[k] end;return _G[k] end,
            __newindex=function(t,k,v) if wrap[k] then real[k]=c.hooking and v or wrap[k](v) else rawset(t,k,v) end end})
        function c:kor(text,name,guid) self:msg("CHANNEL",text,name,guid,nil,self.korAt,"KOR",0) end
    end
    return c
end
