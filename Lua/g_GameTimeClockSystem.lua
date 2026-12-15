local GameTimeClockSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")

function GameTimeClockSystem:OnInitialize(...)
  _SP.Logger.Log("GameTimeClockSystem Init")
  self.TimeZoneOffset = 0
  self.RefreshType = {
    Day = 1,
    Week = 2,
    Month = 3
  }
end

function GameTimeClockSystem:OnPostInitialize(...)
end

function GameTimeClockSystem:OnUnInitialize(...)
  _SP.Logger.Log("GameTimeClockSystem UnInit")
end

function GameTimeClockSystem:SetTimeZoneOffset(time_zone_offset_seconds)
  self.TimeZoneOffset = time_zone_offset_seconds or 0
  _SP.Logger.LogFormat("GameTimeClockSystem:SetTimeZoneOffset: Server TimeZoneOffset: %s, set local TimeZoneOffset: %s", tostring(time_zone_offset_seconds), tostring(self.TimeZoneOffset))
end

function GameTimeClockSystem:GetTimeZoneOffset()
  return self.TimeZoneOffset
end

function GameTimeClockSystem:GetGameServerTimeInSeconds()
  if not _SP.NetWork:IsNetMode() then
    return math.floor(os.time()), os.time()
  end
  if nil == self.GlobalTimeSystemCPP then
    self.GlobalTimeSystemCPP = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGlobalTimeSystemSubFlow.StaticClass())
  end
  if nil ~= self.GlobalTimeSystemCPP then
    local serverTime = self.GlobalTimeSystemCPP:GetSPServerGameTime()
    if nil ~= serverTime and serverTime > 1 then
      return math.floor(serverTime), serverTime
    end
  end
  return nil, nil
end

function GameTimeClockSystem:GetCurrentTimeInSeconds()
  local sec = os.time()
  local server_time = self:GetGameServerTimeInSeconds()
  if nil ~= server_time then
    sec = server_time
  end
  return sec
end

function GameTimeClockSystem:IsServerTimeValid()
  self.GlobalTimeSystemCPP = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGlobalTimeSystemSubFlow.StaticClass())
  if self.GlobalTimeSystemCPP ~= nil then
    local serverTime = self.GlobalTimeSystemCPP:GetSPServerGameTime()
    if nil ~= serverTime and serverTime > 1 then
      return true
    end
  end
  return nil
end

function GameTimeClockSystem:GetCurrentTimeInZone()
  local serverTime = self:GetGameServerTimeInSeconds()
  if nil == serverTime then
    serverTime = os.time()
  end
  serverTime = math.floor(serverTime)
  if nil ~= serverTime then
    return serverTime + self.TimeZoneOffset
  end
  _SP.Logger.LogWarn("GameTimeClockSystem:GetCurrentTimeInZone: ServerTime is nil")
  return nil
end

function GameTimeClockSystem:GetNewTimeData(timeNow)
  timeNow = math.floor(timeNow or self:GetGameServerTimeInSeconds() or os.time())
  return os.date("!*t", timeNow)
end

function GameTimeClockSystem:ConvertTimeByTimeType(time, timeType)
  if not timeType then
    local TimeStamp = self:TimeStringToStamp(time)
    local FormattedTimeData = self:GetFormattedTimeData(TimeStamp + self.TimeZoneOffset)
    _SP.Logger.LogFormat("GameTimeClockSystem:ConvertTimeByTimeType: Convert time: %s to TimeZone time: %s", time, FormattedTimeData)
    return FormattedTimeData
  elseif 1 == timeType then
    return time
  else
    _SP.Logger.LogWarn("GameTimeClockSystem:ConvertTimeByTimeType: Invalid timeType: %s", tostring(timeType))
  end
  return time
end

function GameTimeClockSystem:GetFormattedTimeData(timeNow)
  timeNow = timeNow or self:GetGameServerTimeInSeconds()
  if not timeNow or timeNow == math.huge or timeNow == -math.huge then
    return "invalid"
  end
  local timeData = self:GetNewTimeData(timeNow)
  return string.format("%d-%02d-%02d %02d:%02d:%02d", timeData.year, timeData.month, timeData.day, timeData.hour, timeData.min, timeData.sec)
end

function GameTimeClockSystem:AreDatesSame(date1, date2)
  return date1.year == date2.year and date1.month == date2.month and date1.day == date2.day
end

function GameTimeClockSystem:FormatDate(format, timeNow)
  format = format or "*t"
  timeNow = timeNow or self:GetGameServerTimeInSeconds()
  timeNow = timeNow or os.time()
  timeNow = math.floor(timeNow)
  return os.date(string.format("!%s", format), timeNow)
end

function GameTimeClockSystem:DebugGetDeviceCurrentTime()
end

function GameTimeClockSystem:GetMidnightTimestamp(now)
  now = now or self:GetGameServerTimeInSeconds()
  now = now or os.time()
  local dayTime = now % 86400
  return now - (dayTime + self.TimeZoneOffset) % 86400
end

function GameTimeClockSystem:GetDaysInMonth(timeNow)
  timeNow = timeNow or self:GetGameServerTimeInSeconds()
  local timeData = self:GetNewTimeData(timeNow)
  return self:_GetDaysInMonth(timeData.year, timeData.month)
end

function GameTimeClockSystem:GetMonthStartTimestamp(timeNow, resetHour)
  timeNow = timeNow or self:GetGameServerTimeInSeconds()
  resetHour = resetHour or 0
  timeNow = timeNow or os.time()
  local timeFixed = timeNow - resetHour * 3600
  local dateTime = os.date("!*t", math.floor(timeFixed))
  local secondsSinceMidnightUTC = dateTime.hour * 3600 + dateTime.min * 60 + dateTime.sec
  local midnightUTC = math.floor(timeFixed) - secondsSinceMidnightUTC
  local firstDayMidnightUTC = midnightUTC - (dateTime.day - 1) * 86400
  return firstDayMidnightUTC + resetHour * 3600
end

function GameTimeClockSystem:GetWeekStartTimestamp(timeNow, resetHour)
  timeNow = timeNow or self:GetGameServerTimeInSeconds()
  resetHour = resetHour or 0
  timeNow = timeNow or os.time()
  local timeFixed = timeNow - resetHour * 3600
  local dateTime = os.date("!*t", math.floor(timeFixed))
  local secondsSinceMidnightUTC = dateTime.hour * 3600 + dateTime.min * 60 + dateTime.sec
  local midnightUTC = math.floor(timeFixed) - secondsSinceMidnightUTC
  local wday = (dateTime.wday + 5) % 7
  local mondayMidnightUTC = midnightUTC - wday * 86400
  return mondayMidnightUTC + resetHour * 3600
end

function GameTimeClockSystem:GetDayStartTimestamp(timeNow, resetHour)
  timeNow = timeNow or self:GetGameServerTimeInSeconds()
  resetHour = resetHour or 0
  timeNow = timeNow or os.time()
  local timeFixed = timeNow - resetHour * 3600
  local dateTime = os.date("!*t", math.floor(timeFixed))
  local secondsSinceMidnightUTC = dateTime.hour * 3600 + dateTime.min * 60 + dateTime.sec
  local midnightUTC = math.floor(timeFixed) - secondsSinceMidnightUTC
  return midnightUTC + resetHour * 3600
end

function GameTimeClockSystem:GetOSTimeInZone(DateTable)
  local Now = os.time()
  local LocalUTCOffset = os.difftime(os.time(os.date("*t", Now)), os.time(os.date("!*t", Now)))
  return os.time(DateTable) + LocalUTCOffset - self.TimeZoneOffset
end

function GameTimeClockSystem:GetDayRefreshTimestamp()
  local timeNow = self:GetCurrentTimeInZone()
  local isValidTime = type(timeNow) == "number" and timeNow > 1
  if not isValidTime then
    _SP.Logger.LogError("GameTimeClockSystem:GetDayRefreshTimestamp: Invalid timeNow: %s, using os.time() instead", tostring(timeNow))
    timeNow = os.time()
  end
  timeNow = math.floor(timeNow)
  local dateTime = os.date("!*t", timeNow)
  local fourAmToday = {
    year = dateTime.year,
    month = dateTime.month,
    day = dateTime.day,
    hour = 4,
    min = 0,
    sec = 0
  }
  local fourAmTodayTimestamp = self:GetOSTimeInZone(fourAmToday)
  local CurUTC0Timestamp = timeNow - self.TimeZoneOffset
  if fourAmTodayTimestamp > CurUTC0Timestamp then
    return fourAmTodayTimestamp
  else
    local fourAmNextDay = {
      year = dateTime.year,
      month = dateTime.month,
      day = dateTime.day + 1,
      hour = 4,
      min = 0,
      sec = 0
    }
    return self:GetOSTimeInZone(fourAmNextDay)
  end
