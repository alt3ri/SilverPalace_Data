local s_CSM_SUIV2_StoreUI_MonthCard = _SP.MakeClass("Module/CommonSubModule/SubModule_StoreUIV2/ModuleSystem/MainSystem/s_CSM_SUIV2_StoreUI_SpecificSystemBase")
s_CSM_SUIV2_StoreUI_MonthCard.GoodsBoxType = "MonthCard"
local MONTH_CARD_WIDGET_NAME = "MonthCard_Main_V2"
local MONTH_CARD_RULE_ID = 38

function s_CSM_SUIV2_StoreUI_MonthCard:OnConstruct(waitingList)
  self.MonthCardModule = nil
  self.CurSubStoreID = nil
end

function s_CSM_SUIV2_StoreUI_MonthCard:OnInitialize(waitingList)
  self.MonthCardModule = self:GetOtherSubModule("StoreModule")
  if not self.MonthCardModule then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_MonthCard:OnInitialize MonthCard submodule not found")
  end
  self.MonthCardBuyUISys = self.ParentSubModule:GetSubModuleSystem("MonthCardBuyUISys")
  self.SysUtilUI = self.ParentSubModule:GetSubModuleSystem("StoreUI_Util")
end

function s_CSM_SUIV2_StoreUI_MonthCard:OnUnInitialize()
  self:OnDeActivateBySubPage()
  self.MonthCardModule = nil
  self.MonthCardBuyUISys = nil
  self.SysUtilUI = nil
end

function s_CSM_SUIV2_StoreUI_MonthCard:OnActivateByTab(StoreID, SubStoreID)
end

function s_CSM_SUIV2_StoreUI_MonthCard:OnDeActivateByTab()
end

function s_CSM_SUIV2_StoreUI_MonthCard:OnActivateBySubPage(SubStoreID, Main)
  self.CurSubStoreID = SubStoreID
  if self.MonthCardBuyUISys then
    self.MonthCardBuyUISys:SetSubStoreID(SubStoreID)
    self.MonthCardBuyUISys:ProcessMonthCardInfo()
  end
  if self.MonthCardModule then
    self.MonthCardModule:RequestPlayerMonthCardInfo()
  end
  local MainController = Main or self:GetMainUMGController()
  if not MainController then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_MonthCard:OnActivateBySubPage MainController is nil")
    return
  end
  if not self.SysUtilUI then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_MonthCard:OnActivateBySubPage SysUtilUI is nil")
    return
  end
  MainController:ClearMountedGoodsList()
  local bMounted = self.SysUtilUI:RegisterGoodsUMGByType(self.GoodsBoxType, MONTH_CARD_WIDGET_NAME, MainController, MainController.WidgetBP.Slot_List)
  if bMounted then
    MainController:NotifyGoodsListMounted(self.GoodsBoxType)
  end
  MainController:UpdateShopBg("MonthCardBg")
  MainController:UpdateNavigationState(1, false)
  MainController:UpdateRulesFeatureKey(self:_GetFeatureKey())
end

function s_CSM_SUIV2_StoreUI_MonthCard:OnDeActivateBySubPage()
  local MainController = self:GetMainUMGController()
  if MainController then
    MainController:ClearMountedGoodsList()
    MainController:UpdateNavigationState(0, false)
    MainController:UpdateRulesFeatureKey(nil)
  end
  self.CurSubStoreID = nil
end

function s_CSM_SUIV2_StoreUI_MonthCard:RequestStoreData()
end

function s_CSM_SUIV2_StoreUI_MonthCard:_GetFeatureKey()
  local FeatureInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_FeatureInfoTable, MONTH_CARD_RULE_ID)
  if FeatureInfo then
    return FeatureInfo.FeatureKey
  end
end

return s_CSM_SUIV2_StoreUI_MonthCard
