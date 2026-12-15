local RichTextParserBase = {}
RichTextParserBase.RichTextUtilConfig = _SP.MakeClass("Util/RichTextUtil/RichTextUtilConfig").New()

function RichTextParserBase:GetParserType()
  return self.RichTextUtilConfig.ParserType.None
end

function RichTextParserBase:GetRegEx()
  return nil
end

function RichTextParserBase:ParseMatchedLine(MatchedLine)
  return ""
end

function RichTextParserBase:OnRegisterParser()
end

function RichTextParserBase:OnUnRegisterParser()
end

function RichTextParserBase:GetSubModule(SubModuleName)
  return _SP.ModuleManager:GetSubModule(SubModuleName)
end

return RichTextParserBase
