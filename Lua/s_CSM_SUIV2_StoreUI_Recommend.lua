local s_CSM_SUIV2_StoreUI_Recommend = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_CSM_SUIV2_StoreUI_Recommend.GoodsBoxType = "Recommend"

function s_CSM_SUIV2_StoreUI_Recommend:OnConstruct(waitingList)
  self.SysStoreUI = self.ParentSubModule:GetSubModuleSystem("CommonSys")
  self.SysUtilUI = self.ParentSubModule:GetSubModuleSystem("StoreUI_Util")
  self.CurSubTabIndex = -1
  self.SubTabIndexToSubStoreIDMap = {}
  self.MainController = nil
  self.StoreID = nil
  self.ActiveSubSystem = nil
  self.RefreshTimer = nil
  self.RecommendSubStoreRefreshIntervel = self.ParentSubModule.SubModuleConfig.RecommendSubStoreRefreshIntervel or 5
  self._SubTabRedDotRegisterIds = {}
end

function s_CSM_SUIV2_StoreUI_Recommend:OnInitialize(waitingList)
  self.StoreModule = _SP.ModuleManager.CurrentModule.SubModules.StoreModule
  self.ChargeType = _SP.DataManager.DataEnumTypeConfig.ChargeType.Recommond
  self._RedDotUI = self:GetOtherSubModule("RedDotUI")
end

function s_CSM_SUIV2_StoreUI_Recommend:OnInitializeNetworkData(waitingList)
end

function s_CSM_SUIV2_StoreUI_Recommend:OnActive()
end

function s_CSM_SUIV2_StoreUI_Recommend:OnClear(waitingList)
end

function s_CSM_SUIV2_StoreUI_Recommend:OnUnInitialize()
  self:DeactivateCurSubSystem()
end

function s_CSM_SUIV2_StoreUI_Recommend:OnCoreTick(DeltaTime)
  if self.RefreshTimer then
    self.RefreshTimer:TickEvent(DeltaTime)
  end
end

function s_CSM_SUIV2_StoreUI_Recommend:StartTickTimer()
  self:EndTickTimer()
  self.RefreshTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.RefreshTimer:Bind(self, self.RefreshVisibleSubStore)
  self.RefreshTimer:Start(true, self.RecommendSubStoreRefreshIntervel)
end

function s_CSM_SUIV2_StoreUI_Recommend:EndTickTimer()
  if self.RefreshTimer ~= nil then
    self.RefreshTimer:UnBind()
    self.RefreshTimer = nil
  end
end

function s_CSM_SUIV2_StoreUI_Recommend:GetMainUMGController()
  if self.MainController == nil then
    self.MainController = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_StoreUI_Main_V2")
  end
  return self.MainController
end

function s_CSM_SUIV2_StoreUI_Recommend:PushMainTabActivated()
  local Main = self:GetMainUMGController()
  if not Main then
    return
  end
  Main:RefreshSubTabListCount()
  self:RefreshGoodsList()
  Main:UpdateCurrency(self:GetCurShowCurrencyList())
  local SubStoreInfo = self:GetCurSubStoreInfo()
  Main:UpdateShopBg(SubStoreInfo and SubStoreInfo.UIBgBP_Name or nil)
end

function s_CSM_SUIV2_StoreUI_Recommend:OnActivateByTab(StoreID, SubStoreID)
  if self.StoreModule then
    self.StoreModule:OpenStore(self.ChargeType)
  end
  self.StoreID = StoreID
  self:BuildSubStoreIdsToMap()
  local TargetSubTabIndex = 0
  if nil ~= SubStoreID then
    local Idx = self:GetSubTabIndexBySubStoreId(SubStoreID)
    if nil ~= Idx then
      TargetSubTabIndex = Idx
    end
  end
  self:SetCurSubTabIndex(TargetSubTabIndex)
  self:ResolveActiveSubSystem()
  self:PushMainTabActivated()
  self:ActivateCurSubSystem()
  self:StartTickTimer()
