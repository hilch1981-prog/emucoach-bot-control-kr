-- The chat tab must be independent of load order. Conversation presets
-- never opt a player into forwarding text, or change an explicit AI choice.
local new=dofile("tests/Client.lua")
local count=0
for _,first in ipairs({true,false}) do
    for _,opt in ipairs({true,false}) do
        local c=new()
        local E=c.g
        E.BotChatKRDB={llm=opt,userAI=opt,partyAI=not opt}
        local C
        local function control() C=c:load(".","MoP_BotControl_KR") end
        local function chat() c:load(os.getenv("BOTCHAT_REPO") or "../chat","BotChatKR") end
        if first then control();chat() else chat();control() end
        c:event("PLAYER_LOGIN");c:event("PLAYER_ENTERING_WORLD");c:step(1)
        local use=E.SlashCmdList.MOPBOTCONTROLKR
        use("설정");c:check(C.db.tab=="settings","settings")
        use("대화");c:check(C.db.tab=="chat","chat tab")
        local api=E.BotChatKRBridge81.chat
        for _,p in ipairs({{"loud",20},{"normal",40},{"quiet",300}}) do
            api.mood(p[1])
            local v=api.view()
            c:check(api.moodNow()==p[1] and v.gap==p[2],"mood "..p[1])
            c:check(v.user==opt and v.llm==opt and v.partyAI==not opt,"privacy preserved")
        end
        api.toggle("ambient")
        c:check(not api.view().ambient and not api.moodNow(),"custom")
        api.toggle("ambient")
        c:check(api.moodNow()=="quiet","restored")
        c:check(#c.sent==0,"no messages or commands")
        count=count+c.checks
    end
end
print("PASS",count,"chat tab, presets, AI preference and load order")
