local s_CSM_G_GemUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_G_GemUISystem:OnConstruct(waitingList)
  self.AllTeamInfo = {}
  self.TmpTeamInfo = {}
  self.AllGemInfo = {}
  self.CurFilterGemIndexTab = {}
  self.GemEffectTagTab = {}
  self.PreviewTeamID = 1
  self.CurrentTeamID = 1
  self.isHardRefresh = true
  self.RefreshAnimationTab = {}
  self.TmpTeamType = 0
  self.TmpTeamID = {}
  self.IsShowAllGem = false
  self.curSelectGemInfo = {
    CharacterIndex = 0,
    GemSlotIndex = 0,
    curGemID = 0,
    previewGemID = 0,
    previewGemListIndex = 0
  }
  self.bCatalystEnterReported = false
end

function s_CSM_G_GemUISystem:OnInitialize(waitingList)
  _SP.SPUtil.ShowMouseCursor(true, "s_CSM_G_GemUISystem")
  self.OnEventRefreshTeamListPanel = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEventRefreshGemPanel = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEventSelectCharacterGemSlot = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEventSelectListGem = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEventGemNavigationNotify = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.LastHoverBtn = nil
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_G_GemUISystem : PlayerDetailDataModule is nil")
    return
  end
  self.TeamDataSystem = PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not self.TeamDataSystem then
    _SP.Logger.LogWarn("s_CSM_G_GemUISystem : TeamDataSystem is nil")
    return
  end
  self.CharacterDataSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.CharacterDataSystem then
    _SP.Logger.LogWarn("s_CSM_G_GemUISystem : CharacterDataSystem is nil")
    return
  end
  self.GemDataSystem = PlayerDetailDataModule:GetSubModuleSystem("GemData")
  if not self.GemDataSystem then
    _SP.Logger.LogWarn("s_CSM_G_GemUISystem : GemDataSystem is nil")
    return
  end
  self.BagDataSystem = PlayerDetailDataModule:GetSubModuleSystem("BagData")
  if not self.BagDataSystem then
    _SP.Logger.LogWarn("s_CSM_G_GemUISystem : BagDataSystem is nil")
    return
  end
  self.bCatalystEnterReported = false
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self.GemDataChangedHandle = self.GemDataSystem:RegisterOnGemDataChanged(self, self.OnGemDataChanged)
  self.GemDataServerChangedHandle = self.GemDataSystem:RegisterOnServerGemDataChanged(self, self.OnServerGemDataChanged)
  self.OnTeamDataChangeHandle = self.TeamDataSystem:RegisterOnTeamDataChange(self, self.OnTeamDataChange)
  self.CurrentTeamID = self.TeamDataSystem:GetCurrentTeamID()
  self:RefreshBindKeyState(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function s_CSM_G_GemUISystem:RefreshGemUISystemInfo()
  self:RefreshTeamInfo()
  self:RefreshGemInfo()
end

function s_CSM_G_GemUISystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_G_GemUISystem:OnActive()
end

function s_CSM_G_GemUISystem:OnClear(waitingList)
end

function s_CSM_G_GemUISystem:OnUnInitialize()
  self:TrackDataReport_CatalystSystem_CatalystLeave({})
  _SP.SPUtil.ShowMouseCursor(false, "s_CSM_G_GemUISystem")
  if self.GemDataChangedHandle then
    self.GemDataSystem:UnregisterOnGemDataChanged(self.GemDataChangedHandle)
    self.GemDataChangedHandle = nil
  end
  if self.GemDataServerChangedHandle then
    self.GemDataSystem:UnregisterOnServerGemDataChanged(self.GemDataServerChangedHandle)
    self.GemDataServerChangedHandle = nil
  end
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
    self.OnDeviceChangedHandle = nil
  end
  if self.OnTeamDataChangeHandle then
    self.TeamDataSystem:UnRegisterOnTeamDataChange(self.OnTeamDataChangeHandle)
    self.OnTeamDataChangeHandle = nil
  end
end

function s_CSM_G_GemUISystem:RefreshTeamInfo()
  self.AllTeamInfo = {}
  self.TmpTeamInfo = {}
  if self:IsTmpTeam() then
    local count = 0
    for _, v in pairs(self.TmpTeamID) do
      local TmpTeamInfo = self.TeamDataSystem:GetCurTeamData_Temp(self.TmpTeamType, v)
      if TmpTeamInfo then
        count = count + 1
        local name = table.concat({
          _SP.MultiLanguageManager:GetLanguageTransData(1880000124),
          " ",
          count
        })
        self.TmpTeamInfo[v] = {
          TeamID = TmpTeamInfo.team_src,
          TeamName = name,
          Characters = TmpTeamInfo.characters,
          CharacterIDs = TmpTeamInfo.character_ids
        }
      end
    end
  else
    local AllTeamList = self.TeamDataSystem:GetAllTeamList()
    if AllTeamList then
      for i, v in ipairs(AllTeamList) do
        local name = v.name
        if _SP.SPUtil.IsNullOrEmpty(name) then
          local teamTrans = _SP.MultiLanguageManager:GetLanguageTransData(1010100010)
          name = table.concat({
            teamTrans,
            " ",
            i
          })
        end
        self.AllTeamInfo[#self.AllTeamInfo + 1] = {
          TeamID = i,
          TeamName = name,
          Characters = v.characters,
          CharacterIDs = v.character_ids
        }
      end
    end
  end
end

function s_CSM_G_GemUISystem:InitGemInfo()
  local AllGemList = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GemTable)
  if AllGemList then
    for _, v in pairs(AllGemList) do
      local AllGemInfoIndex = #self.AllGemInfo + 1
      local instID = self:_checkGemInTeamCharacterID(v.ID)
      local characterData = self.CharacterDataSystem:GetCharacterBaseInfo(instID)
      local hasGem = self:_checkGemInBag(v.ID)
      local canUse = self:_checkGemCanUse(v)
      if v.GemEffectTag then
        for _, TagId in pairs(v.GemEffectTag) do
          if not self.GemEffectTagTab[TagId] then
            self.GemEffectTagTab[TagId] = 1
          end
        end
      end
      self.AllGemInfo[AllGemInfoIndex] = {
        instID = instID,
        characterID = nil ~= characterData and characterData.character_id or 0,
        hasGem = hasGem,
        canUse = canUse,
        GemData = v
      }
    end
  end
end

function s_CSM_G_GemUISystem:RefreshGemInfo()
  if self.AllGemInfo[1] ~= nil then
    local TabLen = #self.AllGemInfo
    for AllGemInfoIndex = 1, TabLen do
      local SingleGemInfo = self.AllGemInfo[AllGemInfoIndex]
      local GemId = SingleGemInfo.GemData.ID
      local instID = self:_checkGemInTeamCharacterID(GemId)
      local characterData = self.CharacterDataSystem:GetCharacterBaseInfo(instID)
      local hasGem = self:_checkGemInBag(GemId)
      local canUse = self:_checkGemCanUse(SingleGemInfo.GemData)
      self.AllGemInfo[AllGemInfoIndex].instID = instID
      self.AllGemInfo[AllGemInfoIndex].characterID = nil ~= characterData and characterData.character_id or 0
      self.AllGemInfo[AllGemInfoIndex].hasGem = hasGem
      self.AllGemInfo[AllGemInfoIndex].canUse = canUse
    end
  else
    self:InitGemInfo()
  end
  self:ResortGemInfo()
