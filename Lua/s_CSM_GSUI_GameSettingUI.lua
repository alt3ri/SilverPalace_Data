local s_CSM_GSUI_GameSettingUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local GraphicOptSetID = 100001
local UserCenterOptSetID = 20005
local DevicePermissionOptSetID = 20009
local RedeemCodeOptSetID = 20010
local BattleOptSetID = 170001
local BattleOptSetIDs = {
  170005,
  170006,
  170007,
  170008,
  170009
}

function s_CSM_GSUI_GameSettingUI:OnConstruct(waitingList)
end

function s_CSM_GSUI_GameSettingUI:OnInitialize(waitingList)
  self.SettingOptionMap = {}
  self.ChangeSettingList = {}
  self.bRefreshList = false
  self.OptionChangeDelegateHandle = _SP.GameSettingSystem:RegisterOptionChangedDelegate(self, self.OnSettingOptionChange)
  self.SettingConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingConfig)
  self.SettingShowTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingShow)
  self.SettingExtraInfoTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingExtraInfo)
  self:RefreshSettingTab()
  self.SettingGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingGroup)
  self.SettingOptionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingTypeDiscreteDisplay)
  self.GamepadKeyTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GamePadSchemeKey)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.CurrentTabId = self.BelongID and tostring(self.BelongID) or "1"
  self.IsFirstLoginSet = self:GetIsFirstLoginSet()
  self.EFirstLoginSetStep = self.ParentSubModule.SubModuleConfig.EFirstLoginSetStep
  self.FirstLoginSetStep = self.EFirstLoginSetStep.Step1
  self.OnFirstLoginSetDone = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:_InitBattleSetting()
end

function s_CSM_GSUI_GameSettingUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_GSUI_GameSettingUI:OnActive()
end

function s_CSM_GSUI_GameSettingUI:OnClear(waitingList)
end

function s_CSM_GSUI_GameSettingUI:OnUnInitialize()
  _SP.GameSettingSystem:UnRegisterOptionChangedDelegate(self.OptionChangeDelegateHandle)
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  self.BelongID = nil
  self.TargetTabID = nil
end

function s_CSM_GSUI_GameSettingUI:OnCoreTick(DeltaTime)
  if 0 ~= #self.ChangeSettingList or self.bRefreshList then
    self:HandleChangedSetting()
  end
end

function s_CSM_GSUI_GameSettingUI:GetIsFirstLoginSet()
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.VersionUpdate then
    return _SP.LocalCacheManager:GetIsFirstLaunch()
  else
    return false
  end
end

function s_CSM_GSUI_GameSettingUI:RegisterFirstLoginSetDone(obj, func, ...)
  return self.OnFirstLoginSetDone:Register(obj, func, ...)
end

function s_CSM_GSUI_GameSettingUI:UnRegisterFirstLoginSetDone(bindID)
  self.OnFirstLoginSetDone:UnRegister(bindID)
end

function s_CSM_GSUI_GameSettingUI:GetFirstLoginSetStep()
  return self.FirstLoginSetStep
end

function s_CSM_GSUI_GameSettingUI:_InitBattleSetting()
  local Value, IsDefault = _SP.GameSettingSystem:GetSettingValue(BattleOptSetID)
  if Value and not IsDefault then
  else
    _SP.Logger.LogFormat("[GameSettingUI]s_CSM_GSUI_GameSettingUI:_InitBattleSetting() call UpdateBattleSetting")
    self:UpdateBattleSetting()
  end
end

function s_CSM_GSUI_GameSettingUI:UpdateBattleSetting()
  local BattleOptValue = _SP.GameSettingSystem:GetSettingValue(BattleOptSetID)
  _SP.GameSettingSystem:SetSettingValue(BattleOptSetID, BattleOptValue, true)
  if BattleOptValue then
    _SP.Logger.LogFormat("s_CSM_GSUI_GameSettingUI:UpdateBattleSetting() BattleOptValue:%s", tostring(BattleOptValue))
    for i = 1, #BattleOptSetIDs do
      _SP.GameSettingSystem:SetSettingValue(BattleOptSetIDs[i], 1)
      _SP.Logger.LogFormat("s_CSM_GSUI_GameSettingUI:UpdateBattleSetting() BattleOptValues:%s-%s", tostring(BattleOptSetIDs[i]), tostring(1))
    end
  else
    _SP.Logger.LogFormat("s_CSM_GSUI_GameSettingUI:UpdateBattleSetting() BattleOptValue is nil!")
  end