end

function GameTimeClockSystem:GetWeekRefreshTimestamp()
  local timeNow = self:GetCurrentTimeInZone()
  local isValidTime = type(timeNow) == "number" and timeNow > 1
  if not isValidTime then
    _SP.Logger.LogError("GameTimeClockSystem:GetWeekRefreshTimestamp: Invalid timeNow: %s, using os.time() instead", tostring(timeNow))
    timeNow = os.time()
  end
  timeNow = math.floor(timeNow)
  local dateTime = os.date("!*t", timeNow)
  local wday = dateTime.wday
  local dayOffset = 1 == wday and 6 or wday - 2
  local thisMonday4am = {
    year = dateTime.year,
    month = dateTime.month,
    day = dateTime.day - dayOffset,
    hour = 4,
    min = 0,
    sec = 0
  }
  local thisMonday4amTimestamp = self:GetOSTimeInZone(thisMonday4am)
  local CurUTC0Timestamp = timeNow - self.TimeZoneOffset
  if thisMonday4amTimestamp > CurUTC0Timestamp then
    return thisMonday4amTimestamp
  end
  local nextMonday4am = {
    year = thisMonday4am.year,
    month = thisMonday4am.month,
    day = thisMonday4am.day + 7,
    hour = 4,
    min = 0,
    sec = 0
  }
  local nextMonday4amTimestamp = self:GetOSTimeInZone(nextMonday4am)
  return nextMonday4amTimestamp
end

function GameTimeClockSystem:GetMonthRefreshTimestamp()
  local timeNow = self:GetCurrentTimeInZone()
  local isValidTime = type(timeNow) == "number" and timeNow > 1
  if not isValidTime then
    _SP.Logger.LogError("GameTimeClockSystem:GetMonthRefreshTimestamp: Invalid timeNow: %s, using os.time() instead", tostring(timeNow))
    timeNow = os.time()
  end
  timeNow = math.floor(timeNow)
  local dateTime = os.date("!*t", timeNow)
  local firstDayThisMonth4am = {
    year = dateTime.year,
    month = dateTime.month,
    day = 1,
    hour = 4,
    min = 0,
    sec = 0
  }
  local firstDayThisMonth4amTimestamp = self:GetOSTimeInZone(firstDayThisMonth4am)
  local CurUTC0Timestamp = timeNow - self.TimeZoneOffset
  if firstDayThisMonth4amTimestamp > CurUTC0Timestamp then
    return firstDayThisMonth4amTimestamp
  end
  local nextMonth = dateTime.month + 1
  local nextYear = dateTime.year
  if nextMonth > 12 then
    nextMonth = 1
    nextYear = nextYear + 1
  end
  local firstDayNextMonth4am = {
    year = nextYear,
    month = nextMonth,
    day = 1,
    hour = 4,
    min = 0,
    sec = 0
  }
  local firstDayNextMonth4amTimestamp = self:GetOSTimeInZone(firstDayNextMonth4am)
  return firstDayNextMonth4amTimestamp
end

function GameTimeClockSystem:_GetDaysInMonth(year, month)
  local days = {
    31,
    28,
    31,
    30,
    31,
    30,
    31,
    31,
    30,
    31,
    30,
    31
  }
  if 2 == month and (0 == year % 4 and 0 ~= year % 100 or 0 == year % 400) then
    return 29
  end
  return days[month]
end

function GameTimeClockSystem:TimeStringToStamp(timeString)
  local pattern = "(%d+)%-(%d+)%-(%d+) (%d+):(%d+):(%d+)"
  local year, month, day, hour, min, sec = timeString:match(pattern)
  if year and month and day and hour and min and sec then
    local timeTable = {
      year = tonumber(year),
      month = tonumber(month),
      day = tonumber(day),
      hour = tonumber(hour),
      min = tonumber(min),
      sec = tonumber(sec)
    }
    return os.time(timeTable)
  else
    _SP.Logger.LogWarn("GameTimeClockSystem:TimeString2Stamp: Invalid time string format: %q", timeString)
    return 0
  end
