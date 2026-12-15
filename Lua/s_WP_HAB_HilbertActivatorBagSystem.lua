local s_WP_HAB_HilbertActivatorBagSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_HAB_HilbertActivatorBagSystem:OnConstruct(waitingList)
  self.curTeamCharacterIndex = 0
  self.curTeamGemSlot = 0
  self.curBagGemIndex = 0
  self.OnEventRefreshGemData = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEventClearSelectedData = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_WP_HAB_HilbertActivatorBagSystem:OnInitialize(waitingList)
  self.WantedPosterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogCfgError("P_WantedPosterTable", nil, nil, "c_UMG_BW_WPUI_Settlement : PlayerDetailDataModule is nil")
    return
  end
  self.CharacterDataSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.CharacterDataSystem then
    _SP.Logger.LogWarn("c_UMG_AbyssTeam : CharacterDataSystem is nil")
    return
  end
  self.GameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  self.GemModule = self:GetOtherSubModule("WantedPosterGemSystem")
  self.OnGemDataUpdateHandle = self.GemModule:RegisterGemBagDataUpdateDelegate(self, self.OnGemDataUpdate)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
end

function s_WP_HAB_HilbertActivatorBagSystem:OnInitializeNetworkData(waitingList)
end

function s_WP_HAB_HilbertActivatorBagSystem:OnActive()
end

function s_WP_HAB_HilbertActivatorBagSystem:OnClear(waitingList)
end

function s_WP_HAB_HilbertActivatorBagSystem:OnUnInitialize()
  if self.OnGemDataUpdateHandle then
    self.GemModule:UnRegisterGemBagDataUpdateDelegate(self.OnGemDataUpdateHandle)
    self.OnGemDataUpdateHandle = nil
  end
  if nil ~= self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function s_WP_HAB_HilbertActivatorBagSystem:InitBagGemData()
  self.AllGemData = self.GemModule:GetAllGems()
  self.BagIndex2GemID = {}
  for k, v in pairs(self.GemModule:GetAllGems_Sort()) do
    if 0 == v.slot then
      self.BagIndex2GemID[#self.BagIndex2GemID + 1] = v.gem_id
    end
  end
end

function s_WP_HAB_HilbertActivatorBagSystem:GetBagGemID(BagIndex)
  return self.BagIndex2GemID[BagIndex]
end

function s_WP_HAB_HilbertActivatorBagSystem:GetCurBagGemID()
  return self.BagIndex2GemID[self.curBagGemIndex]
end

function s_WP_HAB_HilbertActivatorBagSystem:GetCurBagGemData()
  return self.AllGemData[self.BagIndex2GemID[self.curBagGemIndex]]
end

function s_WP_HAB_HilbertActivatorBagSystem:GetGemDataByBagIndex(BagIndex)
  return self.AllGemData[self.BagIndex2GemID[BagIndex]]
end

function s_WP_HAB_HilbertActivatorBagSystem:GetGemDataByGemID(GemID)
  return self.AllGemData[GemID]
end

function s_WP_HAB_HilbertActivatorBagSystem:GetGemInBagIndexByGemID(GemID)
  for index, toGemID in ipairs(self.BagIndex2GemID) do
    if toGemID == GemID then
      return true, index
    end
  end
  return false, 0
end

function s_WP_HAB_HilbertActivatorBagSystem:InitTeamGemData()
  local allTeamGemData = self.GemModule:GetTmpTeamGemData_WantedPoster()
  local preCharacterSlot2GemID = self.CharacterSlot2GemID or {}
  self.needGetAnimationSlot = {}
  self.CharacterSlot2GemID = {}
  for characterIndex, characterData in pairs(allTeamGemData) do
    self.needGetAnimationSlot[characterIndex] = {}
    self.CharacterSlot2GemID[characterIndex] = {}
    for slot, teamGemData in pairs(characterData) do
      self.CharacterSlot2GemID[characterIndex][slot] = teamGemData.GemID
      if preCharacterSlot2GemID[characterIndex] and preCharacterSlot2GemID[characterIndex][slot] and preCharacterSlot2GemID[characterIndex][slot] ~= teamGemData.GemID and 0 ~= teamGemData.GemID then
        self.needGetAnimationSlot[characterIndex][slot] = true
      else
        self.needGetAnimationSlot[characterIndex][slot] = false
      end
    end
  end
  self.GemLimit = self.WantedPosterTable[self.GameplayModule:GetWantedPosterTypeID()].GemLimit
  self:InitCharacterActivatorCost()
end

function s_WP_HAB_HilbertActivatorBagSystem:CheckNeedGetAnimSlot(CharacterIndex, SlotIndex)
  return self.needGetAnimationSlot[CharacterIndex][SlotIndex]
end

function s_WP_HAB_HilbertActivatorBagSystem:GetCharacterSlotGemID(CharacterIndex, SlotIndex)
  return self.CharacterSlot2GemID[CharacterIndex][SlotIndex]
end

function s_WP_HAB_HilbertActivatorBagSystem:GetCharacterSlotGemData(CharacterIndex, SlotIndex)
  return self.AllGemData[self.CharacterSlot2GemID[CharacterIndex][SlotIndex]]
end

function s_WP_HAB_HilbertActivatorBagSystem:GetCurCharacterSlotGemID()
  return self.CharacterSlot2GemID[self.curTeamCharacterIndex][self.curTeamGemSlot]
end

function s_WP_HAB_HilbertActivatorBagSystem:GetCurCharacterSlotGemData()
  return self.AllGemData[self.CharacterSlot2GemID[self.curTeamCharacterIndex][self.curTeamGemSlot]]
end

function s_WP_HAB_HilbertActivatorBagSystem:GetGemInfoByID(GemID)
  local WPGemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPGem)
  if WPGemTable then
    if WPGemTable[tonumber(GemID)] then
      return WPGemTable[tonumber(GemID)]
    end
    _SP.Logger.LogCfgError("P_WPGem", tonumber(GemID), nil, "s_WP_HAB_HilbertActivatorBagSystem:GetGemInfoByID(): P_WPGem is nil GemType=%s", tostring(GemID))
    return nil
  else
    _SP.Logger.LogCfgError("P_WPGem", nil, nil, "s_WP_HAB_HilbertActivatorBagSystem:GetGemInfoByID(): WPGemTable is nil")
    return
  end
