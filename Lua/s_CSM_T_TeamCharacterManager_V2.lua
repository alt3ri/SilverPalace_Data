local s_CSM_T_TeamCharacterManager_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_T_TeamCharacterManager_V2:OnConstruct(waitingList)
  local CharacterPawnIDTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterPawnIDTable)
  if nil == CharacterPawnIDTable then
    _SP.Logger.LogCfgError("C_CharacterPawnIDTable", nil, nil, "s_CSM_T_TeamCharacterManager_V2:OnConstruct() CharacterPawnIDTable == nil")
    return
  end
  local CharacterClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  if nil == CharacterClientTable then
    _SP.Logger.LogCfgError("C_CharacterClientTable", nil, nil, "s_CSM_T_TeamCharacterManager_V2:OnConstruct() CharacterClientTable == nil")
    return
  end
  self.USPTeamCharacterManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTeamCharacterManager.StaticClass())
  if nil == self.USPTeamCharacterManager then
    _SP.Logger.LogError("s_CSM_T_TeamCharacterManager_V2:OnConstruct() self.USPTeamCharacterManager == nil")
    return
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == self.PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_T_TeamCharacterManager_V2:OnConstruct() PlayerDetailDataModule not found !")
    return
  end
  local CharacterIDs_LuaArray = _SP.BaseType.TArray.New()
  local PawnIDs_LuaArray = _SP.BaseType.TArray.New()
  for _, v in pairs(CharacterPawnIDTable) do
    CharacterIDs_LuaArray:Add(v.ID)
    PawnIDs_LuaArray:Add(v.PawnID)
  end
  self.USPTeamCharacterManager:InitCharacterID2PawnIDMap(_SP.TypeConversion.toUETArray(CharacterIDs_LuaArray), _SP.TypeConversion.toUETArray(PawnIDs_LuaArray))
  local CharacterIDs_LuaArray = _SP.BaseType.TArray.New()
  local CharacterPartGroupNames_LuaArray = _SP.BaseType.TArray.New()
  for _, v in pairs(CharacterClientTable) do
    if v.CharacterPartGroupName then
      CharacterIDs_LuaArray:Add(v.ID)
      CharacterPartGroupNames_LuaArray:Add(v.CharacterPartGroupName)
    end
  end
  self.USPTeamCharacterManager:SetCharacterPartGroupName(_SP.TypeConversion.toUETArray(CharacterIDs_LuaArray), _SP.TypeConversion.toUETArray(CharacterPartGroupNames_LuaArray, _SP.TypeConversion.CppBaseType.string))
end

function s_CSM_T_TeamCharacterManager_V2:OnInitialize(waitingList)
  self.USPTeamCharacterManager:OnLuaDriverInitialize()
end

function s_CSM_T_TeamCharacterManager_V2:ResetSystem()
  self.USPTeamCharacterManager:ResetSystem()
end

function s_CSM_T_TeamCharacterManager_V2:GetUIPositionBySlotIndex(index)
  local bInsideView, UE_SlotUIPosition = self.USPTeamCharacterManager:GetUIPositionBySlotIndex(index)
  return bInsideView, UE_SlotUIPosition
end

function s_CSM_T_TeamCharacterManager_V2:FocusOnSlot(index)
  self.USPTeamCharacterManager:FocusOnSlot(index)
end

function s_CSM_T_TeamCharacterManager_V2:SetFocusCharacter(inst_id)
  local TeamCharacter = UE.FSPTeamCharacterData()
  local character_id = inst_id
  TeamCharacter.InstID = inst_id
  if 0 ~= inst_id then
    character_id = self.PlayerDetailDataModule:GetCharacterIDByInstID(inst_id)
    if character_id > 0 then
      TeamCharacter.CharacterID = character_id
    end
  else
    TeamCharacter.CharacterID = 0
  end
  self.USPTeamCharacterManager:SetFocusCharacter(TeamCharacter)
end

function s_CSM_T_TeamCharacterManager_V2:ExitFocus()
  self.USPTeamCharacterManager:ExitFocus()
end

function s_CSM_T_TeamCharacterManager_V2:SetTeamCharacters(inst_id_list, bIsQuickShow)
  _SP.Logger.Log("s_CSM_T_TeamCharacterManager_V2:SetTeamCharacters: inst_id_list = %s", tostring(inst_id_list))
  local TeamCharacters = self:GetTeamCharactersrData(inst_id_list)
  self.USPTeamCharacterManager:TeamViewReplayShow(TeamCharacters, bIsQuickShow)
end

function s_CSM_T_TeamCharacterManager_V2:TeamViewOpenShow(inst_id_list)
  self:GetSubModuleOtherSystem("TeamUISystem"):HideForModelLoading(inst_id_list)
  local TeamCharacters = self:GetTeamCharactersrData(inst_id_list)
  self.USPTeamCharacterManager:TeamViewOpenShow(TeamCharacters)
end

function s_CSM_T_TeamCharacterManager_V2:TeamViewReplayShow(inst_id_list, bIsQuickShow)
  self:GetSubModuleOtherSystem("TeamUISystem"):HideForModelLoading(inst_id_list)
  local TeamCharacters = self:GetTeamCharactersrData(inst_id_list)
  self.USPTeamCharacterManager:TeamViewReplayShow(TeamCharacters, bIsQuickShow)
end

function s_CSM_T_TeamCharacterManager_V2:TeamViewBackShow(inst_id_list)
  self:GetSubModuleOtherSystem("TeamUISystem"):HideForModelLoading(inst_id_list)
  local TeamCharacters = self:GetTeamCharactersrData(inst_id_list)
  self.USPTeamCharacterManager:TeamViewBackShow(TeamCharacters)
end

function s_CSM_T_TeamCharacterManager_V2:GetTeamCharactersrData(inst_id_list)
  local TeamCharacters = UE.TArray(UE.FSPTeamCharacterData)
  for _, inst_id in ipairs(inst_id_list) do
    local TeamCharacter = UE.FSPTeamCharacterData()
    if 0 == inst_id then
      TeamCharacter.InstID = inst_id
      TeamCharacter.CharacterID = 0
    else
      TeamCharacter.InstID = inst_id
      TeamCharacter.CharacterID = self.PlayerDetailDataModule:GetCharacterIDByInstID(inst_id)
    end
    TeamCharacters:Add(TeamCharacter)
  end
  return TeamCharacters
end

function s_CSM_T_TeamCharacterManager_V2:OnUnInitialize()
  self.USPTeamCharacterManager:ResetSystem()
end

return s_CSM_T_TeamCharacterManager_V2
