local c_UMG_Ashley_LockMark_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Ashley_LockMark_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Ammo_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self:SetVMDefaultValue()
  self.CurSkillBarPercent = 0
  local BattleDynamicUI = self:GetOtherSubModule("BattleDynamicUI")
  if BattleDynamicUI then
    BattleDynamicUI:AddWidgetToLockWidgetPanel(self.WidgetBP, 16, -16)
  end
end

function c_UMG_Ashley_LockMark_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("CanvasPanel_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("ProgressBar_Ammo_Percent", 0)
end

function c_UMG_Ashley_LockMark_V2:OnUnInitialize()
end

function c_UMG_Ashley_LockMark_V2:OnShow()
end

function c_UMG_Ashley_LockMark_V2:OnHidden()
end

function c_UMG_Ashley_LockMark_V2:UpdateEnergyInfoByTick(bInSkillState, UpdateUIInfoParamTab)
  if bInSkillState then
    if nil ~= UpdateUIInfoParamTab[2] and nil ~= UpdateUIInfoParamTab[3] and 0 ~= UpdateUIInfoParamTab[3] then
      local BarPercent = UpdateUIInfoParamTab[2] / UpdateUIInfoParamTab[3]
      self:UpdateSkillBarState(BarPercent)
    end
    self:SetWidgetLuaBindingValue("CanvasPanel_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("CanvasPanel_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Ashley_LockMark_V2:UpdateSkillBarState(percent)
  local bottom, top = 0.21, 0.78
  self.WidgetBP.ProgressBar_Ammo:SetPercent((top - bottom) * percent + bottom)
  self:SetWidgetLuaBindingValue("ProgressBar_Ammo_Percent", (top - bottom) * percent + bottom)
  self.CurSkillBarPercent = percent
end

return c_UMG_Ashley_LockMark_V2
