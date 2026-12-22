local rows, filters, choices = {}, {p={},l={},t={}}, {p={},l={},t={}}
local colors={[0]="180,30,40,255",[1]="190,40,50,255",[2]="120,90,45,255",[3]="0,118,168,255",[4]="0,130,130,255",[11]="0,118,168,255"}
local types={["0"]="TRAM",["1"]="METRO",["2"]="VLAK",["3"]="BUS",["4"]="LOD",["11"]="TROL"}
local last, title, status, count, detail, path
local boardTitle
local function opt(m,k,v) SKIN:Bang("!SetOption",m,k,tostring(v)) end
local function show(m,b) SKIN:Bang(b and "!ShowMeter" or "!HideMeter",m) end
local function active(t) return next(t)~=nil end
local function allowed(t,v) return not active(t) or t[v] end
local function save()
 local f=io.open(path,"w"); if not f then return end
 for k,t in pairs(filters) do for v in pairs(t) do f:write(k,"\t",v,"\n") end end
 f:write("count\t",count,"\n","detail\t",detail and "1" or "0","\n"); f:close()
end
function Initialize()
 path=SKIN:GetVariable("CURRENTPATH").."Board.local.txt"
 count=6; detail=false; title="PID"; status="Loading..."
 local f=io.open(path,"r"); if f then
 for line in f:lines() do local k,v=line:match("^(.-)\t(.*)$"); if filters[k] then filters[k][v]=true elseif k=="count" then count=math.max(1,math.min(12,tonumber(v) or 6)) elseif k=="detail" then detail=v=="1" end end
 f:close() end
end
function Toggle(k,i)
 local v=choices[k][i]; if v then filters[k][v]=not filters[k][v] or nil; save(); Render() end
end
function Clear(k) filters[k]={}; save(); Render() end
function RowClick(i) local r=visible[i]; if r then filters.l[r[2]]=not filters.l[r[2]] or nil; save(); Render() end end
function Count(delta) count=math.max(1,math.min(12,count+delta)); save(); Render() end
function Mode() detail=not detail; save(); Render() end
visible={}
function Render()
 local y=34
 for _,k in ipairs({"p","t","l"}) do
 local set={}; for _,r in ipairs(rows) do local v=r[k=="p" and 4 or k=="t" and 9 or 2]; if v and v~="" then set[v]=true end end
 for v in pairs(filters[k]) do set[v]=true end
 local a={}; for v in pairs(set) do a[#a+1]=v end; table.sort(a); choices[k]=a
 local display=(k~="l" and #a>1) or active(filters[k])
 local x=12
 for i=1,16 do
 local m="Filter"..k..i; local v=a[i]; local label=k=="t" and (types[v] or v) or v
 local w=k=="t" and 46 or 18
 if display and v then
 if x+w>324 then x=12;y=y+21 end
 opt(m,"X",x+w/2);opt(m,"Y",y+9);opt(m,"StringAlign","CenterCenter");opt(m,"W",w);opt(m,"H",18);opt(m,"Padding","0,0,0,0");opt(m,"Text",label);opt(m,"SolidColor",filters[k][v] and "255,54,54,255" or "70,70,70,255");show(m,true);x=x+w+3
 else show(m,false) end
 end
 local m="Clear"..k; show(m,active(filters[k]));opt(m,"X",340);opt(m,"Y",y)
 if display then y=y+21 end
 end
 visible={}; local now=os.time()
 for _,r in ipairs(rows) do if #visible<count and tonumber(r[10]) and tonumber(r[10])>=now and allowed(filters.p,r[4]) and allowed(filters.l,r[2]) and allowed(filters.t,r[9]) then visible[#visible+1]=r end end
 for i=1,12 do
 local r=visible[i]; SKIN:Bang(r and "!ShowMeterGroup" or "!HideMeterGroup","Row"..i)
 if r then
 local function set(n,v) opt(n..i,"Text",v) end
 local function pos(n,dy) opt(n..i,"Y",y+dy) end
 set("Line",r[2]);set("Head",r[3]);set("Platform",r[4]~="" and r[4] or "?");set("Time",r[5]);set("Detail",r[8]);set("Minutes",math.max(0,math.ceil((tonumber(r[10])-now)/60)).." min")
 opt("Badge"..i,"Shape","Rectangle 12,"..y..",24,24 | Fill Color "..(colors[tonumber(r[9])] or "90,90,90,255").." | StrokeWidth 0")
 opt("PlatformBadge"..i,"Shape","Rectangle 209,"..(y+5)..",16,16 | Fill Color 85,85,85,255 | StrokeWidth 0")
 pos("Line",2);pos("Head",detail and 0 or 3);pos("Platform",13);pos("Time",3);pos("Detail",3);pos("Minutes",2)
 local info={}; for j=11,11 do if r[j] and r[j]~="" then info[#info+1]=r[j] end end
 if r[13] and r[13]~="" and title:find(" / ",1,true) then info[#info+1]=r[13] end
 set("Vehicle",table.concat(info," | "));pos("Vehicle",17);show("Vehicle"..i,detail and #info>0)
 y=y+((detail and #info>0) and 34 or 27)
 end end
 opt("MeterTitle","Text",title);opt("MeterLegend","Text",status.." | "..count);opt("MeterLegend","Y",y+3);opt("ModeButton","Text",detail and "DETAIL" or "KOMPAKT");opt("ModeButton","Y",y+3)
 opt("MeterBackground","Shape","Rectangle 0,0,360,"..(y+24).." | Fill Color #BackgroundColor# | StrokeWidth 0")
 opt("MeterAccent","Shape","Rectangle 0,"..(y+22)..",360,2 | Fill Color #AccentColor# | StrokeWidth 0")
 SKIN:Bang("!UpdateMeter","*");SKIN:Bang("!Redraw")
end
function Update()
 local raw=SKIN:GetMeasure("MeasureDepartures"):GetStringValue()
 if raw~=last then
 last=raw;rows={}
 for line in raw:gmatch("[^\r\n]+") do local r={};for v in (line.."\t"):gmatch("(.-)\t") do r[#r+1]=v end
 if r[1]=="HEADER" then if boardTitle and boardTitle~=r[2] then filters={p={},l={},t={}};save() end; boardTitle=r[2];title=r[2];status="Data: "..r[3]..(r[5]=="1" and " | CACHE" or "") elseif r[1]=="ROW" then rows[#rows+1]=r elseif r[1]=="ERROR" then status="API / config error" end end
 end
 Render();return #visible
end

function CountDown() Count(-1) end
function CountUp() Count(1) end
