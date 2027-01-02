local new=dofile("tests/Client.lua")
local K={}
function K.make(o)
    o=o or {}
    local c=new();local E=c.g
    c.faction=o.faction or "Horde"
    E.UnitFactionGroup=function() return c.faction end
    E.UnitIsDead=function(u) return c.units[u] and c.units[u].dead end
    E.UnitClassification=function(u) return c.units[u] and c.units[u].class2 or "normal" end
    local race=c.faction=="Horde" and "오크" or "인간"
    c.who=o.who or {"가계획","가기만세","가나지","가눙"}
    c.races=o.races or {}
    c.area=o.area or "비취 숲"
    c.base=o.base or "공개"
    E.GetWhoInfo=function(i) local n=c.who[i];return n,"",90,c.races[n] or race,"전사",c.area end
    if o.enum then E.EnumerateServerChannels=function() return c.base,(c.base=="General" and "Trade" or "거래") end end
    E.SendWho=function(s) table.insert(c.whoQueries,s);c.whoDue=true end
    for i=1,3 do E["ChatFrame"..i].events.CHAT_MSG_PARTY=(i==1) end
    -- the server accepts a join only under the name this client build knows
    E.JoinPermanentChannel=function(n,p,id,flag)
        assert(p==nil and id==1 and flag==1,"flags");table.insert(c.joins,n)
        if c.reject or n~=c.base then return nil end
        c.slots[1]=c.base.." - "..c.area
        c:event("CHAT_MSG_CHANNEL_NOTICE","YOU_JOINED","","","1. "..c.slots[1],"","",1,1,c.slots[1])
        return 1,c.base
    end
    E.ChatFrame_AddChannel=function(f,n)
        table.insert(c.subscriptions,n);table.insert(f.channelList,n);table.insert(f.zoneChannelList,1);return 1
    end
    if o.member then
        c.slots[1]=c.base.." - "..c.area
        E.ChatFrame1.channelList={o.listName or c.base};E.ChatFrame1.zoneChannelList={1}
    end
    E.GetLocale=function() return c.base=="General" and "enUS" or "koKR" end;E.BotChatKRDB=o.db or {}
    if o.party==nil then c.party=0 else c.party=o.party end
    c.ns=c:load(os.getenv("BOTCHAT_REPO") or "../chat","BotChatKR")
    if o.control then c.C=c:load(".","MoP_BotControl_KR") end
    c:event("PLAYER_LOGIN");c:event("PLAYER_ENTERING_WORLD")
    c.use=E.SlashCmdList.BOTCHATKR
    local step=c.step
    function c:step(n) for i=1,math.ceil(n) do step(self,math.min(1,n-i+1));if self.whoDue then self.whoDue=nil;self:event("WHO_LIST_UPDATE") end end end
    function c:bots(tab) local r={};for _,v in ipairs(self.logs) do if v[2]:find("[봇]",1,true) and (not tab or tab==v[1]) then r[#r+1]=v[2] end end;return r end
    function c:partyLines(tab) local r={};for _,v in ipairs(self.logs) do if v[2]:find("|Hchannel:PARTY|h",1,true) and (not tab or tab==v[1]) then r[#r+1]=v[2] end end;return r end
    return c
end
return K