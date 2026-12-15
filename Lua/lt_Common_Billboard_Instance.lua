local lt_Common_Billboard_Instance = _SP.MakeClass("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_FunctionalNPC_InstanceBase")
lt_Common_Billboard_Instance.StateType = {
  FocusOutFlag = 1,
  FocusOnFlag = 2,
  OutOfCD = 3,
  InRange_Street = 1,
  LoadWidgetComplete = 2
}
lt_Common_Billboard_Instance.BillboardStyle = {
  Newspaper = 1,
  Item = 2,
  Street = 3
}
lt_Common_Billboard_Instance.EDisableReason = {
  None = 0,
  SystemControl = 1,
  Observe = 2,
  InBattle = 4,
  Deactivate = 8
}

function lt_Common_Billboard_Instance:Construct()
  self.BillboardWidgetID = nil
  self.FocusWidgetID = nil
  self.NextState = nil
  self.DisableReasonValue = self.EDisableReason.None
end

function lt_Common_Billboard_Instance:Activate()
end

function lt_Common_Billboard_Instance:ProcessVisibility()
  if self.bVisible and self.InteractingObjectHandle then
    self.InteractingObjectHandle:ResetToStartState()
  end
  self:SetDisableShowReason(lt_Common_Billboard_Instance.EDisableReason.Deactivate, not self.bVisible)
end

function lt_Common_Billboard_Instance:Deactivate()
end

function lt_Common_Billboard_Instance:OnInteractingObjectLoadOver(ID)
  self.InteractingObjectHandle.Delegate_OnInteractingSurveyStateChange:Bind(self, self.OnSurveyStateChanged)
end

function lt_Common_Billboard_Instance:Destroy()
  if self.InstanceData.ID ~= nil and nil ~= self.ParentSystem.BillboardTickList[self.InstanceData.ID] then
    self.ParentSystem.BillboardTickList[self.InstanceData.ID] = nil
  end
  if nil ~= self.InteractingObjectHandle then
    self.InteractingObjectHandle.Delegate_OnInteractingSurveyStateChange:UnBind()
  end
  self.NextState = nil
  self:HiddenBillboardWidget()
  self:HidePointWidget()
  self:Destroy_Base()
end

function lt_Common_Billboard_Instance:RefreshWidgetShow()
  if self.TemplateData == nil then
    _SP.Logger.LogWarn(string.format("lt_Common_Billboard_Instance:RefreshWidgetShow, self.TemplateData is nil"))
    return
  end
  if nil == self.NextState or self:IsDisableShow() then
    return
  end
  if self:IsStreetStyle() then
    if self.NextState == lt_Common_Billboard_Instance.StateType.LoadWidgetComplete then
      self:HiddenBillboardWidget()
    elseif self.NextState == lt_Common_Billboard_Instance.StateType.InRange_Street then
      self:ShowBillboardWidget()
    end
  else
    if self.NextState == lt_Common_Billboard_Instance.StateType.FocusOnFlag then
      self:ShowBillboardWidget()
    else
      self:HiddenBillboardWidget()
    end
    if self.NextState == lt_Common_Billboard_Instance.StateType.FocusOutFlag or self.NextState == lt_Common_Billboard_Instance.StateType.OutOfCD then
      self:ShowPointWidget()
    else
      self:HidePointWidget()
    end
  end
end

function lt_Common_Billboard_Instance:ShowPointWidget()
  if self.FocusWidgetID ~= nil then
    return
  end
  if self:IsStreetStyle() then
    return
  end
  local SceneWidgetSubModule = self.ParentSystem:GetOtherSubModule("SceneWidgetManager")
  if nil == SceneWidgetSubModule then
    _SP.Logger.LogError("lt_Common_Billboard_Instance:ShowPointWidget, SceneWidgetSubModule is nil")
    return
  end
  self.FocusWidgetID = SceneWidgetSubModule:CreateSceneWidget(20, UE.ESPActorType.e_at_Interacting, self.InteractingObjectHandle.InteractingObjectInstanceID)
end