end

function s_CSM_SUIV2_StoreUI_Recommend:OnDeActivateByTab()
  self:UnRegisterSubTabRedDot()
  self:DeactivateCurSubSystem()
  local Main = self:GetMainUMGController()
  if Main then
    Main:ClearMountedGoodsList()
    Main:SetEmptyPlaceholderVisible(false)
  end
  self.CurSubTabIndex = -1
  self.SubTabIndexToSubStoreIDMap = {}
  self.MainController = nil
  self.StoreID = nil
  self.ActiveSubSystem = nil
  self:EndTickTimer()
end

function s_CSM_SUIV2_StoreUI_Recommend:SwitchSubTab(SubTabIndex)
  _SP.Logger.Log("s_CSM_SUIV2_StoreUI_Recommend:SwitchSubTab")
  self:DeactivateCurSubSystem()
  self:SetCurSubTabIndex(SubTabIndex)
  self:ResolveActiveSubSystem()
  local Main = self:GetMainUMGController()
  if Main then
    self:RefreshGoodsList()
    Main:UpdateCurrency(self:GetCurShowCurrencyList())
    local SubStoreInfo = self:GetCurSubStoreInfo()
    Main:UpdateShopBg(SubStoreInfo and SubStoreInfo.UIBgBP_Name or nil)
  end
  self:ActivateCurSubSystem()
end

function s_CSM_SUIV2_StoreUI_Recommend:OnSubTabClicked(SubTabIndex)
  local SubStoreID = self:GetSubStoreIdByTabIndex(SubTabIndex)
  local SubStoreInfo = self:GetSingleSubStoreInfoBySubTabIndex(SubTabIndex)
  if not SubStoreInfo or not self.StoreModule then
    return
  end
  local ChargeTypeEnum = _SP.DataManager.DataEnumTypeConfig.ChargeType
  if SubStoreInfo.ChargeType == ChargeTypeEnum.CumulativePurchaseReward then
    self.StoreModule:MarkCumulativePurchaseRewardActiveRedDotRead()
  elseif SubStoreInfo.ChargeType == ChargeTypeEnum.StoreItem then
    self.StoreModule:MarkStoreSubTabNewRead(SubStoreID)
  end
end

