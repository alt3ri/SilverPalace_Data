local RichTextParser_Time = _SP.MakeClass("Util/RichTextUtil/RichTextParserBase")

function RichTextParser_Time:GetParserType()
  return self.RichTextUtilConfig.ParserType.Time
end

function RichTextParser_Time:GetRegEx()
  return "<Time%s+.-</Time>"
end

function RichTextParser_Time:ParseMatchedLine(MatchedLine)
  local TimeData = {
    UseEnglish = MatchedLine:match("UseEnglish") ~= nil,
    d = tonumber(MatchedLine:match("d=(%d+)")),
    h = tonumber(MatchedLine:match("h=(%d+)")),
    m = tonumber(MatchedLine:match("m=(%d+)")),
    s = tonumber(MatchedLine:match("s=(%d+)"))
  }
  local formatStr = _SP.MultiLanguageManager:GetLanguageTransData(1000100020)
  if TimeData.UseEnglish then
    formatStr = _SP.MultiLanguageManager:GetLanguageTransData(1000100021)
  end
  local placeholders = {
    "{1}",
    "{2}",
    "{3}",
    "{4}"
  }
  local keys = {
    "d",
    "h",
    "m",
    "s"
  }
  for i, key in ipairs(keys) do
    local value = TimeData[key]
    if value then
      formatStr = formatStr:gsub(placeholders[i], tostring(value))
    else
      local before = formatStr
      formatStr = formatStr:gsub(placeholders[i] .. "[^|]*|", "")
      if before == formatStr then
        formatStr = formatStr:gsub("|" .. placeholders[i] .. "[^|]*", "")
      end
      formatStr = formatStr:gsub(placeholders[i], "")
    end
  end
  formatStr = formatStr:gsub("|", "")
  return formatStr
end

return RichTextParser_Time
