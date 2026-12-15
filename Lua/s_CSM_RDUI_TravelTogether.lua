local s_CSM_RDUI_TravelTogether = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RDUI_TravelTogether:OnConstruct()
end

function s_CSM_RDUI_TravelTogether:OnInitialize()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.RomanticDateUI
  })
  self.SwitcherHandle = nil
end

function s_CSM_RDUI_TravelTogether:OnUnInitialize()
  if self.SwitcherHandle ~= nil then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
  self.HandleProxy = nil
end

function s_CSM_RDUI_TravelTogether:OnActive()
  _SP.Logger.LogFormat("[TravelTogetherUI] s_CSM_RDUI_TravelTogether:OnActive")
end

function s_CSM_RDUI_TravelTogether:OnClear(WaitingList)
  _SP.Logger.LogFormat("[TravelTogetherUI] s_CSM_RDUI_TravelTogether:OnClear")
end

function s_CSM_RDUI_TravelTogether:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  local RomanticDate = self:GetOtherSubModule("RomanticDate")
  if RomanticDate then
    local RomanticDateFlowState = RomanticDate:GetRomanticDateFlowState()
    if RomanticDateFlowState > RomanticDate.SubModuleConfig.RomanticDateFlowState.ReqExit then
      return
    end
  end
  self.ParentSubModule:GetViewModel():OpenWidget("SubModule_AffinityU_Travel_Together_Tips")
end

function s_CSM_RDUI_TravelTogether:OnSystemFunctionDeActive(Params)
  _SP.Logger.LogFormat("[TravelTogetherUI] s_CSM_RDUI_TravelTogether:OnSystemFunctionDeActive")
  self.ParentSubModule:GetViewModel():CloseWidget("SubModule_AffinityU_Travel_Together_Tips")
  self.SwitcherHandle = nil
end

function s_CSM_RDUI_TravelTogether:ExitTravelTogetherUI()
  _SP.Logger.LogFormat("[TravelTogetherUI] s_CSM_RDUI_TravelTogether:ExitTravelTogetherUI")
  if self.SwitcherHandle ~= nil then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  else
    _SP.Logger.LogWarn("[TravelTogetherUI] s_CSM_RDUI_TravelTogether:ExitTravelTogetherUI SwitcherHandle is nil")
  end
end

return s_CSM_RDUI_TravelTogether
