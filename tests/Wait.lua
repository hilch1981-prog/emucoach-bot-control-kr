-- the seconds shown while an answer is awaited must be a true upper bound
local K=dofile("tests/tests_lib/PartyFixture.lua");local total,bad=0,0
local function ok(x,s) total=total+1;if not x then bad=bad+1;print("FAIL",s) end end
local own=".bots manageselectedbot"
local function make() local c=K.make({base="공개",enum=true,member=true,party=2,control=true});c:step(2)
    c.C.db.autoRead=false;c.units.target=c.units.party1;c.logs={};return c end
local function shown(c) for i=#c.logs,1,-1 do local n=c.logs[i][2]:match("(%d+)초 뒤");if n then return tonumber(n) end end end
local function blocked(c) return c.C.asking(c.g.UnitGUID("target")) and true or false end
-- the reported case: back on A, own macro on A, then B is chosen
do local c=make();c.C.backAt=c.g.GetTime();c.C.backBot=c.units.party1.guid;c.g.SendChatMessage(own,"SAY");c.units.target=c.units.party2
    local n=#c.sent;c.C.send("selected");ok(#c.sent==n,"held");local s=shown(c);ok(s==20,"20 seconds are announced: "..tostring(s));ok(not c:logged("10초 안에"),"no false 10 seconds")
    c:step(15);ok(blocked(c),"still held after 15");c.logs={};c.C.send("selected");local s2=shown(c);ok(s2==s-15,"the number counts down "..tostring(s2))
    c:step(s2);ok(not blocked(c),"free when promised");n=#c.sent;c.C.send("selected");ok(#c.sent==n+1,"and the button works") end
-- only the menu page is awaited
do local c=make();c.C.backAt=c.g.GetTime();c.C.backBot=c.units.party1.guid;c.C.send("selected");ok(shown(c)==8,"page alone: "..tostring(shown(c)));c:step(8);ok(not blocked(c),"free after 8") end
-- an answer that arrives frees the button earlier
do local c=make();c.g.SendChatMessage(own,"SAY");c.units.target=c.units.party2;c.C.send("selected");ok(shown(c)==20,"other bot asked "..tostring(shown(c)))
    c.g.GetGossipOptions=function() return "Follow (on)","gossip","Flee (off)","gossip","Aggressive (on)","gossip" end;c:event("GOSSIP_SHOW");ok(not blocked(c),"free at once after the answer") end
-- reading all bots: no number until it has ended, then the true one
for _,late in ipairs({false,true}) do local c=make();c.C.backAt=c.g.GetTime();c.C.backBot=c.units.party1.guid;c:press("MoPBotQuick81read");c.logs={};c.C.send("selected")
    ok(c:logged("읽는 중입니다") and not shown(c),"no made-up seconds while reading all");c.logs={}
    if not late then c.g.GetGossipOptions=function() return "Follow (on)","gossip","Flee (off)","gossip","Aggressive (on)","gossip" end;for _=1,3 do c:event("GOSSIP_SHOW") end end
    local t=0;while c.C.batching() and t<9 do c:step(1);t=t+1 end
    local s=shown(c);ok(s,"the end names the seconds");local n=0;while (blocked(c) or c.C.batching()) and n<40 do c:step(1);n=n+1 end;ok(s and n<=s,"held "..n.." after the end, announced "..tostring(s)) end
-- random orders: never held longer than announced, never announced below one second
math.randomseed(81)
local longest=0
for run=1,400 do local c=make()
    for _=1,math.random(1,5) do
        local what=math.random(5)
        if what==1 then c.C.backAt=c.g.GetTime();c.C.backMixed=nil;c.C.backBot=c.units.target.guid
        elseif what==2 then c.g.SendChatMessage(own,"SAY")
        elseif what==3 then c.units.target=c.units["party"..math.random(2)]
        elseif what==4 then c:press("MoPBotQuick81read")
        else c:step(math.random(6)) end
    end
    local guard=0;while c.C.batching() and guard<9 do c:step(1);guard=guard+1 end
    ok(not c.C.batching(),"reading ends")
    local left,t=c.C.waitLeft(),0
    while blocked(c) and t<40 do c:step(1);t=t+1 end
    longest=math.max(longest,t)
    ok(t<=left and left>=1 and left<=20,"run "..run..": held "..t.." announced "..left)
end
ok(longest>10,"the old text was really wrong in some orders "..longest)
print(bad==0 and "PASS" or "BAD",total-bad,"of",total,"announced waiting time");assert(bad==0)
