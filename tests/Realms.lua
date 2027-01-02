-- 5.7.0: 봇의 말은 KOR에 나온다. 사람 사이의 공개 채널 글은 그대로 지나가는지 본다.
-- In-memory channel relay. No network. Two independently isolated tabs and event loops.
local new=dofile("tests/Client.lua")
local function client(zone,slot,tab,char,id)
    local c=new()
    c.area=zone
    c:unit("player",char,id,"TANK")
    c.slots={[slot]="공개 - "..zone,[2]="거래 - 대도시"}
    c.g.ChatFrame1.channelList={c.slots[2]};c.g.ChatFrame1.zoneChannelList={2}
    c.slot=slot;c.tab=tab;c.party=0
    table.insert(c.g["ChatFrame"..tab].channelList,c.slots[slot])
    table.insert(c.g["ChatFrame"..tab].zoneChannelList,1)
    table.insert(c.g["ChatFrame"..tab].channelList,"KOR");table.insert(c.g["ChatFrame"..tab].zoneChannelList,0);c.korIn=true
    c.who={"가계획","가기만세","가나지","유저"}
    c:load((os.getenv("BOTCHAT_REPO") or "../chat"),"BotChatKR");c:load(".","MoP_BotControl_KR")
    c:event("PLAYER_LOGIN");c:event("PLAYER_ENTERING_WORLD");c:step(3)
    c:check(#c.joins==0,"no duplicate join of General")
    c:event("CHAT_MSG_CHANNEL_NOTICE","YOU_JOINED","","",slot..". "..c.slots[slot],"","",1,slot,c.slots[slot])
    c:step(2);c:event("WHO_LIST_UPDATE")
    return c
end
local a=client("비취 숲",3,1,"테스터가",501)
local b=client("비취 숲",7,2,"테스터나",502)
local deliveries=0
local function typed(sender,message)
    local unit=sender.units.player
    local actual=sender.slots[sender.slot]
    for _,c in ipairs({a,b}) do
        if c.slots[c.slot]==actual then
            local event="CHAT_MSG_CHANNEL"
            c:msg("CHANNEL",message,unit.name,unit.guid,nil,c.slot,actual,1)
            local real,who=c:filter(event,message,unit.name,"",c.slot..". "..actual,"","",1,c.slot,actual,0,42,unit.guid)
            c:check(real==message and who==unit.name,"real person untouched")
            for i=1,3 do
                local f=c.g["ChatFrame"..i]
                for _,n in pairs(f.channelList) do
                    if n==actual and f:IsEventRegistered(event) then f:AddMessage(real);deliveries=deliveries+1 end
                end
            end
        end
    end
end
typed(a,"공격");typed(b,"따라와")
a:step(180);b:step(180)
for _,c in ipairs({a,b}) do
    c:check(c:logged("공격",c.tab) and c:logged("따라와",c.tab),"two simulated directions")
    c:check(#c.sent==0 and not c:button("요청 보내기"),"no bot broadcast")
    c:check(c:logged("[봇]",c.tab) and not c:logged("[봇]",3),"only participating tab")
    c:check(c.g.ChatFrame1.zoneChannelList[1]==2 and c.g["ChatFrame"..c.tab].zoneChannelList[c.tab==1 and 2 or 1]==1,"zone configuration unchanged")
    c.g.SlashCmdList.BOTCHATKR("상태")
    c:check(c:logged("공개 채널 참여 중 · /"..c.slot),"receive evidence")
    c:check(c:logged("KOR 채널 참여 중 · /9") and c:logged("[9. KOR]",c.tab),"bot talk in KOR")
    c:check(#c.subscriptions==0 and  #c.joins==0,"respect hand-picked tab")
end
b.g.SlashCmdList.BOTCHATKR("끄기")
typed(a,"이동 중")
b:check(b:logged("이동 중",2) and not b:logged("이동 중",1),"turning off local talk keeps real person route")
b.logs={};b:step(60);b:check(not b:logged("[봇]"),"no ambient posts after stop")
b:check(deliveries==6,"one route per real message")
b.slots[b.slot]="공개 - 오그리마"
b:event("PLAYER_ENTERING_WORLD");typed(a,"다른 지역")
b:check(deliveries==7 and not b:logged("다른 지역",2),"no cross-zone relay")
print("PASS",a.checks+b.checks,"two simulated zone channels with independent routes")