function s_CSM_SUIV2_StoreUI_Recommend:RegisterSubTabRedDot(SubStoreID, RedDotWidget)
  if self._RedDotUI == nil or nil == SubStoreID or nil == RedDotWidget then
    return
  end
  local SubStoreInfo = self.SysStoreUI:GetSubStoreInfoById(SubStoreID)
  if not SubStoreInfo then
    return
  end
  local ChargeTypeEnum = _SP.DataManager.DataEnumTypeConfig.ChargeType
  local RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  if SubStoreInfo.ChargeType ~= ChargeTypeEnum.CumulativePurchaseReward and (SubStoreInfo.ChargeType ~= ChargeTypeEnum.StoreItem or nil == RedDotConfigType.Store_SubTabOpen_New) then
    return
  end
  self:_UnRegisterSubTabRedDotBySubStoreId(SubStoreID)
  local RegisterIds = {}
  if SubStoreInfo.ChargeType == ChargeTypeEnum.CumulativePurchaseReward then
    local RewardRedDotDynamicId = 1
    RegisterIds[#RegisterIds + 1] = self._RedDotUI:RegisterRedDotWidget(RedDotConfigType.MonthCardReward_Active, RedDotWidget, RewardRedDotDynamicId)
    RegisterIds[#RegisterIds + 1] = self._RedDotUI:RegisterRedDotWidget(RedDotConfigType.MonthCardReward_Claim, RedDotWidget, RewardRedDotDynamicId)
  else
    RegisterIds[#RegisterIds + 1] = self._RedDotUI:RegisterRedDotWidget(RedDotConfigType.Store_SubTabOpen_New, RedDotWidget, SubStoreID)
  end
  self._SubTabRedDotRegisterIds[SubStoreID] = RegisterIds
end

function s_CSM_SUIV2_StoreUI_Recommend:UnRegisterSubTabRedDot()
  if self._RedDotUI ~= nil then
    for _, RegisterIds in pairs(self._SubTabRedDotRegisterIds) do
      for _, RegisterId in ipairs(RegisterIds) do
        self._RedDotUI:UnRegisterRedDotWidgetByRegisterID(RegisterId)
      end
    end
  end
  self._SubTabRedDotRegisterIds = {}
end

function s_CSM_SUIV2_StoreUI_Recommend:_UnRegisterSubTabRedDotBySubStoreId(SubStoreID)
  local RegisterIds = self._SubTabRedDotRegisterIds[SubStoreID]
  if not RegisterIds then
    return
  end
  for _, RegisterId in ipairs(RegisterIds) do
    self._RedDotUI:UnRegisterRedDotWidgetByRegisterID(RegisterId)
  end
  self._SubTabRedDotRegisterIds[SubStoreID] = nil
end

function s_CSM_SUIV2_StoreUI_Recommend:GetCurChargeType()
  return self.ChargeType
end

function s_CSM_SUIV2_StoreUI_Recommend:RefreshVisibleSubStore()
  local AvailableSubStoreIDs = self:GetCurSortedSubStoreIDs()
  if not AvailableSubStoreIDs then
    return
  end
  local CurSubStoreID = self:GetCurSubStoreId()
  local bCurStillVisible = false
  for _, SubStoreID in ipairs(AvailableSubStoreIDs) do
    if SubStoreID == CurSubStoreID then
      bCurStillVisible = true
      break
    end
  end
  local bChanged = _SP.SPUtil.CountTableNum(AvailableSubStoreIDs) ~= _SP.SPUtil.CountTableNum(self.SubTabIndexToSubStoreIDMap)
  if not bChanged then
    for SubTabIndex, SubStoreID in ipairs(AvailableSubStoreIDs) do
      if self.SubTabIndexToSubStoreIDMap[SubTabIndex - 1] ~= SubStoreID then
        bChanged = true
        break
      end
    end
  end
  if not bChanged and bCurStillVisible then
    return
  end
  self:UnRegisterSubTabRedDot()
  self:BuildSubStoreIdsToMap()
  if bCurStillVisible then
    self:SetCurSubTabIndex(self:GetSubTabIndexBySubStoreId(CurSubStoreID))
  elseif _SP.SPUtil.CountTableNum(AvailableSubStoreIDs) > 0 then
    self:SwitchSubTab(0)
  else
    self:DeactivateCurSubSystem()
    self:SetCurSubTabIndex(-1)
    self.ActiveSubSystem = nil
    local Main = self:GetMainUMGController()
    if Main then
      Main:ClearMountedGoodsList()
      Main:SetEmptyPlaceholderVisible(true)
      Main:UpdateShopBg(nil)
      Main:NotifyGoodsListMounted(nil)
    end
  end
  local Main = self:GetMainUMGController()
  if Main then
    Main:RefreshSubTabListCount()
  end
end

function s_CSM_SUIV2_StoreUI_Recommend:OnUnlockConditionChange(UnlockConditionID)
  if self:HasTargetUnlockCondition(UnlockConditionID) then
    self:RefreshVisibleSubStore()
  end
end

function s_CSM_SUIV2_StoreUI_Recommend:HasTargetUnlockCondition(UnlockConditionID)
  if not self.StoreID then
    return false
  end
  local SubStoreIDs = self.StoreModule and self.StoreModule:GetSortedSubIDs(self.StoreID) or nil
  if not SubStoreIDs then
    return false
  end
  for _, SubStoreID in ipairs(SubStoreIDs) do
    local SubStoreInfo = self.SysStoreUI:GetSubStoreInfoById(SubStoreID)
    if nil ~= SubStoreInfo and SubStoreInfo.UnLockTyoe == UnlockConditionID then
      return true
    end
  end
  return false
end

function s_CSM_SUIV2_StoreUI_Recommend:OnSystemFunctionEnableChange(SystemFunctionType)
  if self:HasTargetSystemFunctionType(SystemFunctionType) then
    self:RefreshVisibleSubStore()
  end
end

function s_CSM_SUIV2_StoreUI_Recommend:HasTargetSystemFunctionType(SystemFunctionType)
  if not self.StoreID then
    return false
  end
  local TargetType = tonumber(SystemFunctionType)
  if not TargetType then
    return false
  end
  local SubStoreIDs = self.StoreModule and self.StoreModule:GetSortedSubIDs(self.StoreID) or nil
  if not SubStoreIDs then
    return false
  end
  for _, SubStoreID in ipairs(SubStoreIDs) do
    local SubStoreInfo = self.SysStoreUI:GetSubStoreInfoById(SubStoreID)
    if nil ~= SubStoreInfo then
      for _, TabType in ipairs(self.SysStoreUI:ParseSystemFunctionTypeList(SubStoreInfo.SystemFunctionType)) do
        if TabType == TargetType then
          return true
        end
      end
    end
  end
  return false
end

function s_CSM_SUIV2_StoreUI_Recommend:BuildSubStoreIdsToMap()
  if not self.StoreModule or not self.StoreID then
    return
  end
  local SortSubStoreIds = self:GetCurSortedSubStoreIDs()
  if not SortSubStoreIds then
    return
  end
  self.SubTabIndexToSubStoreIDMap = {}
  for index, value in ipairs(SortSubStoreIds) do
    self.SubTabIndexToSubStoreIDMap[index - 1] = value
  end
end

function s_CSM_SUIV2_StoreUI_Recommend:GetCurSortedSubStoreIDs()
  if not self.StoreModule or not self.StoreID then
    return nil
  end
  local SubStoreIDs = self.StoreModule:GetSortedSubIDs(self.StoreID)
  local VisibleSubStoreIDs = {}
  local InsertIndex = 1
  for _, SubStoreID in ipairs(SubStoreIDs) do
    local SubStoreInfo = self.SysStoreUI:GetSubStoreInfoById(SubStoreID)
    if nil ~= SubStoreInfo and self:_IsSubTabVisible(SubStoreInfo) then
      VisibleSubStoreIDs[InsertIndex] = SubStoreID
      InsertIndex = InsertIndex + 1
    end
  end
  return VisibleSubStoreIDs
end

function s_CSM_SUIV2_StoreUI_Recommend:GetSubTabCount()
  local SortSubStoreIds = self:GetCurSortedSubStoreIDs()
  return SortSubStoreIds and _SP.SPUtil.CountTableNum(SortSubStoreIds) or 0
end

function s_CSM_SUIV2_StoreUI_Recommend:GetSubStoreIdByTabIndex(SubTabIndex)
  return self.SubTabIndexToSubStoreIDMap[SubTabIndex]
end

function s_CSM_SUIV2_StoreUI_Recommend:GetSubTabIndexBySubStoreId(SubStoreID)
  if not SubStoreID then
    return nil
  end
  for SubTabIndex, LocalSubStoreID in pairs(self.SubTabIndexToSubStoreIDMap) do
    if LocalSubStoreID == SubStoreID then
      return SubTabIndex
    end
  end
  return nil
end

function s_CSM_SUIV2_StoreUI_Recommend:GetCurSubStoreId()
  return self:GetSubStoreIdByTabIndex(self.CurSubTabIndex)
end

function s_CSM_SUIV2_StoreUI_Recommend:GetCurSubStoreInfo()
  return self.SysStoreUI:GetSubStoreInfoById(self:GetCurSubStoreId())
end

function s_CSM_SUIV2_StoreUI_Recommend:GetSingleSubStoreInfoBySubTabIndex(SubTabIndex)
  local TargetSubStoreID = self:GetSubStoreIdByTabIndex(SubTabIndex)
  if not TargetSubStoreID then
    return nil
  end
  return self.SysStoreUI:GetSubStoreInfoById(TargetSubStoreID)
end

function s_CSM_SUIV2_StoreUI_Recommend:SetCurSubTabIndex(SubTabIndex)
  self.CurSubTabIndex = SubTabIndex
end

function s_CSM_SUIV2_StoreUI_Recommend:GetCurSubTabIndex()
  return self.CurSubTabIndex
end

function s_CSM_SUIV2_StoreUI_Recommend:GetCurShowCurrencyList()
  return self.SysStoreUI:GetSubStoreShowCurrencyList(self:GetCurSubStoreId())
end

function s_CSM_SUIV2_StoreUI_Recommend:_IsSubTabVisible(SubStoreInfo)
  if not self.SysStoreUI:IsUnlockConditionReached(SubStoreInfo.UnLockTyoe) then
    return false
  end
  if not self.SysStoreUI:IsTabSystemFunctionEnable(SubStoreInfo.SystemFunctionType) then
    return false
  end
  local localStartTime
  if SubStoreInfo.Start_Time then
    localStartTime = _SP.GameTimeClockSystem:TimeStringToStamp(SubStoreInfo.Start_Time)
  end
  local localEndTime
  if SubStoreInfo.End_Time then
    localEndTime = _SP.GameTimeClockSystem:TimeStringToStamp(SubStoreInfo.End_Time)
  end
  if nil ~= localStartTime and nil ~= localEndTime then
    return self.SysUtilUI:InTargetTimeRange(localStartTime, localEndTime)
  elseif nil ~= localStartTime then
    return self.SysUtilUI:HasExceedTime(localStartTime)
  elseif nil ~= localEndTime then
    return not self.SysUtilUI:HasExceedTime(localEndTime)
  else
    return true
  end
end

function s_CSM_SUIV2_StoreUI_Recommend:ResolveActiveSubSystem()
  local SubStoreInfo = self:GetCurSubStoreInfo()
  if not SubStoreInfo then
    self.ActiveSubSystem = nil
    return
  end
  local SubChargeType = SubStoreInfo.ChargeType
  local SubSysName = self.ParentSubModule.SubModuleConfig.ChargeTypeToRecommendSubSystemMap[SubChargeType]
  if not SubSysName then
    _SP.Logger.LogWarn(string.format("s_CSM_SUIV2_StoreUI_Recommend:ResolveActiveSubSystem no recommend sub system for chargeType %s", tostring(SubChargeType)))
    self.ActiveSubSystem = nil
    return
  end
  self.ActiveSubSystem = self.ParentSubModule:GetSubModuleSystem(SubSysName)
  if not self.ActiveSubSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_SUIV2_StoreUI_Recommend:ResolveActiveSubSystem sub system %s not found", SubSysName))
  end
end

function s_CSM_SUIV2_StoreUI_Recommend:ActivateCurSubSystem()
  local SubSystem = self.ActiveSubSystem
  if not SubSystem then
    return
  end
  if SubSystem.OnActivateBySubPage then
    SubSystem:OnActivateBySubPage(self:GetCurSubStoreId(), self:GetMainUMGController())
  end
end

function s_CSM_SUIV2_StoreUI_Recommend:DeactivateCurSubSystem()
  local SubSystem = self.ActiveSubSystem
  if not SubSystem then
    return
  end
  if SubSystem.OnDeActivateBySubPage then
    SubSystem:OnDeActivateBySubPage()
  end
end

function s_CSM_SUIV2_StoreUI_Recommend:RefreshGoodsList()
  local Main = self:GetMainUMGController()
  if not Main then
    return
  end
  _SP.Logger.Log("s_CSM_SUIV2_StoreUI_Recommend:RefreshGoodsList")
  Main:ClearMountedGoodsList()
  Main:SetEmptyPlaceholderVisible(false)
  Main:NotifyGoodsListMounted(nil)
end

return s_CSM_SUIV2_StoreUI_Recommend
