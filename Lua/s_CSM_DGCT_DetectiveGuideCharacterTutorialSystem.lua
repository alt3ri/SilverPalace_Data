local s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:OnConstruct(waitingList)
  self._CharacterTutorialDungeonTypeInst = 16
  self._BattleTutorialDungeonTypeInst = 18
  self._CurSelectedDungeonID = nil
  self._CurSelectedDungeonTabID = nil
  self._UnlockedTutorialDungeonList = {}
  self._AllDungeonIDList = {}
  self._UnlockedTutorialDungeonListByDungeonTabsID = {}
  self._TutorialDungeonGroupIDToDungeonTabsID = {}
  self._TutorialDungeonIDToDungeonGroupID = {}
  self.SortedDungeonTabIDList = {}
  self.Delegate_InitDataFinish = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_SelectDungeonChanged = _SP.DeclarationUtil.LuaDelegate()
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:OnInitialize(waitingList)
  self._RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  self._GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  self._PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:OnUnInitialize()
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:OnTabInitialize()
  self._CurSelectedDungeonID = nil
  self._CurSelectedDungeonTabID = nil
  self._UnlockedTutorialDungeonList = {}
  self._AllDungeonIDList = {}
  self:_LoadDungeonList()
  self:_FilterAndSortUnlockedList()
  self.Delegate_InitDataFinish:ExecuteIfBind()
  local DetectiveGuideModule = self:GetOtherSubModule("DetectiveGuide")
  if DetectiveGuideModule then
    local SwitcherParams = DetectiveGuideModule:GetCurActiveParams()
    if SwitcherParams then
      if SwitcherParams.SystemJump and _SP.SPUtil.CountTableNum(SwitcherParams.SystemJump) > 0 then
        local DungeonID = SwitcherParams.SystemJump.IntArgs[1]
        if DungeonID then
          self._CurSelectedDungeonID = DungeonID
        end
      elseif SwitcherParams.CurSelectedDungeonID then
        self._CurSelectedDungeonID = SwitcherParams.CurSelectedDungeonID
      end
    end
  end
  self:_CheckSelectedDungeonIDUnlockedOrReset()
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:OnTabUnInitialize()
  self._CurSelectedDungeonID = nil
  self._CurSelectedDungeonTabID = nil
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:GetDeActiveParams()
  local Params = {}
  Params.CurSelectedDungeonID = self._CurSelectedDungeonID
  return Params
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:_LoadDungeonList()
  local TabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsTabTable)
  local DungeonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
  local ClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  if not (TabTable and DungeonTable) or not ClientTable then
    _SP.Logger.LogCfgError("P_RepeatableDungeonsTable", nil, nil, "s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:_LoadDungeonList - TabTable or DungeonTable or ClientTable not found")
    return
  end
  self._TutorialDungeonGroupIDToDungeonTabsID = {}
  self._TutorialDungeonIDToDungeonGroupID = {}
  self.SortedDungeonTabIDList = {}
  local TabOrder = {}
  for _, Config in pairs(TabTable) do
    if Config.DungeonTypeInst == self._CharacterTutorialDungeonTypeInst or Config.DungeonTypeInst == self._BattleTutorialDungeonTypeInst then
      self.SortedDungeonTabIDList[#self.SortedDungeonTabIDList + 1] = Config.ID
      TabOrder[Config.ID] = Config.Priority or 1
      for _, GroupID in ipairs(Config.ListID) do
        self._TutorialDungeonGroupIDToDungeonTabsID[GroupID] = Config.ID
      end
    end
  end
  table.sort(self.SortedDungeonTabIDList, function(a, b)
    return TabOrder[a] < TabOrder[b]
  end)
  if not next(self._TutorialDungeonGroupIDToDungeonTabsID) then
    _SP.Logger.LogWarn("s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:_LoadDungeonList - Character tutorial tab config not found")
    return
  end
  for DungeonID, DungeonData in pairs(DungeonTable) do
    if self._TutorialDungeonGroupIDToDungeonTabsID[DungeonData.DungeonGroupID] then
      if ClientTable[DungeonID] then
        self._TutorialDungeonIDToDungeonGroupID[DungeonID] = DungeonData.DungeonGroupID
        self._AllDungeonIDList[#self._AllDungeonIDList + 1] = DungeonID
      else
        _SP.Logger.LogFormat("s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:_LoadDungeonList - skip hidden DungeonID=%s because C_RepeatableDungeonsClientTable row is missing", tostring(DungeonID))
      end
    end
  end
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:_FilterAndSortUnlockedList()
  self._UnlockedTutorialDungeonList = {}
  self._UnlockedTutorialDungeonListByDungeonTabsID = {}
  local DungeonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
  if not DungeonTable then
    return
  end
  for _, DungeonID in ipairs(self._AllDungeonIDList) do
    local DungeonData = DungeonTable[DungeonID]
    if DungeonData and self:_IsDungeonUnlocked(DungeonData, DungeonID) then
      self._UnlockedTutorialDungeonList[#self._UnlockedTutorialDungeonList + 1] = DungeonID
    end
  end
  local RepeatableDungeonModule = self._RepeatableDungeonSystemModule
  table.sort(self._UnlockedTutorialDungeonList, function(a, b)
    local aFirstPass = RepeatableDungeonModule and RepeatableDungeonModule:IsDungeonFirstPass(a) or false
    local bFirstPass = RepeatableDungeonModule and RepeatableDungeonModule:IsDungeonFirstPass(b) or false
    if aFirstPass ~= bFirstPass then
      return aFirstPass
    end
    local aData = DungeonTable[a]
    local bData = DungeonTable[b]
    local aPriority = aData and aData.ID or 0
    local bPriority = bData and bData.ID or 0
    return aPriority < bPriority
  end)
  for _, DungeonID in ipairs(self._UnlockedTutorialDungeonList) do
    local DungeonData = DungeonTable[DungeonID]
    local DungeonTabsID = self._TutorialDungeonGroupIDToDungeonTabsID[DungeonData.DungeonGroupID]
    if DungeonTabsID then
      self._UnlockedTutorialDungeonListByDungeonTabsID[DungeonTabsID] = self._UnlockedTutorialDungeonListByDungeonTabsID[DungeonTabsID] or {}
      self._UnlockedTutorialDungeonListByDungeonTabsID[DungeonTabsID][#self._UnlockedTutorialDungeonListByDungeonTabsID[DungeonTabsID] + 1] = DungeonID
    end
  end
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:_IsDungeonUnlocked(DungeonData, DungeonID, bShowLog)
  if DungeonData.UnlockCondition ~= nil then
    if not self._GlobalEventModule then
      _SP.Logger.LogWarn("s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:_IsDungeonUnlocked - GlobalEventModule not found")
      return false
    end
    if not self._GlobalEventModule:IsUnlockConditionReached(DungeonData.UnlockCondition) then
      if bShowLog then
        _SP.Logger.LogWarn("s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:_IsDungeonUnlocked - UnlockCondition not reached, DungeonID=" .. tostring(DungeonID) .. ", UnlockCondition=" .. tostring(DungeonData.UnlockCondition))
      end
      return false
    end
  end
  local ClientRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable, DungeonID)
  if not ClientRow then
    if bShowLog then
      _SP.Logger.LogFormat("s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:_IsDungeonUnlocked - skip hidden DungeonID=%s because C_RepeatableDungeonsClientTable row is missing", tostring(DungeonID))
    end
    return false
  end
  local CharacterID = ClientRow.CharacterID or 0
  if 0 ~= CharacterID then
    if not self._PlayerDetailDataModule then
      _SP.Logger.LogWarn("s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:_IsDungeonUnlocked - PlayerDetailDataModule not found")
      return false
    end
    if 0 == self._PlayerDetailDataModule.CharacterDataSystem:GetInstIDByCharacterID(CharacterID, true) then
      if bShowLog then
        _SP.Logger.LogWarn("s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:_IsDungeonUnlocked - Character not owned, DungeonID=" .. tostring(DungeonID) .. ", CharacterID=" .. tostring(CharacterID))
      end
      return false
    end
  end
  return true
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:GetUnlockedTutorialDungeonList()
  return self._UnlockedTutorialDungeonList
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:GetRepeatableDungeonsTutorialSortedTabIdList()
  return self.SortedDungeonTabIDList
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:GetUnlockedTutorialDungeonListInDungeonTabID()
  return self._UnlockedTutorialDungeonListByDungeonTabsID
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:GetCurSelectedDungeonID()
  return self._CurSelectedDungeonID
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:GetCurSelectedDungeonTabID()
  return self._CurSelectedDungeonTabID
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:SelectDungeon(DungeonID)
  if self._CurSelectedDungeonID == DungeonID then
    return
  end
  self._CurSelectedDungeonID = DungeonID
  self.Delegate_SelectDungeonChanged:ExecuteIfBind(DungeonID)
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:SelectDungeonTypeInstBySystemFunctionID(SystemFunctionID)
  local SelectedDungeonTypeInstID
  if SystemFunctionID == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DetectiveGuide_CharacterTutorial then
    SelectedDungeonTypeInstID = self._CharacterTutorialDungeonTypeInst
  elseif SystemFunctionID == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BattleTutorialDungeonEntry then
    SelectedDungeonTypeInstID = self._BattleTutorialDungeonTypeInst
  end
  local TabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsTabTable)
  if TabTable then
    for _, Config in pairs(TabTable) do
      if SelectedDungeonTypeInstID == Config.DungeonTypeInst then
        self._CurSelectedDungeonTabID = Config.ID
      end
    end
  end
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:IsDungeonFirstPass(DungeonID)
  if self._RepeatableDungeonSystemModule then
    return self._RepeatableDungeonSystemModule:IsDungeonFirstPass(DungeonID)
  end
  return false
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:_CheckSelectedDungeonIDUnlockedOrReset()
  local bFind = false
  if self._CurSelectedDungeonID then
    for DungeonTabID, DungeonIDList in pairs(self._UnlockedTutorialDungeonListByDungeonTabsID) do
      for _, DungeonID in ipairs(DungeonIDList) do
        if DungeonID == self._CurSelectedDungeonID then
          self._CurSelectedDungeonTabID = DungeonTabID
          bFind = true
          break
        end
      end
    end
  end
  if not bFind then
    self._CurSelectedDungeonTabID = self.SortedDungeonTabIDList[1]
    if self._CurSelectedDungeonTabID and self._UnlockedTutorialDungeonListByDungeonTabsID[self._CurSelectedDungeonTabID] then
      self._CurSelectedDungeonID = self._UnlockedTutorialDungeonListByDungeonTabsID[self._CurSelectedDungeonTabID][1]
    end
  elseif self._TutorialDungeonIDToDungeonGroupID[self._CurSelectedDungeonID] then
    self._CurSelectedDungeonTabID = self._TutorialDungeonIDToDungeonGroupID[self._CurSelectedDungeonID]
  end
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:RefreshDungeonList()
  self:_FilterAndSortUnlockedList()
  self:_CheckSelectedDungeonIDUnlockedOrReset()
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:ShouldJumpAtStart()
  return false
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:ReqEnterDungeon(DungeonID)
  if not DungeonID or DungeonID <= 0 then
    _SP.Logger.LogWarn("s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:ReqEnterDungeon DungeonID is invalid: " .. tostring(DungeonID))
    return false
  end
  local DungeonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
  local DungeonData = DungeonTable and DungeonTable[DungeonID]
  if not DungeonData then
    _SP.Logger.LogCfgError("P_RepeatableDungeonsTable", DungeonID, nil, "s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:ReqEnterDungeon DungeonID not found in P_RepeatableDungeonsTable, DungeonID=%s", tostring(DungeonID))
    return false
  end
  if not self:_IsDungeonUnlocked(DungeonData, DungeonID, true) then
    _SP.Logger.LogWarn("s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:ReqEnterDungeon dungeon not unlocked, DungeonID=" .. tostring(DungeonID))
    return false
  end
  if not self._RepeatableDungeonSystemModule then
    _SP.Logger.LogWarn("s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:ReqEnterDungeon RepeatableDungeonSystemModule not found")
    return false
  end
  _SP.Logger.Log("s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:ReqEnterDungeon entering dungeon, DungeonID=" .. tostring(DungeonID))
  self._RepeatableDungeonSystemModule:ReqEnterDungeon(DungeonID)
  self:TrackOnClickEnter(DungeonID)
  return true
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:Bind_Delegate_InitDataFinish(LuaObject, Callback, ...)
  return self.Delegate_InitDataFinish:Bind(LuaObject, Callback, ...)
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:UnBind_Delegate_InitDataFinish()
  self.Delegate_InitDataFinish:UnBind()
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:Bind_Delegate_SelectDungeonChanged(LuaObject, Callback, ...)
  return self.Delegate_SelectDungeonChanged:Bind(LuaObject, Callback, ...)
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:UnBind_Delegate_SelectDungeonChanged()
  self.Delegate_SelectDungeonChanged:UnBind()
end

function s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:TrackOnClickEnter(DungeonID)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("DetectiveGuideDungeon")
  event_data.stage_id = DungeonID
  event_data.result = "1"
  local DungeonData = self._RepeatableDungeonSystemModule:GetDungeonData(DungeonID)
  if DungeonData then
    event_data.primary_category = tostring(DungeonData.DungeonTypeInstID)
    event_data.secondary_category = tostring(DungeonData.DungeonType)
  else
    _SP.Logger.LogWarn("s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:TrackOnClickEnter GetDungeonData is nil DungeonID:%q", DungeonID)
  end
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Dungeons, _SP.TrackSystem.Config.SubCategoryType.Enter_Trial_Click, event_data)
end

return s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem
