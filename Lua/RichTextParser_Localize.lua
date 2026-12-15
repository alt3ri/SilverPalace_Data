local RichTextParser_Localize = _SP.MakeClass("Util/RichTextUtil/RichTextParserBase")

function RichTextParser_Localize:GetParserType()
  return self.RichTextUtilConfig.ParserType.Localize
end

function RichTextParser_Localize:GetRegEx()
  return "<[Ll]ocalize%s+.->"
end

function RichTextParser_Localize:ParseMatchedLine(MatchedLine)
  local LocalizeID = string.match(MatchedLine, "[Ii][Dd]=\"(.-)\"")
  if not LocalizeID then
    _SP.Logger.LogWarn("RichTextParser_Localize:ParseMatchedLine - %s Cannot find KeyFlag", MatchedLine)
    return ""
  end
  local LocalizeIDNumber = tonumber(LocalizeID)
  if not LocalizeIDNumber then
    _SP.Logger.LogWarn("RichTextParser_Localize:ParseMatchedLine - %s Cannot convert to number", LocalizeID)
    return ""
  end
  local Text = _SP.MultiLanguageManager:GetLanguageTransData(LocalizeIDNumber)
  return Text
end

return RichTextParser_Localize