end

function s_CSM_G_GemUISystem:GetAllGemInfo()
  return self.AllGemInfo
end

function s_CSM_G_GemUISystem:GetGemEffectTagTab()
  return self.GemEffectTagTab
end

function s_CSM_G_GemUISystem:SetGemEffectTagTab(GemEffectTagIdTab)
  for _, v in pairs(GemEffectTagIdTab) do
    self.GemEffectTagTab[v.Id] = v.Val
  end
  self:UpdateCurFilterGemIndexTab()
end

function s_CSM_G_GemUISystem:GetCurFilterGemIndexTab()
  return self.CurFilterGemIndexTab
end

function s_CSM_G_GemUISystem:GetGemListIndexByID(GemID)
  if not GemID or 0 == GemID then
    return false, self.curSelectGemInfo.previewGemListIndex
  end
  for Index, AllGemInfoIndex in ipairs(self.CurFilterGemIndexTab) do
    if self.AllGemInfo[AllGemInfoIndex].GemData.ID == GemID then
      return true, Index
    end
  end
  return false, self.curSelectGemInfo.previewGemListIndex
end

function s_CSM_G_GemUISystem:GetFirstUnsetRecommendGemIndex()
  for Index, AllGemInfoIndex in ipairs(self.CurFilterGemIndexTab) do
    if 0 == self.AllGemInfo[AllGemInfoIndex].characterID then
      return true, Index
    end
  end
  return false, 0
end

function s_CSM_G_GemUISystem:GetGemInfoByIndex(ListIndex)
  if ListIndex < 0 or ListIndex > #self.CurFilterGemIndexTab then
    return nil
  end
  local CurAllGemInfoIndex = self.CurFilterGemIndexTab[ListIndex]
  return self.AllGemInfo[CurAllGemInfoIndex]
end

function s_CSM_G_GemUISystem:GetGemInfoByGemID(GemID)
  local isFind, ListIndex = false, self.curSelectGemInfo.previewGemListIndex
  if not GemID or 0 == GemID then
    isFind = false
    ListIndex = self.curSelectGemInfo.previewGemListIndex
  end
  for AllGemInfoIndex, AllGemInfo in ipairs(self.AllGemInfo) do
    if AllGemInfo.GemData.ID == GemID then
      isFind = true
      ListIndex = AllGemInfoIndex
      break
    end
  end
  if not isFind then
    return nil
  end
  if ListIndex < 0 or ListIndex > #self.AllGemInfo then
    return nil
  end
  return self.AllGemInfo[ListIndex]
end

function s_CSM_G_GemUISystem:GetGemInfoByPreviewGemListIndex()
  local CurAllGemInfoIndex = self.CurFilterGemIndexTab[self.curSelectGemInfo.previewGemListIndex]
  local curGemInfo = self.AllGemInfo[CurAllGemInfoIndex]
  curGemInfo = curGemInfo or self:GetGemInfoByPreviewGemId()
  return curGemInfo
end

function s_CSM_G_GemUISystem:GetGemInfoByPreviewGemId()
  for index, info in pairs(self.AllGemInfo) do
    if info.GemData.ID == self.curSelectGemInfo.curGemID then
      return info
    end
  end
  return nil
end

function s_CSM_G_GemUISystem:GetCharacterCardIcon(characterID)
  return _SP.UIManager.UIIconManager:GetCharacterCardIcon(characterID)
end

function s_CSM_G_GemUISystem:GetCharacterHeadIcon(characterID)
  return _SP.UIManager.UIIconManager:GetCharacterHeadIcon(characterID)
end

function s_CSM_G_GemUISystem:EnableTeam()
  local Characters = self:GetPreviewTeamInfo().Characters
  if 0 == _SP.SPUtil.CountTableNum(Characters) then
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1010800014)
    return false
  end
  self.TeamDataSystem:TrySwitchTeam(self.PreviewTeamID)
  return true
end

function s_CSM_G_GemUISystem:OnGetElementTypeData(ElementType)
  local characterElementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable)
  if characterElementTable then
    for _, v in pairs(characterElementTable) do
      if v.ID == ElementType then
        return v
      end
    end
    _SP.Logger.LogCfgError("C_CharacterElementTable", ElementType, nil, "s_CSM_T_TeamUISystem:OnGetElementTypeData(): C_CharacterElementTable is nil ElementType: " .. ElementType)
    return nil
  else
    _SP.Logger.LogCfgError("C_CharacterElementTable", nil, nil, "s_CSM_T_TeamUISystem:OnGetElementTypeData(): characterElementTable is nil")
    return
  end
end

function s_CSM_G_GemUISystem:OnGetGemIDData(GemID)
  local itemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable)
  if itemUITable then
    if itemUITable[tonumber(GemID)] then
      return itemUITable[tonumber(GemID)]
    end
    _SP.Logger.LogCfgError("C_ItemUITable", tonumber(GemID), nil, "s_CSM_T_TeamUISystem:OnGetElementTypeData(): C_ItemUITable is nil GemType=%s", tostring(GemID))
    return nil
  else
    _SP.Logger.LogCfgError("C_ItemUITable", nil, nil, "s_CSM_T_TeamUISystem:OnGetElementTypeData(): itemUITable is nil")
    return
  end
end

function s_CSM_G_GemUISystem:OnGetGemTypeData(GemType)
  local typeUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GemTypeConfig)
  if typeUITable then
    if typeUITable[tonumber(GemType)] then
      return typeUITable[tonumber(GemType)]
    end
    _SP.Logger.LogCfgError("C_GemTypeConfig", tonumber(GemType), nil, "s_CSM_T_TeamUISystem:OnGetElementTypeData(): C_GemTypeConfig is nil GemType=%s", tostring(GemType))
    return nil
  else
    _SP.Logger.LogCfgError("C_GemTypeConfig", nil, nil, "s_CSM_T_TeamUISystem:OnGetElementTypeData(): gemTypeConfig is nil")
    return
  end
end

function s_CSM_G_GemUISystem:OnGetIconColorByElementType(ElementType)
  local elementData = self:OnGetElementTypeData(ElementType)
  return elementData.ElementIconColor
end

function s_CSM_G_GemUISystem:OnGetIconByGemID(GemID)
  local gemData = self:OnGetGemIDData(GemID)
  return gemData.Icon
end

function s_CSM_G_GemUISystem:OnGetIconByGemType(GemType)
  local typeData = self:OnGetGemTypeData(GemType)
  return typeData.GemTypeIcon
end

function s_CSM_G_GemUISystem:FindPreviewTeamFirstCharacter()
  local PreviewTeamInfo = self:GetPreviewTeamInfo()
  if not PreviewTeamInfo then
    return 0, 0
  end
  for k, v in ipairs(PreviewTeamInfo.Characters) do
    if 0 ~= v then
      return k, v
    end
  end
  return 0, 0
end

