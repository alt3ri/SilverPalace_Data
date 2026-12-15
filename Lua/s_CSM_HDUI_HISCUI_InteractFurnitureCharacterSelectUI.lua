local s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:OnConstruct(waitingList)
  self.HandleProxy = nil
  self.HomesteadModule = nil
  self.AffinityTipsModule = nil
  self.PlayerDetailDataModule = nil
  self.PlayerDetailSystem = nil
  self.ElementTable = nil
  self.CurDisPlayCharacterIDList = {}
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:OnInitialize(waitingList)
  self.AffinityTipsModule = self:GetOtherSubModule("AffinityTips")
  if not self.AffinityTipsModule then
    _SP.Logger.LogWarn("s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:OnInitialize AffinityTipsModule unavailable!")
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.PlayerDetailSystem = self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:OnInitialize PlayerDetailSystem unavailable")
  end
  self:_GetHomesteadModule()
  self.ElementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable)
  if not self.ElementTable then
    _SP.Logger.Log("s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:InitDataAsset ElementTable unavailable\239\188\129 ")
  end
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.HomesteadInteractSelectCharUI,
    AudioID = 0,
    WidgetName = "UMG_BigWorld_InteractingObject_MultiList"
  })
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:OnActive()
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:OnClear(waitingList)
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:OnUnInitialize()
  self.HandleProxy = nil
  self.HomesteadModule = nil
  self.AffinityTipsModule = nil
  self.PlayerDetailDataModule = nil
  self.PlayerDetailSystem = nil
  self.ElementTable = nil
  self.CurDisPlayCharacterIDList = {}
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:_GetHomesteadModule()
  if self.HomesteadModule then
    return
  end
  self.HomesteadModule = self:GetOtherSubModule("Homestead")
  if not self.HomesteadModule then
    _SP.Logger.Log("s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:OnInitialize HomesteadModule unavailable")
  end
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
  self.CurDisPlayCharacterIDList = Params and Params.CharacterIDList or {}
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:OnSystemFunctionActive(Params, SystemFunctionType)
  s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI.Super.OnSystemFunctionActive(self, Params, SystemFunctionType)
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI.Super.OnSystemFunctionDeActive(self, Params, SystemFunctionType)
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:OnSystemFunctionUnLoad(Params, SystemFunctionType)
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:TryExitSystem()
  if self.HandleProxy == nil then
    return false
  end
  return self.HandleProxy:TryExitSystem()
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:GetAffinityLevelAndStageByCharacterID(CharacterEntryIndex)
  CharacterEntryIndex = CharacterEntryIndex or 0
  if self.AffinityTipsModule and self.AffinityTipsModule.GetCharacterAffinityLevelByCharacterID and self.AffinityTipsModule.GetCharacterAffinityStageByCharacterID and CharacterEntryIndex > 0 then
    local CharacterId = self.CurDisPlayCharacterIDList and self.CurDisPlayCharacterIDList[CharacterEntryIndex]
    if CharacterId then
      local AffinityLevel = self.AffinityTipsModule:GetCharacterAffinityLevelByCharacterID(CharacterId)
      local AffinityStage = self.AffinityTipsModule:GetCharacterAffinityStageByCharacterID(CharacterId)
      return AffinityLevel, AffinityStage
    end
  else
    _SP.Logger.Log("s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:GetAffinityLevelAndStageByCharacterID AffinityTipsModule unavailable\239\188\129")
  end
  return 0, 0
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:GetCharacterBaseInfo(CharacterEntryIndex)
  CharacterEntryIndex = CharacterEntryIndex or 0
  if self.PlayerDetailSystem and self.PlayerDetailSystem.GetCharacterBaseInfo and CharacterEntryIndex > 0 then
    local CharacterId = self.CurDisPlayCharacterIDList and self.CurDisPlayCharacterIDList[CharacterEntryIndex]
    if CharacterId then
      return self.PlayerDetailSystem:GetCharacterDataByTID(CharacterId)
    end
  else
    _SP.Logger.Log("s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:GetCharacterBaseInfo PlayerDetailSystem unavailable\239\188\129")
  end
  return
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:GetCharacterNameByIndex(CharacterEntryIndex)
  CharacterEntryIndex = CharacterEntryIndex or 0
  if self.PlayerDetailDataModule and self.PlayerDetailDataModule.GetCharacterNameTransIDFromTable and CharacterEntryIndex > 0 then
    local CharacterId = self.CurDisPlayCharacterIDList and self.CurDisPlayCharacterIDList[CharacterEntryIndex]
    if CharacterId then
      return self.PlayerDetailDataModule:GetCharacterNameTransIDFromTable(CharacterId)
    end
  else
    _SP.Logger.Log("s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:GetCharacterName PlayerDetailDataModule unavailable\239\188\129")
  end
  return ""
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:CheckCanInviteByIndex(CharacterEntryIndex)
  CharacterEntryIndex = CharacterEntryIndex or 0
  if not self.HomesteadModule or CharacterEntryIndex <= 0 then
    return false
  end
  local CharacterId
  if self.CurDisPlayCharacterIDList then
    CharacterId = self.CurDisPlayCharacterIDList[CharacterEntryIndex]
  end
  if CharacterId and self.HomesteadModule.GetCurrentInteriorHouseID and self.HomesteadModule.GetHouseResidentCharacterIDListByHouseID then
    local HouseID = self.HomesteadModule:GetCurrentInteriorHouseID()
    local ResidentCharacterID = self.HomesteadModule:GetHouseResidentCharacterIDListByHouseID(HouseID) or {}
    local Pick = false
    for _, Value in pairs(ResidentCharacterID) do
      Pick = Value == CharacterId
      if Pick then
        break
      end
    end
    return Pick
  end
  return false
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:GetCharacterElementPath(ElementType)
  if ElementType and self.ElementTable then
    return (self.ElementTable[ElementType] or {}).ElementIconColor or ""
  end
  return ""
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:GetDisPlayCharacterListNum()
  return #self:GetDisPlayCharacterIDList()
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:GetDisPlayCharacterIDList()
  self:_GetHomesteadModule()
  if self.HomesteadModule and self.HomesteadModule.GetCurrentHomeDecorationActionItemValidCharacterIDList then
    self.CurDisPlayCharacterIDList = self.HomesteadModule:GetCurrentHomeDecorationActionItemValidCharacterIDList() or {}
  end
  return self.CurDisPlayCharacterIDList
end

function s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:ConfirmInviteCharacter(CharacterEntryIndex)
  CharacterEntryIndex = CharacterEntryIndex or 0
  self:_GetHomesteadModule()
  local CharacterId = self.CurDisPlayCharacterIDList and self.CurDisPlayCharacterIDList[CharacterEntryIndex]
  if self.HomesteadModule and self.HomesteadModule.OnFurnitureUsageCharacterSelected and CharacterEntryIndex > 0 then
    if CharacterId then
      return self.HomesteadModule:OnFurnitureUsageCharacterSelected(CharacterId)
    else
      _SP.Logger.Log("s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI:ConfirmInviteCharacter CharacterId is nil\227\128\130 Index: %d", tonumber(CharacterEntryIndex))
    end
  end
end

return s_CSM_HDUI_HISCUI_InteractFurnitureCharacterSelectUI
