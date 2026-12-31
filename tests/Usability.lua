local new=dofile("tests/Client.lua")
local c=new()
local E=c.g
E.BotChatKRDB={on=true,human={},gap=60,guild=false}
c:load((os.getenv("BOTCHAT_REPO") or "../chat"),"BotChatKR")
c:load(".","MoP_BotControl_KR")
c:event("PLAYER_LOGIN")
local use=E.SlashCmdList.MOPBOTCONTROLKR
use("대화")
c:check(E.MoPBotControlKRDB.tab=="settings" and not c:has("공쳇") and not c:has("잡담"),"only optional party settings")
local before=#c.joins
local pref=E.BotChatKRChannel81.auto
local function link()
    c:click("파티 대화 연동  ·  "..(E.BotChatKRBridge81.enabled() and "켜짐" or "꺼짐"))
    c:check(E.BotChatKRChannel81.auto==pref and E.BotChatKRDB.gap==60,"party link cannot change channels")
end
link()
c:check(#c.joins==before and not E.BotChatKRBridge81.enabled() and not c:logged("공쳇 참여 미확인"),"party-only response")
c:msg("PARTY","쉬자");c:check(not c:logged("새 공격 요청을 보류"),"disabled")
link()
local t=c:unit("target","망령",900)
t.npc=true;t.enemy=true
link();c:msg("PARTY","공격");c:check(#c.sent==0,"opted-out bridge sends nothing")
link();c:step(1);c:msg("PARTY","지금 공격하지 마!");c:msg("PARTY","공격")
c:check(#c.sent==0,"negative intent holds the next request")
c:msg("PARTY","가자");c:step(1);c:msg("PARTY","공격")
c:check(#c.sent==1 and not c:button("요청 보내기"),"immediate request")
c.sent={}
use("설정")
c:click("전투 시 소형  ·  꺼짐")
c:event("PLAYER_REGEN_DISABLED")
c:check(E.MoPBotMini81:IsShown(),"auto mini")
c:event("PLAYER_REGEN_ENABLED")
c:check(E.MoPBotControlKRFrame:IsShown() and E.MoPBotControlKRDB.tab=="settings","restore window")
c:click("진단 미리보기");c:check(E.MoPBotPreview81:IsVisible(),"preview")
use("")
c:check(not E.MoPBotPreview81:IsShown(),"hide dialogues with control")
c:check(#c.sent==0,"settings and chat do not send messages")
print("PASS",c.checks,"paired status and preferences, prompt invalidation, combat restore")