function s_CSM_G_GemUISystem:FindFirstValidCharacterGemSlot()
  local PreviewGemInfo = self:GetPreviewTeamGemInfo()
  local characterIndex, characterID = self:FindPreviewTeamFirstCharacter()
  if not PreviewGemInfo or 0 == characterIndex then
    return 0, 0
  end
  for k, v in ipairs(PreviewGemInfo[characterIndex]) do
    if 0 == v.GemID then
      return characterIndex, k
    end
  end
  return characterIndex, 1
end

function s_CSM_G_GemUISystem:FindSelectedCharacterGemSlot()
  return self.curSelectGemInfo.CharacterIndex, self.curSelectGemInfo.GemSlotIndex
end

function s_CSM_G_GemUISystem:FindSelectedGemItemInfo()
  return self.curSelectGemInfo.previewGemListIndex, self.curSelectGemInfo.previewGemID
end

function s_CSM_G_GemUISystem:GetGemCostMax()
  return self.GemDataSystem:GetGemCostMax()
end

function s_CSM_G_GemUISystem:GetPreviewTeamInfo()
  if self:IsTmpTeam() then
    return self.TmpTeamInfo[self.PreviewTeamID]
  else
    return self.AllTeamInfo[self.PreviewTeamID]
  end
end

function s_CSM_G_GemUISystem:GetPreviewTeamGemCost()
  if not self.GemDataSystem then
    return 0
  end
  local curCost = 0
  if self:IsTmpTeam() then
    curCost = self.GemDataSystem:GetTeamGemCost_Tmp(self.PreviewTeamID, self.TmpTeamType)
  else
    curCost = self.GemDataSystem:GetTeamGemCost(self.PreviewTeamID)
  end
  if curCost >= 0 then
    return curCost
  else
    return 0
  end
end

function s_CSM_G_GemUISystem:GetTeamCostAfterSlotGemChanged()
  if 0 == self.curSelectGemInfo.CharacterIndex or 0 == self.curSelectGemInfo.GemSlotIndex then
    return -1, false
  end
  local newCost = 0
  if self:IsTmpTeam() then
    newCost = self.GemDataSystem:GetTeamGemCostAfterChangeByTeamIndex_Tmp(self.TmpTeamType, self.PreviewTeamID, self.curSelectGemInfo.CharacterIndex, self.curSelectGemInfo.GemSlotIndex, self.curSelectGemInfo.previewGemID)
  else
    newCost = self.GemDataSystem:GetTeamGemCostAfterChangeByTeamIndex(self.PreviewTeamID, self.curSelectGemInfo.CharacterIndex, self.curSelectGemInfo.GemSlotIndex, self.curSelectGemInfo.previewGemID)
  end
  return newCost, newCost > self.GemDataSystem:GetGemCostMax()
end

function s_CSM_G_GemUISystem:GetPreviewTeamGemInfo()
  if not self.GemDataSystem then
    return nil
  end
  if self:IsTmpTeam() then
    return self.GemDataSystem:GetTeamGemDataConst_Tmp(self.PreviewTeamID, self.TmpTeamType)
  else
    return self.GemDataSystem:GetTeamGemDataConst(self.PreviewTeamID)
  end
end

function s_CSM_G_GemUISystem:GetPreviewTeamElementInfo()
  local PreviewTeamInfo = self:GetPreviewTeamInfo()
  local ElementTable = {}
  for _, v in ipairs(PreviewTeamInfo.Characters) do
    if 0 ~= v then
      local roleBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(v)
      if roleBaseInfo then
        if not ElementTable[roleBaseInfo.Element_Type] then
          ElementTable[roleBaseInfo.Element_Type] = {}
        end
        table.insert(ElementTable[roleBaseInfo.Element_Type], roleBaseInfo.character_id)
      end
    end
  end
  return ElementTable
end

function s_CSM_G_GemUISystem:ResortGemInfo()
  table.sort(self.AllGemInfo, function(a, b)
    if a.canUse ~= b.canUse or a.hasGem ~= b.hasGem then
      if a.hasGem ~= b.hasGem then
        return a.hasGem
      else
        return a.canUse
      end
    end
    local aRecommendValue, bRecommendValue = self:_checkGemForCurCharacterView(a.GemData.ID), self:_checkGemForCurCharacterView(b.GemData.ID)
    if aRecommendValue ~= bRecommendValue then
      return aRecommendValue > bRecommendValue
    end
    return a.GemData.ID < b.GemData.ID
  end)
  self:UpdateCurFilterGemIndexTab()
end

function s_CSM_G_GemUISystem:UpdateCurFilterGemIndexTab()
  self.CurFilterGemIndexTab = {}
  local AllGemInfoLen = #self.AllGemInfo
  local CurFilterGemIndexTabIndex = 0
  local iNeedResetCurSelectGemInfo = 0 ~= self.curSelectGemInfo.previewGemID
  local CurItemIndex = 0
  for i = 1, AllGemInfoLen do
    local GemEffectTagTab = self.AllGemInfo[i].GemData.GemEffectTag
    if GemEffectTagTab then
      for _, GemEffectTagId in pairs(GemEffectTagTab) do
        if 1 == self.GemEffectTagTab[GemEffectTagId] and (self.IsShowAllGem or self.AllGemInfo[i].hasGem and self.AllGemInfo[i].canUse) then
          CurFilterGemIndexTabIndex = CurFilterGemIndexTabIndex + 1
          self.CurFilterGemIndexTab[CurFilterGemIndexTabIndex] = i
          if iNeedResetCurSelectGemInfo and self.curSelectGemInfo.previewGemID == self.AllGemInfo[i].GemData.ID then
            iNeedResetCurSelectGemInfo = false
            self.curSelectGemInfo.previewGemListIndex = CurFilterGemIndexTabIndex
          end
          if 0 == CurItemIndex and self.curSelectGemInfo.curGemID == self.AllGemInfo[i].GemData.ID then
            CurItemIndex = CurFilterGemIndexTabIndex
          end
          break
        end
      end
    end
  end
  if 0 ~= CurItemIndex and not self.isHardRefresh then
    self.curSelectGemInfo.previewGemListIndex = CurItemIndex
  elseif iNeedResetCurSelectGemInfo then
    self.curSelectGemInfo.previewGemListIndex = 0
  end
  if CurFilterGemIndexTabIndex > 0 then
    self.OnEventSelectListGem:Broadcast()
  end
end

function s_CSM_G_GemUISystem:SetShowAllGemState(bState)
  if self.IsShowAllGem ~= bState then
    self.IsShowAllGem = bState
    self:UpdateCurFilterGemIndexTab()
  end
end

function s_CSM_G_GemUISystem:_checkGemInTeamCharacterID(GemID)
  local PreviewGemInfo = self:GetPreviewTeamGemInfo()
  if not PreviewGemInfo then
    return 0
  end
  for k, v in ipairs(PreviewGemInfo) do
    for _, v2 in ipairs(v) do
      if v2.GemID == GemID then
        local TeamInfo = self:GetPreviewTeamInfo()
        local CharacterID = TeamInfo.Characters[k]
        return CharacterID
      end
    end
  end
  return 0
end

function s_CSM_G_GemUISystem:_checkGemInBag(GemID)
  if 0 == GemID or self.BagDataSystem:GetItemNumByID(GemID) <= 0 then
    return false
  end
  return true
