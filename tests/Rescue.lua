-- Check the rescue row without issuing live orders.
local new=dofile("tests/Client.lua")
local count=0
for _,enabled in ipairs({true,false}) do
    local c=new()
    local E=c.g
    E.MoPBotControlKRDB={aidBar=enabled}
    local C=c:load(".","MoP_BotControl_KR")
    c:event("PLAYER_LOGIN");c:event("PLAYER_ENTERING_WORLD");c:step(1)
    local use=E.SlashCmdList.MOPBOTCONTROLKR
    -- The fixture has two party bots. Empty positions must stay hidden.
    local function row(on)
        c:check(C.db.aidBar==on,"saved row state")
        c:check(C.quickRow()==(on and 58 or 32),"quick row height")
        for i=1,4 do
            local btn=E["MoPBotQuick81aid"..i]
            c:check(btn and not not btn:IsShown()==(on and i<=c.party),"rescue slot "..i)
        end
    end
    row(enabled)
    c.lock=true;c.units.player.combat=true;use("구조")
    row(enabled)
    c.lock=false;c.units.player.combat=false;c:event("PLAYER_REGEN_ENABLED")
    use("구조 단추");row(not enabled)
    use("구조");row(enabled)
    c:check(#c.sent==0,"appearance never sends orders")
    count=count+c.checks
end
print("PASS",count,"rescue row and combat lock")
