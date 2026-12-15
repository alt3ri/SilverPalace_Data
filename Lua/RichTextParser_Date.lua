local RichTextParser_Date = _SP.MakeClass("Util/RichTextUtil/RichTextParserBase")
local StringFormat = string.format
local StringGsub = string.gsub
local NumberAttributePatternMap = {
  Y = {
    "%sY%s*=%s*\"(%d+)\"",
    "%sY%s*=%s*(%d+)%f[%s>/]"
  },
  M = {
    "%sM%s*=%s*\"(%d+)\"",
    "%sM%s*=%s*(%d+)%f[%s>/]"
  },
  D = {
    "%sD%s*=%s*\"(%d+)\"",
    "%sD%s*=%s*(%d+)%f[%s>/]"
  },
  HH = {
    "%sHH%s*=%s*\"(%d+)\"",
    "%sHH%s*=%s*(%d+)%f[%s>/]"
  },
  H = {
    "%sH%s*=%s*\"(%d+)\"",
    "%sH%s*=%s*(%d+)%f[%s>/]"
  },
  h = {
    "%sh%s*=%s*\"(%d+)\"",
    "%sh%s*=%s*(%d+)%f[%s>/]"
  },
  mm = {
    "%smm%s*=%s*\"(%d+)\"",
    "%smm%s*=%s*(%d+)%f[%s>/]"
  },
  m = {
    "%sm%s*=%s*\"(%d+)\"",
    "%sm%s*=%s*(%d+)%f[%s>/]"
  },
  ss = {
    "%sss%s*=%s*\"(%d+)\"",
    "%sss%s*=%s*(%d+)%f[%s>/]"
  },
  s = {
    "%ss%s*=%s*\"(%d+)\"",
    "%ss%s*=%s*(%d+)%f[%s>/]"
  }
}

local function GetMatchedNumber(MatchedLine, AttrName)
  local PatternInfo = NumberAttributePatternMap[AttrName]
  if nil == PatternInfo then
    return nil
  end
  return MatchedLine:match(PatternInfo[1]) or MatchedLine:match(PatternInfo[2])
end

local function GetMatchedFormat(MatchedLine)
  return MatchedLine:match("%s[Ff]ormat%s*=%s*\"(.-)\"")
end

local function FormatDate(YearText, MonthText, DayText, HourText, MinuteText, SecondText, Format)
  local Year = tonumber(YearText)
  local Month = tonumber(MonthText)
  local Day = tonumber(DayText)
  if not (Year and Month) or not Day then
    _SP.Logger.LogWarn("RichTextParser_Date:FormatDate - Invalid date data, Y=%s M=%s D=%s", tostring(YearText), tostring(MonthText), tostring(DayText))
    return ""
  end
  local Hour = tonumber(HourText) or 0
  local Minute = tonumber(MinuteText) or 0
  local Second = tonumber(SecondText) or 0
  local Text = Format
  Text = StringGsub(Text, "YYYY", StringFormat("%04d", Year))
  Text = StringGsub(Text, "YY", StringFormat("%02d", Year % 100))
  Text = StringGsub(Text, "MM", StringFormat("%02d", Month))
  Text = StringGsub(Text, "M", tostring(Month))
  Text = StringGsub(Text, "DD", StringFormat("%02d", Day))
  Text = StringGsub(Text, "D", tostring(Day))
  Text = StringGsub(Text, "HH", StringFormat("%02d", Hour))
  Text = StringGsub(Text, "hh", StringFormat("%02d", Hour))
  Text = StringGsub(Text, "mm", StringFormat("%02d", Minute))
  Text = StringGsub(Text, "ss", StringFormat("%02d", Second))
  return Text
end

local function GetTimeNumber(HourText, MinuteText)
  if not HourText or not MinuteText then
    return nil, nil
  end
  local HourNumber = tonumber(HourText)
  local MinuteNumber = tonumber(MinuteText)
  if not HourNumber or not MinuteNumber then
    return nil, nil
  end
  return HourNumber, MinuteNumber
end

function RichTextParser_Date:GetParserType()
  return self.RichTextUtilConfig.ParserType.Date
end

function RichTextParser_Date:GetRegEx()
  return "<Date%s+.->"
end

function RichTextParser_Date:ParseMatchedLine(MatchedLine)
  local YearText = GetMatchedNumber(MatchedLine, "Y") or "nil"
  local MonthText = GetMatchedNumber(MatchedLine, "M") or "nil"
  local DayText = GetMatchedNumber(MatchedLine, "D") or "nil"
  local Format = GetMatchedFormat(MatchedLine)
  if Format then
    local HourText = GetMatchedNumber(MatchedLine, "HH") or GetMatchedNumber(MatchedLine, "H") or GetMatchedNumber(MatchedLine, "h")
    local MinuteText = GetMatchedNumber(MatchedLine, "mm") or GetMatchedNumber(MatchedLine, "m")
    local SecondText = GetMatchedNumber(MatchedLine, "ss") or GetMatchedNumber(MatchedLine, "s")
    return FormatDate(YearText, MonthText, DayText, HourText, MinuteText, SecondText, Format)
  end
  local OutString = MatchedLine
  local formatStr = _SP.MultiLanguageManager:GetLanguageTransData(1000100038)
  if "YYYY/MM/DD" == formatStr then
    OutString = StringFormat("%s/%s/%s", YearText, MonthText, DayText)
  elseif "YYYY-MM-DD" == formatStr then
    OutString = StringFormat("%s-%s-%s", YearText, MonthText, DayText)
  elseif "DD/MM/YYYY" == formatStr then
    OutString = StringFormat("%s/%s/%s", DayText, MonthText, YearText)
  elseif "DD.MM.YYYY" == formatStr then
    OutString = StringFormat("%s.%s.%s", DayText, MonthText, YearText)
  elseif "DD-MM-YYYY" == formatStr then
    OutString = StringFormat("%s-%s-%s", DayText, MonthText, YearText)
  else
    OutString = StringFormat("%s/%s/%s", YearText, MonthText, DayText)
  end
  local HourText = GetMatchedNumber(MatchedLine, "HH") or GetMatchedNumber(MatchedLine, "H") or GetMatchedNumber(MatchedLine, "h")
  local MinuteText = GetMatchedNumber(MatchedLine, "mm") or GetMatchedNumber(MatchedLine, "m")
  local HourNumber, MinuteNumber = GetTimeNumber(HourText, MinuteText)
  if not HourNumber or not MinuteNumber then
    return OutString
  end
  return StringFormat("%s %02d:%02d", OutString, HourNumber, MinuteNumber)
end

return RichTextParser_Date
