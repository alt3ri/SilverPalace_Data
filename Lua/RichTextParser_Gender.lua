local RichTextParser_Gender = _SP.MakeClass("Util/RichTextUtil/RichTextParserBase")

function RichTextParser_Gender:GetParserType()
  return self.RichTextUtilConfig.ParserType.Gender
end

function RichTextParser_Gender:GetRegEx()
  return "<Gender%s+M%s*=%s*%b{}%s+F%s*=%s*%b{}%s*>"
end

function RichTextParser_Gender:GetAttributeValue(MatchedLine, Key)
  local BracedValue = MatchedLine:match(Key .. "%s*=%s*(%b{})")
  if nil ~= BracedValue then
    return BracedValue:sub(2, -2)
  end
end

function RichTextParser_Gender:ParseMatchedLine(MatchedLine)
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

return RichTextParser_Gender
