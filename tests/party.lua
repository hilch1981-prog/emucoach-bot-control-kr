-- Lua 5.1 mock. Pass the actual addon path as the first argument.
local sent, messages, buttons, frames, labels = {}, {}, {}, {}, {}
local calls = 0
local function ok(value, name)
    assert(value, name)
    calls = calls + 1
end
local function noop() end
local obj = {}
for s in ("SetSize SetWidth SetHeight ClearAllPoints SetAllPoints SetMovable EnableMouse SetClampedToScreen RegisterForDrag StartMoving StopMovingOrSizing SetTexture SetTextColor SetJustifyH SetOwner AddLine SetFrameStrata SetBackdrop SetBackdropColor SetBackdropBorderColor SetFont SetNormalFontObject RegisterForClicks"):gmatch("%S+") do obj[s]=noop end
function obj:SetPoint(...) self.point={...} end
function obj:GetPoint() return unpack(self.point or {}) end
function obj:Hide() self.hidden=true end
function obj:Show() self.hidden=false end
function obj:IsShown() return not self.hidden end
function obj:SetText(v) self.text=v end
function obj:Enable() self.off=false end
function obj:Disable() self.off=true end
function obj:RegisterEvent(e) self.events[e]=true end
function obj:SetScript(s,fn) self[s]=fn end
function obj:CreateFontString() local f=CreateFrame("FontString"); table.insert(labels,f);return f end
function obj:CreateTexture() return CreateFrame("Texture") end
function CreateFrame(t,n,p)
    local f=setmetatable({events={},parent=p}, {__index=obj})
    if n then _G[n]=f end
    if t=="Button" then table.insert(buttons,f) end
    table.insert(frames,f)
    return f
end
local function event(name)
    for _,f in ipairs(frames) do if f.events[name] and f.OnEvent then f:OnEvent(name) end end
end
local function advance()
    for _,f in ipairs(frames) do if f.OnUpdate and f:IsShown() then f:OnUpdate(2) end end
end
local function click(name)
    for _,v in ipairs(buttons) do if v.text==name then if not v.off then v:OnClick() end return end end
    error(name)
