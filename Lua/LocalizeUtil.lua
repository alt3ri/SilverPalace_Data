local LocalizeUtil = {}
LocalizeUtil.ETextGender = {
  Masculine = "ETextGender::Masculine",
  Feminine = "ETextGender::Feminine",
  Neuter = "ETextGender::Neuter"
}
LocalizeUtil.EnmGenderMap = nil
LocalizeUtil.ScenarioArgs = {
  PlayerName = "PlayerName",
  PlayerGender = LocalizeUtil.ETextGender.Masculine,
  SecondPlayerName = "SecondPlayerName",
  SecondPlayerGender = LocalizeUtil.ETextGender.Feminine
}
LocalizeUtil.GenderArgs = {
  PlayerGender = LocalizeUtil.ETextGender.Feminine
}

function LocalizeUtil.GetScenarioArgs()
  if not _SP.NetWork:IsNetMode() then
    return LocalizeUtil.ScenarioArgs
  end
  if not LocalizeUtil.EnmGenderMap then
    LocalizeUtil.EnmGenderMap = {
      [_SP.MsgEnum.EnmGender.ENM_GENDER_INVALID] = LocalizeUtil.ETextGender.Masculine,
      [_SP.MsgEnum.EnmGender.ENM_GENDER_MALE] = LocalizeUtil.ETextGender.Masculine,
      [_SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE] = LocalizeUtil.ETextGender.Feminine,
      [_SP.MsgEnum.EnmGender.ENM_GENDER_MAX] = LocalizeUtil.ETextGender.Masculine
    }
  end
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  if not PlayerInfo then
    _SP.Logger.LogError("LocalizeUtil.GetScenarioArgs PlayerInfo is nil!")
    return LocalizeUtil.ScenarioArgs
  end
  local Gender = PlayerInfo.gender
  local SecondGender = Gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE and _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE or _SP.MsgEnum.EnmGender.ENM_GENDER_MALE
  LocalizeUtil.ScenarioArgs.PlayerGender = LocalizeUtil.EnmGenderMap[Gender]
  LocalizeUtil.ScenarioArgs.PlayerName = PlayerInfo.role_name
  LocalizeUtil.ScenarioArgs.SecondPlayerGender = LocalizeUtil.EnmGenderMap[SecondGender]
  LocalizeUtil.ScenarioArgs.SecondPlayerName = PlayerInfo.second_role_name
  return LocalizeUtil.ScenarioArgs
end

function LocalizeUtil.GetGenderArgs()
  if not _SP.NetWork:IsNetMode() then
    return LocalizeUtil.GenderArgs
  end
  if not LocalizeUtil.EnmGenderMap then
    LocalizeUtil.EnmGenderMap = {
      [_SP.MsgEnum.EnmGender.ENM_GENDER_INVALID] = LocalizeUtil.ETextGender.Masculine,
      [_SP.MsgEnum.EnmGender.ENM_GENDER_MALE] = LocalizeUtil.ETextGender.Masculine,
      [_SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE] = LocalizeUtil.ETextGender.Feminine,
      [_SP.MsgEnum.EnmGender.ENM_GENDER_MAX] = LocalizeUtil.ETextGender.Masculine
    }
  end
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  if not PlayerInfo then
    _SP.Logger.LogError("LocalizeUtil.GetGenderArgs PlayerInfo is nil!")
    return LocalizeUtil.GenderArgs
  end
  local Gender = PlayerInfo.gender
  LocalizeUtil.GenderArgs.PlayerGender = LocalizeUtil.EnmGenderMap[Gender]
  return LocalizeUtil.GenderArgs
end

function LocalizeUtil.LocalizeMark(...)
  local Bit = 0
  for i = 1, select("#", ...) do
    local Arg = select(i, ...)
    if math.type(Arg) ~= "integer" then
      _SP.Logger.LogError("LocalizeUtil.LocalizeMark: Invalid argument type at %d, expected integer", i)
    else
      Bit = Bit | 1 << Arg
    end
  end
  return Bit
end

function LocalizeUtil.IsMarkedLocalize(LocalizeMark, Index)
  if math.type(LocalizeMark) ~= "integer" then
    _SP.Logger.LogError("LocalizeUtil.IsMarkedLocalize: Invalid argument type, expected integer at LocalizeMark")
    return false
  end
  if math.type(Index) ~= "integer" then
    _SP.Logger.LogError("LocalizeUtil.IsMarkedLocalize: Invalid argument type, expected integer at Index")
    return false
  end
  return 0 ~= LocalizeMark & 1 << Index
end

function LocalizeUtil.GetLocalizeText(LocalizeID, bIgnoreRichTextConversion)
  return _SP.MultiLanguageManager:GetLanguageTransData(LocalizeID, bIgnoreRichTextConversion)
end

function LocalizeUtil.GetScenarioLocalizeText(ScenarioID, bIgnoreRichTextConversion)
  local ScenarioLocalizedText = _SP.MultiLanguageManager:GetScenarioTransData(ScenarioID)
  if bIgnoreRichTextConversion then
    return ScenarioLocalizedText
  end
  local RichTextConversion = _SP.RichTextUtil.TryRichTextConversation(ScenarioLocalizedText, true)
  return RichTextConversion
end

function LocalizeUtil.FormatText(Text, ...)
  if 0 == select("#", ...) then
    return Text
  end
  if type(Text) ~= "string" or not Text:find("|plural(", 1, true) then
    return UE.USPFunctionLibrary.FormatText_CPP(Text, ...)
  end
  local Args = table.pack(...)
  for Escapes, Index in Text:gmatch("(`*){([0-9]+)}|plural%(") do
    local ArgIndex = tonumber(Index)
    if 0 == #Escapes % 2 and ArgIndex < Args.n then
      ArgIndex = ArgIndex + 1
      local Arg = Args[ArgIndex]
      if type(Arg) == "string" then
        Args[ArgIndex] = tonumber(Arg) or Arg
      end
    end
  end
  return UE.USPFunctionLibrary.FormatText_CPP(Text, table.unpack(Args, 1, Args.n))
end

LocalizeUtil.RomanNumberParams = {
  [1] = 1690000139,
  [2] = 1690000140,
  [3] = 1690000141,
  [4] = 1690000142,
  [5] = 1690000143,
  [6] = 1690000144,
  [7] = 1690000145,
  [8] = 1690000146,
  [9] = 1690000147,
  [10] = 1690000148
}

function LocalizeUtil.GetRomaNumberText(InNumber)
  if type(InNumber) ~= "number" then
    _SP.Logger.LogError("LocalizeUtil.GetRomaNumberText: invalid type, expected number, got %s (%s)", type(InNumber), tostring(InNumber))
    return ""
  end
  local locId = LocalizeUtil.RomanNumberParams[InNumber]
  if not locId then
    _SP.Logger.LogError("LocalizeUtil.GetRomaNumberText: no LocID configured for InNumber=%s", tostring(InNumber))
    return tostring(InNumber)
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(locId)
end

return LocalizeUtil
