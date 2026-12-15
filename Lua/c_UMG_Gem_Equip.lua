local c_UMG_Gem_Equip = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Gem_Equip:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PCOrMobile = _SP.CommonDefine.WidgetLuaBindingType.int32,
    GemSystemTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DefaultBackBtnIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.GemUISystem = self.ParentSubModule.SubSystems.GemUISystem
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.CurrencyCreateHandle = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_Gem_Equip:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Gem_Equip:OnShow()
  self:SetWidgetLuaBindingLocalizedText("GemSystemTitle", 1700000010)
  local _suffix = ""
  self:SetWidgetLuaBindingValue("PCOrMobile", 0)
  _suffix = "_PC"
  local SelfControllerID = self.ControllerID
  local SelfWidgetBP = self.WidgetBP
  local WidgetName = "UMG_Gem_Equip_CharacterList"
  local ChildLuaObject = self.ViewModel:GetWidgetLuaObject(WidgetName)
  local OverlaySlot = _SP.UIUtil.AddChildToPanel(SelfWidgetBP[WidgetName .. _suffix], SelfWidgetBP, SelfControllerID, ChildLuaObject.WidgetBP, ChildLuaObject.ControllerID)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  self.ViewModel:OpenWidget(WidgetName)
  WidgetName = "UMG_Gem_Equip_CharacterList_List"
  ChildLuaObject = self.ViewModel:GetWidgetLuaObject(WidgetName)
  OverlaySlot = _SP.UIUtil.AddChildToPanel(SelfWidgetBP[WidgetName .. _suffix], SelfWidgetBP, SelfControllerID, ChildLuaObject.WidgetBP, ChildLuaObject.ControllerID)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  self.ViewModel:OpenWidget(WidgetName)
  WidgetName = "UMG_Gem_Equip_SelecteGem"
  ChildLuaObject = self.ViewModel:GetWidgetLuaObject(WidgetName)
  OverlaySlot = _SP.UIUtil.AddChildToPanel(SelfWidgetBP[WidgetName .. _suffix], SelfWidgetBP, SelfControllerID, ChildLuaObject.WidgetBP, ChildLuaObject.ControllerID)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  self.ViewModel:OpenWidget(WidgetName)
  WidgetName = "UMG_Gem_Equip_GemInfo"
  ChildLuaObject = self.ViewModel:GetWidgetLuaObject(WidgetName)
  OverlaySlot = _SP.UIUtil.AddChildToPanel(SelfWidgetBP[WidgetName .. _suffix], SelfWidgetBP, SelfControllerID, ChildLuaObject.WidgetBP, ChildLuaObject.ControllerID)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  self.ViewModel:OpenWidget(WidgetName)
  self:SetMainCloseBtnVisi(true)
  self:CreateCurrencyWidget()
  self.DelegateHandle_OnDragStart = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.DragRegion.OnDragStart, self, self.OnDragStart)
  self.DelegateHandle_OnDragEnd = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.DragRegion.OnDragEnd, self, self.OnDragEnd)
  self.DelegateHandle_OnDragJudgeFail = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.DragRegion.OnDragJudgeFail, self, self.OnDragJudgeFail)
end

function c_UMG_Gem_Equip:SetMainCloseBtnVisi(iShow)
  if iShow then
    self.WidgetBP.UMG_Common_Top.UMG_Common_Close_Btn:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.UMG_Common_Top.UMG_Common_Close_Btn:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Gem_Equip:OnHidden()
  local WidgetName = "UMG_Gem_Equip_CharacterList"
  self.ViewModel:CloseWidget(WidgetName)
  WidgetName = "UMG_Gem_Equip_SelecteGem"
  self.ViewModel:CloseWidget(WidgetName)
  WidgetName = "UMG_Gem_Equip_GemInfo"
  self.ViewModel:CloseWidget(WidgetName)
  self:RemoveOperation()
  self:ClearCurrencyWidget()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_OnDragStart)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_OnDragEnd)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_OnDragJudgeFail)
end

function c_UMG_Gem_Equip:BtnClose_OnButtonClicked()
  self:CloseWidget()
end

function c_UMG_Gem_Equip:CloseWidget()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_Gem_Equip:_Out_OnAnimationEnd()
end

