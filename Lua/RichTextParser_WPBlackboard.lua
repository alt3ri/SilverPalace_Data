local RichTextParser_WPBlackboard = _SP.MakeClass("Util/RichTextUtil/RichTextParserBase")

function RichTextParser_WPBlackboard:GetParserType()
  return self.RichTextUtilConfig.ParserType.WP_Blackboard
end

function RichTextParser_WPBlackboard:GetRegEx()
  return "<WP_Blackboard .->"
end

function RichTextParser_WPBlackboard:ParseMatchedLine(MatchedLine)
  local char, blackboardKey = string.match(MatchedLine, "<WP_Blackboard Char=\"([^\"]+)\" Key=\"([^\"]+)\">")
  if not blackboardKey or not char then
    _SP.Logger.LogWarn("RichTextParser_WPBlackboard:ParseMatchedLine - %s Cannot find Key for %s", tostring(blackboardKey), tostring(char))
    return 0
  end
  local WPGameplay = self:GetSubModule("WantedPosterGameplay")
  if nil == WPGameplay then
    return 0
  end
  _SP.Logger.LogWithGFrameNumber("RichTextParser_WPBlackboard:charSlot = %s blackKey = %s", tostring(char), tostring(blackboardKey))
  return WPGameplay:GetBlackboardValue(tonumber(char), blackboardKey)
end

return RichTextParser_WPBlackboard
