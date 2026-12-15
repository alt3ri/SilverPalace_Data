local c_UMG_Common_Element = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Common_Element:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
end

function c_UMG_Common_Element:OnUnInitialize()
end

function c_UMG_Common_Element:OnShow()
end

function c_UMG_Common_Element:OnHidden()
end

function c_UMG_Common_Element:InitWidget()
  self.WidgetBP:StopAllAnimations()
end

function c_UMG_Common_Element:UpdateElementData(ElementData, IsUpdate)
  if not ElementData then
    return
  end
  if IsUpdate then
    self:ResetWidget(self.WidgetBP, "UpdateElementData", ElementData.ElementID)
  end
  self:UpdateStaticContent(ElementData, IsUpdate)
  self:UpdateDynamicContent(ElementData, IsUpdate)
  if ElementData.IsNewElement then
    self:SetCommonInInitStatus()
    self.WidgetBP:StopAnimation(self.WidgetBP.Common_In)
    self.WidgetBP:StopAnimation(self.WidgetBP.Common_Out)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
    _SP.Logger.Log("c_UMG_Common_Element:UpdateElementData IsNewElement ElementID = " .. tostring(ElementData.ElementID))
  end
end

function c_UMG_Common_Element:UpdateStaticContent(ElementData, IsUpdate)
  if IsUpdate then
    local ElementID = ElementData.ElementID
    self.WidgetBP.WidgetSwitcher_icon:SetActiveWidgetIndex(ElementID)
    local BuffColor = self.WidgetBP.BuffColor[ElementID + 1]
    if BuffColor then
      self.WidgetBP.Progress_circle:SetFillColorAndOpacity(BuffColor)
      self.WidgetBP.time_circle:SetColorAndOpacity(BuffColor)
    end
    self.WidgetBP.Switcher_Type:SetActiveWidgetIndex(0)
    local GlowColor = self.WidgetBP.GlowColor[ElementID + 1]
    if GlowColor then
      self.WidgetBP.Glow:SetColorAndOpacity(GlowColor)
    end
    local LightColor = self.WidgetBP.LightColor[ElementID + 1]
    if LightColor then
      self.WidgetBP.Light:SetColorAndOpacity(LightColor)
    end
    local RingColor = self.WidgetBP.RingColor[ElementID + 1]
    if RingColor then
      self.WidgetBP.Ring:SetColorAndOpacity(RingColor)
    end
    local LiZi_RingColor = self.WidgetBP.LiZi_RingColor[ElementID + 1]
    if LiZi_RingColor then
      self.WidgetBP.LiZi_Ring:SetColorAndOpacity(LiZi_RingColor)
    end
    local effectColor = self.WidgetBP.effectColor[ElementID + 1]
    if effectColor then
      self.WidgetBP.effect:SetColorAndOpacity(effectColor)
    end
  end
end

