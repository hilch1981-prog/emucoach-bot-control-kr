local new=dofile("tests/Client.lua")
local total=0
for _,first in ipairs({true,false}) do
    local c=new()
    local E=c.g
    E.BotChatKRDB={partyTalk=false}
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
    c:msg("PARTY","쉬자");c:step(2)
    c:check(#c.sent==0 and c:logged("휴식"),"hold from own party")
    c:msg("PARTY","엠탐");c:step(4)
    c:check(#c.sent==0,"manual rest survives mana check")
    c:msg("PARTY","가자");c:step(1)
    c:check(#c.sent==1 and c.sent[1][1]==".bots control flee 0","resume only clears retreat");c.sent={}
    c.units.party1.mp=12;c:msg("PARTY","마나 딸린다");c:msg("PARTY","상태");use(".bot control attack")
    c:check(#c.sent==0 and c:logged("12%"),"mana status")
    c.units.party1.mp=100;c:step(4)
    c:check(#c.sent==0 and c:logged("마나 회복"),"notify only")
    c:msg("PARTY","물빵 좀");c:check(c:logged("마법사") and #c.sent==0,"food guidance")
    local n=0
    local function same(why) c:check(#c.sent==n,why) end
    local function sent(cmd,why)
        if cmd==".bots control attack" or cmd==".bots control aggressive 1" then
            c:check(c.sent[n+1] and c.sent[n+1][1]==".bots control flee 0" and c.sent[n+1][2]=="SAY","release first")
            n=n+1
        end
        c:send(cmd);n=n+1;same(why)
    end
    c:msg("PARTY","공격",nil,nil,502);c:msg("PARTY_LEADER","공격",nil,nil,502)
    sent(".bots control attack","party speech is sent once without a window")
    c:check(not c:button("요청 보내기") and not E.MoPBotConfirm81 and c:logged("파티 대화 · 선택 대상 공격"),"no window, one notice")
    c:step(12);same("no repeats")
    for say,cmd in pairs({["따라와"]="follow 1",["따라오지 마"]="follow 0",["후퇴!"]="flee 1",["후퇴 꺼"]="flee 0",
        ["선공 켜"]="aggressive 1",["선공 꺼"]="aggressive 0"}) do
        c.units.target=nil;c:step(1);c:msg("PARTY",say);sent(".bots control "..cmd,say)
    end
    -- Ordinary conversation that only contains a command word never runs.
    for _,say in ipairs({"공격할까?","후퇴?","따라와?","따라와 줘서 고마워","이제 공격해도 되나요","아까 후퇴 좋았어","나 따라와도 돼","선공 몹 많네",
        "공격하지 마","힐러만 따라와","탱만 공격"}) do c:step(1);c:msg("PARTY",say) end
    same("no accidental commands")
    local foe=c:unit("target","적",900);foe.npc=true;foe.enemy=true
    c:step(1);c:msg("PARTY","쉬자");same("rest is passive");c:msg("PARTY","공격");sent(".bots control attack","explicit attack clears rest")
    c:msg("PARTY","가자");sent(".bots control flee 0","resume sends no attack")
    c.units.party1.dead=true;c:step(1);c:msg("PARTY","공격");same("readiness is checked");c.units.party1.dead=false
    foe.hp=0;c:step(1);c:msg("PARTY","공격");same("dead target");foe.hp=100
    c:step(2);c.leader=false;c:msg("PARTY","공격");same("leader");c.leader=true
    c.raid=true;c:msg("RAID","따라와");sent(".bots control follow 1","raid leader command")
    c:msg("PARTY","따라와");same("do not repeat a command immediately")
    c:step(2);c.leader=false;c:msg("RAID","따라와");same("raid member cannot command")
    c.leader=true
    c.raid=false;c.instance=true;c.kind="party";c:event("PLAYER_ENTERING_WORLD")
    c:step(2);c:msg("PARTY","따라와");same("instance category")
    c:step(1);c:msg("INSTANCE_CHAT","따라와");sent(".bots control follow 1","instance party")
    c:step(2);c.overlap=true;c:msg("INSTANCE_CHAT","선공 꺼");sent(".bots control aggressive 0","overlap allows deactivation");c:step(1);c:msg("INSTANCE_CHAT","선공 켜");same("overlap forbids activation")
    total=total+c.checks
end
print("PASS",total,"paired addons, both orders, speech boundaries and live revalidation")
