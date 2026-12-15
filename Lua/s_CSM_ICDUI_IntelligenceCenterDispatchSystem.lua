local s_CSM_ICDUI_IntelligenceCenterDispatchSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:OnConstruct(waitingList)
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:OnInitialize(waitingList)
  self:InitData()
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:OnUnInitialize()
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:InitData()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SFT_IntelCenterDepatchUI
  })
  self.HouseModule = self:GetOtherSubModule("House")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.HouseModule then
    _SP.Logger.LogWarn("s_CSM_ICDUI_IntelligenceCenterDispatchSystem : HouseModule is nil")
  end
  self.HouseID = 0
  self.bHideBg = false
  self:InitHouseGlobalEffectTable()
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:GetHouseID()
  return self.HouseID or 0
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:IsHideBg()
  return self.bHideBg == true
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:GetSlotNum()
  local P_HouseDispatchTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, self.HouseID)
  if not P_HouseDispatchTableRow then
    return 0
  end
  local SlotNum = 0
  for i = 1, 4 do
    local DispatchSlot = P_HouseDispatchTableRow["Slot" .. i .. "CountLevel"]
    if DispatchSlot and DispatchSlot > 0 then
      SlotNum = SlotNum + 1
    end
  end
  return SlotNum
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:InitHouseGlobalEffectTable()
  self.HouseGlobalEffectTableMap = {}
  local EffectTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseGlobalEffectTable)
  for ID, TableInfo in pairs(EffectTable or {}) do
    if not self.HouseGlobalEffectTableMap[TableInfo.CharaID] then
      self.HouseGlobalEffectTableMap[TableInfo.CharaID] = {}
    end
    self.HouseGlobalEffectTableMap[TableInfo.CharaID][#self.HouseGlobalEffectTableMap[TableInfo.CharaID] + 1] = TableInfo
  end
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:OnSystemFunctionActive(Params)
  local ActiveParams = Params.ActiveParams and Params.ActiveParams.IntelligenceCenterDispatchUI or {}
  self.bHideBg = ActiveParams.bHideBg == true
  if ActiveParams.HouseID then
    self.HouseID = ActiveParams.HouseID
  end
  self:RefreshAllCharacterList()
  self.ViewModel:OpenWidget("UMG_Intelligence_Center_Character_List")
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self.bHideBg = false
  self.ViewModel:CloseWidget("UMG_Intelligence_Center_Character_List")
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:CloseDepatchFrame()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:HasCharacterEffectiveSkill(CharacterInstID)
  if not (self.HouseModule and CharacterInstID and not (CharacterInstID <= 0) and self.HouseID) or self.HouseID <= 0 then
    return false
  end
  local EffectList = self.HouseModule:GetCharacterGlobalEffectListByInstID(CharacterInstID, self.HouseID) or {}
  for _, SkillInfo in ipairs(EffectList) do
    if SkillInfo.IsActive then
      return true
    end
  end
  return false
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:RefreshAllCharacterList()
  self.AllCharacterInstIDList = {}
  if not self.PlayerDetailDataModule then
    return
  end
  local CharacterDataMap = self.PlayerDetailDataModule:GetCharacterDataMap()
  local AllDispatchInfo = self.HouseModule and self.HouseModule:GatAllDispatchInfoConst() or {}
  local HouseDispatchTypeEnum = _SP.CommonEnumType.HouseDispatchTypeEnum
  local OccupiedInstIDSet = {}
  for _, DispatchInfo in pairs(AllDispatchInfo) do
    if DispatchInfo.DispatchState == HouseDispatchTypeEnum.Dispatching or DispatchInfo.DispatchState == HouseDispatchTypeEnum.Reward then
      for _, EachInstID in pairs(DispatchInfo.DispatchedCharacterList or {}) do
        OccupiedInstIDSet[EachInstID] = true
      end
    end
  end
  local CharacterSortDataMap = {}
  for InstID, CharacterData in pairs(CharacterDataMap) do
    local HasEffectiveSkill = self:HasCharacterEffectiveSkill(InstID)
    local IsOccupied = true == OccupiedInstIDSet[InstID]
    local CharacterTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, CharacterData.character_id)
    local Rarity = CharacterTableRow and CharacterTableRow.Rare_Type or 0
    CharacterSortDataMap[InstID] = {
      HasEffectiveSkill = HasEffectiveSkill,
      IsOccupied = IsOccupied,
      Rarity = Rarity,
      CharacterLevel = CharacterData.level,
      CharacterID = CharacterData.character_id
    }
    self.AllCharacterInstIDList[#self.AllCharacterInstIDList + 1] = InstID
  end
  table.sort(self.AllCharacterInstIDList, function(a, b)
    local SortDataA = CharacterSortDataMap[a]
    local SortDataB = CharacterSortDataMap[b]
    if not SortDataA or not SortDataB then
      return false
    end
    if SortDataA.HasEffectiveSkill ~= SortDataB.HasEffectiveSkill then
      return SortDataA.HasEffectiveSkill
    end
    if SortDataA.IsOccupied ~= SortDataB.IsOccupied then
      return not SortDataA.IsOccupied
    end
    if SortDataA.Rarity ~= SortDataB.Rarity then
      return SortDataA.Rarity > SortDataB.Rarity
    end
    if SortDataA.CharacterLevel ~= SortDataB.CharacterLevel then
      return SortDataA.CharacterLevel > SortDataB.CharacterLevel
    end
    if SortDataA.CharacterID ~= SortDataB.CharacterID then
      return SortDataA.CharacterID > SortDataB.CharacterID
    end
    return false
  end)
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:GetAllCharacterList()
  if not self.AllCharacterInstIDList or 0 == #self.AllCharacterInstIDList then
    self:RefreshAllCharacterList()
  end
  return self.AllCharacterInstIDList
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:GetHouseGlobalEffectInfoList(CharacterID)
  if not self.HouseGlobalEffectTableMap then
    return {}
  end
  return self.HouseGlobalEffectTableMap[CharacterID] or {}
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:GetCurHouseBaseOutput()
  local P_HouseDispatchTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, self.HouseID)
  if not P_HouseDispatchTableRow then
    return 0
  end
  return P_HouseDispatchTableRow.BasicOutput or 0
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:IsIntelHouse(houseID)
  local P_HouseDispatchTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, houseID)
  if not P_HouseDispatchTableRow then
    return false
  end
  local IntelHouseTypeSet = self.HouseModule and self.HouseModule.SubModuleConfig.IntelHouseTypeSet
  return nil ~= IntelHouseTypeSet and IntelHouseTypeSet[P_HouseDispatchTableRow.HouseType] == true
end

function s_CSM_ICDUI_IntelligenceCenterDispatchSystem:OpenCommonPopup(CommonPopupType)
  local WidgetName = "UMG_RealtySystem_Tip"
  local CommonPopupLua = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if CommonPopupLua then
    CommonPopupLua:InitData(CommonPopupType)
    self.ViewModel:OpenWidget(WidgetName)
  else
    _SP.Logger.LogWarn("SM_Common_RealtySystem:OpenCommonPopup CommonPopupLua is nil!")
  end
end

return s_CSM_ICDUI_IntelligenceCenterDispatchSystem