function c_UMG_Common_Element:UpdateDynamicContent(ElementData, IsUpdate)
  local Level = ElementData.Level
  local LastLevel = ElementData.LastLevel
  local MaxLevel = ElementData.MaxLevel
  local CountdownTime = 0.2
  local Percent = ElementData.Percent
  local LastPercent = ElementData.LastPercent
  local TimePercent = ElementData.TimePercent >= 0 and ElementData.TimePercent or 0
  local LastTimePercent = ElementData.LastTimePercent >= 0 and ElementData.LastTimePercent or 0
  if Level ~= LastLevel or IsUpdate then
    self:SetVisibilitySafe(self.WidgetBP.Text_level, Level > 1 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Text_level:SetText(Level)
    if Level > LastLevel and LastLevel > 0 then
      self.WidgetBP:StopAnimation(self.WidgetBP.Superposition)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Superposition)
    end
    if 0 == LastLevel and Level > 0 then
      self.WidgetBP:StopAnimation(self.WidgetBP.Superposition_Max_Out)
      self.WidgetBP:StopAnimation(self.WidgetBP.Superposition_Max)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Superposition_Max)
    elseif LastLevel > 0 and 0 == Level then
      self.WidgetBP:StopAnimation(self.WidgetBP.Superposition_Max_Out)
      self.WidgetBP:StopAnimation(self.WidgetBP.Superposition_Max)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Superposition_Max_Out)
    elseif IsUpdate then
      self:ResetEffectAnimState(Level > 0 or 0 == Level and TimePercent > 0, ElementData.ElementID)
    end
  end
  if Percent ~= LastPercent or IsUpdate then
    local Mat = self.WidgetBP.time_circle:GetDynamicMaterial()
    if Mat then
      Mat:SetScalarParameterValue("Percent", Percent)
    end
  end
  if TimePercent ~= LastTimePercent or IsUpdate then
    self.WidgetBP.Progress_circle:SetPercent(TimePercent)
    local CountdownAnimation = Level <= 1 and self.WidgetBP.Countdown_Loop or self.WidgetBP.SuperpositionCountdown_Loop
    if CountdownTime <= LastTimePercent and CountdownTime > TimePercent and Level > 1 or 1 == Level and LastLevel > 1 and CountdownTime >= TimePercent and Percent <= 0 then
      self.WidgetBP:StopAnimation(self.WidgetBP.Countdown_Loop)
      self.WidgetBP:StopAnimation(self.WidgetBP.SuperpositionCountdown_Loop)
      self.WidgetBP:PlayAnimation(CountdownAnimation, 0, 0)
    elseif CountdownTime > LastTimePercent and CountdownTime < TimePercent or 0 == TimePercent then
      self.WidgetBP:StopAnimation(self.WidgetBP.Countdown_Loop)
      self.WidgetBP:StopAnimation(self.WidgetBP.SuperpositionCountdown_Loop)
      self.WidgetBP.Text_level:SetRenderOpacity(1)
      self.WidgetBP.CanvasPanel_0:SetRenderOpacity(1)
    end
  end
end

function c_UMG_Common_Element:SetVisibilitySafe(Widget, Vis)
  if Widget and Widget:GetVisibility() ~= Vis then
    Widget:SetVisibility(Vis)
  end
end

function c_UMG_Common_Element:ResetEffectAnimState(IsMax, ElementID)
  _SP.Logger.Log("c_UMG_Common_Element:ResetEffectAnimState IsMax:" .. tostring(IsMax) .. " ElementID:" .. tostring(ElementID))
  local Widget = self.WidgetBP
  Widget.effect:SetRenderOpacity(0)
  Widget.Light:SetRenderOpacity(0)
  local LightMaterial = Widget.Light:GetDynamicMaterial()
  if LightMaterial then
    local BaseTexCtrlY = IsMax and -0.2 or 0.6
    LightMaterial:SetVectorParameterValue("BaseTexCtrl", UE.FLinearColor(0, BaseTexCtrlY, 1, 1))
  end
  Widget.Lizi_Ring:SetRenderOpacity(0)
  local LiziRingMaterial = Widget.Lizi_Ring:GetDynamicMaterial()
  if LiziRingMaterial then
    LiziRingMaterial:SetVectorParameterValue("DissolveCtrl", UE.FLinearColor(2, 0.5, 0, 0.2))
    local DissolveProgress = IsMax and 0.6 or 0.1044
    local MaskDistortion = IsMax and 0 or 0.0784
    LiziRingMaterial:SetScalarParameterValue("DissolveProgress", DissolveProgress)
    LiziRingMaterial:SetScalarParameterValue("Mask_Distortion", MaskDistortion)
  end
  local LiziRingScale = IsMax and 0.6 or 1
  Widget.Lizi_Ring:SetRenderScale(UE.FVector2D(LiziRingScale, LiziRingScale))
  Widget.Text_level:SetRenderTranslation(UE.FVector2D(0, IsMax and 50 or 0))
  Widget.Text_level:SetRenderTransformAngle(0)
  Widget.Text_level:SetRenderScale(UE.FVector2D(IsMax and 0.5 or 1, IsMax and 0.5 or 1))
  Widget.Text_level:SetRenderShear(UE.FVector2D(0, 0))
  Widget.Text_level:SetRenderOpacity(IsMax and 0 or 1)
  Widget.Overlay_1:SetRenderOpacity(1)
  Widget.Ring:SetRenderOpacity(0)
  local RingScale = IsMax and 2 or 0.5
  Widget.Ring:SetRenderScale(UE.FVector2D(RingScale, RingScale))
  local RingMaterial = Widget.Ring:GetDynamicMaterial()
  if RingMaterial then
    RingMaterial:SetScalarParameterValue("Mask2_ScaleV", IsMax and 0.02 or 0.5)
  end
  Widget.VX:SetRenderOpacity(1)
  Widget.VX_Max:SetRenderOpacity(IsMax and 1 or 0)
  Widget.VX_Superposition:SetRenderOpacity(1)