function c_UMG_Gem_Equip:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_Gem_Equip:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_All:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListGamepad = {
    {DescID = 1010700144},
    {DescID = 1000012121},
    {DescID = 1000012122}
  }
  Controller:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_Gem_Equip:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_Gem_Equip:OnExitKeyExecute()
  self.bExitFromKey = true
  self:CloseWidget()
  return true
end

function c_UMG_Gem_Equip:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Right then
    self:OnGamepadRightKey()
  end
  return false
end

function c_UMG_Gem_Equip:OnGamepadRightKey()
  local WidgetName = "UMG_Gem_Equip_SelecteGem"
  local ChildLuaObject = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if nil == ChildLuaObject then
    return
  end
  if ChildLuaObject.OnCheckAllStateChanged then
    local IsCheckedState = ChildLuaObject.WidgetBP.CheckBox_AllJeweled:IsChecked()
    ChildLuaObject.WidgetBP.CheckBox_AllJeweled:SetIsChecked(not IsCheckedState)
    ChildLuaObject:OnCheckAllStateChanged()
  end
end

function c_UMG_Gem_Equip:OnGamepadDownKey()
  local WidgetName = "UMG_Gem_Equip_CharacterList"
  local ChildLuaObject = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if nil == ChildLuaObject then
    return
  end
  if ChildLuaObject.Button_AllTeamList_OnButtonClicked then
    ChildLuaObject:Button_AllTeamList_OnButtonClicked()
  end
end

function c_UMG_Gem_Equip:OnGamepadXKey()
  local WidgetName = "UMG_Gem_Equip_CharacterList"
  local ChildLuaObject = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if nil == ChildLuaObject then
    return
  end
  if 0 ~= ChildLuaObject.ViewModel.RecommendBtnIndex then
    return
  end
  if ChildLuaObject.Button_Recommend_OnButtonClicked then
    ChildLuaObject:Button_Recommend_OnButtonClicked()
  end
end

function c_UMG_Gem_Equip:OnGamepadYKey()
  local WidgetName = "UMG_Gem_Equip_GemInfo"
  local ChildLuaObject = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if nil == ChildLuaObject or 0 == ChildLuaObject.ViewModel.InfoShowIndex then
    return
  end
  if 0 == ChildLuaObject.ViewModel.InfoBtnState and ChildLuaObject.Button_ChangeGem_OnEquipButtonClicked then
    ChildLuaObject:Button_ChangeGem_OnEquipButtonClicked()
    return
  end
  if 1 == ChildLuaObject.ViewModel.InfoBtnState and ChildLuaObject.Button_ChangeGem_OnUnInstallButtonClicked then
    ChildLuaObject:Button_ChangeGem_OnUnInstallButtonClicked()
    return
  end
end

function c_UMG_Gem_Equip:OnGamepadLSKey()
  local WidgetName = "UMG_Gem_Equip_SelecteGem"
  local ChildLuaObject = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if nil == ChildLuaObject then
    return
  end
  if ChildLuaObject.OnClick_FilterBtn then
    ChildLuaObject:OnClick_FilterBtn()
  end
end

function c_UMG_Gem_Equip:OnGamepadRBKey()
  local WidgetName = "UMG_Gem_Equip_CharacterList"
  local ChildLuaObject = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if nil == ChildLuaObject then
    return
  end
  if ChildLuaObject.Btn_Right_OnButtonClicked then
    ChildLuaObject:Btn_Right_OnButtonClicked()
  end
  local GemUISystem = ChildLuaObject.GemUISystem
  if nil == GemUISystem then
    return
  end
  self:RefreshGemNavigation(GemUISystem)
end

function c_UMG_Gem_Equip:OnGamepadLBKey()
  local WidgetName = "UMG_Gem_Equip_CharacterList"
  local ChildLuaObject = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if nil == ChildLuaObject then
    return
  end
  if ChildLuaObject.Btn_Left_OnButtonClicked then
    ChildLuaObject:Btn_Left_OnButtonClicked()
  end
  local GemUISystem = ChildLuaObject.GemUISystem
  if nil == GemUISystem then
    return
  end
  self:RefreshGemNavigation(GemUISystem)
end

