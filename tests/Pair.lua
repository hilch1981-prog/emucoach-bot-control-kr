local new=dofile("tests/Client.lua")
local total=0
for _,first in ipairs({true,false}) do
    local c=new()
    local E=c.g
    local function loadControl() c:load(".","MoP_BotControl_KR") end
    local function loadChat() c:load((os.getenv("BOTCHAT_REPO") or "../chat"),"BotChatKR") end
    if first then loadControl();loadChat() else loadChat();loadControl() end
    c:event("PLAYER_LOGIN");c:event("PLAYER_ENTERING_WORLD")
    local use=E.SlashCmdList.MOPBOTCONTROLKR
    c:check(c.hooks.GossipFrameOptionsUpdate==1,"only one menu hook")
    use(".bots manageparty");c:menu("Follow on","Attack")
    c:check(E.GossipTitleButton3.text=="따라오기 켜기" and E.GossipTitleButton3.resized==1,"single owner")
    c:event("GOSSIP_CLOSED")
    c.sent={}
    c:step(1)
    local target=c:unit("target","적",900)
    target.npc=true;target.enemy=true
    for _,ev in ipairs({"SAY","GUILD","WHISPER","RAID","RAID_WARNING","INSTANCE_CHAT","CHANNEL"}) do
        c:msg(ev,"공격",nil,nil,nil,4,"공쳇",0)
    end
    for _,s in ipairs({"공격할까?","선공 꺼줘?","공격 ㄴㄴ","힐러만 따라와","'공격'","시작","attack","그냥 공격","공격\n.bots control flee 1"}) do c:msg("PARTY",s) end
    c:msg("PARTY","공격","치유봇",c.units.party1.guid)
    c:msg("PARTY","공격","나","")
    c:msg("PARTY","공격","나","0x00000000000003E7")
    c:check(#c.sent==0 and not c:button("요청 보내기"),"no ambiguous or foreign intents")
    c:msg("PARTY","쉬자");use(".bots control attack")
    c:check(#c.sent==0 and c:logged("휴식"),"hold from own party")
    c:msg("PARTY","엠탐");c:step(4);use(".bots control attack")
    c:check(#c.sent==0,"manual rest survives mana check")
    c:msg("PARTY","가자");c:step(1)
    c:check(#c.sent==0,"resume does not attack")
    c.units.party1.mp=12;c:msg("PARTY","마나 딸린다");c:msg("PARTY","상태");use(".bot control attack")
    c:check(#c.sent==0 and c:logged("12%"),"mana status")
    c.units.party1.mp=100;c:step(4)
    c:check(#c.sent==0 and c:logged("마나 회복"),"notify only")
    c:msg("PARTY","물빵 좀");c:check(c:logged("마법사") and #c.sent==0,"food guidance")
    c:msg("PARTY","공격",nil,nil,502);c:msg("PARTY_LEADER","공격",nil,nil,502)
    c:check(c:button("요청 보내기") and #c.sent==0,"explicit confirm")
    c:click("요청 보내기");c:send(".bots control attack")
    c:check(#c.sent==1 and not c:button("요청 보내기"),"exactly once")
    c:step(1);c:msg("PARTY","공격");c.units.target.guid="0x0000000000000030";c:click("요청 보내기")
    c:check(#c.sent==1,"stale target")
    c:step(2);c:msg("PARTY","공격");c:msg("PARTY","공격하지 마")
    c:check(not c:button("요청 보내기"),"negation discards pending")
    c:msg("PARTY","준비됐어")
    c:step(2);c:msg("PARTY","공격");c:step(12)
    c:check(#c.sent==1 and not c:button("요청 보내기"),"no delayed sends")
    c:msg("PARTY","공격");c.units.party2.guid="0x0000000017D78403";c:event("GROUP_ROSTER_UPDATE")
    c:check(not c:button("요청 보내기"),"roster change")
    c:step(2);c:msg("PARTY","공격");c.units.party1.dead=true;c:click("요청 보내기")
    c:check(#c.sent==1,"recheck readiness on click")
    c.units.party1.dead=false
    c:step(2);c.leader=false;c:msg("PARTY","공격")
    c:check(not c:button("요청 보내기"),"leader")
    c.leader=true;c.raid=true;c:msg("RAID","따라와");c:msg("PARTY","따라와")
    c:check(not c:button("요청 보내기"),"no raid controls")
    c.raid=false;c.instance=true;c.kind="party";c:event("PLAYER_ENTERING_WORLD")
    c:step(2);c:msg("PARTY","따라와");c:check(not c:button("요청 보내기"),"instance category")
    c:msg("INSTANCE_CHAT","따라와");c:click("요청 보내기");c:send(".bots control follow 1")
    c:step(2);c.overlap=true;c:msg("INSTANCE_CHAT","선공 꺼")
    c:check(not c:button("요청 보내기") and #c.sent==2,"overlap")
    total=total+c.checks
end
print("PASS",total,"paired addons, both orders, speech boundaries and live revalidation")
