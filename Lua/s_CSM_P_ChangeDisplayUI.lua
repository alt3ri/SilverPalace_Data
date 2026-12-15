local NotifyListeners = require("Module.CommonSubModule.SubModule_Guide.GuideEvents.ge_EnterBattleField").NotifyListeners
local RequestTalentNodeLevelUp = require("Global.GlobalSystem.GMTool.g_GMSystem").RequestTalentNodeLevelUp
local s_CSM_P_ChangeDisplayUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_P_ChangeDisplayUI:OnConstruct(waitingList)
end

function s_CSM_P_ChangeDisplayUI:OnInitialize(waitingList)
  self.AllCharacterList = {}
  self.SocializationModule = self:GetOtherSubModule("Socialization")
  if not self.SocializationModule then
    _SP.Logger.LogError("[ProfileChangeDisplay] s_CSM_P_ChangeDisplayUI:OnInitialize Socialization is nil\239\188\129 ")
    return
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("[ProfileChangeDisplay]  s_CSM_P_ChangeDisplayUI:OnInitialize PlayerDetailDataModule is nil ")
    return
  end
  self.PlayerDisplayCharactersChangedHandle = self.SocializationModule:RegisterPlayerDisplayCharactersChangedDelegate(self, self.OnPlayerDisplayCharactersChanged)
end

function s_CSM_P_ChangeDisplayUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_P_ChangeDisplayUI:OnActive()
end

function s_CSM_P_ChangeDisplayUI:OnClear(waitingList)
end

function s_CSM_P_ChangeDisplayUI:OnUnInitialize()
  self.RequestChangeDisplayCharacters = nil
  if self.PlayerDisplayCharactersChangedHandle and self.SocializationModule then
    self.SocializationModule:UnRegisterPlayerDisplayCharactersChangedDelegate(self.PlayerDisplayCharactersChangedHandle)
    self.PlayerDisplayCharactersChangedHandle = nil
  end
end

function s_CSM_P_ChangeDisplayUI:ResetCharacterFilter()
  if not self.PlayerDetailDataModule or not self.PlayerDetailDataModule.ResetCharacterFilterMap then
    _SP.Logger.LogWarn("[ProfileChangeDisplay] s_CSM_P_ChangeDisplayUI:ResetCharacterFilter ResetCharacterFilterMap missing")
    return
  end
  self.PlayerDetailDataModule:ResetCharacterFilterMap(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character)
end

function s_CSM_P_ChangeDisplayUI:GetCharFilterCharacterList()
  if not (self.PlayerDetailDataModule and self.PlayerDetailDataModule.HasCharacterFilterMap and self.PlayerDetailDataModule.GetSortedCharacterList) or not self.PlayerDetailDataModule.MakeCharacterFilter_Affinity then
    _SP.Logger.LogWarn("[ProfileChangeDisplay] s_CSM_P_ChangeDisplayUI:GetCharFilterCharacterList PlayerDetailDataModule Related Interfaces missing")
    return
  end
  local CharacterList = self.PlayerDetailDataModule:GetSortedCharacterList() or {}
  self.AllCharacterList = CharacterList
  if self.PlayerDetailDataModule:HasCharacterFilterMap(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character) then
    local filterFunc = self.PlayerDetailDataModule:MakeCharacterFilter_Affinity(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character)
    local newCharacterList = {}
    for _, characterData in pairs(CharacterList) do
      if filterFunc(characterData) then
        newCharacterList[_SP.SPUtil.CountTableNum(newCharacterList) + 1] = characterData
      end
    end
    return newCharacterList, true
  else
    return CharacterList, false
  end
end

function s_CSM_P_ChangeDisplayUI:GetSortedCharacterList(SortID, SortOrder, CharacterList)
  if not (self.SubModuleConfig and self.SubModuleConfig.CharacterSortID) or not self.SubModuleConfig.CharacterSortOrder then
    _SP.Logger.LogWarn("[ProfileChangeDisplay] s_CSM_P_ChangeDisplayUI:GetCharFilterCharacterList SubModuleConfig Related missing")
    return {}
  end
  if nil == CharacterList then
    CharacterList = self:GetCharFilterCharacterList()
  end
  local FriendAddSortID = self.SubModuleConfig and self.SubModuleConfig.CharacterSortID or {}
  local SortLevel = FriendAddSortID.Level or 1
  local SortQuality = FriendAddSortID.Quality or 2
  local SortOrderConfig = self.SubModuleConfig and self.SubModuleConfig.CharacterSortOrder or {}
  if SortID ~= SortLevel then
    SortID = SortQuality
  end
  table.sort(CharacterList, function(Left, Right)
    local LeftLevel = tonumber(Left.level) or 0
    local RightLevel = tonumber(Right.level) or 0
    local LeftRare = tonumber(Left.Rare_Type) or 0
    local RightRare = tonumber(Right.Rare_Type) or 0
    local LeftCharacterId = tonumber(Left.character_id) or 0
    local RightCharacterId = tonumber(Right.character_id) or 0
    if SortID == SortLevel then
      if SortOrder == SortOrderConfig.Asc then
        if LeftLevel ~= RightLevel then
          return LeftLevel < RightLevel
        elseif LeftRare ~= RightRare then
          return LeftRare > RightRare
        else
          return LeftCharacterId < RightCharacterId
        end
      elseif SortOrder == SortOrderConfig.Desc then
        if LeftLevel ~= RightLevel then
          return LeftLevel > RightLevel
        elseif LeftRare ~= RightRare then
          return LeftRare > RightRare
        else
          return LeftCharacterId < RightCharacterId
        end
      end
    end
    if SortID == SortQuality then
      local LeftRare = tonumber(Left.Rare_Type) or 0
      local RightRare = tonumber(Right.Rare_Type) or 0
      local LeftCharacterId = tonumber(Left.character_id) or 0
      local RightCharacterId = tonumber(Right.character_id) or 0
      if SortOrder == SortOrderConfig.Asc then
        if LeftRare ~= RightRare then
          return LeftRare < RightRare
        elseif LeftLevel ~= RightLevel then
          return LeftLevel > RightLevel
        else
          return LeftCharacterId < RightCharacterId
        end
      elseif SortOrder == SortOrderConfig.Desc then
        if LeftRare ~= RightRare then
          return LeftRare > RightRare
        elseif LeftLevel ~= RightLevel then
          return LeftLevel > RightLevel
        else
          return LeftCharacterId < RightCharacterId
        end
      end
    end
  end)
  return CharacterList or {}