function c_UMG_Gem_Equip:RefreshGemNavigation(GemUISystem)
  local TeamInfo = GemUISystem:GetPreviewTeamInfo()
  if nil == TeamInfo then
    return
  end
  local Characters = TeamInfo.Characters
  local CharactersNum = #Characters
  if CharactersNum <= 0 then
    GemUISystem:SetGemNavigation(false)
    return
  end
  local allZero = true
  for i = 1, #Characters do
    if 0 ~= Characters[i] then
      allZero = false
      break
    end
  end
  GemUISystem:SetGemNavigation(not allZero)
end

function c_UMG_Gem_Equip:OnShowCurrencyWidget()
  local UMG_Common_CurrencyList = self.PopupModule:OnGetCurrencyWidgetByTag(self.WidgetName)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_Common_Top.Overlay_CurrencyList, self.WidgetBP, self.ControllerID, UMG_Common_CurrencyList.WidgetBP, UMG_Common_CurrencyList.ControllerID)
  self.PopupModule:GetViewModel():OpenWidget("UMG_Common_CurrencyList")
  UMG_Common_CurrencyList:OnShowRuleBtn("Gem")
  UMG_Common_CurrencyList.WidgetBP.SizeBox_ListCurrency:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Gem_Equip:CreateCurrencyWidget()
  if self.PopupModule then
    self.PopupModule:OnCreateCurrencyWidget(self.WidgetName)
    self.CurrencyCreateHandle = self.PopupModule:RegisterOnCurrencyCreateFinished(self, self.OnShowCurrencyWidget)
  else
    _SP.Logger.LogError("c_UMG_Gem_Equip:OnShow popup is nil")
  end
end

function c_UMG_Gem_Equip:ClearCurrencyWidget()
  if self.PopupModule and self.CurrencyCreateHandle then
    self.PopupModule:UnRegisterOnCurrencyCreateFinished(self.CurrencyCreateHandle)
    self.CurrencyCreateHandle = nil
    self.PopupModule:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_Gem_Equip:OnPressedDragWidget(GemIconPath, DragDirection)
  local DragWidget = self.WidgetBP.DragRegion:GetDragInWidget()
  if not DragWidget then
    return
  end
  local SelecteGemLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Gem_Equip_SelecteGem")
  if SelecteGemLuaObject then
    SelecteGemLuaObject.WidgetBP.UniFallView_JeweledList:SetIsPointerScrollingEnabled(false)
  end
  self.IconLoader:LoadIcon(GemIconPath, self, self.OnLoadMaterialIcon, DragWidget.Image_JeweledIcon, "BaseTexture")
  self.WidgetBP.DragRegion:SetDragDirection(DragDirection)
  self.WidgetBP.DragRegion:StartJudgeDrag()
end

function c_UMG_Gem_Equip:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_Gem_Equip:OnDragStart()
  _SP.Logger.LogFormat("c_UMG_Gem_Equip:OnDragStart !!!")
  local SelecteGemLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Gem_Equip_SelecteGem")
  if SelecteGemLuaObject then
    SelecteGemLuaObject:SetDragHoverVisi(true)
  end
  self.GemUISystem:SetDragIcon(false)
  self.GemUISystem:SetInDragMode(true)
  self.GemUISystem:CheckCanDragInSlot()
end

function c_UMG_Gem_Equip:OnDragEnd()
  _SP.Logger.LogFormat("c_UMG_Gem_Equip:OnDragEnd !!!")
  local SelecteGemLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Gem_Equip_SelecteGem")
  if SelecteGemLuaObject then
    SelecteGemLuaObject.WidgetBP.UniFallView_JeweledList:SetIsPointerScrollingEnabled(true)
    SelecteGemLuaObject:SetDragHoverVisi(false)
  end
  self.GemUISystem:DragInGem()
  self.GemUISystem:SetInDragMode(false)
  self.GemUISystem:ClearCanDragInSlot()
end

function c_UMG_Gem_Equip:OnDragJudgeFail()
  _SP.Logger.LogFormat("c_UMG_Gem_Equip:OnDragJudgeFail !!!")
  local SelecteGemLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Gem_Equip_SelecteGem")
  if SelecteGemLuaObject then
    SelecteGemLuaObject.WidgetBP.UniFallView_JeweledList:SetIsPointerScrollingEnabled(true)
  end
end

function c_UMG_Gem_Equip:IsGemUIActive()
  return self.bIsShow and not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Common_Out)
end

return c_UMG_Gem_Equip
