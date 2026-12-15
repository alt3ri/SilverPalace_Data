local s_CSM_IEUI_SingleExchange = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_IEUI_SingleExchange:OnConstruct(waitingList)
end

function s_CSM_IEUI_SingleExchange:OnInitialize(waitingList)
end

function s_CSM_IEUI_SingleExchange:OnInitializeNetworkData(waitingList)
end

function s_CSM_IEUI_SingleExchange:OnActive()
end

function s_CSM_IEUI_SingleExchange:OnClear(waitingList)
end

function s_CSM_IEUI_SingleExchange:OnUnInitialize()
end

function s_CSM_IEUI_SingleExchange:OnSystemFunctionActive(Params)
  local active_params = Params and Params.ActiveParams or {}
  local single_params = active_params.Single or active_params.ItemExchange
  if nil == single_params then
    _SP.Logger.LogWarn("s_CSM_IEUI_SingleExchange:OnSystemFunctionActive: Single params are nil")
    self.ParentSubModule:OnSystemFunctionActiveFinish()
    self.ParentSubModule:TryExitSystem()
    return
  end
  self.ParentSubModule:OpenWidget("UMG_Common_Popup_ItemExchange")
  local controller = self.ParentSubModule:GetWidgetLuaObject("UMG_Common_Popup_ItemExchange")
  if nil == controller then
    _SP.Logger.LogError("s_CSM_IEUI_SingleExchange:OnSystemFunctionActive: widget is nil")
    self.ParentSubModule:OnSystemFunctionActiveFinish()
    self.ParentSubModule:TryExitSystem()
    return
  end
  controller:InitData({
    SwitcherHandle = Params and Params.SwitcherHandle or nil,
    ActiveParams = {ItemExchange = single_params}
  })
  self.ParentSubModule:OnSystemFunctionActiveFinish()
end

function s_CSM_IEUI_SingleExchange:OnSystemFunctionDeActive()
  self.ParentSubModule:CloseWidget("UMG_Common_Popup_ItemExchange")
end

return s_CSM_IEUI_SingleExchange
