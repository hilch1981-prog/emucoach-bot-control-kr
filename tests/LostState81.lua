-- The menu must be Korean however it was opened and whatever cleared the request state.
local new=dofile("tests/Client.lua")
local party={"Attack","Pull","Flee on","Flee off","Follow on","Follow off","Aggressive on","Aggressive off","Party management","Development"}
local ko={"공격","끌어오기","후퇴 켜기","후퇴 끄기","따라오기 켜기","따라오기 끄기","공격 태세 켜기","공격 태세 끄기","파티 관리","개발용 메뉴"}
local role={"Add tank","Add DPS","Add healer","PvP Gear off","Tank by spec","DPS by spec","Healer by spec","back"}
local failed,total={},0
for _,both in ipairs({true,false}) do
    local function case(name,run,want)
        local c=new();local E=c.g
        if both then c:load(os.getenv("BOTCHAT_REPO") or "../chat","BotChatKR") end
        local C=c:load(".","MoP_BotControl_KR")
        c.units.npc=c.units.player
        c:event("PLAYER_LOGIN");c:event("PLAYER_ENTERING_WORLD")
        run(c,E,C);c:step(1)
        for i,s in ipairs(want or ko) do
            local b=E["GossipTitleButton"..(i+2)]
            total=total+1
            if b:GetText()~=s or b.id~=i or b.type~="Gossip" or E.GossipTitleButton1.text~="Attack" then failed[#failed+1]=name.." / "..tostring(b:GetText());break end
        end
    end
    local function first(c,C) C.send("add");c:menu(unpack(role)) end
    case("opened without the addon button",function(c) c:menu(unpack(party)) end)
    case("typed in guild chat",function(c,E) E.SendChatMessage(".bots manageparty","GUILD");c:menu(unpack(party)) end)
    case("client closes inside the selection call",function(c,E,C)
        first(c,C);local old=E.SelectGossipOption
        -- post-hooks already wrap old, so close from the innermost function
        c.closeInside=true;old(8);c.closeInside=nil;c:menu(unpack(party)) end)
    case("panel opened between pages",function(c,E,C) first(c,C);C.open("party");E.SelectGossipOption(8);c:event("GOSSIP_CLOSED");c:menu(unpack(party)) end)
    case("page left open for two minutes",function(c,E,C) first(c,C);c:step(120);E.SelectGossipOption(8);c:event("GOSSIP_CLOSED");c:menu(unpack(party)) end)
    case("slow server",function(c,E,C) first(c,C);E.SelectGossipOption(8);c:event("GOSSIP_CLOSED");c:step(5);c:menu(unpack(party)) end)
    case("GossipFrame redraws English later",function(c,E,C) C.send("party");c:menu(unpack(party));c:step(1);E.GossipFrameOptionsUpdate(unpack(c.options)) end)
    case("addon hears the event before the frame is filled",function(c,E,C)
        C.send("party");c.options={};for _,s in ipairs(party) do c.options[#c.options+1]=s;c.options[#c.options+1]="gossip" end
        E.GossipFrame:Show();c:event("GOSSIP_SHOW");E.GossipFrameOptionsUpdate(unpack(c.options)) end)
    case("another unit's menu stays untouched",function(c) c:unit("npc","경비병",80);c:menu(unpack(party)) end,party)
    case("original mode stays original",function(c,E,C) C.slash("원문");c:menu(unpack(party)) end,party)
end
-- GUID format read in the real client.
for _,both in ipairs({true,false}) do
    local c=new();if both then c:load(os.getenv("BOTCHAT_REPO") or "../chat","BotChatKR") end
    c:load(".","MoP_BotControl_KR");c:event("PLAYER_LOGIN")
    for guid,want in pairs({["0x0700000017D7A248"]="따라갈게요.",["0x070000000000AC22"]="following",["0xF130000017D7A248"]="following"}) do
        c:check(c:filter("CHAT_MSG_PARTY","following","시험","","","","",0,0,"",0,77,guid)==want,guid);total=total+1
    end
end
do -- relabelled only: a page for another target never confirms a request
    local c=new();local C=c:load(".","MoP_BotControl_KR");c.units.npc=c.units.player;c:event("PLAYER_LOGIN")
    c.units.target=c.units.party1;C.send("selected");c.units.target=c.units.party2;c:event("PLAYER_TARGET_CHANGED")
    c:menu("Aggressive (on)","Follow (on)","Flee (off)")
    c:check(c.g.GossipTitleButton3.text=="공격 태세 (켜짐)" and C.history[1].state~="응답 확인","no cross-target confirmation");total=total+1
end
for _,both in ipairs({true,false}) do -- speech bubbles
    local c=new();local E=c.g;local kids={}
    local function bubble(text,file)
        local r={text=text,GetObjectType=function() return "FontString" end,GetText=function(r) return r.text end,SetText=function(r,t) r.text=t end}
        kids[#kids+1]={GetName=function() end,IsShown=function() return true end,GetBackdrop=function() return {bgFile=file or "Interface\\Tooltips\\ChatBubble-Background"} end,
            GetNumRegions=function() return 1 end,GetRegions=function() return r end}
        return r
    end
    E.WorldFrame={GetChildren=function() return unpack(kids) end}
    if both then c:load(os.getenv("BOTCHAT_REPO") or "../chat","BotChatKR") end
    c:load(".","MoP_BotControl_KR");c:event("PLAYER_LOGIN")
    local early=bubble("following");c:step(1);c:check(early.text=="following","no bot speech, no change")
    c:event("CHAT_MSG_PARTY","following","사람","","","","",0,0,"",0,1,"0x070000000000AC22");c:step(1)
    c:check(early.text=="following","a player's bubble is untouched")
    local a,b,x=bubble("following"),bubble("hello"),bubble("following","Interface\\Other")
    c:event("CHAT_MSG_PARTY","following","시험","","","","",0,0,"",0,2,"0x0700000017D7A248");c:step(1)
    c:check(a.text=="따라갈게요." and b.text=="hello" and x.text=="following","only the bot's sentence in a bubble");total=total+3
end
for _,s in ipairs(failed) do print("  FAIL",s) end
assert(#failed==0,#failed.." cases failed")
print("PASS",total,"menu translated without request state")