end

function GameTimeClockSystem:RunAllTests()
  local tests = {
    {
      name = "GetGameServerTimeInSeconds",
      func = function()
        local result = self:GetGameServerTimeInSeconds()
        if result and result > 0 then
          return true, "Server time valid: " .. result
        else
          return false, "Server time invalid or not available"
        end
      end
    },
    {
      name = "IsServerTimeValid",
      func = function()
        local result = self:IsServerTimeValid()
        return true == result, "Server time valid: " .. tostring(result)
      end
    },
    {
      name = "GetCurrentTimeInZone",
      func = function()
        local result = self:GetCurrentTimeInZone()
        if result then
          return true, "Current time in zone: " .. result
        else
          return false, "Failed to get current time in zone"
        end
      end
    },
    {
      name = "GetNewTimeData",
      func = function()
        local result = self:GetNewTimeData()
        if result then
          return true, string.format("New time data: %d-%02d-%02d %02d:%02d:%02d", result.year, result.month, result.day, result.hour, result.min, result.sec)
        else
          return false, "Failed to get new time data"
        end
      end
    },
    {
      name = "GetFormattedTimeData",
      func = function()
        local result = self:GetFormattedTimeData()
        if result and "invalid" ~= result then
          return true, "Formatted time data: " .. result
        else
          return false, "Failed to get formatted time data"
        end
      end
    },
    {
      name = "GetDaysInMonth",
      func = function()
        local result = self:GetDaysInMonth()
        if result then
          return true, "Days in month: " .. result
        else
          return false, "Failed to get days in month"
        end
      end
    },
    {
      name = "GetMonthStartTimestamp",
      func = function()
        local result = self:GetMonthStartTimestamp()
        if result then
          return true, "Month start timestamp: " .. result
        else
          return false, "Failed to get month start timestamp"
        end
      end
    },
    {
      name = "GetWeekStartTimestamp",
      func = function()
        local result = self:GetWeekStartTimestamp()
        if result then
          return true, "Week start timestamp: " .. result
        else
          return false, "Failed to get week start timestamp"
        end
      end
    },
    {
      name = "GetDayStartTimestamp",
      func = function()
        local result = self:GetDayStartTimestamp()
        if result then
          return true, "Day start timestamp: " .. result
        else
          return false, "Failed to get day start timestamp"
        end
      end
    },
    {
      name = "GetDayRefreshTimestamp",
      func = function()
        local result = self:GetDayRefreshTimestamp()
        if result then
          return true, "day refresh timestamp: " .. result
        else
          return false, "Failed to get day refresh"
        end
      end
    },
    {
      name = "GetWeekRefreshTimestamp",
      func = function()
        local result = self:GetWeekRefreshTimestamp()
        if result then
          return true, "week refresh timestamp: " .. result
        else
          return false, "Failed to get week refresh timestamp"
        end
      end
    },
    {
      name = "GetMonthRefreshTimestamp",
      func = function()
        local result = self:GetMonthRefreshTimestamp()
        if result then
          return true, "month refresh timestamp: " .. result
        else
          return false, "Failed to get month refresh timestamp"
        end
      end
    }
  }
  _SP.Logger.Log("Running all test cases for GameTimeClockSystem...")
  for _, test in ipairs(tests) do
    local success, message = test.func()
    if success then
      _SP.Logger.Log(string.format("[PASS] %s: %s", test.name, message))
    else
      _SP.Logger.LogError(string.format("[FAIL] %s: %s", test.name, message))
    end
  end
  _SP.Logger.Log("All tests completed.")
end

