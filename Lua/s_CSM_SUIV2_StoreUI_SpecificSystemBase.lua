local s_CSM_SUIV2_StoreUI_SpecificSystemBase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SUIV2_StoreUI_SpecificSystemBase:OnConstruct(waitingList)
end

function s_CSM_SUIV2_StoreUI_SpecificSystemBase:OnInitialize(waitingList)
end

function s_CSM_SUIV2_StoreUI_SpecificSystemBase:OnInitializeNetworkData(waitingList)
end

function s_CSM_SUIV2_StoreUI_SpecificSystemBase:OnActive()
end

function s_CSM_SUIV2_StoreUI_SpecificSystemBase:OnClear(waitingList)
end

function s_CSM_SUIV2_StoreUI_SpecificSystemBase:OnUnInitialize()
end

function s_CSM_SUIV2_StoreUI_SpecificSystemBase:OnActivateByTab(StoreID, SubStoreID)
end

function s_CSM_SUIV2_StoreUI_SpecificSystemBase:OnDeActivateByTab()
end

function s_CSM_SUIV2_StoreUI_SpecificSystemBase:OnActivateBySubPage(SubStoreID, Main)
end

function s_CSM_SUIV2_StoreUI_SpecificSystemBase:OnDeActivateBySubPage()
end

function s_CSM_SUIV2_StoreUI_SpecificSystemBase:OnUnlockConditionChange(UnlockConditionID)
end

function s_CSM_SUIV2_StoreUI_SpecificSystemBase:HasTargetUnlockCondition(UnlockConditionID)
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

function s_CSM_SUIV2_StoreUI_SpecificSystemBase:OnSystemFunctionEnableChange(SystemFunctionType)
end

function s_CSM_SUIV2_StoreUI_SpecificSystemBase:HasTargetSystemFunctionType(SystemFunctionType)
  if not self.StoreID then
    return false
  end
  local TargetType = tonumber(SystemFunctionType)
  if not TargetType then
    return false
  end
  local SysStoreUI = self.SysStoreUI or self.ParentSubModule:GetSubModuleSystem("CommonSys")
  if not SysStoreUI then
    return false
  end
  local SubStoreIDs = self.StoreModule and self.StoreModule:GetSortedSubIDs(self.StoreID) or nil
  if not SubStoreIDs then
    return false
  end
  for _, SubStoreID in ipairs(SubStoreIDs) do
    local SubStoreInfo = SysStoreUI:GetSubStoreInfoById(SubStoreID)
    if nil ~= SubStoreInfo then
      for _, TabType in ipairs(SysStoreUI:ParseSystemFunctionTypeList(SubStoreInfo.SystemFunctionType)) do
        if TabType == TargetType then
          return true
        end
      end
    end
  end
  return false
end

function s_CSM_SUIV2_StoreUI_SpecificSystemBase:_RebuildSubTabsKeepSelection()
end

function s_CSM_SUIV2_StoreUI_SpecificSystemBase:GetMainUMGController()
  if self.MainController == nil then
    self.MainController = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_StoreUI_Main_V2")
  end
  return self.MainController
end

return s_CSM_SUIV2_StoreUI_SpecificSystemBase
