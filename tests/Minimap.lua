-- Lua 5.1. Opening an addon window must never dispatch a bot request.
local new=dofile("tests/Client.lua")
local total=0
local function session(db,build,late)
    local c=new()
    local E=c.g
    c.build=build or 18414
    E.MoPBotControlKRDB=db
    local map=E.CreateFrame("Frame","Minimap",E.UIParent)
    function map:GetWidth() return 140 end
    function map:GetHeight() return 140 end
    if late then E.Minimap=nil end
    local C=c:load(".","MoP_BotControl_KR")
    c:event("PLAYER_LOGIN")
    E.Minimap=map
    c:event("PLAYER_ENTERING_WORLD")
    return c,C,E.MoPBotControlKRMinimapButton
end
local db={hideOnLogin=true,tab="dungeon",x=50,y=12,point="TOP",relativePoint="TOP"}
local c,C,b=session(db)
c:check(b and b:IsVisible() and not C.main:IsShown() and not C.mini:IsShown(),"closed at login")
local x,y=b.point[4],b.point[5]
c:check(b.parent==c.g.Minimap and x<0 and y>0 and math.abs(x*x+y*y-6400)<.01,"upper left rim")
for _,e in ipairs({"PLAYER_ENTERING_WORLD","UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED"}) do c:event(e) end
local count=0
for _,v in ipairs(c.frames) do if v:GetName()=="MoPBotControlKRMinimapButton" then count=count+1 end end
c:check(count==1 and b==c.g.MoPBotControlKRMinimapButton,"only one button")
b:OnEnter()
c:check(c.g.GameTooltip:GetText()=="봇 제어","tooltip")
b:OnLeave()
c:check(not c.g.GameTooltip:IsShown(),"tooltip closes")
b:OnClick("LeftButton")
c:check(C.main:IsShown() and db.tab=="dungeon" and db.x==50 and db.y==12,"restore tab and position")
b:OnClick("LeftButton")
c:check(not C.main:IsShown() and db.hideOnLogin and b:IsVisible(),"hide keeps button")
b:OnClick("RightButton")
c:check(C.mini:IsShown() and not C.main:IsShown(),"toggle compact")
b:OnClick("LeftButton")
c:check(C.main:IsShown() and not C.mini:IsShown(),"compact to full")
b:OnClick("RightButton")
c:check(C.mini:IsShown() and not C.main:IsShown(),"full to compact")
b:OnClick("RightButton")
c:check(not C.mini:IsShown() and not C.main:IsShown() and b:IsVisible(),"close compact")
C.slash("잠금");b:OnClick("MiddleButton")
c:check(not db.minimapLower and b.point[4]==x and b.point[5]==y,"locked")
C.slash("잠금");b:OnClick("MiddleButton")
c:check(not C.main:IsShown() and not C.mini:IsShown(),"move keeps windows closed")
c:check(db.minimapLower and b.point[4]<0 and b.point[5]<0 and not b.OnUpdate,"lower left")
c:check(#c.sent==0,"no requests on click or move")
total=total+c.checks
c,C,b=session(db)
c:check(b.point[4]<0 and b.point[5]<0 and not C.main:IsShown() and not C.mini:IsShown(),"persist")
b:OnClick("MiddleButton")
c:check(not db.minimapLower and b.point[4]==x and b.point[5]==y,"return to top")
b:OnClick("LeftButton");b:OnClick("MiddleButton")
c:check(C.main:IsShown() and db.tab=="dungeon" and db.x==50 and db.y==12,"move preserves active window")
C.slash("위치 초기화")
c:check(not db.minimapLower and b.point[4]==x and b.point[5]==y and #c.sent==0,"reset")
total=total+c.checks
c,C,b=session({minimapLower="oops",hideOnLogin=true},18414,true)
c:check(b and b.point[4]==x and b.point[5]==y,"late minimap and malformed position")
total=total+c.checks
c,C,b=session({},18415)
c:check(not b and #c.sent==0,"build guard")
print("Minimap OK",total+c.checks)
