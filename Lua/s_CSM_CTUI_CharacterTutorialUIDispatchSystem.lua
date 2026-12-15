local s_CSM_CTUI_CharacterTutorialUIDispatchSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CTUI_CharacterTutorialUIDispatchSystem:OnConstruct()
  self.UIGuideStopDelegateRegisterId = nil
  self.ConfirmAndPauseStateChangedRegisterId = nil
  self.UIGuideStopDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.bPauseUIGuideEventListening = false
  self.CurrentUIGuideID = nil
  self.CurrentPendingUIGuideID = nil
end

function s_CSM_CTUI_CharacterTutorialUIDispatchSystem:OnInitialize()
  self:BindConfirmAndPause()
end

function s_CSM_CTUI_CharacterTutorialUIDispatchSystem:OnUnInitialize()
  self:UnBindUIGuideStopDelegate()
  self:UnRegisterUIGuideStopDelegate()
  if self.CurrentUIGuideID then
    self:StopUIGuide(self.CurrentUIGuideID)
  end
  self:ReleaseUIGuidePending()
  self:UnBindConfirmAndPause()
  self:PauseOrResumeUIGuideEventListening(false)
end

function s_CSM_CTUI_CharacterTutorialUIDispatchSystem:PauseOrResumeUIGuideEventListening(bPause)
  _SP.Logger.Log("s_CSM_CTUI_CharacterTutorialUIDispatchSystem:PauseGuideEventListening")
  local UIGuideModule = self.ParentSubModule:GetOtherSubModule("Guide")
  if not UIGuideModule then
    _SP.Logger.LogWarn("s_CSM_CTUI_CharacterTutorialUIDispatchSystem:PauseGuideEventListening - UIGuideModule is nil")
    return
  end
  if self.bPauseUIGuideEventListening == bPause then
    return
  end
  self.bPauseUIGuideEventListening = bPause
  _SP.Logger.Log("s_CSM_CTUI_CharacterTutorialUIDispatchSystem:PauseGuideEventListening:%s", tostring(bPause))
  if bPause then
    UIGuideModule:PauseEventListening("CharacterTutorial")
  else
    UIGuideModule:ResumeEventListening("CharacterTutorial")
  end
end

function s_CSM_CTUI_CharacterTutorialUIDispatchSystem:StartUIGuide(UIGuideID)
  _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUIDispatchSystem:StartUIGuide UIGuideID: %s", UIGuideID)
  local UIGuideModule = self.ParentSubModule:GetOtherSubModule("Guide")
  if not UIGuideModule then
    _SP.Logger.LogWarn("s_CSM_CTUI_CharacterTutorialUIDispatchSystem:StartUIGuide - UIGuideModule is nil")
    return
  end
  self:UnRegisterUIGuideStopDelegate()
  self.UIGuideStopDelegateRegisterId = UIGuideModule:RegisterGuideStopDelegate(self, self.OnGuideStop)
  self.CurrentUIGuideID = UIGuideID
  UIGuideModule:StartGuide(UIGuideID)
end

function s_CSM_CTUI_CharacterTutorialUIDispatchSystem:StopUIGuide(UIGuideID)
  _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUIDispatchSystem:StopUIGuide UIGuideID: %s", UIGuideID)
  local UIGuideModule = self.ParentSubModule:GetOtherSubModule("Guide")
  if not UIGuideModule then
    _SP.Logger.LogWarn("s_CSM_CTUI_CharacterTutorialUIDispatchSystem:StopUIGuide - UIGuideModule is nil")
    return false
  end
  local bStopSuccess = UIGuideModule:StopGuide(UIGuideID, _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal)
  if bStopSuccess and self.CurrentUIGuideID == UIGuideID then
    self.CurrentUIGuideID = nil
  end
  return bStopSuccess
end

function s_CSM_CTUI_CharacterTutorialUIDispatchSystem:IsUIGuideGuiding(UIGuideID)
  _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUIDispatchSystem:IsUIGuideGuiding UIGuideID: %s", UIGuideID)
  local UIGuideModule = self.ParentSubModule:GetOtherSubModule("Guide")
  if not UIGuideModule then
    _SP.Logger.LogWarn("s_CSM_CTUI_CharacterTutorialUIDispatchSystem:IsUIGuideGuiding - UIGuideModule is nil")
    return false
  end
  return UIGuideModule:IsGuiding(UIGuideID)
end

