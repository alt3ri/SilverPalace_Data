local lt_Common_Observeboard_Instance = _SP.MakeClass("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_FunctionalNPC_InstanceBase")
lt_Common_Observeboard_Instance.StateType = {
  FocusOutFlag = 1,
  FocusOnFlag = 2,
  OutOfCD = 3
}
lt_Common_Observeboard_Instance.WidgetType = {ObserveboardPoint = 29, ObserveboardPanel = 30}
lt_Common_Observeboard_Instance.EDisableReason = {
  None = 0,
  SystemControl = 1,
  Observe = 2,
  InBattle = 4,
  Lock = 8
}

function lt_Common_Observeboard_Instance:Construct()
  self.ObserveboardWidgetID = nil
  self.FocusWidgetID = nil
  self.CurrentState = nil
  self.DisableReasonValue = self.EDisableReason.None
  self.UrbanMemory = self.ParentSystem:GetOtherSubModule("UrbanMemory")
  if nil == self.UrbanMemory then
    _SP.Logger.LogError("UrbanMemory is nil")
    return
  end
end

function lt_Common_Observeboard_Instance:Activate()
end

function lt_Common_Observeboard_Instance:Deactivate()
end

function lt_Common_Observeboard_Instance:OnInteractingObjectLoadOver(ID)
  self.InteractingObjectHandle.Delegate_OnInteractingSurveyStateChange:Bind(self, self.OnSurveyStateChanged)
end

function lt_Common_Observeboard_Instance:Destroy()
  if self.InstanceData.ID ~= nil and nil ~= self.ParentSystem.ObserveboardTickList[self.InstanceData.ID] then
    self.ParentSystem.ObserveboardTickList[self.InstanceData.ID] = nil
  end
  if nil ~= self.InteractingObjectHandle then
    self.InteractingObjectHandle.Delegate_OnInteractingSurveyStateChange:UnBind()
  end
  self.CurrentState = nil
  self:HiddenObserveboardWidget()
  self:HidePointWidget()
  self:Destroy_Base()
end

function lt_Common_Observeboard_Instance:RefreshWidgetShow()
  if self.TemplateData == nil then
    _SP.Logger.LogWarn(string.format("lt_Common_Observeboard_Instance:RefreshWidgetShow, self.TemplateData is nil"))
    return
  end
  if nil == self.CurrentState or self:IsDisableShow() then
    return
  end
  if self.CurrentState == lt_Common_Observeboard_Instance.StateType.FocusOnFlag then
    self.UrbanMemory:ObserveCollectionByID(self:GetTemplateID())
    self:ShowObserveboardWidget()
  else
    self:HiddenObserveboardWidget()
  end
  if self.CurrentState == lt_Common_Observeboard_Instance.StateType.FocusOutFlag or self.CurrentState == lt_Common_Observeboard_Instance.StateType.OutOfCD then
    self:ShowPointWidget()
  else
    self:HidePointWidget()
  end
end

function lt_Common_Observeboard_Instance:ShowPointWidget()
  if self.FocusWidgetID ~= nil then
    return
  end
  local SceneWidgetSubModule = self.ParentSystem:GetOtherSubModule("SceneWidgetManager")
  if nil == SceneWidgetSubModule then
    _SP.Logger.LogError("lt_Common_Observeboard_Instance:ShowPointWidget, SceneWidgetSubModule is nil")
    return
  end
  self.FocusWidgetID = SceneWidgetSubModule:CreateSceneWidget(lt_Common_Observeboard_Instance.WidgetType.ObserveboardPoint, UE.ESPActorType.e_at_Interacting, self.InteractingObjectHandle.InteractingObjectInstanceID)
  self.FunctionalNPCSystem:AddToInstanceBySceneWidgetCompID(self.FocusWidgetID, self)
end

