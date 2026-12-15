local c_UMG_Cynthia_ExtraEffect_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local QTEResult = {
  None = 0,
  Running = 1,
  Failure = 2,
  Great = 3,
  Perfect = 4,
  Cancelled = 5
}

function c_UMG_Cynthia_ExtraEffect_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CP_Pointer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.bShowQTE = false
end

function c_UMG_Cynthia_ExtraEffect_V2:OnUnInitialize()
end

function c_UMG_Cynthia_ExtraEffect_V2:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self.WidgetBP.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if self.bShowQTE then
    self.WidgetBP:StopAllAnimations()
    local AnimTime = self.WidgetBP.QTE_In:GetEndTime() - 0.01
    self.WidgetBP:PlayAnimation(self.WidgetBP.QTE_In, AnimTime)
  else
    self.WidgetBP:StopAllAnimations()
    local AnimTime = self.WidgetBP.QTE_Out:GetEndTime() - 0.01
    self.WidgetBP:PlayAnimation(self.WidgetBP.QTE_Out, AnimTime)
  end
end

function c_UMG_Cynthia_ExtraEffect_V2:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self.bShowQTE = false
end

function c_UMG_Cynthia_ExtraEffect_V2:ActiveQTE(QTEData)
  if self.bShowQTE then
    return
  end
  _SP.Logger.LogFormat("c_UMG_Cynthia_ExtraEffect_V2: ActiveQTE")
  self.bShowQTE = true
  self.WidgetBP:StopAllAnimations()
  self.WidgetBP:PlayAnimation(self.WidgetBP.QTE_In)
  if not QTEData then
    _SP.Logger.LogFormat("c_UMG_Cynthia_ExtraEffect_V2:ActiveQTE with nil QTEData")
    return
  end
  self:RefreshPerfectZone(QTEData.ZoneStartPercent, QTEData.ZoneEndPercent, QTEData.bPerfectZone)
  self.bResult = QTEData.Result
end

function c_UMG_Cynthia_ExtraEffect_V2:DeActiveQTE(QTEData)
  if not self.bShowQTE then
    return
  end
  _SP.Logger.LogFormat("c_UMG_Cynthia_ExtraEffect_V2: DeActiveQTE")
  self.bShowQTE = false
  self.WidgetBP:StopAllAnimations()
  self.WidgetBP:PlayAnimation(self.WidgetBP.QTE_Out)
  if not QTEData then
    _SP.Logger.LogFormat("c_UMG_Cynthia_ExtraEffect_V2:DeActiveQTE with nil QTEData")
    return
  end
  self.bResult = QTEData.Result
end

function c_UMG_Cynthia_ExtraEffect_V2:UpdateQTE(QTEData, deltaTime)
  if not QTEData then
    _SP.Logger.LogFormat("c_UMG_Cynthia_ExtraEffect_V2:UpdateQTE with nil QTEData")
    return
  end
  if QTEData.Result == QTEResult.Running then
    self:ActiveQTE(QTEData)
  elseif QTEData.Result == QTEResult.None then
    self:DeActiveQTE(QTEData)
  end
  if self.bResult ~= QTEResult.Running then
    self.bResult = QTEData.Result
    return
  end
  if QTEData.Result ~= QTEResult.Running then
    if QTEData.Result == QTEResult.Perfect then
      self.WidgetBP:StopAllAnimations()
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Prefect)
    elseif QTEData.Result == QTEResult.Great then
      self.WidgetBP:StopAllAnimations()
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Great)
    elseif QTEData.Result == QTEResult.Failure or QTEData.Result == QTEResult.Cancelled then
      self.WidgetBP:StopAllAnimations()
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_False)
    end
    self.bShowQTE = false
    self.bResult = QTEData.Result
    return
  end
  self:SetWidgetLuaBindingValue("CP_Pointer_SetRenderTransformAngle", -135.0 + (QTEData.PointerStartPercent + QTEData.PointerPercent) * 3.6)
  self:SetPointerLine(QTEData.PointerPercent)
  self.bResult = QTEData.Result
end

function c_UMG_Cynthia_ExtraEffect_V2:RefreshPerfectZone(StartPercent, EndPercent, bPerfectZone)
  if not StartPercent or not EndPercent then
    return
  end
  local Mat = self.WidgetBP.Image_Progress_02:GetDynamicMaterial()
  if Mat then
    local startAngle = StartPercent * 3.6
    local progress = (EndPercent - StartPercent) / 100
    Mat:SetScalarParameterValue("StartAngle", startAngle)
    Mat:SetScalarParameterValue("Progress", progress)
  end
  if bPerfectZone then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Change)
  else
    self.WidgetBP:PlayAnimationReverse(self.WidgetBP.Anim_Change)
  end
end

function c_UMG_Cynthia_ExtraEffect_V2:SetPointerLine(PointerPercent)
  if not PointerPercent then
    return
  end
  local Mat = self.WidgetBP.Image_Progress_01:GetDynamicMaterial()
  if Mat then
    local startAngle = 0
    local progress = (100 - PointerPercent) / 100
    Mat:SetScalarParameterValue("StartAngle", startAngle)
    Mat:SetScalarParameterValue("Progress", progress)
  end
end

function c_UMG_Cynthia_ExtraEffect_V2:RefreshBindKeyState()
  local GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  if nil == GameSettingSubModule then
    _SP.Logger.LogWarn("c_UMG_Cynthia_ExtraEffect_V2:RefreshBindKeyState GameSettingSubModule is nil")
    return
  end
  self.WidgetBP.UMG_InputPrompt:WBPSetText(self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("SelfSkill")))
end

function c_UMG_Cynthia_ExtraEffect_V2:MatchKeyImg(keyName, needPress)
  local parts = {}
  if "None" == keyName then
    parts[1] = ""
  elseif needPress then
    parts[1] = "<img id=\""
    parts[2] = keyName
    parts[3] = "_Press"
    parts[4] = "\"/>"
  else
    parts[1] = "<img id=\""
    parts[2] = keyName
    parts[3] = "\"/>"
  end
  return table.concat(parts)
end

return c_UMG_Cynthia_ExtraEffect_V2
