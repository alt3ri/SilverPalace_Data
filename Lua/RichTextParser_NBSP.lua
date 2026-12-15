local RichTextParser_NBSP = _SP.MakeClass("Util/RichTextUtil/RichTextParserBase")

function RichTextParser_NBSP:GetParserType()
  return self.RichTextUtilConfig.ParserType.NBSP
end

function RichTextParser_NBSP:GetRegEx()
  return "<NBSP>"
end

function RichTextParser_NBSP:ParseMatchedLine(MatchedLine)
  return utf8.char(160)
end

return RichTextParser_NBSP
