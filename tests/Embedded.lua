-- Bot menus are listed in the control window; every other dialogue keeps the game's window.
local new=dofile("tests/Client.lua")
local c=new();local E=c.g
E.MoPBotControlKRDB={}
local C=c:load(".","MoP_BotControl_KR")
c:event("PLAYER_LOGIN");c:event("PLAYER_ENTERING_WORLD");c:step(1)
local M=E.MoPBotMenu81
local closed=0
local close=E.CloseGossip;E.CloseGossip=function() closed=closed+1;close() end
local function game() return E.GossipFrame:IsShown() end
local role={"Add tank","Add DPS","Add healer","PvP Gear off","Tank by spec","DPS by spec","Healer by spec","back"}
c:click("봇 추가");c:menu(unpack(role))
c:check(M:IsShown() and not game() and closed==0,"role menu in our window, dialogue still open")
c:check(M.parent==C.main and c:button("방어 담당 추가") and c:button("뒤로"),"inside the main window, Korean")
c:click("방어 전문화 선택");c:check(c.clicks[1]==5,"option number kept")
c:event("GOSSIP_CLOSED");c:check(M:IsShown(),"no flicker between pages")
c:menu("Warrior Protection","Paladin Protection","Death Knight Blood","Monk Brewmaster","Druid Guardian","back")
c:check(M:IsShown() and not game() and c:button("방어 전사"),"spec page")
c:step(1);c:click("뒤로");c:check(c.clicks[2]==6,"back");c:event("GOSSIP_CLOSED");c:menu(unpack(role))
c:check(c:button("치유 담당 추가"),"role page again")
c:step(1);c:click("치유 담당 추가");c:check(c.clicks[3]==3,"add");c:event("GOSSIP_CLOSED");c:step(2)
c:check(not M:IsShown(),"closes when the server ends it")
-- party management and closing by hand
c:click("파티 관리");c:menu("Attack","Pull","Flee on","Flee off","Follow on","Follow off","Aggressive on","Aggressive off","Party management")
c:check(M:IsShown() and not game(),"party page");closed=0
c:click("메뉴 닫기");c:check(not M:IsShown() and closed==1,"close ends the dialogue once")
-- another tab closes it
c:step(1);c:click("파티 관리");c:menu("Attack","Pull","Flee on");C.open("settings");c:check(not M:IsShown(),"tab change")
C.open("party")
-- real NPC, quest giver and unknown menus
c:unit("npc","여관주인",80).npc=true
c:menu("Let me browse your goods.","Make this inn your home.");c:check(game() and not M:IsShown(),"innkeeper untouched")
E.GossipFrame:Hide();c.units.npc=nil
c.units.npc=c.units.player;c.quests=1
c:menu("Attack","Follow on");c:check(game() and not M:IsShown(),"quests keep the game's window");E.GossipFrame:Hide();c.quests=0
c:step(20);c:menu("Teleport to Orgrimmar","Teleport to Dalaran","Morph");c:check(game() and not M:IsShown(),"other server menu")
E.GossipFrame:Hide()
-- opened by typing, then a real NPC while ours is open
c:step(20);c:menu("Attack","Pull","Flee on","Flee off");c:check(M:IsShown() and not game(),"recognised without a request")
c:unit("npc","상인",81).npc=true;c:menu("Let me browse your goods.");c:check(game() and not M:IsShown(),"NPC replaces ours")
E.GossipFrame:Hide();c.units.npc=nil
-- many entries, raw names kept
c:step(1);c.units.target=c.units.party1;C.send("selected")
local many={};for i=1,23 do many[i]="|cff0070dd|Hitem:"..i.."|h[Sword "..i.."]|h|r" end;many[24]="back"
c:menu(unpack(many));c:check(c:has("1 / 3"),"paged")
c:click(">");c:click(">");c:click("[Sword 23]");c:check(c.clicks[#c.clicks]==23,"right entry on the last page");c:event("GOSSIP_CLOSED");c:step(2)
-- mini bar
C.view(true);C.send("selected");c:menu("Aggressive (on)","Follow (off)","Flee (off)","Talent management","Equip item","Trade item")
c:check(M.parent==C.mini and c:button("아이템 거래") and not game(),"under the mini bar");c:click("메뉴 닫기")
E.SlashCmdList.MOPBOTCONTROLKR("게임 메뉴");c:step(1);C.send("party");c:menu("Attack","Pull","Flee on")
c:check(game() and not M:IsShown(),"the old window on request")
print("PASS",c.checks,"bot menus inside the control window, NPC dialogues untouched")
