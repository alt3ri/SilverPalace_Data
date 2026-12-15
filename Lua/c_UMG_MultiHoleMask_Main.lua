local c_UMG_MultiHoleMask_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MultiHoleMask_Main:OnInitialize()
  self.HoleIDs = {}
  self.GeneratedVMBindInfo_ReadOnly = {
    MultiHoleMask_77_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MultiHoleMask_77_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    MultiHoleMask_77_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    MultiHoleMask_77_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_64_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_64_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_64_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_64_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_64_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
end

function c_UMG_MultiHoleMask_Main:_UpdateStatus(Message)
  if not self.WidgetBP or not self.WidgetBP.Text_Status_Codex then
    return
  end
  self.WidgetBP.Text_Status_Codex:SetText(string.format("STATUS  \226\128\162  %s  |  tracked holes %d / 33", Message or "ready", #self.HoleIDs))
end

function c_UMG_MultiHoleMask_Main:_RemoveAllHoles()
  for _, HoleID in ipairs(self.HoleIDs) do
    if HoleID then
      self.WidgetBP.MultiHoleMask_77:RemoveHole(HoleID)
    end
  end
  self.HoleIDs = {}
end

function c_UMG_MultiHoleMask_Main:BindEvent_Button_64_OnClicked()
  self:_RemoveAllHoles()
  self.HoleIDs[#self.HoleIDs + 1] = self.WidgetBP.MultiHoleMask_77:AddHole(self.WidgetBP.Button_64, UE.EMultiHoleMaskShape.Rectangle)
  self.HoleIDs[#self.HoleIDs + 1] = self.WidgetBP.MultiHoleMask_77:AddHole(self.WidgetBP.Button, UE.EMultiHoleMaskShape.Circle)
  self.HoleIDs[#self.HoleIDs + 1] = self.WidgetBP.MultiHoleMask_77:AddHole(self.WidgetBP.Image_69, UE.EMultiHoleMaskShape.Circle)
  for i = 1, 30 do
    self.HoleIDs[#self.HoleIDs + 1] = self.WidgetBP.MultiHoleMask_77:AddHole(self.WidgetBP["Button_" .. tostring(i)], UE.EMultiHoleMaskShape.Circle)
  end
  self:_UpdateStatus("all holes active")
end

function c_UMG_MultiHoleMask_Main:BindEvent_Button_OnClicked()
  self:_RemoveAllHoles()
  self:_UpdateStatus("all holes removed")
end

function c_UMG_MultiHoleMask_Main:OnUnInitialize()
  if self.WidgetBP and self.WidgetBP.MultiHoleMask_77 then
    self:_RemoveAllHoles()
  end
end

function c_UMG_MultiHoleMask_Main:OnShow()
  self:_UpdateStatus("ready")
end

function c_UMG_MultiHoleMask_Main:OnHidden()
end

return c_UMG_MultiHoleMask_Main
