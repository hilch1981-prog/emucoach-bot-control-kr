-- The quick buttons behave as the last row of the main and mini windows, also in combat.
local new=dofile("tests/Client.lua")
local c=new();local E=c.g
E.MoPBotControlKRDB={tab="party",quickPos={point="CENTER",relativePoint="CENTER",x=5,y=5}}
local C=c:load(".","MoP_BotControl_KR")
c:event("PLAYER_LOGIN");c:event("PLAYER_ENTERING_WORLD");C.open("party");c:step(1)
local Q,M,S=E.MoPBotQuick81,C.main,C.mini
local function at(x,y) return Q.point[1]=="BOTTOMLEFT" and Q.point[2]==E.UIParent and Q.point[4]==x and Q.point[5]==y end
c:check(C.db.quickPos==nil,"old separate position removed")
c:check(Q:IsShown() and Q.host==M and at(108,206),"in the last row of the window")
M.left,M.bottom=300,50
M:OnDragStart();c:step(.02);c:check(at(308,56),"follows while dragging");M:OnDragStop()
C.slash("잠금");M.left=10;M:OnDragStart();c:check(not M.moving and at(308,56),"one lock");C.slash("잠금");M.left=300
C.view(true);S.left,S.bottom=40,60;c:step(1);c:check(Q.host==S and at(48,66),"row of the mini bar")
C.hide();c:check(not Q:IsShown(),"closes with the window")
C.slash("단축키 살려줘 F5");c:check(c.bindings.F5=="MoPBotQuick81heal","key works while closed")
C.open("party");c:check(Q:IsShown() and Q.host==M,"opens with the window")
-- a fight: every control stays free of blocked actions
c.units.player.combat=true;M:OnDragStart();c:event("PLAYER_REGEN_DISABLED");c:check(not M.moving,"drag ends with the fight")
c.lock=true;local p=Q.point
M:OnDragStart();c:check(not M.moving and c:logged("전투가 끝난 뒤에 옮기세요"),"no moving in a fight")
for _,t in ipairs({"dungeon","settings","plan","party"}) do C.open(t);c:step(1);c:check(M.point[1]=="BOTTOMLEFT" and M.point[5]==50,"bottom edge stays "..t) end
c:press("MoPBotQuick81heal");c:check(#c.sent==1,"heal in the row")
C.view(true);c:step(1);c:check(S:IsShown() and S.row.hint:IsShown() and Q:IsShown(),"mini in a fight")
C.hide();c:step(1);c:check(Q:IsShown() and Q.point==p,"buttons remain until the fight ends")
C.open("party");c:check(not M.row.hint:IsShown(),"back in its row")
C.layout();C.slash("크기 90");C.slash("위치 초기화");c:check(M.point[1]=="BOTTOMLEFT" and C.later=="reset","size and place wait");C.hide()
c.lock=false;c.units.player.combat=false;c:event("PLAYER_REGEN_ENABLED");c:check(not Q:IsShown(),"then they close too")
c:check(M.point[1]=="CENTER" and not C.later and C.db.scale==.9,"and are applied")
C.open("plan");c:check(Q:IsShown() and not M.lifted,"settled")
-- opened in the middle of a fight
C.hide();c.lock=true;C.open("party");c:check(M.row.hint:IsShown() and not Q:IsShown(),"says why the row is empty");c.lock=false
c:event("PLAYER_REGEN_ENABLED");c:check(Q:IsShown() and not M.row.hint:IsShown(),"appears afterwards")
C.toggleQuick();c:check(not Q:IsShown() and not M.row:IsShown(),"row removed");C.toggleQuick();c:check(Q:IsShown(),"and back")
-- automatic mini bar
C.db.autoMini=true;C.open("party");c:event("PLAYER_REGEN_DISABLED");c.lock=true;c:step(1);c:check(S:IsShown() and Q.host==S,"moves along before the lock")
c.lock=false;c:event("PLAYER_REGEN_ENABLED");c:check(M:IsShown() and Q.host==M,"and back")
print("PASS",c.checks,"quick buttons joined to the windows")
