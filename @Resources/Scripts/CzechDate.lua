local days = {"Neděle", "Pondělí", "Úterý", "Středa", "Čtvrtek", "Pátek", "Sobota"}
local months = {"ledna", "února", "března", "dubna", "května", "června", "července", "srpna", "září", "října", "listopadu", "prosince"}

function Update()
    local t = os.date("*t")
    return string.format("%s %d. %s %d", days[t.wday], t.day, months[t.month], t.year)
end
