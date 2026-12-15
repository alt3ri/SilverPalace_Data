local s_BW_HSUI_HuntSettlementUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_HSUI_HuntSettlementUI:OnConstruct(waitingList)
end

function s_BW_HSUI_HuntSettlementUI:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.HuntSettlementUI,
    AudioID = 0,
    WidgetName = "UMG_HuntFlowUI_Settlement"
  })
end

function s_BW_HSUI_HuntSettlementUI:GetIsRewardSettlement()
  return self.IsRewardSettlement
end

function s_BW_HSUI_HuntSettlementUI:OnSystemFunctionActive(Params)
  local Params = Params.ActiveParams.Normal
  if not Params then
    _SP.Logger.LogError("[s_BW_HSUI_HuntSettlementUI] OnSystemFunctionActive: Params is nil")
    return
  end
  self.HuntSettlementInfo = Params
  if 5 == Params.HuntSettlementType then
    self.ViewModel:OpenWidget("UMG_HuntFlowUI_KillBossAvatar")
    self.IsRewardSettlement = true
    return
  end
  self.IsRewardSettlement = false
  self.ViewModel:OpenWidget("UMG_HuntFlowUI_Settlement")
end

function s_BW_HSUI_HuntSettlementUI:GetHuntSettlementInfo()
  return self.HuntSettlementInfo
end

function s_BW_HSUI_HuntSettlementUI:ShowBossReward()
  self.ViewModel:CloseWidget("UMG_HuntFlowUI_KillBossAvatar")
  self.ViewModel:OpenWidget("UMG_HuntFlowUI_Settlement")
end

function s_BW_HSUI_HuntSettlementUI:OnSystemFunctionDeActive(Params)
  _SP.Logger.Log("[s_BW_HSUI_HuntSettlementUI] OnSystemFunctionDeActive")
  self.ViewModel:CloseWidget("UMG_HuntFlowUI_Settlement")
end

function s_BW_HSUI_HuntSettlementUI:TryExitSystem()
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem()
  end
end

function s_BW_HSUI_HuntSettlementUI:OnInitializeNetworkData(waitingList)
end

function s_BW_HSUI_HuntSettlementUI:OnActive()
end

function s_BW_HSUI_HuntSettlementUI:OnClear(waitingList)
end

function s_BW_HSUI_HuntSettlementUI:OnUnInitialize()
end

return s_BW_HSUI_HuntSettlementUI