end

function s_WP_HAB_HilbertActivatorBagSystem:SelectCharacterSlot(CharacterIndex, Slot)
  if 2 ~= self.CurInputDeviceType then
    local preCharacterIndex, preSlot = self.curTeamCharacterIndex, self.curTeamGemSlot
    if self.curTeamCharacterIndex == CharacterIndex and self.curTeamGemSlot == Slot then
      self.curTeamCharacterIndex = 0
      self.curTeamGemSlot = 0
    else
      self.curTeamCharacterIndex = CharacterIndex
      self.curTeamGemSlot = Slot
    end
    return preCharacterIndex, preSlot, self.curTeamCharacterIndex, self.curTeamGemSlot
  else
    local preCharacterIndex, preSlot = self.curTeamCharacterIndex, self.curTeamGemSlot
    if self.curTeamCharacterIndex == CharacterIndex and self.curTeamGemSlot == Slot then
      preCharacterIndex = 0
      preSlot = 0
    else
      self.curTeamCharacterIndex = CharacterIndex
      self.curTeamGemSlot = Slot
    end
    return preCharacterIndex, preSlot, self.curTeamCharacterIndex, self.curTeamGemSlot
  end
end

function s_WP_HAB_HilbertActivatorBagSystem:SelectBagIndex(GemIndex)
  if 2 ~= self.CurInputDeviceType then
    local preGemIndex = self.curBagGemIndex
    if self.curBagGemIndex == GemIndex then
      self.curBagGemIndex = 0
    else
      self.curBagGemIndex = GemIndex
    end
    return preGemIndex, self.curBagGemIndex
  else
    local preGemIndex = self.curBagGemIndex
    if self.curBagGemIndex == GemIndex then
      preGemIndex = 0
    else
      self.curBagGemIndex = GemIndex
    end
    return preGemIndex, self.curBagGemIndex
  end
end

