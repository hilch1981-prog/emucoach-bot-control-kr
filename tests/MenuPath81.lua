-- Reproduce the Korean 18414 client's add -> back -> management navigation.
local new=dofile("tests/Client.lua")
local total=0
for _,order in ipairs({"chat-first","control-first","control-only"}) do
    local c=new()
    local E=c.g
    local function chat() c:load(os.getenv("BOTCHAT_REPO") or "../chat","BotChatKR") end
    if order=="chat-first" then chat() end
    local C=c:load(".","MoP_BotControl_KR")
    if order=="control-first" then chat() end
    c.units.npc=c.units.player
    c:event("PLAYER_LOGIN");c:event("PLAYER_ENTERING_WORLD")
    local party={"Attack","Pull","Flee on","Flee off","Follow on","Follow off","Aggressive on","Aggressive off","Party management","Development"}
    local partyKo={"공격","끌어오기","후퇴 켜기","후퇴 끄기","따라오기 켜기","따라오기 끄기","공격 태세 켜기","공격 태세 끄기","파티 관리","개발용 메뉴"}
    local role={"Add tank","Add DPS","Add healer","PvP Gear off","Tank by spec","DPS by spec","Healer by spec","back"}
    local roleKo={"방어 담당 추가","공격 담당 추가","치유 담당 추가","플레이어 간 전투 장비 (꺼짐)","방어 전문화 선택","공격 전문화 선택","치유 전문화 선택","뒤로"}
    local function page(items,expected)
        local n,m=#c.sent,#c.clicks
        c:menu(unpack(items))
        for i,s in ipairs(expected) do
            local b=E["GossipTitleButton"..(i+2)]
            c:check(b.id==i and b.type=="Gossip" and b:GetText()==s,order.." "..items[i].." -> "..b:GetText())
        end
        c:check(#c.sent==n and #c.clicks==m and E.GossipTitleButton1.text=="Attack","no automatic picks, sends or quest edits")
    end
    local function pick(i)
        local n=#c.clicks
        E.SelectGossipOption(i)
        c:check(#c.clicks==n+1 and c.clicks[#c.clicks]==i,"manual ID preserved")
        c:event("GOSSIP_CLOSED");c:step(.05)
    end
    C.send("add");page(role,roleKo);pick(8);page(party,partyKo)
    pick(9);page(role,roleKo);pick(5)
    page({"Warrior Protection","back"},{"방어 전사","뒤로"})
    pick(2);page(role,roleKo);pick(8);page(party,partyKo)
    pick(10);page({"Reload spell/action stores","back"},{"주문과 행동 자료 다시 불러오기","뒤로"})
    pick(2);page(party,partyKo)
    c:check(c.hooks.GossipFrameOptionsUpdate==1 and #c.filters.CHAT_MSG_PARTY==1,"single display and chat filter")
    c:check(#c.sent==1,"only the original button sent a request")
    pick(9);c:step(3);page(role,roleKo)
    c:step(1);C.send("add");page(role,roleKo);pick(8)
    c:unit("npc","다른 대상",80);page(party,party)
    c.units.npc=c.units.player
    c:step(1);C.send("add");page(role,roleKo);pick(8);C.hide();page(party,partyKo)
    C.slash("원문");c:step(1);C.send("add");page(role,role);pick(8);page(party,party)
    C.slash("병기");c:step(1);C.send("add");c:menu(unpack(role));pick(8);c:menu(unpack(party))
    c:check(E.GossipTitleButton3.text=="공격  (Attack)","bilingual navigation")
    c:check(not E.EmuCoachBotLocale81.translate("Someone off","role"),"unknown suffix untouched")
    total=total+c.checks
end
print("PASS",total,"8.1 Korean menu navigation, all load orders")