end

function s_CSM_G_GemUISystem:_checkGemCanUse(GemData)
  local TeamElementInfo = self:GetPreviewTeamElementInfo()
  local ElementLimitTypeList = GemData.ElementLimitType or {}
  local ElementLimitNumList = GemData.ElementLimitNum or {}
  for i = 1, #ElementLimitTypeList do
    local TeamElementInfoSingle = TeamElementInfo[ElementLimitTypeList[i]]
    if TeamElementInfoSingle then
      local Count = #TeamElementInfoSingle
      if Count < ElementLimitNumList[i] then
        return false
      end
    else
      return false
    end
  end
  return true
end

function s_CSM_G_GemUISystem:_checkGemForCurCharacterView(GemID)
  local curCharacterIndex = self.curSelectGemInfo.CharacterIndex
  local curCharacterID = self:GetPreviewTeamInfo().Characters[curCharacterIndex]
  local roleBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(curCharacterID)
  if not roleBaseInfo then
    return 0
  end
  _SP.Logger:Log(table.concat({
    "s_CSM_G_GemUISystem:_checkGemForCurCharacterView curCharacterID = ",
    roleBaseInfo.character_id,
    ", GemID = ",
    GemID,
    ", Value = ",
    self.GemDataSystem:GetGemTagValue(roleBaseInfo.character_id, GemID)
  }))
  return self.GemDataSystem:GetGemTagValue(roleBaseInfo.character_id, GemID)
end

function s_CSM_G_GemUISystem:GetGemLimitInfo(GemData)
  local TeamElementInfo = self:GetPreviewTeamElementInfo()
  local ElementLimitTypeList = GemData.ElementLimitType or {}
  local ElementLimitNumList = GemData.ElementLimitNum or {}
  local LimitInfo = {}
  for i = 1, #ElementLimitTypeList do
    local ElementLimitType = ElementLimitTypeList[i]
    if ElementLimitType then
      local LimitNum = ""
      local TeamElementInfoSingle = TeamElementInfo[ElementLimitType]
      local CharCount = 0
      if TeamElementInfoSingle then
        CharCount = #TeamElementInfoSingle
      end
      if CharCount < ElementLimitNumList[i] then
        LimitNum = table.concat({
          "<N_Warn24>",
          CharCount,
          "</>/",
          ElementLimitNumList[i]
        })
      else
        LimitNum = table.concat({
          CharCount,
          "/",
          ElementLimitNumList[i]
        })
      end
      LimitInfo[#LimitInfo + 1] = {
        ElementType = ElementLimitType,
        Count = LimitNum,
        CharIdTab = TeamElementInfoSingle
      }
    end
  end
  return LimitInfo
end

function s_CSM_G_GemUISystem:CheckGemOperateState()
  local previewGemInfo = self:GetGemInfoByPreviewGemListIndex()
  if not previewGemInfo.hasGem then
    return false, 2
  end
  local curCharacterID = self:GetPreviewTeamInfo().Characters[self.curSelectGemInfo.CharacterIndex]
  _SP.Logger.LogWarn("s_CSM_G_GemUISystem:CheckGemOperateState: curCharacterID =%q   self.curSelectGemInfo.curGemID =%q    previewGemInfo.canUse=%q    previewGemInfo.characterID=%q   self.curSelectGemInfo.previewGemID=%q", curCharacterID, self.curSelectGemInfo.curGemID, previewGemInfo.canUse, previewGemInfo.characterID, self.curSelectGemInfo.previewGemID)
  if 0 == curCharacterID then
    if 0 == self.curSelectGemInfo.curGemID then
      if 0 ~= previewGemInfo.characterID then
        return false, 0, 1700000020
      else
        return false, 0, 1700000018
      end
    elseif self.curSelectGemInfo.curGemID ~= self.curSelectGemInfo.previewGemID then
      return false, 0, 1700000020
    else
      return true, 1, 1700000019
    end
  elseif 0 == self.curSelectGemInfo.curGemID then
    if 0 ~= previewGemInfo.characterID then
      if previewGemInfo.canUse then
        return true, 0, 1700000020
      else
        return false, 0, 1700000020
      end
    elseif previewGemInfo.canUse then
      return true, 0, 1700000018
    else
      return false, 0, 1700000018
    end
  elseif self.curSelectGemInfo.curGemID ~= self.curSelectGemInfo.previewGemID then
    if 0 == self.curSelectGemInfo.previewGemID then
      return true, 1, 1700000019
    elseif previewGemInfo.canUse then
      return true, 0, 1700000020
    else
      return false, 0, 1700000020
    end
  else
    return true, 1, 1700000019
  end
  return false, 2
end

function s_CSM_G_GemUISystem:_checkAllCharacterMeet(Characters)
  local PreviewCharacters = self:GetPreviewTeamInfo().Characters
  local checkCount = 0
  for k1, CharacterID in ipairs(Characters) do
    for k2, curCharacterID in ipairs(PreviewCharacters) do
      if curCharacterID == CharacterID then
        checkCount = checkCount + 1
        break
      end
    end
  end
  if checkCount == #PreviewCharacters then
    return true
  else
    return false
  end
end

function s_CSM_G_GemUISystem:CheckRecommendGem()
  return true
end

function s_CSM_G_GemUISystem:ApplyRecommendGem()
  self:_StashCatalystAutoEquipBefore()
  if not self.GemDataSystem:ApplyRecommendGem(self.PreviewTeamID, self.TmpTeamType) then
    self.PendingCatalystReport = nil
    _SP.Logger.Log("s_CSM_G_GemUISystem:ApplyRecommendGem Fail  PreviewTeamID : ", self.PreviewTeamID)
    return
  end
end

function s_CSM_G_GemUISystem:CheckCharacterGemAllMatchByIndex(CharacterIndex)
  local curCharacterID = self:GetPreviewTeamInfo().Characters[CharacterIndex]
  if 0 == curCharacterID then
    return false
  end
  local curTeamGemInfo = self:GetPreviewTeamGemInfo()
  for k, v in ipairs(curTeamGemInfo[CharacterIndex]) do
    if 0 == v.GemID then
      return false
    end
    local LenAllGemInfoTab = #self.AllGemInfo
    for i = 1, LenAllGemInfoTab do
      local Info = self.AllGemInfo[i]
      if Info.GemData.ID == v.GemID then
        if not Info.canUse then
          return false
        else
          break
        end
      end
    end
  end
  return true
end

