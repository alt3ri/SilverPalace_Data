local s_CSM_IEUI_TreasuresPurchase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_IEUI_TreasuresPurchase:OnConstruct(waitingList)
end

function s_CSM_IEUI_TreasuresPurchase:OnInitialize(waitingList)
end

function s_CSM_IEUI_TreasuresPurchase:OnInitializeNetworkData(waitingList)
end

function s_CSM_IEUI_TreasuresPurchase:OnActive()
end

function s_CSM_IEUI_TreasuresPurchase:OnClear(waitingList)
end

function s_CSM_IEUI_TreasuresPurchase:OnUnInitialize()
end

function s_CSM_IEUI_TreasuresPurchase:OnSystemFunctionActive(Params)
  local active_params = Params and Params.ActiveParams or {}
  local single_exchange_params = active_params.SingleExchange
  if nil == single_exchange_params then
    _SP.Logger.LogWarn("s_CSM_IEUI_TreasuresPurchase:OnSystemFunctionActive: SingleExchange params are nil")
    self.ParentSubModule:OnSystemFunctionActiveFinish()
    self.ParentSubModule:TryExitSystem()
    return
  end
  self.ParentSubModule:OpenWidget("UMG_Common_Popup_TreasuresPurchase")
  local Controller = self.ParentSubModule:GetWidgetLuaObject("UMG_Common_Popup_TreasuresPurchase")
  if nil == Controller then
    _SP.Logger.LogError("s_CSM_IEUI_TreasuresPurchase:OnSystemFunctionActive: widget is nil")
    self.ParentSubModule:OnSystemFunctionActiveFinish()
    self.ParentSubModule:TryExitSystem()
    return
  end
  Controller:InitData({
    SwitcherHandle = Params and Params.SwitcherHandle or nil,
    ActiveParams = {SingleExchange = single_exchange_params}
  })
  self.ParentSubModule:OnSystemFunctionActiveFinish()
end

function s_CSM_IEUI_TreasuresPurchase:OnSystemFunctionDeActive()
  self.ParentSubModule:CloseWidget("UMG_Common_Popup_TreasuresPurchase")
end

return s_CSM_IEUI_TreasuresPurchase