function lt_Common_Observeboard_Instance:HidePointWidget()
  if self.FocusWidgetID == nil then
    return
  end
  local SceneWidgetSubModule = self.ParentSystem:GetOtherSubModule("SceneWidgetManager")
  if nil == SceneWidgetSubModule then
    _SP.Logger.LogError("lt_Common_Observeboard_Instance:HidePointWidget, SceneWidgetSubModule is nil")
    return
  end
  SceneWidgetSubModule:RequestDestroySceneWidget(self.FocusWidgetID)
  self.FocusWidgetID = nil
end

function lt_Common_Observeboard_Instance:ShowObserveboardWidget()
  if self.ObserveboardWidgetID ~= nil then
    return
  end
  local SceneWidgetSubModule = self.ParentSystem:GetOtherSubModule("SceneWidgetManager")
  if nil == SceneWidgetSubModule then
    _SP.Logger.LogError("lt_Common_Observeboard_Instance:ShowObserveboardWidget, SceneWidgetSubModule is nil")
    return
  end
  self.ObserveboardWidgetID = SceneWidgetSubModule:CreateSceneWidget(lt_Common_Observeboard_Instance.WidgetType.ObserveboardPanel, UE.ESPActorType.e_at_Interacting, self.InteractingObjectHandle.InteractingObjectInstanceID)
  self.FunctionalNPCSystem:AddToInstanceBySceneWidgetCompID(self.ObserveboardWidgetID, self)
end

function lt_Common_Observeboard_Instance:HiddenObserveboardWidget()
  if self.ObserveboardWidgetID == nil then
    return
  end
  local SceneWidgetSubModule = self.ParentSystem:GetOtherSubModule("SceneWidgetManager")
  if nil == SceneWidgetSubModule then
    _SP.Logger.LogError("lt_Common_Observeboard_Instance:HiddenObserveboardWidget, SceneWidgetSubModule is nil")
    return
  end
  SceneWidgetSubModule:RequestDestroySceneWidget(self.ObserveboardWidgetID)
  self.FunctionalNPCSystem:RemoveInstanceBySceneWidgetCompID(self.ObserveboardWidgetID)
  self.ObserveboardWidgetID = nil
end

function lt_Common_Observeboard_Instance:OnInteractingObjectStateChange(ID, LastState, CurrentState)
  if self.ParentSystem.ParentSubModule.SubSystems.FunctionalNPC.FunctionalNPCStateChangeDelegateList[self.InstanceData.ID] ~= nil then
    self.ParentSystem.ParentSubModule.SubSystems.FunctionalNPC.FunctionalNPCStateChangeDelegateList[self.InstanceData.ID]:Broadcast(LastState, CurrentState)
  end
  self.CurrentState = CurrentState
  self.ParentSystem.ObserveboardTickList[self.InstanceData.ID] = self
end

function lt_Common_Observeboard_Instance:IsDisableShow()
  return self.DisableReasonValue ~= lt_Common_Observeboard_Instance.EDisableReason.None
end

function lt_Common_Observeboard_Instance:SetDisableShowReason(InDisableReason, bAddOrRemove)
  local bDisableShowOld = self:IsDisableShow()
  if bAddOrRemove then
    self.DisableReasonValue = self.DisableReasonValue | InDisableReason
  else
    self.DisableReasonValue = self.DisableReasonValue & ~InDisableReason
  end
  local bDisableShowNow = self:IsDisableShow()
  if bDisableShowNow ~= bDisableShowOld then
    if self:IsDisableShow() then
      self:HiddenObserveboardWidget()
      self:HidePointWidget()
    else
      self:RefreshWidgetShow()
    end
  end
end

function lt_Common_Observeboard_Instance:GetShouldSetMapTag()
  return self.ParentSystem:GetShouldSetMapTag(self.TemplateData.ID)
end

function lt_Common_Observeboard_Instance:OnSurveyStateChanged(InteractingObjectInstanceID, LastSurveyType, CurSurveyType)
  self.ParentSystem:NotifySurveyStateChange(self, LastSurveyType, CurSurveyType)
end

return lt_Common_Observeboard_Instance
