local RichTextParser_Blank = _SP.MakeClass("Util/RichTextUtil/RichTextParserBase")

function RichTextParser_Blank:GetParserType()
  return self.RichTextUtilConfig.ParserType.Blank
end

function RichTextParser_Blank:GetRegEx()
  return "<Blank>"
end

function RichTextParser_Blank:ParseMatchedLine(MatchedLine)
  return ""
end

return RichTextParser_Blank