function s_CSM_CTUI_CharacterTutorialUIDispatchSystem:RequestUIGuidePending(UIGuideID)
  _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUIDispatchSystem:RequestUIGuidePending")
  if nil == UIGuideID then
    _SP.Logger.LogWarn("s_CSM_CTUI_CharacterTutorialUIDispatchSystem:RequestUIGuidePending - UIGuideID is nil")
    return
  end
  local UIGuideModule = self.ParentSubModule:GetOtherSubModule("Guide")
  if not UIGuideModule then
    _SP.Logger.LogWarn("s_CSM_CTUI_CharacterTutorialUIDispatchSystem:RequestUIGuidePending - UIGuideModule is nil")
    return
  end
  self.CurrentPendingUIGuideID = UIGuideID
  UIGuideModule:RequestGuidePermanentPending(UIGuideID, "CharacterTutorial")
end

function s_CSM_CTUI_CharacterTutorialUIDispatchSystem:ReleaseUIGuidePending()
  _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUIDispatchSystem:ReleaseUIGuidePending")
  if self.CurrentPendingUIGuideID == nil then
    _SP.Logger.Log("s_CSM_CTUI_CharacterTutorialUIDispatchSystem:ReleaseUIGuidePending - UIGuideID is nil")
    return
  end
  local UIGuideModule = self.ParentSubModule:GetOtherSubModule("Guide")
  if not UIGuideModule then
    _SP.Logger.LogWarn("s_CSM_CTUI_CharacterTutorialUIDispatchSystem:ReleaseUIGuidePending - UIGuideModule is nil")
    return
  end
  UIGuideModule:ReleaseGuidePermanentPending(self.CurrentPendingUIGuideID, "CharacterTutorial")
  self.CurrentPendingUIGuideID = nil
end

function s_CSM_CTUI_CharacterTutorialUIDispatchSystem:OnGuideStop(guide_id, reason, reason_param, step_type, guide_group_id)
  self:UnRegisterUIGuideStopDelegate()
  if self.CurrentUIGuideID == guide_id then
    self.CurrentUIGuideID = nil
  end
  self.UIGuideStopDelegate:ExecuteIfBind(guide_id)
end

function s_CSM_CTUI_CharacterTutorialUIDispatchSystem:UnRegisterUIGuideStopDelegate()
  if self.UIGuideStopDelegateRegisterId then
    local UIGuideModule = self.ParentSubModule:GetOtherSubModule("Guide")
    if UIGuideModule then
      UIGuideModule:UnRegisterGuideStopDelegate(self.UIGuideStopDelegateRegisterId)
    end
    self.UIGuideStopDelegateRegisterId = nil
  end
end

function s_CSM_CTUI_CharacterTutorialUIDispatchSystem:BindUIGuideStopDelegate(LuaObject, Callback)
  self.UIGuideStopDelegate:Bind(LuaObject, Callback)
end

function s_CSM_CTUI_CharacterTutorialUIDispatchSystem:UnBindUIGuideStopDelegate()
  self.UIGuideStopDelegate:UnBind()
end

function s_CSM_CTUI_CharacterTutorialUIDispatchSystem:BindConfirmAndPause()
  local ConfirmAndPauseModule = self.ParentSubModule:GetOtherSubModule("ConfirmAndPause")
  if ConfirmAndPauseModule and not self.ConfirmAndPauseStateChangedRegisterId then
    self.ConfirmAndPauseStateChangedRegisterId = ConfirmAndPauseModule:RegisterPauseFunction(self, self.OnPauseStateChanged)
  end
end

function s_CSM_CTUI_CharacterTutorialUIDispatchSystem:UnBindConfirmAndPause()
  local ConfirmAndPauseModule = self.ParentSubModule:GetOtherSubModule("ConfirmAndPause")
  if ConfirmAndPauseModule and self.ConfirmAndPauseStateChangedRegisterId then
    ConfirmAndPauseModule:UnregisterPauseFunction(self.ConfirmAndPauseStateChangedRegisterId)
    self.ConfirmAndPauseStateChangedRegisterId = nil
  end
end

function s_CSM_CTUI_CharacterTutorialUIDispatchSystem:OnPauseStateChanged(bPaused, PauseType)
  _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUIDispatchSystem:OnPauseStateChanged bPaused: %s, PauseType: %s", tostring(bPaused), tostring(PauseType))
  if bPaused then
    if self.CurrentUIGuideID == nil then
      return
    end
    self:RequestUIGuidePending(self.CurrentUIGuideID)
  else
    if nil == self.CurrentPendingUIGuideID then
      return
    end
    self:ReleaseUIGuidePending()
  end
end

return s_CSM_CTUI_CharacterTutorialUIDispatchSystem
