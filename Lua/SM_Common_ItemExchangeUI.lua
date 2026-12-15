local SM_Common_ItemExchangeUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_ItemExchangeUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ItemExchangeUI/SMC_Common_ItemExchangeUI"):New()
SM_Common_ItemExchangeUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ItemExchangeUI/SL_Common_ItemExchangeUI"):New()

function SM_Common_ItemExchangeUI:OnConstruct(MainModuleConfig)
  self.SingleExchangeSystem = self:GetSubModuleSystem("SingleExchange")
  self.MultiExchangeSystem = self:GetSubModuleSystem("MultiExchange")
  self.TreasuresPurchaseSystem = self:GetSubModuleSystem("TreasuresPurchase")
  self._active_system = nil
end

function SM_Common_ItemExchangeUI:OnInitialize(MainModuleConfig)
  self.ItemTableReaderModule = self:GetOtherSubModule("ItemTableReader")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.ItemExchangeModule = self:GetOtherSubModule("ItemExchange")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ItemExchange,
    WidgetName = "UMG_Common_Popup_ItemExchange"
  })
end

function SM_Common_ItemExchangeUI:OnUnInitialize()
  self.SingleExchangeSystem = nil
  self.MultiExchangeSystem = nil
  self.TreasuresPurchaseSystem = nil
  self.ItemTableReaderModule = nil
  self.PlayerDetailDataModule = nil
  self.ItemExchangeModule = nil
  self.PopupModule = nil
  self.HandleProxy = nil
end

function SM_Common_ItemExchangeUI:ShowMultiItemExchangePopup(args, LuaObj, LuaFunc)
  local item_exchange_module = self:GetOtherSubModule("ItemExchange")
  if nil == item_exchange_module then
    return false
  end
  return item_exchange_module:ShowMultiItemExchangePopupByRequirements(args, LuaObj, LuaFunc)
end

function SM_Common_ItemExchangeUI:IsCanUseExchangePopup(args)
  local item_exchange_module = self:GetOtherSubModule("ItemExchange")
  if nil == item_exchange_module then
    return false
  end
  return item_exchange_module:HasRecipe(args)
end

function SM_Common_ItemExchangeUI:GetHandleProxy()
  return self.HandleProxy
end

function SM_Common_ItemExchangeUI:GetWidgetLuaObject(WidgetName)
  local view_model = self:GetViewModel()
  if nil == view_model then
    return nil
  end
  return view_model:GetWidgetLuaObject(WidgetName)
end

function SM_Common_ItemExchangeUI:OnSystemFunctionActiveFinish()
  local handle_proxy = self:GetHandleProxy()
  if nil ~= handle_proxy then
    handle_proxy:OnSystemFunctionActiveFinish()
  end
end

function SM_Common_ItemExchangeUI:OnSystemFunctionActive(Params, SystemFunctionType)
  local active_params = Params and Params.ActiveParams or {}
  if active_params.Single ~= nil or nil ~= active_params.ItemExchange then
    self._active_system = self.SingleExchangeSystem
  elseif nil ~= active_params.Multi then
    self._active_system = self.MultiExchangeSystem
  elseif nil ~= active_params.SingleExchange then
    self._active_system = self.TreasuresPurchaseSystem
  end
  if nil ~= self._active_system then
    self._active_system:OnSystemFunctionActive(Params)
    return
  end
  _SP.Logger.LogWarn("SM_Common_ItemExchangeUI:OnSystemFunctionActive: unsupported SystemReason")
  self:OnSystemFunctionActiveFinish()
  self:TryExitSystem()
end

function SM_Common_ItemExchangeUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self._active_system ~= nil then
    self._active_system:OnSystemFunctionDeActive(Params)
  end
  self._active_system = nil
end

function SM_Common_ItemExchangeUI:TryExitSystem(DeActiveReason, DeActiveParams)
  local handle_proxy = self:GetHandleProxy()
  if nil == handle_proxy then
    return false
  end
  return handle_proxy:TryExitSystem(DeActiveReason, DeActiveParams)
end

return SM_Common_ItemExchangeUI
