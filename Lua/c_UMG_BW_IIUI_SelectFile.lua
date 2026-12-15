local c_UMG_BW_IIUI_SelectFile = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_IIUI_SelectFile:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SelectFile_CloseButtonVis = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.InspectItemUISystem = self.ParentSubModule.SubSystems.InspectItemUISystem
end

function c_UMG_BW_IIUI_SelectFile:OnUnInitialize()
end

function c_UMG_BW_IIUI_SelectFile:Open()
  self:AddOperation()
  self.bCanExit = self.InspectItemUISystem:CanExitCurScene()
  if self.bCanExit then
    self:SetWidgetLuaBindingValue("SelectFile_CloseButtonVis", UE.ESlateVisibility.Visible)
  else
    self:SetWidgetLuaBindingValue("SelectFile_CloseButtonVis", UE.ESlateVisibility.Collapsed)
  end
  self:PlayAnimation("FadeIn")
  self.bOnClose = false
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_BW_IIUI_SelectFile:Close()
  self:RemoveOperation()
  self.bOnClose = false
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_BW_IIUI_SelectFile:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_BW_IIUI_SelectFile:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListOnKeyboard = {
    {DescID = 1080100029}
  }
  local OperationListOnGamepad = {
    {DescID = 1080100015},
    {DescID = 1080100010}
  }
  if self.bCanExit then
    local Operation = {DescID = 1080100011}
    OperationListOnGamepad[#OperationListOnGamepad + 1] = Operation
  end
  Controller:SetOperationOnKeyboard(OperationListOnKeyboard)
  Controller:SetOperationOnGamepad(OperationListOnGamepad)
end

function c_UMG_BW_IIUI_SelectFile:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_BW_IIUI_SelectFile:OnCurSceneEnd()
  self.InspectItemUISystem:PlayEndAnimation("CloseEye")
end

function c_UMG_BW_IIUI_SelectFile:OnEndAnimationEnd()
  self.InspectItemUISystem:TryExitCurScene()
end

function c_UMG_BW_IIUI_SelectFile:Button_Close_OnButtonClicked()
  if self.bCanExit and not self.bOnClose then
    self.bOnClose = true
    self.InspectItemUISystem:TryExitCurScene()
  end
end

function c_UMG_BW_IIUI_SelectFile:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    self:Button_Close_OnButtonClicked()
    return true
  end
  return false
end

return c_UMG_BW_IIUI_SelectFile
