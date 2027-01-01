-- Lua 5.1 from the repository root.
local new=dofile("tests/Client.lua")
local c=new()
local E=c.g
local db={point="TOP",relativePoint="TOP",x=4,y=-12,dungeon=false}
E.MoPBotControlKRDB=db
c:load(".","MoP_BotControl_KR")
c:event("PLAYER_LOGIN")
local use=E.SlashCmdList.MOPBOTCONTROLKR
local main=E.MoPBotControlKRFrame
c:check(#c.sent==0 and E.SLASH_MOPBOTCONTROLKR2=="/봇","passive login and alias")
c:check(main.point[1]=="TOP" and main.point[4]==4,"migration")
use("");c:check(not main:IsShown(),"hide")
use("");c:check(main:IsShown(),"restore")
local function command(key) if key:sub(1,1)=="." then use(key) else c:click(key) end end
local function action(key,expected,fast)
    if not fast then c:step(1) end
    local before=#c.sent
    command(key)
    local free=expected=="control attack" or expected=="control aggressive 1"
    c:check(#c.sent==before+(free and 2 or expected and 1 or 0),"count "..key)
    if free then c:check(c.sent[before+1][1]==".bots control flee 0" and c.sent[before+1][2]=="SAY","release precedes "..key) end
    if expected then c:send(".bots "..expected) end
end
for _,s in ipairs({".server shutdown 5",".bots control follow 2",".bots addRoleBotsToGroup 1 100",
                   ".bot control attack\n.server shutdown 5",".bots control attack\n.server shutdown 5",".bots control botcast A 43987"}) do
    action(s)
end
action("봇 추가","addRoleBotsToGroup")
action("파티 관리","manageparty")
action("선택 봇")
c:unit("target","사람",700);action("선택 봇")
c.units.target=c.units.party1;action("선택 봇","manageselectedbot")
action("봇 추가",nil,true)
for _,s in ipairs({"add","addRoleBotsToGroup 3 1","addRoleBotsToGroup 1 1","addRoleBotsToGroup 2 1","addRoleBotsToGroup 2 5"}) do
    action(".bot "..s,"addRoleBotsToGroup")
end
action("선택 대상 공격")
local enemy=c:unit("target","적",520)
enemy.npc=true;enemy.enemy=true
action("선택 대상 공격","control attack")
for _,row in ipairs({{"따라오기 켜기","follow 1"},{"따라오기 끄기","follow 0"},{"후퇴 켜기","flee 1"},
        {"후퇴 끄기","flee 0"},{"공격 태세 켜기","aggressive 1"},{"공격 태세 끄기","aggressive 0"}}) do
    action(row[1],"control "..row[2])
end
for _,s in ipairs({"follow","flee","aggressive"}) do action(".bot control "..s,"control "..s.." 1") end
action(".bot control pulling","manageparty")
action("끌어오기 안내","manageparty")
c:check(c:has("끌어오기"),"server menu explanation")
c.raise=true;action("파티 관리")
c:check(c:has("전송하지 못"),"transport error")
c.raise=false;use("던전")
action("다음 전투")
c:check(c:has("던전 밖"),"outside")
c.kind="party";c:event("PLAYER_ENTERING_WORLD");c:step(1)
c:check(c:has("우트가드 성채"),"instance")
local h=c.units.party1
h.mp=24;h.hp=41;c.units.party2.dead=true;c:step(1)
for _,str in ipairs({"사망","24%","치유봇","41%"}) do c:check(c:has(str),"show multiple causes "..str) end
action("다음 전투");action(".bot control attack")
use("파티");action("선택 대상 공격")
use("던전")
h.hp=100;h.mp=100
action("다음 전투")
c.units.party2.dead=false;h.offline=true;action("다음 전투")
h.offline=false;h.mp=34;action("다음 전투")
h.mp=35;h.hp=64;action("다음 전투")
h.hp=65;action("다음 전투","control attack")
h.hp=100;h.mpMax=0;action("다음 전투")
h.mpMax=100;h.hpMax=0;action("다음 전투")
h.hpMax=100;h.combat=true;action("다음 전투","control attack")
action(".bots control flee 1","control flee 1")
h.combat=false;c.units.player.combat=true;action("다음 전투","control attack")
c.units.player.combat=false;c.units.player.mp=1;action("다음 전투")
c.units.player.mp=100
c.units.party2=nil;action("다음 전투")
c:unit("party2","마법봇",400000002,"DAMAGER","MAGE")
c.party=0;action("다음 전투")
c.party=2;c.raid=true;action("다음 전투","control attack")
c.leader=false;action("다음 전투");c.leader=true
c.raid=false;c.kind="arena";action(".bots control attack")
c.kind="pvp";action(".bots control attack")
c.kind="party";c.leader=false;action(".bots control attack")
c.leader=true;c.instance=true;c.overlap=true;action(".bots control attack")
c.overlap=false;c.instance=false;c.build=12340;action(".bots manageparty")
c.build=18414;c:step(1)
use("휴식");action("다음 전투","control attack")
use("재개");action("다음 전투","control attack")
local before=#c.sent
c:step(101);c:check(#c.sent==before,"no automatic combat")
use("내역");c:check(c:has("확인 안 됨"),"timeout does not imply success")
action(".bots control follow 1","control follow 1")
c:msg("PARTY","following","치유봇",h.guid)
c:step(1);c:check(c:has("응답 확인"),"matching response")
action(".bots control follow 0","control follow 0")
c:msg("SYSTEM","You do not have permission to use this command.","","")
c:step(1);c:check(c:has("거절"),"permission refusal")
use("구성");c:check(c:has("공격") and c:has("부족"),"party preference")
use("선호 마법사");c:check(c:has("마법사"),"class preference")
use("소형");local mini=E.MoPBotMini81
c:check(mini:IsVisible() and not main:IsVisible(),"mini view")
before=#c.sent
c:click("편집");c:click("공격");c:click("+");c:click("완료")
c:check(#c.sent==before and #db.favorites==6,"editor never sends")
c:click("전체");use("설정");use("크기 120")
c:check(math.abs(main:GetScale()-1.2)<.01,"scale")
use("잠금");c:check(db.locked,"lock")
use("위치 초기화")
c:check(main.point[1]=="CENTER" and mini.point[1]=="CENTER","reset both positions")
use("던전");c:check(db.dungeon and db.tab=="dungeon","remember tab")
use("");c:event("PLAYER_LOGIN");c:check(not main:IsShown() and db.hideOnLogin,"hidden on login")
for _,v in ipairs(c.sent) do
    c:check(v[1]:match("^%.bots ") and not v[1]:match("pulling") and not v[1]:match("Group "),"no injected command")
end
print("PASS",c.checks,"party, safe actions, readiness, preferences, mini bar, history")