function GameTimeClockSystem:GetRemainingTimeShowStringByRefreshType(RefreshType, TemplateCount, LessMinuteTextID)
  if not RefreshType then
    _SP.Logger.LogWarn("GameTimeClockSystem:GetRemainingTimeShowStringByRefreshType RefreshType is nil!")
    return nil
  end
  local endTime
  if RefreshType == self.RefreshType.Day then
    endTime = self:GetDayRefreshTimestamp()
  elseif RefreshType == self.RefreshType.Week then
    endTime = self:GetWeekRefreshTimestamp()
  elseif RefreshType == self.RefreshType.Month then
    endTime = self:GetMonthRefreshTimestamp()
  else
    _SP.Logger.LogWarn("GameTimeClockSystem:GetRemainingTimeShowStringByRefreshType RefreshType is an incorrect type, RefreshType is %q", RefreshType)
    return ""
  end
  return self:GetRemainingTimeShowString(endTime, TemplateCount, LessMinuteTextID)
end

function GameTimeClockSystem:GetRemainingTimeShowStringByRestTime(RestTime, TemplateCount, LessMinuteTextID)
  local nowTs = self:GetGameServerTimeInSeconds()
  if not nowTs then
    _SP.Logger.LogWarn("GameTimeClockSystem:GetRemainingTimeShowStringByRestTime GetGameServerTimeInSeconds return nil!")
    return nil
  end
  local endTime = nowTs + RestTime
  return self:GetRemainingTimeShowString(endTime, TemplateCount, LessMinuteTextID)
end

function GameTimeClockSystem:GetRemainingTimeShowString(EndTime, TemplateCount, LessMinuteTextID)
  TemplateCount = TemplateCount or 3
  local nowTs = self:GetGameServerTimeInSeconds()
  if nil == nowTs then
    _SP.Logger.LogWarn("GameTimeClockSystem:GetRemainingTimeShowString GetGameServerTimeInSeconds return nil!")
    return nil
  end
  local remain = math.max(0, math.floor(EndTime - nowTs))
  local days = math.floor(remain / 86400)
  local hours = math.floor(remain % 86400 / 3600)
  local minutes = math.floor(remain % 3600 / 60)
  local seconds = remain % 60
  local timeTag
  if 1 == TemplateCount then
    if remain >= 86400 then
      timeTag = string.format("<Time d=%d h=%d></Time>", days, hours)
    else
      timeTag = string.format("<Time h=%d></Time>", hours)
    end
  elseif 2 == TemplateCount then
    if remain >= 86400 then
      timeTag = string.format("<Time d=%d h=%d></Time>", days, hours)
    elseif remain < 86400 and remain >= 3600 then
      timeTag = string.format("<Time h=%d m=%d></Time>", hours, minutes)
    else
      timeTag = string.format("<Time m=%d></Time>", minutes)
    end
  elseif 4 == TemplateCount then
    if remain >= 86400 then
      timeTag = string.format("<Time d=%d h=%d></Time>", days, hours)
    elseif remain >= 3600 then
      timeTag = string.format("<Time h=%d m=%d></Time>", hours, minutes)
    elseif remain >= 60 then
      timeTag = string.format("<Time m=%d s=%d></Time>", minutes, seconds)
    else
      if LessMinuteTextID then
        return _SP.LocalizeUtil.GetLocalizeText(LessMinuteTextID)
      end
      timeTag = string.format("<Time s=%d></Time>", seconds)
    end
  elseif 5 == TemplateCount then
    if remain >= 86400 then
      timeTag = string.format("<Time d=%d></Time>", days)
    elseif remain >= 3600 then
      timeTag = string.format("<Time h=%d></Time>", hours)
    elseif remain >= 60 then
      timeTag = string.format("<Time m=%d></Time>", minutes)
    else
      if LessMinuteTextID then
        return _SP.LocalizeUtil.GetLocalizeText(LessMinuteTextID)
      end
      timeTag = string.format("<Time m=1></Time>", minutes)
    end
  elseif remain >= 86400 then
    timeTag = string.format("<Time d=%d h=%d></Time>", days, hours)
  elseif remain >= 3600 then
    timeTag = string.format("<Time h=%d m=%d></Time>", hours, minutes)
  elseif remain >= 60 then
    timeTag = string.format("<Time m=%d></Time>", minutes)
  else
    if LessMinuteTextID then
      return _SP.LocalizeUtil.GetLocalizeText(LessMinuteTextID)
    end
    timeTag = string.format("<Time m=%d></Time>", 1)
  end
  local result = _SP.RichTextUtil.TryRichTextConversation(timeTag)
  return result
end

return GameTimeClockSystem
