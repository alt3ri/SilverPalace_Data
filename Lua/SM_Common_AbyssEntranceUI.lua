local SM_Common_AbyssEntranceUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_AbyssEntranceUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AbyssEntranceUI/SMC_Common_AbyssEntranceUI"):New()
SM_Common_AbyssEntranceUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AbyssEntranceUI/SL_Common_AbyssEntranceUI"):New()

function SM_Common_AbyssEntranceUI:OnConstruct(MainModuleConfig, WaitingList)
  local AbyssSystemModule = self:GetOtherSubModule("AbyssSystem")
  if AbyssSystemModule then
    AbyssSystemModule:InitNetData(WaitingList)
  else
    _SP.Logger.LogWarn("SM_Common_AbyssEntranceUI:OnSystemFunctionLoad - AbyssSystemModule is nil")
  end
end

function SM_Common_AbyssEntranceUI:OnInitialize(MainModuleConfig)
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.AbyssEntrance,
    WidgetName = "UMG_AbyssEntranceUI_Entrance"
  })
  self.IconLoader = _SP.UIManager:CreateIconLoader("AbyssEntranceUI")
end

function SM_Common_AbyssEntranceUI:OnUnInitialize()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function SM_Common_AbyssEntranceUI:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
  local AbyssModule = self:GetOtherSubModule("AbyssSystem")
  if not AbyssModule then
    _SP.Logger.LogWarn("SM_Common_AbyssEntranceUI:OnSystemFunctionLoad - AbyssModule is nil")
    self:TryExitSystem()
    return
  end
  local bAbyssNetDataReady = AbyssModule:IsNetDataReady()
  if not bAbyssNetDataReady then
    _SP.Logger.LogWarn("SM_Common_AbyssEntranceUI:OnSystemFunctionLoad - AbyssNetData is not ready")
    self:TryExitSystem()
    return
  end
end

function SM_Common_AbyssEntranceUI:OnSystemFunctionActive(Params, SystemFunctionType)
  local AbyssEntranceMainSystem = self:GetSubModuleSystem("AbyssEntranceUIMain")
  if AbyssEntranceMainSystem then
    AbyssEntranceMainSystem:SetAbyssEntranceParams(Params)
    AbyssEntranceMainSystem:BuildAbyssEntranceUIData()
    if Params.SwitcherParams then
      AbyssEntranceMainSystem:SetSelectedEntranceLayerIndex(Params.SwitcherParams.SelectedEntranceLayerIndex)
      AbyssEntranceMainSystem:SetAbyssID(Params.SwitcherParams.SelectedAbyssID)
    end
    if not AbyssEntranceMainSystem:GetCurrAbyssEntranceUIData() then
      _SP.Logger.LogWarn("SM_Common_AbyssEntranceUI:OnSystemFunctionActive - active abyss data is missing")
      self:TryExitSystem()
      return
    end
    self:OpenWidget("UMG_AbyssEntranceUI_Entrance")
    self:TrackOnOpen()
  end
end

function SM_Common_AbyssEntranceUI:_OnConfirmClick()
  local AbyssSystemModule = self:GetOtherSubModule("AbyssSystem")
  if AbyssSystemModule then
    local SnapShot = AbyssSystemModule:GetAbyssSnapShot()
    if SnapShot then
      AbyssSystemModule:ReqEnterAbyss(SnapShot[1], SnapShot[2], SnapShot[3] + 1)
    end
  end
end

function SM_Common_AbyssEntranceUI:_OnCancelClick()
  local AbyssSystemModule = self:GetOtherSubModule("AbyssSystem")
  if AbyssSystemModule then
    AbyssSystemModule:ReqGiveUpProgress()
  end
end

function SM_Common_AbyssEntranceUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self.HandleProxy then
    local AbyssEntranceMainSystem = self:GetSubModuleSystem("AbyssEntranceUIMain")
    if AbyssEntranceMainSystem then
      self.HandleProxy:SetSwitcherParams(SystemFunctionType, {
        SelectedEntranceLayerIndex = AbyssEntranceMainSystem:GetSelectedEntranceLayerIndex(),
        SelectedAbyssID = AbyssEntranceMainSystem:GetAbyssID()
      })
    end
    self:TrackOnClose()
  end
  self:CloseWidget("UMG_AbyssEntranceUI_Entrance")
end

function SM_Common_AbyssEntranceUI:NeedAutoTickSystem()
  return true
end

function SM_Common_AbyssEntranceUI:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:SetSwitcherParams(self.HandleProxy.FunctionHandleParam.SystemFunctionType, nil)
    self.HandleProxy:TryExitSystem()
  end
end

function SM_Common_AbyssEntranceUI:TrackOnOpen()
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("Abyss")
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Abyss, _SP.TrackSystem.Config.SubCategoryType.Battle_Interface_Enter, event_data)
end

function SM_Common_AbyssEntranceUI:TrackOnClose()
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("Abyss")
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Abyss, _SP.TrackSystem.Config.SubCategoryType.Battle_Interface_Leave, event_data)
end

return SM_Common_AbyssEntranceUI