end

function c_UMG_Common_Element:SetCommonInInitStatus()
  local WidgetBP = self.WidgetBP
  WidgetBP.CanvasPanel_0:SetRenderOpacity(1.0)
  WidgetBP.circle:SetRenderOpacity(0.0)
  WidgetBP.effect:SetRenderOpacity(1.0)
  WidgetBP.SizeBox_0:SetRenderOpacity(0.0)
  WidgetBP.Text_level:SetRenderOpacity(0.0)
  WidgetBP.VX:SetRenderOpacity(1.0)
  WidgetBP.VX_Superposition:SetRenderOpacity(0.0)
end

function c_UMG_Common_Element:ResetWidget(Widget, FuncName, ElementID)
  if not Widget or not Widget:IsValid() then
    return
  end
  _SP.Logger.Log("c_UMG_Common_Element:ResetWidget, FuncName:" .. tostring(FuncName) .. " ElementID:" .. tostring(ElementID))
  Widget.effect:SetRenderOpacity(0)
  Widget.Text_level:SetRenderTranslation(UE.FVector2D(0, 0))
  Widget.Text_level:SetRenderTransformAngle(0)
  Widget.Text_level:SetRenderScale(UE.FVector2D(1, 1))
  Widget.Text_level:SetRenderShear(UE.FVector2D(0, 0))
  Widget.Text_level:SetRenderOpacity(0)
  Widget.CanvasPanel_0:SetRenderOpacity(1)
  Widget.Overlay_1:SetRenderOpacity(1)
  Widget.VX:SetRenderOpacity(1)
  Widget.VX_Max:SetRenderOpacity(0)
  Widget.VX_Superposition:SetRenderOpacity(1)
  Widget.Ring:SetRenderScale(UE.FVector2D(0.5, 0.5))
  Widget.Ring:SetRenderOpacity(0)
  local RingMat = Widget.Ring:GetDynamicMaterial()
  if RingMat then
    RingMat:SetScalarParameterValue("Mask2_ScaleV", 0.5)
  end
  Widget.Light:SetRenderOpacity(0)
  local LightMat = Widget.Light:GetDynamicMaterial()
  if LightMat then
    LightMat:SetVectorParameterValue("BaseTexCtrl", UE.FLinearColor(0, 0.6, 1, 1))
  end
  Widget.Lizi_Ring:SetRenderOpacity(0)
  Widget.Lizi_Ring:SetRenderScale(UE.FVector2D(1, 1))
  local LiziRingMat = Widget.Lizi_Ring:GetDynamicMaterial()
  if LiziRingMat then
    LiziRingMat:SetVectorParameterValue("DissolveCtrl", UE.FLinearColor(2, 0.5, 0, 0.2))
    LiziRingMat:SetScalarParameterValue("DissolveProgress", 0.1044)
    LiziRingMat:SetScalarParameterValue("Mask_Distortion", 0.0784)
  end
end

return c_UMG_Common_Element
