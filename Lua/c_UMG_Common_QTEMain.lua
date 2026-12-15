local c_UMG_Common_QTEMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_QTEMain:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    QTE_Countdown_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.BattleDynamicUISystem = self.ParentSubModule.SubSystems.DynamicUILoader
  if not self.BattleDynamicUISystem then
    _SP.Logger.LogError("c_UMG_Common_QTEMain:OnInitialize self.BattleDynamicUISystem is nil!")
    return
  end
  self.AnimArgs_Blinking = {
    WidgetBP = self.WidgetBP.QTE_Countdown,
    AnimationName = "Qte_Blinking",
    AnimationParams = {NumLoopsToPlay = 0}
  }
end

function c_UMG_Common_QTEMain:OnUnInitialize()
end

function c_UMG_Common_QTEMain:OnShow()
  self.WidgetBinding.QTE_Countdown_Visibility = UE.ESlateVisibility.Collapsed
  self.IsPlayingBlinking = false
end

function c_UMG_Common_QTEMain:OnHidden()
  self.WidgetBinding.QTE_Countdown_Visibility = UE.ESlateVisibility.Collapsed
  if self.QTEUpdateHandle then
    self.BattleDynamicUISystem:UnRegisterOnQTEUpdateDelegate(self.QTEUpdateHandle)
    self.QTEUpdateHandle = nil
  end
  self.IsPlayingBlinking = false
  UE.USPUIFunctionLibrary.StopUserWidgetAnimation(self.WidgetBP.QTE_Countdown, "Qte_Blinking")
end

function c_UMG_Common_QTEMain:StartTimeLimit()
  self.WidgetBinding.QTE_Countdown_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  if self.QTEUpdateHandle then
    self.BattleDynamicUISystem:UnRegisterOnQTEUpdateDelegate(self.QTEUpdateHandle)
  end
  self.QTEUpdateHandle = self.BattleDynamicUISystem:RegisterOnQTEUpdateDelegate(self, self.OnQTEUpdate)
end

function c_UMG_Common_QTEMain:OnQTEUpdate(ProgerssPercent, TimePercent, deltaTime, TimeValue, TimeLimit)
  local material = self.WidgetBP.QTE_Countdown.Img_Progress_1:GetDynamicMaterial()
  if material then
    material:SetScalarParameterValue("Percent", TimePercent)
  end
  material = self.WidgetBP.QTE_Countdown.Img_Progress:GetDynamicMaterial()
  if material then
    material:SetScalarParameterValue("Percent", TimePercent)
  end
  local NiagaraComponent = self.WidgetBP.QTE_Countdown.Par_Handle:GetNiagaraComponent()
  if NiagaraComponent then
    NiagaraComponent:SetFloatParameter("percentage", TimePercent)
  end
  if self.WidgetBP.CurveColor_InputProgress then
    local Ratio = TimeLimit / 15
    local RealTimeValue = TimeValue / Ratio
    RealTimeValue = math.max(RealTimeValue, 0)
    RealTimeValue = math.min(RealTimeValue, 15)
    local LinearColorValue = self.WidgetBP.CurveColor_InputProgress:GetLinearColorValue(RealTimeValue)
    if LinearColorValue then
      self.WidgetBP.QTE_Countdown.Img_Countdown_Light:SetColorAndOpacity(LinearColorValue)
      self.WidgetBP.QTE_Countdown.Img_Progress_1:SetColorAndOpacity(LinearColorValue)
      self.WidgetBP.QTE_Countdown.Img_Progress:SetColorAndOpacity(LinearColorValue)
      self.WidgetBP.QTE_Countdown.Img_Countdown:SetColorAndOpacity(LinearColorValue)
    end
  end
  if not self.IsPlayingBlinking and 1 - TimePercent <= 0.15 then
    self.IsPlayingBlinking = true
    self:PlayUserWidgetAnimation(self.AnimArgs_Blinking)
  end
end

return c_UMG_Common_QTEMain