end

function s_CSM_GSUI_GameSettingUI:InitSet_OnlyFirstLogin()
  local Value, IsDefault = _SP.GameSettingSystem:GetSettingValue(GraphicOptSetID)
  if 3 ~= Value then
    _SP.GameSettingSystem:SetSettingValue(GraphicOptSetID, 3)
  end
  self:UpdateBattleSetting()
end

function s_CSM_GSUI_GameSettingUI:RefreshSettingTab()
  _SP.Logger.LogWarn("s_CSM_GSUI_GameSettingUI:RefreshSettingTab _SP.ModuleManager.CurrentModuleType : %s self.IsFirstLoginSet: %s self.FirstLoginSetStep: %s", tostring(_SP.ModuleManager.CurrentModuleType), tostring(self.IsFirstLoginSet), tostring(self.FirstLoginSetStep))
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.LoginV1 or _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.VersionUpdate then
    if self.IsFirstLoginSet then
      if self.FirstLoginSetStep == self.EFirstLoginSetStep.Step1 then
        self.SettingTabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingFirstLoginTabStep1)
      else
        self.SettingTabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingFirstLoginTabStep2)
      end
    else
      self.SettingTabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingTab)
    end
  else
    self.SettingTabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingTab)
  end
end

function s_CSM_GSUI_GameSettingUI:NextFirstLoginSetStep()
  self.ViewModel:CloseWidget("UMG_Setting_Main")
  self.FirstLoginSetStep = self.FirstLoginSetStep + 1
  _SP.Logger.LogWarn("s_CSM_GSUI_GameSettingUI:NextFirstLoginSetStep self.FirstLoginSetStep: %s", tostring(self.FirstLoginSetStep))
  if self.FirstLoginSetStep >= self.EFirstLoginSetStep.StepMax then
    self.IsFirstLoginSet = false
    self.OnFirstLoginSetDone:Broadcast()
  else
    self.ViewModel:OpenWidget("UMG_Setting_Main")
  end
  self.ParentSubModule:TryExitSystem()
end

function s_CSM_GSUI_GameSettingUI:BackFirstLoginSetStep()
  self.ViewModel:CloseWidget("UMG_Setting_Main")
  self.FirstLoginSetStep = self.FirstLoginSetStep - 1
  if self.FirstLoginSetStep < self.EFirstLoginSetStep.Step1 then
    _SP.Logger.LogError("s_CSM_GSUI_GameSettingUI:BackFirstLoginSetStep self.FirstLoginSetStep illegal\239\188\129: %s", tostring(self.FirstLoginSetStep))
    self.FirstLoginSetStep = self.EFirstLoginSetStep.Step1
  end
  _SP.Logger.LogWarn("s_CSM_GSUI_GameSettingUI:BackFirstLoginSetStep self.FirstLoginSetStep: %s", tostring(self.FirstLoginSetStep))
  self.ViewModel:OpenWidget("UMG_Setting_Main")
end

function s_CSM_GSUI_GameSettingUI:GetSettingTab()
  return self.SettingTabTable
end

function s_CSM_GSUI_GameSettingUI:GetSettingGroup()
  return self.SettingGroupTable
end

function s_CSM_GSUI_GameSettingUI:GetSettingTabById(tabId)
  return self.SettingTabTable[tabId]
end

function s_CSM_GSUI_GameSettingUI:GetSettingGroupById(groupId)
  return self.SettingGroupTable[groupId]
end