function s_CSM_G_GemUISystem:QuickSwitchTeam(Index)
  local beforeTeamID = self.PreviewTeamID
  local beforeTeamInfo = self:_BuildTeamInfoString(beforeTeamID)
  if self:IsTmpTeam() then
    if self:IsMultiTmpTeam() then
      for teamID, teamInfo in pairs(self.TmpTeamInfo) do
        if teamInfo.TeamID ~= self.PreviewTeamID then
          self.PreviewTeamID = teamInfo.TeamID
          break
        end
      end
    else
      return
    end
  else
    self.PreviewTeamID = self.PreviewTeamID + Index
    local MaxTeamNum = #self.AllTeamInfo
    if self.PreviewTeamID < 1 then
      self.PreviewTeamID = MaxTeamNum
    elseif MaxTeamNum < self.PreviewTeamID then
      self.PreviewTeamID = 1
    end
  end
  self:ResetCurSelectGemInfo()
  _SP.Logger.Log("s_CSM_G_GemUISystem:QuickSwitchTeam  PreviewTeamID : ", self.PreviewTeamID)
  self.isHardRefresh = true
  self:RefreshGemInfo()
  self.OnEventRefreshGemPanel:Broadcast(true)
  self:TrackDataReport_CatalystSystem_CatalystSwitch({
    TeamNum = self.PreviewTeamID,
    Orginal = "1",
    BeforeTeamInfo = beforeTeamInfo,
    TeamInfo = self:_BuildTeamInfoString(self.PreviewTeamID)
  })
end

function s_CSM_G_GemUISystem:ChangePreviewTeam(TeamID)
  if self:IsTmpTeam() then
    return
  end
  local beforeTeamID = self.PreviewTeamID
  local beforeTeamInfo = self:_BuildTeamInfoString(beforeTeamID)
  self.PreviewTeamID = TeamID
  self:ResetCurSelectGemInfo()
  self.isHardRefresh = true
  self:RefreshGemInfo()
  self.OnEventRefreshGemPanel:Broadcast(true)
  self:TrackDataReport_CatalystSystem_CatalystSwitch({
    TeamNum = self.PreviewTeamID,
    Orginal = "2",
    BeforeTeamInfo = beforeTeamInfo,
    TeamInfo = self:_BuildTeamInfoString(self.PreviewTeamID)
  })
end

function s_CSM_G_GemUISystem:ResetCurSelectGemInfo()
  self.curSelectGemInfo = {
    CharacterIndex = 0,
    GemSlotIndex = 0,
    curGemID = 0,
    previewGemID = 0,
    previewGemListIndex = 0
  }
end

function s_CSM_G_GemUISystem:SwitchCharacterGemSlot(CharacterIndex, SlotIndex, IsClickedByUser)
  local preCharacterIndex = self.curSelectGemInfo.CharacterIndex
  self.curSelectGemInfo.CharacterIndex = CharacterIndex
  self.curSelectGemInfo.GemSlotIndex = SlotIndex
  local curTeamGemInfo = self:GetPreviewTeamGemInfo()
  local curGemID = 0 ~= CharacterIndex and curTeamGemInfo[CharacterIndex][SlotIndex].GemID or 0
  self.curSelectGemInfo.curGemID = curGemID
  if IsClickedByUser and 0 ~= curGemID then
    self.curSelectGemInfo.previewGemID = curGemID
  end
  if CharacterIndex ~= preCharacterIndex then
    self:ResortGemInfo()
    self.isHardRefresh = false
    self.OnEventRefreshGemPanel:Broadcast()
  end
  self.OnEventSelectCharacterGemSlot:Broadcast(curGemID, IsClickedByUser)
end

function s_CSM_G_GemUISystem:FocusToGemList()
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    local GemIndex = self:FindSelectedGemItemInfo() - 1
    if not GemIndex or GemIndex < 0 then
      return
    end
    local SelecteGemLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Gem_Equip_SelecteGem")
    if SelecteGemLuaObject then
      SelecteGemLuaObject:FocusToGemByIndex(GemIndex)
    end
  end
end

function s_CSM_G_GemUISystem:SwitchListGem(Index)
  local CurAllGemInfoIndex = self.CurFilterGemIndexTab[Index] or 0
  local curGemInfo = self.AllGemInfo[CurAllGemInfoIndex]
  if curGemInfo then
    self.curSelectGemInfo.previewGemID = curGemInfo.GemData.ID
  else
    self.curSelectGemInfo.previewGemID = 0
  end
  self.curSelectGemInfo.previewGemListIndex = Index
  self.OnEventSelectListGem:Broadcast()
end

function s_CSM_G_GemUISystem:MarkListGemNewRead(Index)
  local GemNewRedDotId = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Gem_New
  local curGemInfo = self.AllGemInfo[self.CurFilterGemIndexTab[Index] or 0]
  if not GemNewRedDotId or not curGemInfo then
    return
  end
  local RedDotUIModule = self.ParentSubModule:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    RedDotUIModule:MarkDynamicRedDotRead(GemNewRedDotId, {
      curGemInfo.GemData.ID
    })
  end
end

function s_CSM_G_GemUISystem:ChangeGemInSlot()
  local curGemInfo = self:GetGemInfoByPreviewGemListIndex()
  local canApply, OperateState = self.GemDataSystem:CanApplyGemByTeamIndex(self.PreviewTeamID, self.curSelectGemInfo.CharacterIndex, self.curSelectGemInfo.GemSlotIndex, self.curSelectGemInfo.previewGemID, self.TmpTeamType)
  if canApply then
    self:_StashCatalystEquipBefore(self.curSelectGemInfo.CharacterIndex, self.curSelectGemInfo.GemSlotIndex)
    self.GemDataSystem:ApplyGem(self.PreviewTeamID, self.curSelectGemInfo.CharacterIndex, self.curSelectGemInfo.GemSlotIndex, self.curSelectGemInfo.previewGemID, self.TmpTeamType)
    self.curSelectGemInfo.curGemID = self.curSelectGemInfo.previewGemID
  end
  if OperateState == self.GemDataSystem:GetCheckStateDefine().Valid then
  elseif OperateState == self.GemDataSystem:GetCheckStateDefine().CostExceed then
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1700000023)
    _SP.Logger.Log("s_CSM_G_GemUISystem:ChangeGemInSlot  CostExceed")
  elseif OperateState == self.GemDataSystem:GetCheckStateDefine().ElementLimit then
    _SP.Logger.Log("s_CSM_G_GemUISystem:ChangeGemInSlot  ElementLimit")
  end
end

function s_CSM_G_GemUISystem:UnInstallGemInSlot()
  local curGemInfo = self:GetGemInfoByPreviewGemListIndex()
  local canApply, OperateState = self.GemDataSystem:CanApplyGemByTeamIndex(self.PreviewTeamID, self.curSelectGemInfo.CharacterIndex, self.curSelectGemInfo.GemSlotIndex, 0, self.TmpTeamType)
  if canApply then
    self:_StashCatalystEquipBefore(self.curSelectGemInfo.CharacterIndex, self.curSelectGemInfo.GemSlotIndex)
    self.GemDataSystem:ApplyGem(self.PreviewTeamID, self.curSelectGemInfo.CharacterIndex, self.curSelectGemInfo.GemSlotIndex, 0, self.TmpTeamType)
    self.curSelectGemInfo.curGemID = 0
  end
  if OperateState == self.GemDataSystem:GetCheckStateDefine().Valid then
  else
    _SP.Logger.Log("s_CSM_G_GemUISystem:UnInstallGemInSlot Fail!!! State = " .. OperateState)
  end
end

function s_CSM_G_GemUISystem:IsTmpTeam()
  return self.TmpTeamType > 0
end

function s_CSM_G_GemUISystem:IsMultiTmpTeam()
  return #self.TmpTeamID > 1
end

