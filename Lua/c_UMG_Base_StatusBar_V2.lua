local c_UMG_Base_StatusBar_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Base_StatusBar_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_StrafeSkill = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EnergyBarKeyTipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
end

function c_UMG_Base_StatusBar_V2:OnUnInitialize()
end

function c_UMG_Base_StatusBar_V2:OnShow()
end

function c_UMG_Base_StatusBar_V2:OnHidden()
end

function c_UMG_Base_StatusBar_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
end

function c_UMG_Base_StatusBar_V2:UpdateBarState(CurBarPercent, SetBarPercent)
end

function c_UMG_Base_StatusBar_V2:SetBuffNiagaraPos(percent)
end

function c_UMG_Base_StatusBar_V2:SetKeyTipsShow(IsShow)
  self:SetWidgetLuaBindingValue("EnergyBarKeyTipsVisi", IsShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Base_StatusBar_V2:RefreshBindKeyState()
  local GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  if nil == GameSettingSubModule then
    _SP.Logger.LogWarn("c_UMG_Base_StatusBar:RefreshBindKeyState GameSettingSubModule is nil")
    return
  end
  self:SetWidgetLuaBindingValue("Key_StrafeSkill", self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("SelfSkill")))
end

function c_UMG_Base_StatusBar_V2:MatchKeyImg(keyName)
  local parts = {}
  if "None" == keyName then
    parts[1] = ""
  else
    parts[1] = "<img id=\""
    parts[2] = keyName
    parts[3] = "\"/>"
  end
  return table.concat(parts)
end

return c_UMG_Base_StatusBar_V2
