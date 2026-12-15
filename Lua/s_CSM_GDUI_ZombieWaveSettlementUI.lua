local s_CSM_GDUI_ZombieWaveSettlementUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GDUI_ZombieWaveSettlementUI:OnConstruct(waitingList)
end

function s_CSM_GDUI_ZombieWaveSettlementUI:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ZombieWaveSettlementUI,
    AudioID = 0,
    WidgetName = "UMG_SettlementUI"
  })
  self.Delegate_InitSettleData = _SP.DeclarationUtil.LuaDelegate()
end

function s_CSM_GDUI_ZombieWaveSettlementUI:OnUnInitialize()
  self.HandleProxy = nil
end

function s_CSM_GDUI_ZombieWaveSettlementUI:OnSystemFunctionActive(Params)
  _SP.Logger.Log("s_CSM_GDUI_ZombieWaveSettlementUI:OnSystemFunctionActive")
  local ParamsVars = Params.ActiveParams.active_reason
  if ParamsVars then
    self.Delegate_InitSettleData:ExecuteIfBind(ParamsVars[1], ParamsVars[2], ParamsVars[3], ParamsVars[4], ParamsVars[5], ParamsVars[6], ParamsVars[7])
  else
    _SP.Logger.LogError("s_CSM_GDUI_ZombieWaveSettlementUI:OnSystemFuncActive ParamsVars is nil")
  end
end

function s_CSM_GDUI_ZombieWaveSettlementUI:CloseThisWidget()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

return s_CSM_GDUI_ZombieWaveSettlementUI