function s_CSM_G_GemUISystem:GetPreviewTeamID(previewTeamIndex)
  if self:IsTmpTeam() then
    return self.TmpTeamID[previewTeamIndex].TeamID
  else
    return self.AllTeamInfo[previewTeamIndex].TeamID
  end
end

function s_CSM_G_GemUISystem:OnGemDataChanged()
end

function s_CSM_G_GemUISystem:OnServerGemDataChanged(DataChangedTab)
  if self.isHardRefresh then
    return
  end
  local PreviewGemInfo = self:GetPreviewTeamGemInfo()
  if not PreviewGemInfo then
    return
  end
  self.RefreshAnimationTab = {}
  local Len_RefreshAnimationTab = 0
  for _, ChangeInfo in pairs(DataChangedTab) do
    if ChangeInfo.OldGemState ~= ChangeInfo.NewGemState then
      if ChangeInfo.NewGemState == _SP.MsgEnum.EnmGemState.VALID then
        Len_RefreshAnimationTab = Len_RefreshAnimationTab + 1
        self.RefreshAnimationTab[Len_RefreshAnimationTab] = {
          UMGName = "UMG_Gem_Equip_SlotListItem",
          AnimName = "Activate_In",
          TeamIndex = ChangeInfo.TeamIndex,
          CharacterIndex = ChangeInfo.CharacterIndex,
          GemSlotIndex = ChangeInfo.GemSlotIndex
        }
        local GemCount = 0
        for k, v in ipairs(PreviewGemInfo[ChangeInfo.CharacterIndex]) do
          if v.GemID > 0 then
            GemCount = GemCount + 1
          else
            break
          end
        end
        if 3 == GemCount then
          Len_RefreshAnimationTab = Len_RefreshAnimationTab + 1
          self.RefreshAnimationTab[Len_RefreshAnimationTab] = {
            UMGName = "UMG_Germ_Equip_CharacterListItem",
            AnimName = "Activation_In",
            TeamIndex = ChangeInfo.TeamIndex,
            CharacterIndex = ChangeInfo.CharacterIndex,
            GemSlotIndex = ChangeInfo.GemSlotIndex
          }
        end
      end
    elseif ChangeInfo.NewGemState == _SP.MsgEnum.EnmGemState.INVALID then
      Len_RefreshAnimationTab = Len_RefreshAnimationTab + 1
      self.RefreshAnimationTab[Len_RefreshAnimationTab] = {
        UMGName = "UMG_Gem_Equip_SlotListItem",
        AnimName = "Unactivated_In",
        TeamIndex = ChangeInfo.TeamIndex,
        CharacterIndex = ChangeInfo.CharacterIndex,
        GemSlotIndex = ChangeInfo.GemSlotIndex
      }
    elseif ChangeInfo.NewGemState == _SP.MsgEnum.EnmGemState.EMPTY then
      Len_RefreshAnimationTab = Len_RefreshAnimationTab + 1
      self.RefreshAnimationTab[Len_RefreshAnimationTab] = {
        UMGName = "UMG_Gem_Equip_SlotListItem",
        AnimName = "Remove_In",
        TeamIndex = ChangeInfo.TeamIndex,
        CharacterIndex = ChangeInfo.CharacterIndex,
        GemSlotIndex = ChangeInfo.GemSlotIndex
      }
      local GemCount = 0
      for k, v in ipairs(PreviewGemInfo[ChangeInfo.CharacterIndex]) do
        if v.GemID > 0 then
          GemCount = GemCount + 1
        end
      end
      if 2 == GemCount then
        Len_RefreshAnimationTab = Len_RefreshAnimationTab + 1
        self.RefreshAnimationTab[Len_RefreshAnimationTab] = {
          UMGName = "UMG_Germ_Equip_CharacterListItem",
          AnimName = "Activation_Out",
          CharacterIndex = ChangeInfo.CharacterIndex,
          GemSlotIndex = ChangeInfo.GemSlotIndex
        }
      end
    end
  end
  self.isHardRefresh = false
  self:RefreshGemInfo()
  local EquipLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Gem_Equip")
  if EquipLuaObject and EquipLuaObject:IsGemUIActive() then
    self.OnEventRefreshGemPanel:Broadcast()
  end
  self:_FlushCatalystReport()
end

function s_CSM_G_GemUISystem:GetRefreshAnimationName()
  return self.RefreshAnimationTab
end

function s_CSM_G_GemUISystem:ClearRefreshAnimationNam()
  self.RefreshAnimationTab = {}
end

function s_CSM_G_GemUISystem:SetTeamName(TeamName, TeamID)
  if self:IsTmpTeam() then
    return
  end
  _SP.Logger.Log("s_CSM_G_GemUISystem:SetTeamName  TeamName : ", TeamName)
  self.TeamDataSystem:ChangeTeamName(TeamID and TeamID or self.PreviewTeamID, TeamName)
  if TeamID == self.PreviewTeamID then
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("TeamName", TeamName)
  end
end

function s_CSM_G_GemUISystem:GetCharacterRareBg(rareType)
  return _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Mid_2K, tonumber(rareType))
end

function s_CSM_G_GemUISystem:OnTeamDataChange()
  _SP.Logger.Log("s_CSM_G_GemUISystem:OnTeamDataChange")
  self:RefreshTeamInfo()
  self.OnEventRefreshTeamListPanel:Broadcast()
end

