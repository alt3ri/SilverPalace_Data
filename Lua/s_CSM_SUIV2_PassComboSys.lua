local s_CSM_SUIV2_PassComboSys = _SP.MakeClass("Module/CommonSubModule/SubModule_StoreUIV2/ModuleSystem/MainSystem/s_CSM_SUIV2_StoreUI_SpecificSystemBase")
s_CSM_SUIV2_PassComboSys.GoodsBoxType = "PassCombo"
local PASS_COMBO_WIDGET_NAME = "UMG_StoreUI_PassCombo_Main"

function s_CSM_SUIV2_PassComboSys:OnConstruct(waitingList)
  self.CurSubStoreID = nil
end

function s_CSM_SUIV2_PassComboSys:OnInitialize(waitingList)
  self.StoreModule = self:GetOtherSubModule("StoreModule")
  self.SysUtilUI = self.ParentSubModule:GetSubModuleSystem("StoreUI_Util")
  if not self.StoreModule then
    _SP.Logger.LogWarn("s_CSM_SUIV2_PassComboSys:OnInitialize StoreModule is nil")
  end
end

function s_CSM_SUIV2_PassComboSys:OnInitializeNetworkData(waitingList)
end

function s_CSM_SUIV2_PassComboSys:OnActive()
end

function s_CSM_SUIV2_PassComboSys:OnClear(waitingList)
end

function s_CSM_SUIV2_PassComboSys:OnUnInitialize()
  self:OnDeActivateBySubPage()
  self.StoreModule = nil
  self.SysUtilUI = nil
end

function s_CSM_SUIV2_PassComboSys:OnActivateByTab(StoreID, SubStoreID)
end

function s_CSM_SUIV2_PassComboSys:OnDeActivateByTab()
end

function s_CSM_SUIV2_PassComboSys:OnActivateBySubPage(SubStoreID, Main)
  self.CurSubStoreID = SubStoreID
  if self.StoreModule then
    self.StoreModule:RequestCumulativePurchaseRewardState()
  end
  local MainController = Main or self.ViewModel:GetWidgetLuaObject("UMG_StoreUI_Main_V2")
  if not MainController then
    _SP.Logger.LogWarn("s_CSM_SUIV2_PassComboSys:OnActivateBySubPage MainController is nil")
    return
  end
  if not self.SysUtilUI then
    _SP.Logger.LogWarn("s_CSM_SUIV2_PassComboSys:OnActivateBySubPage SysUtilUI is nil")
    return
  end
  MainController:ClearMountedGoodsList()
  local bMounted = self.SysUtilUI:RegisterGoodsUMGByType(self.GoodsBoxType, PASS_COMBO_WIDGET_NAME, MainController, MainController.WidgetBP.Slot_List)
  if bMounted then
    MainController:NotifyGoodsListMounted(self.GoodsBoxType)
  end
  MainController:UpdateShopBg("PassCombo")
  MainController:UpdateNavigationState(1, false)
end

function s_CSM_SUIV2_PassComboSys:OnDeActivateBySubPage()
  local MainController = self.ViewModel:GetWidgetLuaObject("UMG_StoreUI_Main_V2")
  if MainController then
    MainController:ClearMountedGoodsList()
    MainController:UpdateNavigationState(0, false)
  end
  self.CurSubStoreID = nil
end

function s_CSM_SUIV2_PassComboSys:RequestStoreData()
end

return s_CSM_SUIV2_PassComboSys