function lt_Common_Billboard_Instance:HidePointWidget()
  if self.FocusWidgetID == nil then
    return
  end
  if self:IsStreetStyle() then
    return
  end
  local SceneWidgetSubModule = self.ParentSystem:GetOtherSubModule("SceneWidgetManager")
  if nil == SceneWidgetSubModule then
    _SP.Logger.LogError("lt_Common_Billboard_Instance:HidePointWidget, SceneWidgetSubModule is nil")
    return
  end
  SceneWidgetSubModule:RequestDestroySceneWidget(self.FocusWidgetID)
  self.FocusWidgetID = nil
end

function lt_Common_Billboard_Instance:ShowBillboardWidget()
  if self.BillboardWidgetID ~= nil then
    return
  end
  local SceneWidgetSubModule = self.ParentSystem:GetOtherSubModule("SceneWidgetManager")
  if nil == SceneWidgetSubModule then
    _SP.Logger.LogError("lt_Common_Billboard_Instance:ShowBillboardWidget, SceneWidgetSubModule is nil")
    return
  end
  local WidgetTypeID = self:IsStreetStyle() and 22 or 21
  self.BillboardWidgetID = SceneWidgetSubModule:CreateSceneWidget(WidgetTypeID, UE.ESPActorType.e_at_Interacting, self.InteractingObjectHandle.InteractingObjectInstanceID)
  self.FunctionalNPCSystem:AddToInstanceBySceneWidgetCompID(self.BillboardWidgetID, self)
end

function lt_Common_Billboard_Instance:HiddenBillboardWidget()
  if self.BillboardWidgetID == nil then
    return
  end
  local SceneWidgetSubModule = self.ParentSystem:GetOtherSubModule("SceneWidgetManager")
  if nil == SceneWidgetSubModule then
    _SP.Logger.LogError("lt_Common_Billboard_Instance:HiddenBillboardWidget, SceneWidgetSubModule is nil")
    return
  end
  SceneWidgetSubModule:RequestDestroySceneWidget(self.BillboardWidgetID)
  self.FunctionalNPCSystem:RemoveInstanceBySceneWidgetCompID(self.BillboardWidgetID)
  self.BillboardWidgetID = nil
end

function lt_Common_Billboard_Instance:OnInteractingObjectStateChange(ID, LastState, CurrentState)
  if self.ParentSystem.ParentSubModule.SubSystems.FunctionalNPC.FunctionalNPCStateChangeDelegateList[self.InstanceData.ID] ~= nil then
    self.ParentSystem.ParentSubModule.SubSystems.FunctionalNPC.FunctionalNPCStateChangeDelegateList[self.InstanceData.ID]:Broadcast(LastState, CurrentState)
  end
  self.NextState = CurrentState
  self.ParentSystem.BillboardTickList[self.InstanceData.ID] = self
end

function lt_Common_Billboard_Instance:IsStreetStyle()
  return self.TemplateData.Style == lt_Common_Billboard_Instance.BillboardStyle.Street
end

function lt_Common_Billboard_Instance:IsDisableShow()
  return self.DisableReasonValue ~= lt_Common_Billboard_Instance.EDisableReason.None
end

function lt_Common_Billboard_Instance:SetDisableShowReason(InDisableReason, bAddOrRemove)
  local bDisableShowOld = self:IsDisableShow()
  if bAddOrRemove then
    self.DisableReasonValue = self.DisableReasonValue | InDisableReason
  else
    self.DisableReasonValue = self.DisableReasonValue & ~InDisableReason
  end
  local bDisableShowNow = self:IsDisableShow()
  if bDisableShowNow ~= bDisableShowOld then
    if self:IsDisableShow() then
      self:HiddenBillboardWidget()
      self:HidePointWidget()
    else
      self:RefreshWidgetShow()
    end
  end
end

function lt_Common_Billboard_Instance:OnSurveyStateChanged(InteractingObjectInstanceID, LastSurveyType, CurSurveyType)
  self.ParentSystem:NotifySurveyStateChange(self, LastSurveyType, CurSurveyType)
end

return lt_Common_Billboard_Instance
