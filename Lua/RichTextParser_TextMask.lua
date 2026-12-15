local RichTextParser_TextMask = _SP.MakeClass("Util/RichTextUtil/RichTextParserBase")

function RichTextParser_TextMask:GetParserType()
  return self.RichTextUtilConfig.ParserType.TextMask
end

function RichTextParser_TextMask:GetRegEx()
  return "<TextMask .->"
end

function RichTextParser_TextMask:ParseMatchedLine(MatchedLine)
  local MaskID = string.match(MatchedLine, "<TextMask MaskID=\"([^\"]+)\">")
  local NumericMaskID = tonumber(MaskID)
  if nil == NumericMaskID then
    _SP.Logger.LogWarn("RichTextParser_TextMask:ParseMatchedLine invalid MaskID: %s", tostring(MaskID))
    return ""
  end
  local TextMaskModule = self:GetSubModule("TextMask")
  if nil == TextMaskModule then
    _SP.Logger.LogWarn("RichTextParser_TextMask:ParseMatchedLine TextMask module not found")
    return ""
  end
  local Text = TextMaskModule:GetTextMaskText(NumericMaskID)
  if nil == Text then
    return ""
  end
  return Text
end

return RichTextParser_TextMask
