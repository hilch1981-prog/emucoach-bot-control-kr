-- Free talk in party chat: one bot answers, on this screen only, and talk never becomes a command.
local new=dofile("tests/Client.lua")
local c=new();local E=c.g
E.MoPBotControlKRDB={};E.BotChatKRDB={on=true,ambient=false}
for i=1,3 do E["ChatFrame"..i]:RegisterEvent(i==1 and "CHAT_MSG_PARTY" or "X") end
E.math=setmetatable({random=function() return 1 end},{__index=math})
local C=c:load(".","MoP_BotControl_KR");c:load((os.getenv("BOTCHAT_REPO") or "../chat"),"BotChatKR")
c:event("PLAYER_LOGIN");c:event("PLAYER_ENTERING_WORLD");c:step(2);c.sent={}
local A,B2=c.units.party1,c.units.party2
local function last() return c.sent[#c.sent] end
local function says() local n=0;for _,s in ipairs(c.sent) do if s[2]=="SAY" then n=n+1 end end;return n end
c:msg("PARTY","오늘 던전 어디 갈까?")
c:check(#c.sent==1 and last()[2]=="WHISPER" and last()[4]=="치유봇","one bot is asked by whisper, not four")
c:check(last()[1]~="오늘 던전 어디 갈까?" and last()[1]:find("OK",1,true),"never the exact words, so never a whispered command")
c:msg("WHISPER","OK, World of Warcraft 던전에 가요!","치유봇",A.guid);c:step(1)
c:check(c:logged("아제로스 던전에 가요!",1) and not c:logged("OK, ",1),"answer as a party line without the OK")
c:check(not c:logged("아제로스",2),"only where party chat is shown")
c:check(says()==0 and #c.sent==1,"an answer sends nothing")
-- fixed words stay commands
c:step(2);c:msg("PARTY","따라와");c:check(last()[1]==".bots control follow 1" and last()[2]=="SAY","command word");local n=#c.sent
-- an answer that contains a command word
c:step(6);c:msg("PARTY","마법사 뭐 하고 있어?");c:check(#c.sent==n+1 and last()[4]=="마법봇","called by class")
c:msg("WHISPER","공격","마법봇",B2.guid);c:step(1);c:check(says()==1 and #c.sent==n+1,"a bot cannot give orders")
-- silence and English are replaced by a short prepared line
c:step(3);n=#c.sent;c:msg("PARTY","마법봇 나 배고프다");c:check(#c.sent==n+1 and last()[4]=="마법봇","called by name")
local before=#c.logs;c:step(6);c:check(#c.logs==before+1 and c.logs[#c.logs][2]:find("마법봇",1,true),"one prepared line")
c:msg("WHISPER","늦은 대답이에요","마법봇",B2.guid);c:step(1);c:check(not c:logged("늦은 대답"),"late answer hidden")
c:step(9);n=#c.sent;c:msg("PARTY","치유봇 심심하다");c:msg("WHISPER","lol, me too!","치유봇",A.guid);c:step(1);c:check(not c:logged("me too"),"English dropped")
-- facts from the game, not from the model
c:step(9);n=#c.sent;c:msg("PARTY","치유봇 너 직업이 뭐야?");c:step(2)
c:check(#c.sent==n and c:logged("저 사제예요."),"real class")
A.mp=37;c:step(5);c:msg("PARTY","치유봇 지금 마나 어때?");c:step(2);c:check(c:logged("마나 37%"),"real mana")
c:step(9);n=#c.sent;c:msg("PARTY","치유봇 공격하지 마");c:step(2);c:check(#c.sent==n and c:logged("공격 금지"),"an order in other words is not promised")
-- limits
c:step(9);n=#c.sent
for _,s in ipairs({"hello there","/댄스 해","!안녕하세요","|Hitem:1|h[검]|h 어때",("가"):rep(80)}) do c:msg("PARTY",s) end
c:msg("PARTY","안녕하세요","다른사람","0x0000000000000063");c:msg("GUILD","안녕하세요");c:msg("SAY","안녕하세요")
c:step(3);c:check(#c.sent==n,"English, links, other people and other channels")
c.units.player.combat=true;c:msg("PARTY","이거 어렵다 진짜");c:check(#c.sent==n,"quiet in combat");c.units.player.combat=false
c:unit("party3","친구",77);c.party=3;c:event("GROUP_ROSTER_UPDATE")
c:msg("PARTY","저녁 뭐 먹지 그래");c:step(3);c:check(#c.sent==n,"talk between people is left alone")
c:msg("PARTY","힐러 고마워");c:step(9);c:check(#c.sent==n,"no party text relayed while a person is in the group")
c.party=2;c.units.party3=nil;c:event("GROUP_ROSTER_UPDATE");c:step(3)
E.SlashCmdList.BOTCHATKR("파티대화 끄기");n=#c.sent;c:msg("PARTY","힐러 안녕");c:step(3);c:check(#c.sent==n,"switch")
E.SlashCmdList.BOTCHATKR("파티대화 켜기");E.SlashCmdList.BOTCHATKR("파티ai");c:msg("PARTY","힐러 안녕");c:step(3);c:check(#c.sent==n,"without the server AI")
print("PASS",c.checks,"party talk")