end

function s_CSM_P_ChangeDisplayUI:SortOnFirstOpenWidget(CharacterList)
  if CharacterList and type(CharacterList) == "table" then
    local DisplayCharacterInstIDList = self:GetPlayerDisplayInstIDList() or {}
    local InstIdSortList = {}
    for i = #CharacterList, 1, -1 do
      for j = 1, #DisplayCharacterInstIDList do
        if CharacterList[i].inst_id == DisplayCharacterInstIDList[j] then
          InstIdSortList[#InstIdSortList + 1] = CharacterList[i]
          table.remove(CharacterList, i)
          break
        end
      end
    end
    for i = #DisplayCharacterInstIDList, 1, -1 do
      for j = 1, #InstIdSortList do
        if InstIdSortList[j].inst_id == DisplayCharacterInstIDList[i] then
          table.insert(CharacterList, 1, InstIdSortList[j])
        end
      end
    end
  end
  return CharacterList
end

function s_CSM_P_ChangeDisplayUI:GetDisplayCharacterCountlimit()
  if not self.SocializationModule or not self.SocializationModule.GetDisplayCharacterCountLimit then
    _SP.Logger.LogWarn("[ProfileChangeDisplay] s_CSM_P_ChangeDisplayUI:GetDisplayCharacterCountlimit GetDisplayCharacterCountLimit missing")
    return 0
  end
  return self.SocializationModule:GetDisplayCharacterCountLimit() or 0
end

function s_CSM_P_ChangeDisplayUI:GetPlayerDisplayInstIDList()
  if not self.SocializationModule or not self.SocializationModule.GetPlayerDisplayCharacterList then
    _SP.Logger.LogWarn("[ProfileChangeDisplay] s_CSM_P_ChangeDisplayUI:GetPlayerDisplayInstIDList GetPlayerDisplayCharacterList missing\239\188\129")
    return
  end
  local DisplayCharacterList = self.SocializationModule:GetPlayerDisplayCharacterList()
  local DisplayCharacterInstIDList = {}
  for i = 1, _SP.SPUtil.CountTableNum(DisplayCharacterList) do
    DisplayCharacterInstIDList[_SP.SPUtil.CountTableNum(DisplayCharacterInstIDList) + 1] = DisplayCharacterList[i]:GetInstID()
  end
  return DisplayCharacterInstIDList
end

function s_CSM_P_ChangeDisplayUI:GetCharacterDisplayInfo(InstID)
  local CharacterID
  for i = 1, _SP.SPUtil.CountTableNum(self.AllCharacterList) do
    local CharacterInfo = self.AllCharacterList[i]
    if CharacterInfo and CharacterInfo.inst_id == InstID then
      CharacterID = CharacterInfo.character_id
      break
    end
  end
  if not CharacterID then
    _SP.Logger.LogWarn(table.concat({
      "[ProfileChangeDisplay] s_CSM_P_ChangeDisplayUI:GetCharacterDisplayInfo InstID not found in AllCharacterList!    InstID: ",
      tostring(InstID)
    }))
    return
  end
  local Rare_Type = self.PlayerDetailDataModule:GetCharacterRare(InstID)
  local ConstellationLevel = self.PlayerDetailDataModule:GetCharacterConstellationLevel(InstID)
  return CharacterID, Rare_Type, ConstellationLevel
end

function s_CSM_P_ChangeDisplayUI:ChangeDisplayChCharacters(InstIdList)
  if not self.SocializationModule or not self.SocializationModule.Request_ChangeDisplayCharacters then
    _SP.Logger.LogWarn("[ProfileChangeDisplay] s_CSM_P_ChangeDisplayUI:ChangeDisplayChCharacters Request_ChangeDisplayCharacters missing")
    return
  end
  self.RequestChangeDisplayCharacters = InstIdList
  return self.SocializationModule:Request_ChangeDisplayCharacters(InstIdList)
end

function s_CSM_P_ChangeDisplayUI:OnPlayerDisplayCharactersChanged(display_character_list)
  if self.RequestChangeDisplayCharacters ~= nil then
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(1011220047)
    else
      _SP.Logger.LogWarn("[ProfileChangeDisplay] s_CSM_P_ChangeDisplayUI:ShowToast: Popup module not found")
    end
    self.ViewModel:CloseWidget("UMG_Profile_ChangeDisplay")
    self.RequestChangeDisplayCharacters = nil
  end
end

return s_CSM_P_ChangeDisplayUI
