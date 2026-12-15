local c_UMG_TrainCarBattle_OperationTip = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_TrainCarBattle_OperationTip:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_Shoot_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Aim_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UISystem = self.ParentSubModule.SubSystems.TrainCarBattleUISystem
  self.OnShootTypeChangedHandle = self.UISystem:RegisterOnShootTypeChanged(self, self.OnShootTypeChanged)
  self.OnDeadEyeChangedHandle = self.UISystem:RegisterOnDeadEyeChanged(self, self.OnDeadEyeChanged)
  self.GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  if self.GameSettingSubModule then
    self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  else
    _SP.Logger.LogError("c_UMG_TrainCarBattle_OperationTip : GameSettingSubModule is nil")
  end
end

function c_UMG_TrainCarBattle_OperationTip:OnUnInitialize()
  if self.OnShootTypeChangedHandle then
    self.UISystem:UnRegisterOnShootTypeChanged(self.OnShootTypeChangedHandle)
    self.OnShootTypeChangedHandle = nil
  end
  if self.OnDeadEyeChangedHandle then
    self.UISystem:UnRegisterOnDeadEyeChanged(self.OnDeadEyeChangedHandle)
    self.OnDeadEyeChangedHandle = nil
  end
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
    self.OnDeviceChangedHandle = nil
  end
end

function c_UMG_TrainCarBattle_OperationTip:OnShow()
  self:InitButtonStaticState()
  self:RefreshBindKeyState()
end

function c_UMG_TrainCarBattle_OperationTip:OnHidden()
end

function c_UMG_TrainCarBattle_OperationTip:OnShootTypeChanged(ShootType)
  if ShootType == UE.ESPShootingStageLuaEvent.CoverShooting then
    self:SetWidgetLuaBindingLocalizedText("Key_Aim_SPRichTextBlock_Content_Text", 1000012217)
    self.WidgetBP.Key_Aim.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("StrafeSkill")))
  elseif ShootType == UE.ESPShootingStageLuaEvent.MoveShooting then
    self:SetWidgetLuaBindingLocalizedText("Key_Aim_SPRichTextBlock_Content_Text", 1000012231)
    self.WidgetBP.Key_Aim.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("SelfSkill")))
  end
  self.ShootType = ShootType
end

function c_UMG_TrainCarBattle_OperationTip:OnDeadEyeChanged(bDeadEye)
end

function c_UMG_TrainCarBattle_OperationTip:InitButtonStaticState()
  self:SetWidgetLuaBindingLocalizedText("Key_Shoot_SPRichTextBlock_Content_Text", 1000012216)
  if self.ShootType == UE.ESPShootingStageLuaEvent.CoverShooting then
    self:SetWidgetLuaBindingLocalizedText("Key_Aim_SPRichTextBlock_Content_Text", 1000012217)
  elseif self.ShootType == UE.ESPShootingStageLuaEvent.MoveShooting then
    self:SetWidgetLuaBindingLocalizedText("Key_Aim_SPRichTextBlock_Content_Text", 1000012231)
  end
end

function c_UMG_TrainCarBattle_OperationTip:RefreshBindKeyState()
  if not self.GameSettingSubModule then
    return
  end
  self.WidgetBP.Key_Shoot.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("Attack")))
  if self.ShootType == UE.ESPShootingStageLuaEvent.CoverShooting then
    self.WidgetBP.Key_Aim.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("StrafeSkill")))
  elseif self.ShootType == UE.ESPShootingStageLuaEvent.MoveShooting then
    self.WidgetBP.Key_Aim.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("SelfSkill")))
  end
end

function c_UMG_TrainCarBattle_OperationTip:MatchKeyImg(keyName, needPress)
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

return c_UMG_TrainCarBattle_OperationTip
