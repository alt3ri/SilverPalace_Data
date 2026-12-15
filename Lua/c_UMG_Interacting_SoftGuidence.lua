local c_UMG_Interacting_SoftGuidence = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/Controller/c_UMG_NavigationTrack_Base")

function c_UMG_Interacting_SoftGuidence:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Panel_MidDisabled_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_ActivatedDisabled_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Inactive_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_InactiveDisabled_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Point_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.NavigationUISystem = self.ParentSubModule:GetSubModuleSystem("NavigationUISystem")
  self.OnSoftGuidanceChangedRegisterID = nil
  self.bHidden = false
  self.bActivated = false
  self.CurrentInstanceID = self.PointID or -1
  self.CurrentState = nil
  self.LastState = nil
  self:InitWidget()
  self:RegisterInteractingDelegate()
end

function c_UMG_Interacting_SoftGuidence:OnUnInitialize()
end

function c_UMG_Interacting_SoftGuidence:OnShow()
end

function c_UMG_Interacting_SoftGuidence:OnHidden()
end

function c_UMG_Interacting_SoftGuidence:RegisterInteractingDelegate()
  local SM_BW_InteractingObject = self:GetOtherSubModule("InteractingObjectSubModule")
  if SM_BW_InteractingObject then
    self.CurrentState = SM_BW_InteractingObject:GetSoftGuidanceState(self.CurrentInstanceID)
    self.OnSoftGuidanceChangedRegisterID = SM_BW_InteractingObject:RegisterSoftGuidanceStateChange(self, self.OnSoftGuidanceChanged)
    local UIActionSystem = SM_BW_InteractingObject:GetSubModuleSystem("UIActionSystem")
    if UIActionSystem then
      self.bActivated = UIActionSystem:IsUIActionInstanceIDCurrentSelected(self.CurrentInstanceID)
      self.OnSelectUIActionRegisterID = UIActionSystem:BindOnSelectUIAction(self, self.OnSelectUIAction)
    end
    self:UpdateUIByCurrentState()
  end
end

function c_UMG_Interacting_SoftGuidence:UnRegisterInteractingDelegate()
  local SM_BW_InteractingObject = self:GetOtherSubModule("InteractingObjectSubModule")
  if SM_BW_InteractingObject and self.OnSoftGuidanceChangedRegisterID then
    SM_BW_InteractingObject:UnRegisterSoftGuidanceStateChange(self.OnSoftGuidanceChangedRegisterID)
    local UIActionSystem = SM_BW_InteractingObject:GetSubModuleSystem("UIActionSystem")
    if UIActionSystem and self.OnSelectUIActionRegisterID then
      self.OnSelectUIActionRegisterID = UIActionSystem:UnBindOnSelectUIAction(self.OnSelectUIActionRegisterID)
    end
  end
end

function c_UMG_Interacting_SoftGuidence:OnSelectUIAction(HandleID, InteractingInstanceID)
  if self.bHidden then
    return
  end
  local SM_BW_InteractingObject = self:GetOtherSubModule("InteractingObjectSubModule")
  if not SM_BW_InteractingObject then
    return
  end
  local NewActivated = InteractingInstanceID == self.CurrentInstanceID
  if NewActivated == self.bActivated then
    return
  end
  self.bActivated = NewActivated
  local CurrentInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 3 ~= CurrentInputDevice then
    if self.bActivated then
      self:SetWidgetLuaBindingValue("Img_Point_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("Img_Point_Visibility", UE.ESlateVisibility.Collapsed)
    end
  end
  self:UpdateUIByCurrentState()
end

function c_UMG_Interacting_SoftGuidence:OnSoftGuidanceChanged(InteractingInstanceID, State)
  if self.CurrentInstanceID ~= InteractingInstanceID then
    return
  end
  local SM_BW_InteractingObject = self:GetOtherSubModule("InteractingObjectSubModule")
  if SM_BW_InteractingObject and SM_BW_InteractingObject.SubModuleConfig.SoftGuidanceState then
    local UIActionSystem = SM_BW_InteractingObject:GetSubModuleSystem("UIActionSystem")
    if UIActionSystem then
      self.bActivated = UIActionSystem:IsUIActionInstanceIDCurrentSelected(InteractingInstanceID)
    end
    self.LastState = self.CurrentState
    if self.CurrentState ~= State then
      self.CurrentState = State
      self:UpdateUIByCurrentState()
      self.LastState = State
    end
  end
end

function c_UMG_Interacting_SoftGuidence:InitWidget()
  self:SetIsDisable(false)
end

function c_UMG_Interacting_SoftGuidence:UpdateUIByCurrentState()
  local SM_BW_InteractingObject = self:GetOtherSubModule("InteractingObjectSubModule")
  if not SM_BW_InteractingObject then
    return
  end
  self.bHidden = self.CurrentState == SM_BW_InteractingObject.SubModuleConfig.SoftGuidanceState.Hidden
  if self.LastState == SM_BW_InteractingObject.SubModuleConfig.SoftGuidanceState.Middle then
    if self.CurrentState == SM_BW_InteractingObject.SubModuleConfig.SoftGuidanceState.Close then
      self:UpdateAnimation("Distance_1to2")
    end
  elseif self.LastState == SM_BW_InteractingObject.SubModuleConfig.SoftGuidanceState.Close then
    if self.CurrentState == SM_BW_InteractingObject.SubModuleConfig.SoftGuidanceState.Middle then
      self:UpdateAnimation("Distance_2to1")
    elseif self.CurrentState == SM_BW_InteractingObject.SubModuleConfig.SoftGuidanceState.Close then
      if self.bActivated then
        self:UpdateAnimation("Activate_2to1")
      else
        self:UpdateAnimation("Activate_1to2")
      end
    end
  elseif self.CurrentState == SM_BW_InteractingObject.SubModuleConfig.SoftGuidanceState.Middle then
    self:UpdateAnimation("MidPoint_In")
  elseif self.CurrentState == SM_BW_InteractingObject.SubModuleConfig.SoftGuidanceState.Close then
    if self.bActivated then
      self:UpdateAnimation("Activate_2to1")
    else
      self:UpdateAnimation("Activate_1to2")
    end
  end
end

function c_UMG_Interacting_SoftGuidence:SetIsDisable(bIsDisable)
  if bIsDisable then
    self:SetWidgetLuaBindingValue("Panel_MidDisabled_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Panel_ActivatedDisabled_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Panel_InactiveDisabled_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Panel_Activated_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Panel_Inactive_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Panel_MidDisabled_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Panel_ActivatedDisabled_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Panel_InactiveDisabled_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Panel_Activated_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Panel_Inactive_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Interacting_SoftGuidence:UpdateAnimation(TargetAnimationName)
  self:PlayAnimation(TargetAnimationName, 0, 1, 0, 1)
end

return c_UMG_Interacting_SoftGuidence
