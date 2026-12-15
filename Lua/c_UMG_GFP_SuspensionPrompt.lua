local c_UMG_GFP_SuspensionPrompt = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GFP_SuspensionPrompt:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_Other_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.Button_Other_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.CanvasSlot_Main = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.MenuAnchor_Main)
  self.MenuAnchorChanged = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.EventMenuAnchor_MainChanged, self, self.OnMenuAnchorChanged)
  self.MenuAnchorController = _SP.MakeClass("Module/CommonSubModule/SubModule_GlobalFloatingPrompt/Controller/lt_Controller_SuspensionPrompt_Item").New(self)
  self.CurrentOpenRequest = nil
  self.bKeepMenuAnchorOpen = false
  self.PassthroughInputType = nil
end

function c_UMG_GFP_SuspensionPrompt:OnUnInitialize()
  if self.MenuAnchorController then
    self.MenuAnchorController:Destruct()
    self.MenuAnchorController = nil
  end
  if self.MenuAnchorChanged then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MenuAnchorChanged)
  end
end

function c_UMG_GFP_SuspensionPrompt:OnShow()
end

function c_UMG_GFP_SuspensionPrompt:OnHidden()
end

function c_UMG_GFP_SuspensionPrompt:Common_Out_OnAnimationEnd()
  self.bParentPendingHide = true
  self:TryHideParent()
end

function c_UMG_GFP_SuspensionPrompt:SetMenuAnchorData(Target, InConfigData, BorderStyleData, ...)
  self.PassthroughInputType = InConfigData.PassthroughInputType or _SP.DataManager.DataEnumTypeConfig.PassthroughInputType.Consume
  if self.bIsHidingItem then
    self:ForceFinishHide(true)
    if self.bIsHidingItem then
      return nil
    end
  end
  if self.bIsShow then
    if self:IsSameOpenRequest(Target, InConfigData) then
      return nil
    end
    self:ApplyMenuAnchorLayout(Target, InConfigData, BorderStyleData)
    self.MenuAnchorController:CloseNowItem(nil, true)
    self.CurrentOpenRequest = {
      Target = Target,
      UMGItemName = InConfigData.UMGItemName,
      SubModuleName = InConfigData.SubModuleName
    }
    return self.MenuAnchorController:SetCurrentDisplayComponent(Target, InConfigData, BorderStyleData, ...)
  end
  self:ApplyMenuAnchorLayout(Target, InConfigData, BorderStyleData)
  self:ShowItem()
  self.CurrentOpenRequest = {
    Target = Target,
    UMGItemName = InConfigData.UMGItemName,
    SubModuleName = InConfigData.SubModuleName
  }
  return self.MenuAnchorController:SetCurrentDisplayComponent(Target, InConfigData, BorderStyleData, ...)
end

function c_UMG_GFP_SuspensionPrompt:ApplyMenuAnchorLayout(Target, InConfigData, BorderStyleData)
  local ControlSize = UE.FVector2D(0, 0)
  local Ret, ScreenStartPos, ScreenEndPos = UE.UUWidgetExtensionHelper.GetUserWidgetShowInScreen(Target)
  if Ret then
    ControlSize = UE.UKismetMathLibrary.GetAbs2D(ScreenStartPos - ScreenEndPos)
  end
  local offset = InConfigData.Offset or {0, 0}
  if InConfigData.DisplayModeType ~= _SP.DataManager.DataEnumTypeConfig.DisplayModeType.None and BorderStyleData and BorderStyleData.BorderSize then
    if InConfigData.DisplayDirectionType == UE.EMenuPlacement.MenuPlacement_BelowAnchor or InConfigData.DisplayDirectionType == UE.EMenuPlacement.MenuPlacement_AboveAnchor then
      offset[1] = BorderStyleData.BorderSize * -1
    elseif InConfigData.DisplayDirectionType == UE.EMenuPlacement.MenuPlacement_MenuRight or InConfigData.DisplayDirectionType == UE.EMenuPlacement.MenuPlacement_MenuLeft then
      offset[2] = BorderStyleData.BorderSize
    end
  end
  self.CanvasSlot_Main:SetPosition(ScreenStartPos + UE.FVector2D(offset[1], offset[2]))
  self.CanvasSlot_Main:SetSize(ControlSize)
  self.WidgetBP.MenuAnchor_Main:SetPlacement(InConfigData.DisplayDirectionType or 0)
end

