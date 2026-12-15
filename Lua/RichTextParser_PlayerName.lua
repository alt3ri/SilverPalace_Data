local RichTextParser_PlayerName = _SP.MakeClass("Util/RichTextUtil/RichTextParserBase")

function RichTextParser_PlayerName:GetParserType()
  return self.RichTextUtilConfig.ParserType.PlayerName
end

function RichTextParser_PlayerName:GetRegEx()
  return "<PlayerName>"
end

function RichTextParser_PlayerName:ParseMatchedLine(MatchedLine)
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  return PlayerInfo and PlayerInfo.role_name or ""
end

return RichTextParser_PlayerName
