-- One-press heal, ready and read-all keys. Lua 5.1 from the repository root.
local new=dofile("tests/Client.lua")
local c=new();local E=c.g
E.MoPBotControlKRDB={}
local C=c:load(".","MoP_BotControl_KR")
c:event("PLAYER_LOGIN");c:event("PLAYER_ENTERING_WORLD");c:step(1)
local H,R,A="MoPBotQuick81heal","MoPBotQuick81ready","MoPBotQuick81read"
c:check(E.MoPBotQuick81:IsShown() and #c.sent==0,"bar with a party, nothing sent")
C.open("party")
c:check(E.MoPBotQuick81.parent==E.UIParent and E[H].parent==E.MoPBotQuick81,"secure buttons outside main and mini")
local function sent(n,...)
    c:check(#c.sent==n,"sent "..#c.sent.." expected "..n)
    for i,s in ipairs({...}) do local x=c.sent[n-select("#",...)+i];c:check(x[1]==s and x[2]=="SAY",s.." got "..x[1]) end
end
-- heal: me as target, target restored, no request to the damage dealers
local foe=c:unit("target","적",520);foe.npc=true;foe.enemy=true
c.lock=true;c.units.player.combat=true;foe.combat=true
c:press(H);sent(1,".bots control botcast 치유봇 2061")
c:check(c.units.target==foe,"previous target restored in combat")
c:event("UNIT_SPELLCAST_SUCCEEDED","party1","순간 치유","",1,2061)
c:check(C.history[1].state=="시전 확인" and C.history[1].caption=="살려줘","cast confirmed by the bot itself")
c.units.target=nil;c:press(H);sent(2,".bots control botcast 치유봇 2061")
c:check(c.units.target==nil,"no old target dug up")
c:step(8);c:check(C.history[1].state=="확인 안 됨" and c:logged("확인하지 못했습니다"),"missing cast is reported")
-- roster changes under the lock may not touch the buttons
c.units.party1.dead=true;c:event("GROUP_ROSTER_UPDATE");c:step(3)
c.lock=false;c.units.player.combat=false;c:event("PLAYER_REGEN_ENABLED")
c:press(H);sent(2);c:check(c:logged("치유할 수 있는 봇이 없습니다"),"dead healer, clear reason")
c.units.party1.dead=false
for _,v in ipairs({{"PALADIN",90,19750},{"SHAMAN",90,8004},{"DRUID",90,8936},{"DRUID",10,774},{"MONK",90,116694},{"MONK",12,115175}}) do
    c.units.party1.class=v[1];c.units.party1.level=v[2];c:step(1);local n=#c.sent
    c:press(H);sent(n+1,".bots control botcast 치유봇 "..v[3])
end
c.units.party1.level=3;c:step(1);local n=#c.sent;c:press(H);sent(n)
c.units.party1.class="PRIEST";c.units.party1.level=90
c.units.party1.role="NONE";c:step(1);c:press(H);sent(n+1,".bots control botcast 치유봇 2061")
c.units.party1.role="HEALER";c.units.party1.name="나쁜 이름\n/s";c:step(1);c:press(H);sent(n+1)
c.units.party1.name="치유봇";c:step(1)
-- ready: only what is missing
n=#c.sent;c:press(R);sent(n+2,".bots control botcast 치유봇 21562",".bots control botcast 마법봇 1459")
for _,u in ipairs({"player","party1","party2"}) do c.units[u].aura={["주문21562"]=1,["주문1459"]=1} end
c:step(6);c:check(c:logged("출발 준비 완료"),"ready report")
n=#c.sent;c:press(R);sent(n)
c.units.player.mp=50;c:step(1);c:press(R);sent(n+1,".bots control botcast 마법봇 43987")
c:step(6);c:check(c:logged("식탁이 나오면"),"eating stays manual")
for _,u in ipairs({"player","party1","party2"}) do c.units[u].aura["주문1459"]=nil end
c:step(1);n=#c.sent;c:press(R);sent(n+1,".bots control botcast 마법봇 1459");c:step(6);c:check(c:logged("한 번 더 누르면 식탁"),"one spell for each bot in a press")
for _,u in ipairs({"player","party1","party2"}) do c.units[u].aura["주문1459"]=1 end
n=n
c.units.party2.level=40;c:step(1);c:press(R);sent(n+2,".bots control botcast 마법봇 42955")
c.units.player.combat=true;c:event("PLAYER_REGEN_DISABLED");c.lock=true
c:press(R);sent(n+2);c.lock=false;c.units.player.combat=false;c:event("PLAYER_REGEN_ENABLED")
c.units.player.mp=100;c:step(1)
-- read all: answers by order, never a guess
local function menu(a,b,d) c:menu("Aggressive ("..a..")","Follow ("..b..")","Flee ("..d..")","back") end
c.units.target=c.units.party2;n=#c.sent
c:press(A);sent(n+2,".bots manageselectedbot",".bots manageselectedbot")
menu("on","on","off");c:check(not E.GossipFrame:IsShown(),"answer window closed")
menu("off","on","on")
local s=C.snapshot()
local one,two=C.flags(s.rows[2]),C.flags(s.rows[3])
c:check(one and one.aggressive and one.follow and not one.flee,"first bot")
c:check(two and not two.aggressive and two.flee,"second bot although it is the target")
c:check(c:logged("봇 2명 확인"),"summary")
c:step(5);n=#c.sent
C.forgetFlags(c.units.party1.guid);C.forgetFlags(c.units.party2.guid)
c:press(A);menu("on","on","off");c:step(5)
s=C.snapshot();c:check(not C.flags(s.rows[2]) and not C.flags(s.rows[3]) and c:logged("2명 중 1명만"),"partial answers dropped")
c:step(3);n=#c.sent;c:step(10);sent(n)
-- keys
local use=E.SlashCmdList.MOPBOTCONTROLKR
c.actions81.F5="TARGETPARTYMEMBER4"
use("단축키 살려줘 F5");c:check(c.bindings.F5==H and c:logged("대신 작동합니다"),"key and its old use")
use("단축키 출발 준비 f5");c:check(c.bindings.F5==R and not C.db.keys.heal,"a key has one use")
use("단축키 출발 준비 해제");c:check(not next(c.bindings),"key given back")
c:press(A,"RightButton");c:check(E.MoPBotKey81:IsShown(),"capture");c.ctrl=true
E.MoPBotKey81:OnKeyDown("LCTRL");c:check(E.MoPBotKey81:IsShown(),"modifier alone");E.MoPBotKey81:OnKeyDown("H")
c:check(c.bindings["CTRL-H"]==A and not E.MoPBotKey81:IsShown(),"captured key")
c.lock=true;use("단축키 살려줘 F6");use("빠른");use("위치 초기화");use("크기 90")
c:check(not c.bindings.F6 and E.MoPBotQuick81:IsShown(),"locked in combat");c.lock=false;c:event("PLAYER_REGEN_ENABLED")
use("빠른");c:check(not E.MoPBotQuick81:IsShown(),"bar off");use("빠른")
c.raid=true;c:step(1);n=#c.sent;c:press(H);c:press(A);sent(n);c.raid=false
c.leader=false;c:step(1);c:press(H);sent(n);c.leader=true
c.party=0;c:step(1);n=#c.sent;c:press(H);sent(n)
print("PASS",c.checks,"one-press heal, ready, read-all and keys")
