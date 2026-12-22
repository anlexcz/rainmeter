function Initialize()
  last = nil
end
local colors = { [0]="180,30,40,255",[1]="70,100,150,255",[2]="120,90,45,255",[3]="0,118,168,255",[4]="0,130,130,255",[11]="0,118,168,255" }
function Update()
  local raw = SKIN:GetMeasure("MeasureDepartures"):GetStringValue()
  if raw == last then return 0 end
  last = raw
  local i = 0
  local title = "PID"
  local status = "Loading..."
  local filter = ""
  for line in raw:gmatch("[^\r\n]+") do
    local fields = {}
    for value in (line.."\t"):gmatch("(.-)\t") do fields[#fields+1]=value end
    if fields[1]=="HEADER" then title=fields[2] or title; status="Data: "..(fields[3] or ""); filter=fields[4] or ""; status=status.." | "..(filter=="" and "ALL" or filter)
    elseif fields[1]=="ERROR" then status="API / config error"
    elseif fields[1]=="ROW" and i<6 then
      i=i+1
      local function set(name,value) SKIN:Bang("!SetOption",name..i,"Text",value or "") end
      set("Line",fields[2]); set("Head",fields[3]); set("Platform",filter=="" and ((fields[4] or "")~="" and fields[4] or "?") or "")
      set("Time",fields[5]); set("Minutes",(fields[6] or "").." min"); set("Detail",fields[8] or "")
      SKIN:Bang("!SetOption","Detail"..i,"FontColor","240,180,65,255")
      SKIN:Bang("!SetOption","Badge"..i,"Shape","Rectangle 12,"..(34+(i-1)*31)..",28,28 | Fill Color "..(colors[tonumber(fields[9])] or "90,90,90,255").." | StrokeWidth 0")
      SKIN:Bang("!ShowMeterGroup","Row"..i)
      if filter~="" then SKIN:Bang("!HideMeter","Platform"..i); SKIN:Bang("!HideMeter","PlatformBadge"..i) end
    end
  end
  for j=i+1,6 do SKIN:Bang("!HideMeterGroup","Row"..j) end
  if i==0 and status:sub(1,5)=="Data:" then status=status.." | 0" end
  SKIN:Bang("!SetOption","MeterTitle","Text",title)
  SKIN:Bang("!SetOption","MeterLegend","Text",status)
  SKIN:Bang("!UpdateMeter","*")
  SKIN:Bang("!Redraw")
  return i
end