function s_CSM_GSUI_GameSettingUI:GetVisibleSettingsByGroup(TabID, TabType)
  local GroupIDs = self:FilterGroupId(self:GetSettingGroupByTabId(TabID))
  if TabType ~= _SP.DataManager.DataEnumTypeConfig.ETabType.Setting then
    return GroupIDs
  end
  local Platform = _SP.DynamicScaleSystem:GetScalePlatform()
  local InputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  local VisibleGroupIDs, IDsByGroup = {}, {}
  for _, GroupID in ipairs(GroupIDs) do
    local Group = self:GetSettingGroupById(GroupID)
    local SettingIDs = Group and Group.Setting
    local VisibleIDs = {}
    for _, SettingID in ipairs(SettingIDs or {}) do
      local Config = self.SettingConfigTable[SettingID]
      if Config and (Config.VisiblePlatform == nil or Config.VisiblePlatform == Platform) and (nil == Config.VisibleProfiles or Config.VisibleProfiles == InputDevice) then
        VisibleIDs[#VisibleIDs + 1] = SettingID
      end
    end
    if not SettingIDs or 0 == #SettingIDs or #VisibleIDs > 0 then
      VisibleGroupIDs[#VisibleGroupIDs + 1] = GroupID
      IDsByGroup[GroupID] = VisibleIDs
    end
  end
  return VisibleGroupIDs, IDsByGroup
end

function s_CSM_GSUI_GameSettingUI:CheckIsSettingConfigById(settingId)
  return self.SettingConfigTable[settingId]
end

function s_CSM_GSUI_GameSettingUI:GetSettingById(settingId, tabType)
  if tabType == _SP.DataManager.DataEnumTypeConfig.ETabType.Setting then
    return self.SettingConfigTable[settingId]
  else
    return self.SettingShowTable[settingId]
  end
end

function s_CSM_GSUI_GameSettingUI:GetExtraInfoById(ExtraInfoID)
  return self.SettingExtraInfoTable[ExtraInfoID]
end

function s_CSM_GSUI_GameSettingUI:GetOptionsById(optionId)
  return self.SettingOptionTable[optionId]
end

function s_CSM_GSUI_GameSettingUI:GetSchemeById(schemeId)
  return self.GamepadKeyTable[schemeId]
end

function s_CSM_GSUI_GameSettingUI:GetSettingGroupByTabId(tabId)
  local settingTabInfo = self:GetSettingTabById(tabId)
  return settingTabInfo.Group
end

function s_CSM_GSUI_GameSettingUI:GetRichTextByFkey(key)
  local parts = {}
  if "None" ~= key then
    parts[#parts + 1] = "<img id=\""
    parts[#parts + 1] = key .. "\""
    parts[#parts + 1] = "/>"
  end
  local Ret = ""
  Ret = table.concat(parts)
  return Ret
end

function s_CSM_GSUI_GameSettingUI:CheckTabIsValid(ShowRule)
  if ShowRule == _SP.DataManager.DataEnumTypeConfig.ESettingShowRule.Keyboard or ShowRule == _SP.DataManager.DataEnumTypeConfig.ESettingShowRule.Gamepad then
    return false
  end
  return true
end

function s_CSM_GSUI_GameSettingUI:IsSettingVisibleOnPlatform(settingId)
  local IsCNRegion = _SP.CPPUtil.IsCNRegion()
  if settingId == UserCenterOptSetID then
    local commonInfo = _SP.TrackSystem:GetDecodedCommonInfo()
    return nil == commonInfo or nil == string.find(commonInfo.user_platform or "", "bilibili", 1, true)
  elseif settingId == DevicePermissionOptSetID then
    return _SP.DynamicScaleSystem:GetScalePlatform() == _SP.CommonEnumType.EDynamicScalePlatform.Mobile
  elseif 20008 == settingId then
    return IsCNRegion and _SP.DynamicScaleSystem:GetScalePlatform() == _SP.CommonEnumType.EDynamicScalePlatform.Mobile
  elseif 20003 == settingId or 20006 == settingId or 20007 == settingId then
    return IsCNRegion
  end
  return true
end

function s_CSM_GSUI_GameSettingUI:IsSettingSystemFunctionEnable(settingId)
  if settingId == RedeemCodeOptSetID then
    local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
    local bDebtIOSUsable = _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType.Debt_IOS) and _SP.SystemFunctionController:IsSystemFunctionEnable(SystemFunctionType.Debt_IOS)
    if not bDebtIOSUsable then
      return _SP.GEnv.Platform ~= "IOS"
    end
    return _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType.Debt) and _SP.SystemFunctionController:IsSystemFunctionEnable(SystemFunctionType.Debt)
  end
  return true
end

function s_CSM_GSUI_GameSettingUI:CheckGourpSettingIds(SettingGroups)
  SettingGroups = SettingGroups or {}
  if type(SettingGroups) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_GSUI_GameSettingUI:CheckGourpSettingIds: type(SettingGroups) ~= table")
    return false
  end
  local SettingGroupsLen = _SP.CountOfTableValue(SettingGroups)
  if SettingGroupsLen <= 0 then
    _SP.Logger.LogWarn("s_CSM_GSUI_GameSettingUI:CheckGourpSettingIds: SettingGroupsLen <= 0")
    return false
  end
  local IsLocalSettingGroup, IsServerSettingGroup, IsLocalSettingGroupTemp, IsServerSettingGroupTemp
  for _, SettingGroupID in pairs(SettingGroups) do
    local SettingGroup = self:GetSettingGroupById(SettingGroupID)
    local SettingIds = SettingGroup and SettingGroup.Setting
    if not SettingIds then
      _SP.Logger.LogWarn("s_CSM_GSUI_GameSettingUI:CheckGourpSettingIds: not SettingIds SettingGroupID: %s ", tostring(SettingGroupID))
      return false
    end
    local SettingIdsLen = _SP.CountOfTableValue(SettingIds)
    if SettingIdsLen <= 0 then
      _SP.Logger.LogWarn("s_CSM_GSUI_GameSettingUI:CheckGourpSettingIds: SettingIdsLen <= 0")
      return false
    end
    local IsLocalSetting, IsServerSetting, IsLocalSettingTemp, IsServerSettingTemp
    for _, SettingId in pairs(SettingIds) do
      IsLocalSettingTemp = _SP.GameSettingSystem:IsLocalSetting(SettingId)
      IsServerSettingTemp = _SP.GameSettingSystem:IsServerSetting(SettingId)
      if IsLocalSettingTemp and IsServerSettingTemp then
        _SP.Logger.LogWarn("s_CSM_GSUI_GameSettingUI:CheckGourpSettingIds: IsLocalSettingTemp and IsServerSettingTemp SettingId: %s ", tostring(SettingId))
        return false
      elseif IsLocalSettingTemp then
        IsLocalSetting = true
      elseif IsServerSettingTemp then
        IsServerSetting = true
      else
        _SP.Logger.LogWarn("s_CSM_GSUI_GameSettingUI:CheckGourpSettingIds: not IsLocalSettingTemp and not IsServerSettingTemp SettingId: %s ", tostring(SettingId))
        return false
      end
      if IsLocalSetting and IsServerSetting then
        return false
      end
    end
    IsLocalSettingGroupTemp = IsLocalSetting
    IsServerSettingGroupTemp = IsServerSetting
    if IsLocalSettingGroupTemp and IsServerSettingGroupTemp then
      _SP.Logger.LogWarn("s_CSM_GSUI_GameSettingUI:CheckGourpSettingIds: IsLocalSettingGroupTemp and IsServerSettingGroupTemp SettingGroup: %s ", _SP.TableToString(SettingGroup))
      return false
    elseif IsLocalSettingGroupTemp then
      IsLocalSettingGroup = true
    elseif IsServerSettingGroupTemp then
      IsServerSettingGroup = true
    else
      _SP.Logger.LogWarn("s_CSM_GSUI_GameSettingUI:CheckGourpSettingIds: not IsLocalSettingGroupTemp and not IsServerSettingGroupTemp SettingGroup: %s ", _SP.TableToString(SettingGroup))
      return false
    end
    if IsLocalSettingGroup and IsServerSettingGroup then
      return false
    end
  end
  return true, IsLocalSettingGroup, IsServerSettingGroup
end

function s_CSM_GSUI_GameSettingUI:FilterGroupId(groupIds)
  local newGroupIds, platform = {}, _SP.DynamicScaleSystem:GetScalePlatform()
  for i = 1, #groupIds do
    if 114 ~= groupIds[i] or platform ~= _SP.CommonEnumType.EDynamicScalePlatform.Console then
      newGroupIds[#newGroupIds + 1] = groupIds[i]
    end
  end
  return newGroupIds
end

function s_CSM_GSUI_GameSettingUI:TabBelongFilter(belongID)
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.LoginV1 and self.BelongID then
    return 1 == self.BelongID
  end
  if self.BelongID then
    return self.BelongID == belongID
  end
  _SP.Logger.LogFormat("s_CSM_GSUI_GameSettingUI:TabBelongFilter without JumpParams BelongID!!!!! belongID = %d", belongID)
  return 1 == belongID
end

function s_CSM_GSUI_GameSettingUI:SetBelongID(belongID)
  self.BelongID = belongID
end

function s_CSM_GSUI_GameSettingUI:SetTargetTabID(targetTabID)
  self.TargetTabID = targetTabID
end

function s_CSM_GSUI_GameSettingUI:ConsumeTargetTabID()
  local targetTabID = self.TargetTabID
  self.TargetTabID = nil
  return targetTabID
end

function s_CSM_GSUI_GameSettingUI:CacheSettingInfo(tempSettingIdList)
  if next(tempSettingIdList) == nil then
    return
  end
  self.SettingInfoMap = {}
  for i = 1, #tempSettingIdList do
    local option = _SP.GameSettingSystem:GetSettingOption(tempSettingIdList[i])
    local value = _SP.GameSettingSystem:GetSettingValue(tempSettingIdList[i])
    self.SettingInfoMap[tempSettingIdList[i]] = {}
    self.SettingInfoMap[tempSettingIdList[i]].Option = option
    self.SettingInfoMap[tempSettingIdList[i]].Value = value
    self.SettingInfoMap[tempSettingIdList[i]].bValid = option.bValid
  end
end

function s_CSM_GSUI_GameSettingUI:OnSettingOptionChange()
  if not self.SettingInfoMap then
    return
  end
  for settingId, info in pairs(self.SettingInfoMap) do
    local curOption = _SP.GameSettingSystem:GetSettingOption(settingId)
    if nil == curOption then
      self.bRefreshList = true
      break
    end
    curOption = _SP.DeepCopyTable(curOption, {})
    local curValue = _SP.GameSettingSystem:GetSettingValue(settingId)
    local bOptionChanged = not _SP.SPUtil.TableIsSame(curOption, info.Option)
    local bValueChanged = curValue ~= info.Value
    local bValidChanged = curOption.bValid ~= info.bValid
    if bValidChanged then
      self.bRefreshList = true
      break
    end
    if bOptionChanged or bValueChanged then
      self.ChangeSettingList[#self.ChangeSettingList + 1] = settingId
      info.Value = curValue
      info.Option = curOption
      info.bValid = curOption.bValid
      if settingId == BattleOptSetID and _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.VersionUpdate then
        self:UpdateBattleSetting()
      end
    end
  end
end

function s_CSM_GSUI_GameSettingUI:HandleChangedSetting()
  local UMG_Setting_Main = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Setting_Main")
  local UMG_Setting_Main_Widget = self.ParentSubModule:GetViewModel():GetWidgetBlueprintObject("UMG_Setting_Main")
  if UMG_Setting_Main and UMG_Setting_Main_Widget and UMG_Setting_Main_Widget:IsVisible() then
    if self.bRefreshList then
      UMG_Setting_Main:UpdateSettingList()
    else
      UMG_Setting_Main:UpdateSettingListByOptionChange(self.ChangeSettingList)
    end
    self.bRefreshList = false
    self.ChangeSettingList = {}
  end
end

function s_CSM_GSUI_GameSettingUI:SetConflictStatus(bInConflict)
  self.bResolveConflict = bInConflict
end

function s_CSM_GSUI_GameSettingUI:GetConflictStatus()
  return self.bResolveConflict
end

function s_CSM_GSUI_GameSettingUI:GetCurrentPanelMode()
  local ESettingPanelMode = _SP.DataManager.DataEnumTypeConfig.ESettingPanelMode
  if 3 == self.BelongID then
    return ESettingPanelMode.Battle
  end
  return ESettingPanelMode.Normal
end

function s_CSM_GSUI_GameSettingUI:GetSettingDisplayState(settingId)
  local EDisplayState = self.SubModuleConfig.EDisplayState
  if settingId == _SP.DataManager.DataEnumTypeConfig.ESettingID.MobileMoveJoyStickType then
    return EDisplayState.Hidden
  end
  local option = _SP.GameSettingSystem:GetSettingOption(settingId)
  if not option then
    return EDisplayState.Hidden
  end
  if 0 == option.bValid then
    return EDisplayState.Hidden
  end
  local SettingIDEnum = _SP.DataManager.DataEnumTypeConfig.ESettingID
  if settingId >= SettingIDEnum.Forward and settingId < SettingIDEnum.Gamepad and _SP.GameSettingSystem:GetCurrentInputDevice() == UE.EHardwareDevicePrimaryType.Gamepad then
    return EDisplayState.Locked
  end
  local panelMode = self:GetCurrentPanelMode()
  local settingConfig = self.SettingConfigTable[settingId]
  if settingConfig and settingConfig.bReadOnly and 0 == settingConfig.bReadOnly[panelMode] then
    return EDisplayState.Locked
  end
  if 0 == option.bEnable then
    return EDisplayState.Locked
  end
  local TargetKey = _SP.FindValueKeyInTbl(BattleOptSetIDs, settingId)
  if TargetKey then
    local BattleOptValue = _SP.GameSettingSystem:GetSettingValue(BattleOptSetID)
    if 1 == BattleOptValue then
      return EDisplayState.Locked
    end
  end
  if _SP.DynamicScaleSystem:GetScalePlatform() ~= _SP.CommonEnumType.EDynamicScalePlatform.Mobile and 170013 == settingId then
    return EDisplayState.Hidden
  end
  return EDisplayState.Editable
end

function s_CSM_GSUI_GameSettingUI:TrackDataReport_GameSettingUI_SettingMainExposure(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID(self.SubModuleConfig.TrackActionName.GameSetting)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Setting, config.SubCategoryType.Setting_Main_Exposure, event_data)
end

function s_CSM_GSUI_GameSettingUI:TrackDataReport_GameSettingUI_SettingMain(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  local bn = tostring(Params.button_name or "")
  local E_BN = self.SubModuleConfig.ETrackButtonName_SettingMain
  event_data.action_id = _SP.TrackSystem:GetActionID(self.SubModuleConfig.TrackActionName.GameSetting) or -1
  event_data.button_name = bn
  event_data.original = self.CurrentTabId
  if bn == E_BN.TabClick then
    event_data.tab_id = tostring(Params.tab_id or "")
    self.CurrentTabId = event_data.tab_id
  elseif bn == E_BN.FunctionClick then
    event_data.function_id = tostring(Params.function_id or "")
    event_data.function_type = tostring(Params.function_type or "")
    event_data.subtitle_id = tostring(Params.subtitle_id or "")
    if Params.type ~= nil then
      event_data.type = tostring(Params.type)
    end
    if nil ~= Params.progress_before then
      event_data.progress_before = tostring(Params.progress_before)
    end
    if nil ~= Params.progress then
      event_data.progress = tostring(Params.progress)
    end
  end
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Setting, config.SubCategoryType.Setting_Main, event_data)
end

function s_CSM_GSUI_GameSettingUI:TrackDataReport_GameSettingUI_SettingSub(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  local bn = tostring(Params.button_name or "")
  local E_BN = self.SubModuleConfig.ETrackButtonName_SettingSub
  event_data.action_id = _SP.TrackSystem:GetActionID(self.SubModuleConfig.TrackActionName.GameSetting) or -1
  event_data.button_name = bn
  event_data.function_id = tostring(Params.function_id or "")
  event_data.tab_id = self.CurrentTabId
  if bn == E_BN.FunctionClick then
    event_data.sub_function_id = tostring(Params.sub_function_id or "")
    event_data.sub_function_type = tostring(Params.sub_function_type or "")
    if Params.type ~= nil then
      event_data.type = tostring(Params.type)
    end
    if nil ~= Params.progress_before then
      event_data.progress_before = tostring(Params.progress_before)
    end
    if nil ~= Params.progress then
      event_data.progress = tostring(Params.progress)
    end
  end
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Setting, config.SubCategoryType.Setting_Sub, event_data)
end

function s_CSM_GSUI_GameSettingUI:TrackDataReport_GameSettingUI_PSConnection(ChangeState)
  local change_state = tonumber(ChangeState)
  if 1 ~= change_state and 2 ~= change_state then
    return
  end
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID(self.SubModuleConfig.TrackActionName.GameSetting) or -1
  event_data.change_state = change_state
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Setting, config.SubCategoryType.PS_Connection, event_data)
end

return s_CSM_GSUI_GameSettingUI
