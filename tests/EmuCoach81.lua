-- Reproduce the menu transitions and player namespace observed on a stock
-- 18414 test realm. Only artificial identities, no accounts or captured packets.
local new=dofile("tests/Client.lua")
local errors={}
local total=0
local function scenario(title,fn)
    local c=new()
    local E=c.g
    E.MoPBotControlKRDB={tab="party"}
    local C=c:load(".","MoP_BotControl_KR")
    c.units.player.guid="0x070000000000000B"
    c.units.party1.guid="0x0700000017D78404"
    c.units.party2.guid="0x0700000017D78405"
    c:event("PLAYER_LOGIN")
    local ok,err=pcall(fn,c,C,E,E.EmuCoachBotLocale81)
    if not ok then errors[#errors+1]=title.." "..tostring(err) end
    total=total+c.checks
end
local function visibleText(c,str)
    for _,v in ipairs(c.frames) do
        if v:IsVisible() and (v.text or ""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):find(str,1,true) then return true end
    end
end
local function role(c,state)
    c:menu("Add tank","Add DPS","Add healer","PvP Gear "..(state or "off"),"Tank by spec","DPS by spec","Healer by spec","back")
end
local function party(c)
    c:menu("Attack","Pull","Flee on","Flee off","Follow on","Follow off","Aggressive on","Aggressive off","Party management")
end
local function selected(c,follow,aggro,flee)
    c:menu("Aggressive ("..(aggro or "on")..")","Follow ("..(follow or "on")..")","Flee ("..(flee or "off")..")",
        "Talent management","Set attack target","Set healing target [NYI]","Set cc target")
end
local function choose(c,E,id)
    E.SelectGossipOption(id)
    c:event("GOSSIP_CLOSED")
    c:step(.05)
end
scenario("EmuCoach player GUIDs",function(c,C,E,L)
    for _,id in ipairs({"0x0700000017D78404","0x700000017d78405","0x0000000017D78404","0x17d78404"}) do
        c:check(L.bot(id,"시험"),"missed valid namespace "..id)
    end
    for _,id in ipairs({"0x070000000000AB12","0xF130000017D78404","0x0000000117D78404","0x0700000017D783FF",
        "0x0700000017D90AA0","0x0700000017D7840z","0x00700000017D78404","0x0F00000017D78404"}) do
        c:check(not L.bot(id,"시험"),"false positive "..id)
    end
    E.BotChatKRDB={human={["시험"]=true}}
    c:check(not L.bot(c.units.party1.guid,"시험-시험서버"),"honor exclusion")
    E.BotChatKRDB=nil
    c.units.target=c.units.party1;c:event("PLAYER_TARGET_CHANGED");c:click("선택 봇")
    c:send(".bots manageselectedbot")
    c:check(c:filter("CHAT_MSG_WHISPER","following","시험","","","","",0,0,"",0,77,c.units.party1.guid)=="따라갈게요.","response")
end)
scenario("state without brackets",function(c,C,E,L)
    C.slash("추가");c:send(".bots addRoleBotsToGroup");role(c)
    c:check(E.GossipTitleButton6.text=="플레이어 간 전투 장비 (꺼짐)","off")
    choose(c,E,4);role(c,"on")
    c:check(E.GossipTitleButton6.text=="플레이어 간 전투 장비 (켜짐)","on")
    c:check(E.GossipTitleButton6.id==4 and #c.clicks==1,"original option id")
    c:check(not L.translate("Somebody on","role"),"unrelated")
end)
scenario("nested close + show",function(c,C,E)
    c:click("파티 관리");party(c);choose(c,E,9);role(c)
    c:check(E.GossipTitleButton3.text=="방어 담당 추가","management to roles")
    choose(c,E,5);c:menu("Warrior Protection","Paladin Protection","Death Knight Blood","Monk Brewmaster","Druid Guardian","back")
    c:check(E.GossipTitleButton3.text=="방어 전사","role to specs")
    choose(c,E,6);role(c)
    c:check(E.GossipTitleButton4.text=="공격 담당 추가","specs back to roles")
    choose(c,E,8);party(c)
    c:check(E.GossipTitleButton3.text=="공격","roles back to actions")
    c:event("GOSSIP_CLOSED");party(c)
    c:check(E.GossipTitleButton3.text=="공격","reopened menu is still Korean")
    c:check(#c.sent==1 and #c.clicks==4,"no additional selection")
end)
scenario("transient child context only",function(c,C,E)
    c:click("봇 추가");role(c);choose(c,E,5);c:step(3)
    c:menu("Warrior Protection","Paladin Protection","back")
    c:check(E.GossipTitleButton3.text=="Warrior Protection","stale child")
    c:click("봇 추가");role(c);choose(c,E,5);c:unit("npc","다른 대상",15)
    c:menu("Warrior Protection","Paladin Protection","back")
    c:check(E.GossipTitleButton3.text=="Warrior Protection","unknown source")
end)
scenario("empty talents",function(c,C,E)
    c.units.target=c.units.party1
    C.send("selected");selected(c)
    choose(c,E,4);c:menu("back")
    c:check(E.GossipTitleButton3.text=="뒤로","single option")
    choose(c,E,1);selected(c)
    c:check(E.GossipTitleButton3.text=="공격 태세 (켜짐)","return to bot")
    c:step(1);C.send("selected");c:menu("back")
    c:check(E.GossipTitleButton3.text=="back","no initial guess")
end)
scenario("roster change during role selection",function(c,C,E)
    c.party=0;c:event("GROUP_ROSTER_UPDATE")
    c:click("봇 추가");role(c);choose(c,E,3)
    c.units.party1.role="NONE";c.party=1;c:event("GROUP_ROSTER_UPDATE");role(c)
    c:check(E.GossipTitleButton5.text=="치유 담당 추가","menu survives joining")
    local s=C.snapshot()
    c:check(s.counts.HEALER==1 and s.rows[2].inferred,"show request-derived role")
    c.units.party1.role="DAMAGER";s=C.snapshot()
    c:check(s.counts.HEALER==0 and not s.rows[2].inferred and s.counts.DAMAGER==1,"realm overrides hint")
    c.units.party1.role="NONE";c.party=0;c:event("GROUP_ROSTER_UPDATE")
    c.party=1;c:event("GROUP_ROSTER_UPDATE")
    c:check(C.snapshot().counts.NONE==1,"no stale roles")
end)
scenario("ambiguous or late joins",function(c,C,E)
    c.party=0;c.units.party1.role="NONE";c.units.party2.role="NONE";c:event("GROUP_ROSTER_UPDATE")
    c:click("봇 추가");role(c);choose(c,E,3);c.party=2;c:event("GROUP_ROSTER_UPDATE")
    c:check(C.snapshot().counts.NONE==2,"ambiguous")
    c.party=0;c:event("GROUP_ROSTER_UPDATE");c:step(1);C.send("add");role(c);choose(c,E,1);c:step(10)
    c.party=1;c:event("GROUP_ROSTER_UPDATE")
    c:check(C.snapshot().counts.NONE==1,"late")
end)
scenario("full party and recovery",function(c,C,E)
    c:unit("party3","동료",32);c:unit("party4","동료2",33)
    c.party=4;c:event("GROUP_ROSTER_UPDATE");c:click("봇 추가")
    c:check(#c.sent==0 and c:logged("빈자리"),"explain full group")
    c:click("파티 관리");c:send(".bots manageparty")
    C.slash("복구");c:check(C.db.tab=="party" and C.main:IsShown(),"reopen")
end)
scenario("read back actual flags",function(c,C,E)
    c.units.target=c.units.party1;c:event("PLAYER_TARGET_CHANGED")
    C.send("flee");c:send(".bots control flee 1")
    c:check(C.history[1].state=="요청 전송","no optimistic result")
    c:step(1);C.send("selected");selected(c,"on","off","on")
    c:check(C.history[2].state=="상태 일치","check selected bot")
    C.slash("봇 상태")
    c:check(visibleText(c,"후퇴 켜짐") and visibleText(c,"선공 꺼짐"),"show observed flags")
    c:step(1);C.send("aggro");c:step(1);C.send("selected");selected(c,"on","off","on")
    c:check(C.history[2].state=="상태 다름","show mismatch")
    c:step(1);C.send("followOff");c:step(1);C.send("selected");selected(c,"off")
    c:check(C.history[2].state=="일치 1/2","one bot does not prove group")
    c.units.target=c.units.party2;c:step(1);C.send("selected");selected(c,"off")
    c:check(C.history[3].state=="상태 일치","both bots checked")
    c:step(601)
    c:check(#c.sent==8 and c.sent[3][1]==".bots control flee 0" and c.sent[4][1]==".bots control aggressive 1","explicit release then aggro, no polling")
    c:check(C.known(c.units.party1.guid,"flee").seen,"observations stay tied to a present bot")
    local left=c.units.party1.guid
    c:unit("party1","다른봇",400000018,"HEALER");c:event("GROUP_ROSTER_UPDATE");c:step(14);c:event("GROUP_ROSTER_UPDATE");c:step(2)
    c:check(not C.known(left,"flee"),"departed bot no longer tracked")
end)
scenario("party tab separates unknown, asked, on and off",function(c,C,E)
    local function is(want,why) c:step(1);c:check(C.state("follow",C.snapshot())==want,why..C.state("follow",C.snapshot())) end
    is("unknown","never assume OFF ");c:check(visibleText(c,"모름"),"unknown label")
    c:click("따라오기 끄기");c:send(".bots control follow 0")
    is("ask","asked is not a state ");c:check(visibleText(c,"꺼짐 (요청함)"),"asked label")
    c.units.target=c.units.party1;C.send("selected");selected(c,"off");is("ask","one confirmed, one pending ")
    c:check(visibleText(c,"꺼짐 (확인 1/2)"),"mixed label")
    c.units.target=c.units.party2;C.send("selected");selected(c,"off");is("off","both off ")
    c:step(1);C.send("selected");selected(c,"on");is("mixed","split ")
    c.units.target=c.units.party1;C.send("selected");selected(c,"on");is("on","both on ")
    c:step(120);is("on","age, not a guess ");c:check(visibleText(c,"2분 전"),"show age");c:step(600);is("on","retains age for a present bot ");c:check(visibleText(c,"12분 전"),"does not claim a fresh observation")
end)
scenario("every reply sentence in the server program is Korean",function(c,C,E,L)
    -- Read from worldserver 8.1. Free AI chat is not a fixed sentence.
    local list={"My group is already full","Attacking 늑대","fleeing","stop fleeing","following","stop following","aggressive",
        "not aggressive","Please enter a valid number.","Invalid spell ID format. Please enter a valid number.","invalid spell",
        "NOT YET IMPLEMENTED","pulling","no pull spell","pull spell not ready","waiting for pull","Our group does not have a bot tank",
        "Reloaded spells","I'm in combat already","loaded 31 actions from the db","already moving","Inviting 새봇 to group",
        " bot tried starting path in zone 12 that doesn't have pathing data","bot tried moveing to zone that doesn't have pathing data 12",
        "bot wasn't able to find path between positions 1.5 to 2","bot wasn't able to find path between zones to reach end zone",
        "bot failed taking a connection path between zones","bot failed taking paths in zone 12","bot failed taking path between zones",
        "bot failed reaching point in final zone"}
    for _,m in ipairs(list) do
        local ko=L.response(m,false)
        c:check(ko and ko:find("[\234-\237][\128-\191]") and not ko:gsub("|c%x+",""):find("%a%a"),"english reply "..m.." > "..tostring(ko))
    end
    for _,m in ipairs({"hello","I am following you","pulling now","bot","Attacking"}) do c:check(not L.response(m,false),"ordinary talk kept "..m) end
end)
scenario("picking a bot reads it once and closes only its own menu",function(c,C,E)
    local ask=".bots manageselectedbot"
    local function pick(u) c.units.target=c.units[u];c:event("PLAYER_TARGET_CHANGED") end
    pick("party1");c:step(.05);c:check(#c.sent==0,"debounced");c:step(1);c:send(ask);c:check(#c.sent==1,"asked once")
    selected(c,"on","off","off");c:check(not E.GossipFrame:IsShown() and not C.menuOpen(),"nothing flashes");c:step(.05)
    c:check(not E.GossipFrame:IsShown() and C.state("aggro",C.snapshot())=="off" and #C.history==0,"read and closed, no log entry")
    c:step(20);pick("party1");c:step(20);c:check(#c.sent==1,"no polling, no repeat while fresh")
    C.send("aggro");c:step(3);c:check(#c.sent==4 and c.sent[2][1]==".bots control flee 0" and c.sent[4][1]==ask,"read back after a command");selected(c,"on","on","off");c:step(.05)
    c:check(C.history[1].state=="상태 일치" and not E.GossipFrame:IsShown(),"command confirmed")
    c:step(1);C.send("selected");selected(c,"on","on","off");c:step(3)
    c:check(C.menuOpen() and not E.GossipFrame:IsShown(),"a menu the player opened stays, in our window")
    local n=#c.sent
    pick("party2");c:step(2);c:check(#c.sent==n,"never over an open dialogue");C.closeBotMenu()
    c.units.player.combat=true;pick("party2");c:step(2);c:check(#c.sent==n,"never in combat");c.units.player.combat=false
    c.units.npc=c:unit("npc","상인",5);pick("party2");c:step(2);c:check(#c.sent==n,"never at an NPC");c.units.npc=nil
    c:unit("target","사람",77);c:event("PLAYER_TARGET_CHANGED");c:step(2);c:check(#c.sent==n,"players are not asked")
    C.db.autoRead=false;pick("party2");c:step(2);c:check(#c.sent==n,"option off");C.db.autoRead=nil
    C.hide();pick("party2");c:step(2);c:check(#c.sent==n,"closed window");C.view(false)
    for i=1,6 do pick("party2");c:step(5) end
    c:check(#c.sent==n+2,"stops when the server gives no menu "..(#c.sent-n))
end)
scenario("stale target",function(c,C,E)
    c.units.target=c.units.party1
    C.send("flee");c:step(1);C.send("selected");c.units.target=c.units.party2
    c:event("PLAYER_TARGET_CHANGED");selected(c,"on","on","on")
    c:check(C.history[2].state~="상태 일치" and C.history[1].state~="응답 확인","no cross-target attribution")
end)
scenario("manual combat assistance",function(c,C,E)
    local enemy=c:unit("target","적",83);enemy.enemy=true;enemy.npc=true
    c.units.party1.combat=true;enemy.combat=true;c:event("PLAYER_TARGET_CHANGED")
    C.slash("공격");c:send(".bots control attack")
    c:check(C.history[1].state=="요청 전송","no fake attack")
    c.units.party1target=enemy;c:step(1)
    c:check(C.history[1].state=="대상 일치","observe bot target")
    C.slash("휴식");c:step(1);C.slash("공격")
    c:check(#c.sent==4 and not C.rest and c.sent[4][1]==".bots control attack","direct attack resumes an existing fight")
    C.slash("재개");c:step(1);local n=#c.sent;c.units.player.dead=true;C.slash("공격")
    c:check(#c.sent==n,"cannot command a new attack while dead")
end)
scenario("control only",function(c,C,E)
    C.slash("봇 상태");c:check(C.db.tab=="bots","independent status")
    C.slash("대화");c:check(C.db.tab=="chat" and visibleText(c,"봇 대화 5.5.0 이상"),"show a dependency hint when chat is missing")
    c:check(#c.joins==0 and #c.sent==0,"no active calls")
end)
assert(#errors==0,table.concat(errors,"\n"))
print("EmuCoach build 18414 regression assertions",total)
