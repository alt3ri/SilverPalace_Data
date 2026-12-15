local c_UMG_Common_BuffItem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Common_BuffItem:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Square_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Square_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ProgressBar_Square_BorderPadding = _SP.CommonDefine.WidgetLuaBindingType.FVector2D,
    ProgressBar_Square_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Square_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Square_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ProgressBar_Square_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_BuffIcon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_BuffIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_BuffIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_BuffIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_BuffIcon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_BuffIcon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Switcher_Arrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_Arrow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Switcher_Arrow_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Switcher_Arrow_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Switcher_Arrow_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_level_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_level_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_level_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_level_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_level_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Text_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_level_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_level_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
end

function c_UMG_Common_BuffItem:OnUnInitialize()
end

function c_UMG_Common_BuffItem:InitWidget()
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP:StopAnimation(self.WidgetBP.Flash_Loop)
  self.WidgetBP:StopAnimation(self.WidgetBP.Superposition)
  self:ResetWidget()
end

function c_UMG_Common_BuffItem:ResetWidget()
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    return
  end
  if self.WidgetBP.Glow and self.WidgetBP.Glow:IsValid() then
    self.WidgetBP.Glow:SetRenderOpacity(0)
  end
  if self.WidgetBP.Glow_1 and self.WidgetBP.Glow_1:IsValid() then
    self.WidgetBP.Glow_1:SetRenderOpacity(0)
  end
  if self.WidgetBP.Text_level and self.WidgetBP.Text_level:IsValid() then
    self.WidgetBP.Text_level:SetRenderTranslation(UE.FVector2D(0, 0))
    self.WidgetBP.Text_level:SetRenderTransformAngle(0)
    self.WidgetBP.Text_level:SetRenderScale(UE.FVector2D(1, 1))
    self.WidgetBP.Text_level:SetRenderShear(UE.FVector2D(0, 0))
    self.WidgetBP.Text_level:SetRenderOpacity(1)
  end
  if self.WidgetBP.VX and self.WidgetBP.VX:IsValid() then
    self.WidgetBP.VX:SetRenderOpacity(0)
  end
  if self.WidgetBP.CanvasPanel_0 and self.WidgetBP.CanvasPanel_0:IsValid() then
    self.WidgetBP.CanvasPanel_0:SetRenderOpacity(1)
  end
  if self.WidgetBP.CanvasPanel and self.WidgetBP.CanvasPanel:IsValid() then
    self.WidgetBP.CanvasPanel:SetRenderScale(UE.FVector2D(1, 1))
    self.WidgetBP.CanvasPanel:SetRenderOpacity(1)
  end
end

function c_UMG_Common_BuffItem:UpdateBuffChildData(NewBuffData, BuffIcon, IsUpdate)
  self:UpdateStaticBuffEntryUI(NewBuffData.BuffID, BuffIcon, IsUpdate)
  self:UpdateDynamicBuffEntryUI(NewBuffData, IsUpdate)
end

function c_UMG_Common_BuffItem:UpdateStaticBuffEntryUI(BuffID, BuffIcon, IsUpdate)
  if IsUpdate then
    self:ResetWidget()
    local BuffConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BuffUITable, BuffID)
    if not BuffConfig then
      self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
      return
    end
    if BuffIcon then
      self.WidgetBP.Img_BuffIcon:SetBrushFromTexture(BuffIcon)
    end
    if BuffConfig.Propensity ~= nil then
      self.WidgetBP.Switcher_Arrow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Switcher_Arrow:SetActiveWidgetIndex(BuffConfig.Propensity and 1 or 0)
    else
      self.WidgetBP.Switcher_Arrow:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Common_BuffItem:UpdateDynamicBuffEntryUI(BuffData, IsUpdate)
  if not BuffData then
    return
  end
  local OldBuffLevel = BuffData.LastBuffLevel or -1
  local BuffLevel = BuffData.BuffLevel or 0
  if OldBuffLevel ~= BuffLevel or IsUpdate then
    if BuffLevel > 1 then
      self.WidgetBP.Text_level:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Text_level:SetText(BuffLevel)
    else
      self.WidgetBP.Text_level:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if OldBuffLevel < BuffLevel and OldBuffLevel > 0 then
      self.WidgetBP:StopAnimation(self.WidgetBP.Superposition)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Superposition)
    end
  end
  local NewPercent = BuffData.BuffPercent or 1
  local OldPercent = BuffData.LastBuffPercent or 0
  if NewPercent ~= OldPercent or IsUpdate then
    self.WidgetBP.ProgressBar_Square:SetPercent(NewPercent)
  end
  if OldPercent >= 0.1 and NewPercent < 0.1 then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Flash_Loop, 0, 0)
  elseif OldPercent < 0.1 and NewPercent > 0.1 then
    self.WidgetBP:StopAnimation(self.WidgetBP.Flash_Loop)
    self:ResetWidget()
  end
  if BuffData.IsNewBuff then
    self.WidgetBP:StopAnimation(self.WidgetBP.Common_In)
    self.WidgetBP:StopAnimation(self.WidgetBP.Common_Out)
    self.WidgetBP:StopAnimation(self.WidgetBP.Flash_Loop)
    self.WidgetBP:StopAnimation(self.WidgetBP.Superposition)
    self:ResetWidget()
    self.WidgetBP.CanvasPanel:SetRenderScale(UE.FVector2D(0, 0))
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  end
end

return c_UMG_Common_BuffItem