function s_CSM_G_GemUISystem:RefreshBindKeyState(Device)
  local DeviceType = Device
  if 2 == DeviceType then
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("KeyTipsVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("KeyTipsVisi", UE.ESlateVisibility.Collapsed)
  end
end

function s_CSM_G_GemUISystem:SetGemNavigation(bToCharacterList)
  self.OnEventGemNavigationNotify:Broadcast(bToCharacterList, self.curSelectGemInfo)
end

function s_CSM_G_GemUISystem:SetInDragMode(bInDragMode)
  self.bInDragMode = bInDragMode
end

function s_CSM_G_GemUISystem:IsInDragMode()
  return self.bInDragMode or false
end

function s_CSM_G_GemUISystem:DragFromGemList(GemID)
  self.DragGemID = GemID
  self.DragFrom = nil
end

function s_CSM_G_GemUISystem:DragFromCharacterList(GemID, CharacterIndex, GemSlot)
  self.DragGemID = GemID
  self.DragFrom = {CharacterIndex = CharacterIndex, GemSlot = GemSlot}
end

function s_CSM_G_GemUISystem:DragToGemList()
  self.DragTo = {CharacterIndex = 0, GemSlot = 0}
end

function s_CSM_G_GemUISystem:DragToCharacterList(CharacterIndex, GemSlot)
  self.DragTo = {CharacterIndex = CharacterIndex, GemSlot = GemSlot}
end

function s_CSM_G_GemUISystem:ClearDragTo()
  self.DragTo = nil
end

function s_CSM_G_GemUISystem:DragInGem()
  if self.DragTo then
    if 0 ~= self.DragTo.CharacterIndex and 0 ~= self.DragTo.GemSlot then
      _SP.Logger.Log("s_CSM_G_GemUISystem:DragInGem  DragToCharacterList")
      local canApply, OperateState = self.GemDataSystem:CanApplyGemByTeamIndex(self.PreviewTeamID, self.DragTo.CharacterIndex, self.DragTo.GemSlot, self.DragGemID, self.TmpTeamType)
      if canApply then
        self:_StashCatalystEquipBefore(self.DragTo.CharacterIndex, self.DragTo.GemSlot)
        self.GemDataSystem:ApplyGem(self.PreviewTeamID, self.DragTo.CharacterIndex, self.DragTo.GemSlot, self.DragGemID, self.TmpTeamType)
      else
        self:SetDragIcon(true)
      end
      if OperateState == self.GemDataSystem:GetCheckStateDefine().Valid then
      elseif OperateState == self.GemDataSystem:GetCheckStateDefine().CostExceed then
        self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1700000023)
        _SP.Logger.Log("s_CSM_G_GemUISystem:DragInGem  CostExceed")
      elseif OperateState == self.GemDataSystem:GetCheckStateDefine().ElementLimit then
        _SP.Logger.Log("s_CSM_G_GemUISystem:DragInGem  ElementLimit")
      end
    elseif self.DragFrom then
      _SP.Logger.Log("s_CSM_G_GemUISystem:DragInGem  DragToGemContent")
      local canApply, OperateState = self.GemDataSystem:CanApplyGemByTeamIndex(self.PreviewTeamID, self.DragFrom.CharacterIndex, self.DragFrom.GemSlot, 0, self.TmpTeamType)
      if canApply then
        self:_StashCatalystEquipBefore(self.DragFrom.CharacterIndex, self.DragFrom.GemSlot)
        self.GemDataSystem:ApplyGem(self.PreviewTeamID, self.DragFrom.CharacterIndex, self.DragFrom.GemSlot, 0, self.TmpTeamType)
      else
        self:SetDragIcon(true)
      end
      if OperateState == self.GemDataSystem:GetCheckStateDefine().Valid then
      elseif OperateState == self.GemDataSystem:GetCheckStateDefine().CostExceed then
        self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1700000023)
        _SP.Logger.Log("s_CSM_G_GemUISystem:DragInGem  CostExceed")
      elseif OperateState == self.GemDataSystem:GetCheckStateDefine().ElementLimit then
        _SP.Logger.Log("s_CSM_G_GemUISystem:DragInGem  ElementLimit")
      end
    else
      _SP.Logger.Log("s_CSM_G_GemUISystem:DragInGem  self.DragFrom is nil")
      self:SetDragIcon(true)
    end
  else
    _SP.Logger.Log("s_CSM_G_GemUISystem:DragInGem  self.DragTo is nil")
    self:SetDragIcon(true)
  end
  self.DragGemID = nil
  self.DragFrom = nil
  self.DragTo = nil
  if nil ~= self.LastHoverBtn and self.LastHoverBtn:IsValid() then
    UE.USPUIFunctionLibrary.ClearButtonHover(self.LastHoverBtn)
  end
  self.LastHoverBtn = nil
end

function s_CSM_G_GemUISystem:CheckCanDragInSlot()
  self.CanDragInSlotTable = {}
  for i = 1, 4 do
    self.CanDragInSlotTable[i] = {}
    local curCharacterID = self:GetPreviewTeamInfo().Characters[i]
    for j = 1, 3 do
      local canApply, OperateState = self.GemDataSystem:CanApplyGemByTeamIndex(self.PreviewTeamID, i, j, self.DragGemID, self.TmpTeamType)
      self.CanDragInSlotTable[i][j] = canApply and 0 ~= curCharacterID
    end
  end
  local CharacterListLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Gem_Equip_CharacterList_List")
  if CharacterListLuaObject then
    CharacterListLuaObject:RefreshCanDragInSlot()
  end
end

function s_CSM_G_GemUISystem:ClearCanDragInSlot()
  self.CanDragInSlotTable = {}
  local CharacterListLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Gem_Equip_CharacterList_List")
  if CharacterListLuaObject then
    CharacterListLuaObject:RefreshCanDragInSlot()
  end
end

function s_CSM_G_GemUISystem:GetCanDragInSlotTable()
  return self.CanDragInSlotTable or {}
end

function s_CSM_G_GemUISystem:CheckGemCanDragByGemID(GemID)
  local GemInfo = self:GetGemInfoByGemID(GemID)
  if GemInfo.hasGem and GemInfo.canUse then
    return true
  end
  return false
end

function s_CSM_G_GemUISystem:CheckCharacterGemCanDragByGemID(GemID)
  local GemInfo = self:GetGemInfoByGemID(GemID)
  if GemInfo.hasGem then
    return true
  end
  return false
end

function s_CSM_G_GemUISystem:SetDragIcon(bShow)
  if not bShow then
    if self.DragFrom then
      local CharacterListLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Gem_Equip_CharacterList_List")
      if CharacterListLuaObject then
        CharacterListLuaObject:SetDragFromIcon(bShow, self.DragFrom.CharacterIndex, self.DragFrom.GemSlot)
        self.UnShowIconInfo = {
          CharacterIndex = self.DragFrom.CharacterIndex,
          GemSlot = self.DragFrom.GemSlot
        }
      end
    else
      local SelecteGemLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Gem_Equip_SelecteGem")
      if SelecteGemLuaObject then
        SelecteGemLuaObject:SetDragFromIcon(bShow, self.DragGemID)
        self.UnShowIconInfo = {
          DragGemID = self.DragGemID
        }
      end
    end
  elseif self.UnShowIconInfo then
    if self.UnShowIconInfo.CharacterIndex and self.UnShowIconInfo.GemSlot then
      local CharacterListLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Gem_Equip_CharacterList_List")
      if CharacterListLuaObject then
        CharacterListLuaObject:SetDragFromIcon(bShow, self.UnShowIconInfo.CharacterIndex, self.UnShowIconInfo.GemSlot)
        self.UnShowIconInfo = nil
      end
    elseif self.UnShowIconInfo.DragGemID then
      local SelecteGemLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Gem_Equip_SelecteGem")
      if SelecteGemLuaObject then
        SelecteGemLuaObject:SetDragFromIcon(bShow, self.UnShowIconInfo.DragGemID)
        self.UnShowIconInfo = nil
      end
    end
  end
end

