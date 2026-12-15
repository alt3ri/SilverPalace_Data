local c_UMG_PuzzleUI_Hint = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_PuzzleUI_Hint:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Hint = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.HintSystem = self:GetSubModuleSystem("PuzzleHint")
end

function c_UMG_PuzzleUI_Hint:OnUnInitialize()
end

function c_UMG_PuzzleUI_Hint:OnShow()
end

function c_UMG_PuzzleUI_Hint:OnHidden()
end

function c_UMG_PuzzleUI_Hint:Open(DescID)
  DescID = DescID or -1
  self:SetWidgetLuaBindingLocalizedText("Text_Hint", DescID)
  self.ViewModel:OpenWidgetByID(self.ControllerID)
end

function c_UMG_PuzzleUI_Hint:Close()
  self.ViewModel:CloseWidgetByID(self.ControllerID)
end

function c_UMG_PuzzleUI_Hint:Common_Out_OnAnimationEnd()
  if self.HintSystem then
    self.HintSystem:TryRemoveFromHUD()
  end
  _SP.UIManager.UILoader:DestroyCreatedUserWidget(self.ControllerID)
end

return c_UMG_PuzzleUI_Hint