end
local function expect(s)
    ok(sent[#sent]==s, s)
end
local function has(label)
    for _,v in ipairs(labels) do if string.find(v.text or "",label,1,true) then return true end end
end
UIParent=CreateFrame("Frame")
GameTooltip=CreateFrame("Frame")
SlashCmdList={}
DEFAULT_CHAT_FRAME={AddMessage=function(_,s) table.insert(messages,s) end}
local build,inside,time,party,enemy,dead,mana,health,disconnected=18414,false,0,0,false,false,100,100,false
local inCombat,raid,selected,missing,freeze,raise=false,false,false,false,false,false
function GetBuildInfo() return "5.4.8",tostring(build),"",50400 end
function SendChatMessage(s,c) assert(c=="SAY");if raise then error("send failed") end;table.insert(sent,s) end
function GetTime() if not freeze then time=time+2 end;return time end
function IsInRaid() return raid end
function GetNumSubgroupMembers() return party end
function GetNumGroupMembers() return party==0 and 0 or party+1 end
function IsInInstance() return inside, inside and (raid and "raid" or "party") or "none" end
function GetInstanceInfo() return "우트가드 성채","party",1,"일반" end
function UnitExists(u) return u=="target" and (enemy or selected) or u~="target" and u~=missing end
function UnitIsDeadOrGhost(u) return u=="party1" and dead end
function UnitIsConnected(u) return u~="party1" or not disconnected end
function UnitCanAttack() return enemy end
function UnitIsPlayer(u) return u~="target" or selected end
function UnitHealthMax() return 100 end
function UnitHealth() return health end
function UnitPowerMax() return 100 end
function UnitPower() return mana end
function UnitPowerType() return 0 end
function UnitGroupRolesAssigned(u) return u=="party1" and "HEALER" or "TANK" end
function UnitAffectingCombat(u) return inCombat==u end
function UnitIsUnit(a,b) return a==b end
function GetRealZoneText() return "비취 숲" end
function GetLocale() return "koKR" end
assert(loadfile(...))("MoP_BotControl_KR")
event("PLAYER_LOGIN")
ok(#sent==0,"passive login")
ok(SLASH_MOPBOTCONTROLKR2=="/봇","Korean alias preserved")
local use=SlashCmdList.MOPBOTCONTROLKR
use(""); ok(not MoPBotControlKRFrame:IsShown(),"hide")
use(""); ok(MoPBotControlKRFrame:IsShown(),"restore")
use(".server shutdown 5");ok(#sent==0,"no arbitrary commands")
local menu,failMenu={},false
function GetGossipOptions()
    if failMenu then error("no menu yet") end
    return unpack(menu)
end
function SelectGossipOption() error("never choose on behalf of user") end
menu={"Add healer","gossip","DPS by spec","gossip"}
event("GOSSIP_SHOW")
ok(not has("치유 담당 추가"),"ignore unrelated NPCs")
click("봇 추가");expect(".bots addRoleBotsToGroup")
event("GOSSIP_SHOW")
ok(has("치유 담당 추가") and has("전문화별 공격 담당"),"only translated for the real menu choices")
ok(not has("전문화별 방어 담당"),"no invented choices")
event("GOSSIP_CLOSED")
ok(not has("치유 담당 추가"),"clear after close")
click("파티 관리");expect(".bots manageparty")
menu={"Attack","gossip","Follow on","gossip","Follow off","gossip","another NPC","gossip"}
event("GOSSIP_SHOW")
ok(has("따라오기 켜기") and has("따라오기 끄기") and not has("another NPC"),"matching actions only")
event("GOSSIP_CLOSED")
use(".bot addRoleBotsToGroup 3 1");expect(".bots addRoleBotsToGroup")
use(".bot addRoleBotsToGroup 1 1");expect(".bots addRoleBotsToGroup")
use(".bot addRoleBotsToGroup 2 1");expect(".bots addRoleBotsToGroup")
click("선택 대상 공격");ok(#sent==5,"no enemy")
enemy=true;click("선택 대상 공격");expect(".bots control attack")
click("따라오기");expect(".bots control follow 1")
click("후퇴");expect(".bots control flee 1")
use("던전");advance()
ok(has("던전 밖"),"outside dungeon")
party=2;inside=true;event("GROUP_ROSTER_UPDATE");advance()
ok(has("우트가드 성채"),"actual instance name")
dead=true;advance();local before=#sent;click("다음 전투")
ok(#sent==before and has("사망"),"wait on dead member")
dead=false;mana=7;advance();click("다음 전투")
ok(#sent==before and has("마나"),"wait on healer")
mana=100;disconnected=true;advance();click("다음 전투")
ok(#sent==before,"wait on disconnect")
disconnected=false;health=0;advance();click("다음 전투")
ok(#sent==before,"missing health")
health=100;advance();click("다음 전투");ok(#sent==before+1,"player initiated attack");expect(".bots control attack")
build=12340;click("파티 관리");ok(#sent==before+1,"build guard")
for i=1,100 do advance() end
ok(#sent==before+1,"never auto-fights")
build=18414
before=#sent
inCombat="player";click("다음 전투")
ok(#sent==before and has("전투가"),"player in combat")
inCombat=false;raid=true;missing="raid2";click("다음 전투")
ok(#sent==before,"raid roster incomplete")
missing=false;raid=false;party=0;click("다음 전투")
ok(#sent==before and has("파티를"),"solo")
use("파티")
click("선택 봇");ok(#sent==before,"selected non-player")
enemy=false;selected=true;click("선택 봇");expect(".bots manageselectedbot")
freeze=true;use(".bot addRoleBotsToGroup 2 5");ok(#sent==before+1,"debounce")
freeze=false;use(".bot addRoleBotsToGroup 2 5");expect(".bots addRoleBotsToGroup")
click("공격 태세");expect(".bots control aggressive 1")
selected=false;enemy=true;click("끌어오기 안내");expect(".bots manageparty")
ok(has("파티 관리") and has("끌어오기"),"pull via server menu")
raise=true;click("파티 관리");ok(#sent==before+4 and has("전송하지 못"),"transport error")
raise=false;use(".bot control attack\n.server shutdown 5")
ok(#sent==before+4,"reject appended command")
click("따르기 해제");expect(".bots control follow 0")
click("후퇴 해제");expect(".bots control flee 0")
click("태세 해제");expect(".bots control aggressive 0")
use(".bot control pulling");expect(".bots manageparty")
use(".bot control follow");expect(".bots control follow 1")
use(".bot add");expect(".bots addRoleBotsToGroup")
before=#sent
use(".bots control follow 2")
use(".bots addRoleBotsToGroup 1 100")
use(".bots control attack\n.server shutdown 5")
ok(#sent==before,"no user-supplied arguments or chained commands")
menu={"Add healer","gossip","Tank by spec","gossip"}
time=time+30;event("GOSSIP_SHOW")
ok(not has("치유 담당 추가"),"expired request")
click("봇 추가");failMenu=true;event("GOSSIP_SHOW")
ok(not has("치유 담당 추가"),"getter failure is safe")
failMenu=false
click("봇 추가");menu={"Add healer","gossip","unrelated","gossip"};event("GOSSIP_SHOW")
ok(not has("치유 담당 추가"),"one loose hit is not a bot menu")
use("파티")
menu={"Add healer","gossip","DPS by spec","gossip"};event("GOSSIP_SHOW")
ok(not has("치유 담당 추가"),"tab switch cancels waiting")
for _,cmd in ipairs(sent) do
    ok(cmd:match("^%.bots ") and not cmd:find("pulling",1,true) and not cmd:find("Group ",1,true),"registered family without unsupported arguments")
end
MoPBotControlKRDB.hideOnLogin=true;MoPBotControlKRFrame:Hide();event("PLAYER_LOGIN")
ok(not MoPBotControlKRFrame:IsShown(),"login visibility preference")
use("던전");ok(MoPBotControlKRFrame:IsShown() and MoPBotControlKRDB.dungeon,"open dungeon")
print("PASS "..calls.." bot / dungeon checks (Lua 5.1 simulation)")