function s_CSM_G_GemUISystem:_BuildTeamInfoString(TeamID)
  local teamInfo = self:IsTmpTeam() and self.TmpTeamInfo[TeamID] or self.AllTeamInfo[TeamID]
  if not teamInfo or not teamInfo.CharacterIDs then
    return "[]"
  end
  local parts = {}
  for _, characterID in ipairs(teamInfo.CharacterIDs) do
    parts[#parts + 1] = tostring(characterID or "")
  end
  return "[" .. table.concat(parts, ",") .. "]"
end

function s_CSM_G_GemUISystem:_BuildCatalystIDsString(GemSlots)
  local parts = {}
  for i = 1, 3 do
    local slot = GemSlots and GemSlots[i]
    local gemID = slot and slot.GemID or 0
    parts[i] = 0 ~= gemID and tostring(gemID) or ""
  end
  return "[" .. table.concat(parts, ",") .. "]"
end

function s_CSM_G_GemUISystem:_SnapshotCharacterGemSlots(CharacterIndex)
  local gemInfo = self:GetPreviewTeamGemInfo()
  if not gemInfo or not gemInfo[CharacterIndex] then
    return nil
  end
  local snapshot = {}
  for i = 1, 3 do
    local slot = gemInfo[CharacterIndex][i]
    snapshot[i] = {
      GemID = slot and slot.GemID or 0
    }
  end
  return snapshot
end

function s_CSM_G_GemUISystem:_SnapshotTeamGemSlots()
  local gemInfo = self:GetPreviewTeamGemInfo()
  if not gemInfo then
    return nil
  end
  local snapshot = {}
  for charIdx = 1, 4 do
    if gemInfo[charIdx] then
      snapshot[charIdx] = {}
      for i = 1, 3 do
        local slot = gemInfo[charIdx][i]
        snapshot[charIdx][i] = {
          GemID = slot and slot.GemID or 0
        }
      end
    end
  end
  return snapshot
end

local function _IsSameGemSnapshot(a, b)
  if not a or not b then
    return false
  end
  for i = 1, 3 do
    local av = a[i] and a[i].GemID or 0
    local bv = b[i] and b[i].GemID or 0
    if av ~= bv then
      return false
    end
  end
  return true
end

function s_CSM_G_GemUISystem:_StashCatalystEquipBefore(CharacterIndex, SiteID)
  local beforeSnapshot = self:_SnapshotCharacterGemSlots(CharacterIndex)
  if not beforeSnapshot then
    return
  end
  self.PendingCatalystReport = {
    Kind = "single",
    CharacterIndex = CharacterIndex,
    SiteID = SiteID,
    BeforeSnapshot = beforeSnapshot
  }
end

function s_CSM_G_GemUISystem:_StashCatalystAutoEquipBefore()
  local beforeTeamSnapshot = self:_SnapshotTeamGemSlots()
  if not beforeTeamSnapshot then
    return
  end
  self.PendingCatalystReport = {Kind = "auto", BeforeTeamSnapshot = beforeTeamSnapshot}
end

function s_CSM_G_GemUISystem:_FlushCatalystReport()
  local pending = self.PendingCatalystReport
  if not pending then
    return
  end
  self.PendingCatalystReport = nil
  if pending.Kind == "single" then
    local AfterSnapshot = self:_SnapshotCharacterGemSlots(pending.CharacterIndex)
    if _IsSameGemSnapshot(pending.BeforeSnapshot, AfterSnapshot) then
      return
    end
    local teamInfo = self:GetPreviewTeamInfo()
    local characterID = teamInfo and teamInfo.CharacterIDs and teamInfo.CharacterIDs[pending.CharacterIndex] or 0
    self:TrackDataReport_CatalystSystem_CatalystEquip({
      TeamNum = self.PreviewTeamID,
      TeamInfo = self:_BuildTeamInfoString(self.PreviewTeamID),
      CharacterID = characterID,
      SiteID = pending.SiteID,
      BeforeCatalystIDs = self:_BuildCatalystIDsString(pending.BeforeSnapshot),
      CatalystIDs = self:_BuildCatalystIDsString(AfterSnapshot)
    })
  elseif pending.Kind == "auto" then
    local AfterTeamSnapshot = self:_SnapshotTeamGemSlots()
    if not AfterTeamSnapshot then
      return
    end
    local lastChangedIndex
    for charIdx = 1, 4 do
      if not _IsSameGemSnapshot(pending.BeforeTeamSnapshot[charIdx], AfterTeamSnapshot[charIdx]) then
        lastChangedIndex = charIdx
      end
    end
    if not lastChangedIndex then
      return
    end
    local teamInfo = self:GetPreviewTeamInfo()
    local characterID = teamInfo and teamInfo.CharacterIDs and teamInfo.CharacterIDs[lastChangedIndex] or 0
    self:TrackDataReport_CatalystSystem_CatalystAutoEquip({
      TeamNum = self.PreviewTeamID,
      TeamInfo = self:_BuildTeamInfoString(self.PreviewTeamID),
      CharacterID = characterID,
      BeforeCatalystIDs = self:_BuildCatalystIDsString(pending.BeforeTeamSnapshot[lastChangedIndex]),
      CatalystIDs = self:_BuildCatalystIDsString(AfterTeamSnapshot[lastChangedIndex])
    })
  end
end

function s_CSM_G_GemUISystem:SetEnterOrginal(Orginal)
  if self.bCatalystEnterReported then
    return
  end
  self.bCatalystEnterReported = true
  self:TrackDataReport_CatalystSystem_CatalystEnter({Orginal = Orginal})
end

function s_CSM_G_GemUISystem:TrackDataReport_CatalystSystem_CatalystEnter(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("CatalystSystem")
  event_data.orginal = tostring(Params.Orginal or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Catalyst_System, config.SubCategoryType.Catalyst_Enter, event_data)
end

function s_CSM_G_GemUISystem:TrackDataReport_CatalystSystem_CatalystFilter(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("CatalystSystem")
  event_data.team_num = tonumber(Params.TeamNum) or 0
  event_data.button_name = tostring(Params.ButtonName or "")
  event_data.filter_content = tostring(Params.FilterContent or "")
  event_data.filter_count = tonumber(Params.FilterCount) or 0
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Catalyst_System, config.SubCategoryType.Catalyst_Filter, event_data)
end

function s_CSM_G_GemUISystem:TrackDataReport_CatalystSystem_CatalystSwitch(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("CatalystSystem")
  event_data.team_num = tonumber(Params.TeamNum) or 0
  event_data.orginal = tostring(Params.Orginal or "")
  event_data.before_team_info = tostring(Params.BeforeTeamInfo or "")
  event_data.team_info = tostring(Params.TeamInfo or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Catalyst_System, config.SubCategoryType.Catalyst_Switch, event_data)
end

function s_CSM_G_GemUISystem:TrackDataReport_CatalystSystem_CatalystLeave(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("CatalystSystem")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Catalyst_System, config.SubCategoryType.Catalyst_Leave, event_data)
end

function s_CSM_G_GemUISystem:TrackDataReport_CatalystSystem_CatalystAutoEquip(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("CatalystSystem")
  event_data.team_num = tonumber(Params.TeamNum) or 0
  event_data.team_info = tostring(Params.TeamInfo or "")
  event_data.character_id = tonumber(Params.CharacterID) or 0
  event_data.before_catalyst_ids = tostring(Params.BeforeCatalystIDs or "")
  event_data.catalyst_ids = tostring(Params.CatalystIDs or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Catalyst_System, config.SubCategoryType.Catalyst_Auto_Equip, event_data)
end

function s_CSM_G_GemUISystem:TrackDataReport_CatalystSystem_CatalystEquip(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("CatalystSystem")
  event_data.team_num = tonumber(Params.TeamNum) or 0
  event_data.team_info = tostring(Params.TeamInfo or "")
  event_data.character_id = tonumber(Params.CharacterID) or 0
  event_data.site_id = tonumber(Params.SiteID) or 0
  event_data.before_catalyst_ids = tostring(Params.BeforeCatalystIDs or "")
  event_data.catalyst_ids = tostring(Params.CatalystIDs or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Catalyst_System, config.SubCategoryType.Catalyst_Equip, event_data)
end

return s_CSM_G_GemUISystem