function c_UMG_GFP_SuspensionPrompt:IsSameOpenRequest(Target, InConfigData)
  local Current = self.CurrentOpenRequest
  if not Current or not InConfigData then
    return false
  end
  return Current.Target == Target and Current.UMGItemName == InConfigData.UMGItemName and Current.SubModuleName == InConfigData.SubModuleName
end

function c_UMG_GFP_SuspensionPrompt:GetNowItemController()
  return self.MenuAnchorController:GetItemController()
end

function c_UMG_GFP_SuspensionPrompt:TryGetItemWidget()
  return self.WidgetBP.MenuAnchor_Main:GetMenuWidget()
end

function c_UMG_GFP_SuspensionPrompt:OnMenuAnchorChanged()
  if not self.WidgetBP.IsMenuOpen then
    self:BindEvent_Button_Other_OnClicked()
  end
end

function c_UMG_GFP_SuspensionPrompt:BindEvent_Button_Other_OnClicked()
  self:HideItem()
end

function c_UMG_GFP_SuspensionPrompt:ShowItem()
  self.WidgetBinding.Button_Other_Visibility = UE.ESlateVisibility.Visible
  self.ViewModel:OpenWidget("UMG_GFP_SuspensionPrompt")
  local ItemWidget = self.WidgetBP.MenuAnchor_Main:Open()
  ItemWidget = ItemWidget or self.WidgetBP.MenuAnchor_Main:GetMenuWidget()
  self.MenuAnchorController:SetSelfWidgetItem(ItemWidget)
end

function c_UMG_GFP_SuspensionPrompt:OnExitKeyExecute()
  self:HideItem()
  return true
end

function c_UMG_GFP_SuspensionPrompt:HideItem()
  if self.bIsHidingItem or not self.bIsShow then
    return
  end
  self.CurrentOpenRequest = nil
  self.bIsHidingItem = true
  self.bChildFullyRemoved = false
  self.bParentPendingHide = false
  self.MenuAnchorController:CloseNowItem(function()
    self.bChildFullyRemoved = true
    self:TryHideParent()
  end)
  self.ViewModel:CloseWidget("UMG_GFP_SuspensionPrompt")
end

function c_UMG_GFP_SuspensionPrompt:TryHideParent()
  if not self.bChildFullyRemoved or not self.bParentPendingHide then
    return
  end
  self.bChildFullyRemoved = false
  self.bParentPendingHide = false
  if not self.bKeepMenuAnchorOpen and self.WidgetBP and self.WidgetBP.MenuAnchor_Main then
    self.WidgetBP.MenuAnchor_Main:Close()
  end
  self.WidgetBinding.Button_Other_Visibility = UE.ESlateVisibility.Collapsed
  local FloatingWindowSystem = self.ParentSubModule:GetSubModuleSystem("FloatingWindowSystem")
  if FloatingWindowSystem then
    FloatingWindowSystem:BroadcastFloatingWindowClose()
  end
  c_UMG_GFP_SuspensionPrompt.Super.Common_Out_OnAnimationEnd(self)
  self.bIsHidingItem = false
end

function c_UMG_GFP_SuspensionPrompt:ForceFinishHide(bKeepMenuOpen)
  if not self.bIsHidingItem or self.bForceFinishingHide then
    return
  end
  self.bForceFinishingHide = true
  self.bKeepMenuAnchorOpen = true == bKeepMenuOpen
  self.bChildFullyRemoved = true
  self.bParentPendingHide = true
  local MenuAnchorController = self.MenuAnchorController
  if MenuAnchorController then
    if MenuAnchorController.WidgetBP and MenuAnchorController.WidgetBP:IsValid() then
      MenuAnchorController.WidgetBP:StopAllAnimations()
    end
    MenuAnchorController:FinishCloseNowItem()
  end
  if self.bIsHidingItem then
    self.bChildFullyRemoved = true
    self.bParentPendingHide = true
    self:TryHideParent()
  end
  self.bKeepMenuAnchorOpen = false
  self.bForceFinishingHide = false
end

function c_UMG_GFP_SuspensionPrompt:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger or not self.bIsShow then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
    local PassthroughInputType = _SP.DataManager.DataEnumTypeConfig.PassthroughInputType
    if self.PassthroughInputType == PassthroughInputType.DoNotProcess then
      return false
    end
    self:HideItem()
    if self.PassthroughInputType == PassthroughInputType.Passthrough then
      return false
    end
    return true
  end
  return false
end

return c_UMG_GFP_SuspensionPrompt