function s_WP_HAB_HilbertActivatorBagSystem:InitCharacterActivatorCost()
  self.ActivatorCost = {}
  local curTeamList = self.CharacterDataSystem:GetCurrentTeamList()
  if not curTeamList or 0 == _SP.SPUtil.CountTableNum(curTeamList) then
    _SP.Logger.LogFormat(string.format("s_WP_HAB_HilbertActivatorBagSystem:InitCharacterActivatorCost curTeamList is nil"))
    return false
  end
  for characterIndex, characterData in pairs(self.CharacterSlot2GemID) do
    self.ActivatorCost[characterIndex] = {}
    if not curTeamList[characterIndex] or 0 == curTeamList[characterIndex] then
      _SP.Logger.LogWarn(table.concat({
        "s_WP_HAB_HilbertActivatorBagSystem:InitCharacterActivatorCost curTeamList[",
        characterIndex,
        "] is nil or 0"
      }))
      self.ActivatorCost[characterIndex].BaseCost = 0
    else
      local CharacterBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(curTeamList[characterIndex])
      if not CharacterBaseInfo then
        _SP.Logger.LogWarn("s_WP_HAB_HilbertActivatorBagSystem:InitCharacterActivatorCost GetCharacterData is nil, Index = " .. curTeamList[characterIndex])
        self.ActivatorCost[characterIndex].BaseCost = 0
      else
        local curBaseCostInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WPCharacterLiquidCost, CharacterBaseInfo.character_id)
        if not curBaseCostInfo then
          _SP.Logger.LogCfgError("C_WPCharacterLiquidCost", CharacterBaseInfo.character_id, nil, "s_WP_HAB_HilbertActivatorBagSystem:InitCharacterActivatorCost character_id=%s is nil in table C_WPCharacterLiquidCost!!!", tostring(CharacterBaseInfo.character_id))
          self.ActivatorCost[characterIndex].BaseCost = 0
        else
          self.ActivatorCost[characterIndex].BaseCost = curBaseCostInfo.Cost
        end
      end
    end
    local gemCost = 0
    for slot, GemID in pairs(characterData) do
      if 0 ~= GemID then
        local curGemCostInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, GemID)
        local gemLevel = self.GemModule:GetGemLevel(GemID)
        local curCost = curGemCostInfo.Cost and (curGemCostInfo.Cost[gemLevel] or curGemCostInfo.Cost[#curGemCostInfo.Cost]) or 0
        local effectCost = curGemCostInfo.EffectCostAmend and (curGemCostInfo.EffectCostAmend[gemLevel] or curGemCostInfo.EffectCostAmend[#curGemCostInfo.EffectCostAmend]) or 0
        gemCost = gemCost + curCost + effectCost
      end
    end
    self.ActivatorCost[characterIndex].GemCost = gemCost
  end
  return true
end

function s_WP_HAB_HilbertActivatorBagSystem:GetCharacterActivatorCostByIndex(CharacterIndex)
  return self.ActivatorCost[CharacterIndex]
end

function s_WP_HAB_HilbertActivatorBagSystem:AddCharacterSlotGem()
  self.GemModule:ApplyGem_WantedPoster(self.curTeamCharacterIndex, self.curTeamGemSlot, self:GetCurBagGemID())
end

function s_WP_HAB_HilbertActivatorBagSystem:DeleteCharacterSlotGem()
  self.GemModule:ApplyGem_WantedPoster(self.curTeamCharacterIndex, self.curTeamGemSlot, 0)
end

function s_WP_HAB_HilbertActivatorBagSystem:ApplyRecommendGem_WantedPoster()
  self.GemModule:ApplyRecommendGem_WantedPoster()
end

function s_WP_HAB_HilbertActivatorBagSystem:OnGemDataUpdate()
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 ~= CurInputDeviceType then
    self.curTeamCharacterIndex = 0
    self.curTeamGemSlot = 0
    self.curBagGemIndex = 0
    self:InitTeamGemData()
    self:InitBagGemData()
    self.OnEventRefreshGemData:Broadcast()
  else
    self.curBagGemIndex = 0
    self:InitTeamGemData()
    self:InitBagGemData()
    self.OnEventRefreshGemData:Broadcast()
  end
end

function s_WP_HAB_HilbertActivatorBagSystem:ClearActivatorCard()
  if 0 == self.curTeamCharacterIndex + self.curTeamGemSlot + self.curBagGemIndex then
    return
  end
  self.OnEventClearSelectedData:Broadcast(true)
end

function s_WP_HAB_HilbertActivatorBagSystem:ClearBagGemSelected()
  if 0 ~= self.curBagGemIndex then
    self.OnEventClearSelectedData:Broadcast(false)
  end
end

function s_WP_HAB_HilbertActivatorBagSystem:GetGemAutoEquip()
  return self.GemModule:GetGemAutoEquip()
end

function s_WP_HAB_HilbertActivatorBagSystem:SetGemAutoEquip(bAuto)
  self.GemModule:SetGemAutoEquip(bAuto)
end

function s_WP_HAB_HilbertActivatorBagSystem:RegisterGemAutoEquipOffDataDelegate(luaObject, callback)
  return self.GemModule:RegisterGemAutoEquipOffDataDelegate(luaObject, callback)
end

function s_WP_HAB_HilbertActivatorBagSystem:UnRegisterGemAutoEquipOffDataDelegate(bindID)
  self.GemModule:UnRegisterGemAutoEquipOffDataDelegate(bindID)
end

function s_WP_HAB_HilbertActivatorBagSystem:SetInDragMode(bInDragMode)
  self.bInDragMode = bInDragMode
end

function s_WP_HAB_HilbertActivatorBagSystem:IsInDragMode()
  return self.bInDragMode or false
end

function s_WP_HAB_HilbertActivatorBagSystem:DragFromGemList(GemID)
  self.DragGemID = GemID
  self.DragFrom = nil
end

function s_WP_HAB_HilbertActivatorBagSystem:DragFromCharacterList(GemID, CharacterIndex, GemSlot)
  self.DragGemID = GemID
  self.DragFrom = {CharacterIndex = CharacterIndex, GemSlot = GemSlot}
end

function s_WP_HAB_HilbertActivatorBagSystem:DragToGemList()
  self.DragTo = {CharacterIndex = 0, GemSlot = 0}
end

function s_WP_HAB_HilbertActivatorBagSystem:DragToCharacterList(CharacterIndex, GemSlot)
  self.DragTo = {CharacterIndex = CharacterIndex, GemSlot = GemSlot}
end

function s_WP_HAB_HilbertActivatorBagSystem:ClearDragTo()
  self.DragTo = nil
end

function s_WP_HAB_HilbertActivatorBagSystem:DragInGem()
  if self.DragTo then
    if 0 ~= self.DragTo.CharacterIndex and 0 ~= self.DragTo.GemSlot then
      if self.DragFrom then
        self.GemModule:ApplyGem_WantedPoster(self.DragTo.CharacterIndex, self.DragTo.GemSlot, self.DragGemID, self.DragFrom.CharacterIndex, self.DragFrom.GemSlot)
      else
        self.GemModule:ApplyGem_WantedPoster(self.DragTo.CharacterIndex, self.DragTo.GemSlot, self.DragGemID)
      end
    elseif self.DragFrom then
      self.GemModule:ApplyGem_WantedPoster(self.DragFrom.CharacterIndex, self.DragFrom.GemSlot, 0)
    else
      self:SetDragIcon(true)
    end
  else
    self:SetDragIcon(true)
  end
  self.DragGemID = nil
  self.DragFrom = nil
  self.DragTo = nil
end

function s_WP_HAB_HilbertActivatorBagSystem:CheckGemCanDragByGemID(GemID)
  local GemInfo = self:GetGemDataByGemID(GemID)
  if GemInfo then
    return true
  end
  return false
end

function s_WP_HAB_HilbertActivatorBagSystem:SetDragIcon(bShow)
  local HilbertActivatorBagLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_WP_HilbertActivatorBag")
  if HilbertActivatorBagLuaObject then
    if self.DragFrom then
      if not bShow or not self.DragTo then
        HilbertActivatorBagLuaObject:SetDragFromIconInCharacterSlot(bShow, self.DragFrom.CharacterIndex, self.DragFrom.GemSlot)
      end
    else
      HilbertActivatorBagLuaObject:SetDragFromIconInBag(bShow, self.DragGemID)
    end
  end
end

function s_WP_HAB_HilbertActivatorBagSystem:CheckCanDragInSlot()
  self.CanDragInSlotTable = {}
  for i = 1, 4 do
    self.CanDragInSlotTable[i] = {}
    for j = 1, 3 do
      self.CanDragInSlotTable[i][j] = self.CharacterSlot2GemID[i][j] ~= self.DragGemID
    end
  end
  local HilbertActivatorBagLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_WP_HilbertActivatorBag")
  if HilbertActivatorBagLuaObject then
    HilbertActivatorBagLuaObject:RefreshCanDragInSlot()
  end
end

function s_WP_HAB_HilbertActivatorBagSystem:ClearCanDragInSlot()
  self.CanDragInSlotTable = {}
  local HilbertActivatorBagLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_WP_HilbertActivatorBag")
  if HilbertActivatorBagLuaObject then
    HilbertActivatorBagLuaObject:RefreshCanDragInSlot()
  end
end

function s_WP_HAB_HilbertActivatorBagSystem:GetCanDragInSlotTable()
  return self.CanDragInSlotTable or {}
end

function s_WP_HAB_HilbertActivatorBagSystem:OnInputDeviceChanged(DeviceType)
  self.CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  self:ClearActivatorCard()
end

return s_WP_HAB_HilbertActivatorBagSystem
