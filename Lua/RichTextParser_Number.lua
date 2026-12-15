local RichTextParser_Number = _SP.MakeClass("Util/RichTextUtil/RichTextParserBase")

function RichTextParser_Number:GetParserType()
  return self.RichTextUtilConfig.ParserType.Number
end

function RichTextParser_Number:GetRegEx()
  return "<Number%s+.->"
end

function RichTextParser_Number:ParseMatchedLine(MatchedLine)
  local Value = MatchedLine:match("V=([^%s>]+)")
  local DotFormat = _SP.MultiLanguageManager:GetLanguageTransData(1000100039)
  Value = string.gsub(Value, "%.", DotFormat)
  local PercentFormat = _SP.MultiLanguageManager:GetLanguageTransData(1000100040)
  if "space%" == PercentFormat then
    PercentFormat = " %"
  end
  Value = string.gsub(Value, "%%", function()
    return PercentFormat
  end)
  return Value
end

return RichTextParser_Number
