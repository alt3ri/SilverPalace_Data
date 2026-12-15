local RichTextParser_GenderNoBracket = _SP.MakeClass("Util/RichTextUtil/RichTextParserBase")

function RichTextParser_GenderNoBracket:GetParserType()
  return self.RichTextUtilConfig.ParserType.GenderNoBracket
end

function RichTextParser_GenderNoBracket:GetRegEx()
  return "<Gender%s+M%s*=%s*[^{}]-%s+F%s*=%s*[^{}]-%s*>"
end

function RichTextParser_GenderNoBracket:GetAttributeValue(MatchedLine, Key)
  return MatchedLine:match(Key .. "%s*=%s*([^%s>]+)")
end

function RichTextParser_GenderNoBracket:ParseMatchedLine(MatchedLine)
  local GenderData = {
    Male = self:GetAttributeValue(MatchedLine, "M") or "",
    Female = self:GetAttributeValue(MatchedLine, "F") or ""
  }
  local OutString = GenderData.Female
  if _SP.LocalizeUtil.GetGenderArgs().PlayerGender == _SP.LocalizeUtil.ETextGender.Masculine then
    OutString = GenderData.Male
  end
  return OutString
end

return RichTextParser_GenderNoBracket
