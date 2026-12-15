local c_UMG_BW_WPUI_RolePopup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_WPUI_RolePopup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextSelectTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextCost = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_OverlayTips = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextCancel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_ConfirmButton = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_ConfirmGrey = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Grey_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.OwnedThoughtSand = 0
  self.ReviveButtonClickState = 0
  self.CharacterIDList = {}
  self.CharacterSelectInfo = {}
  self.CharacterButtonBinds = {}
  self.ReviveUISystem = self.ParentSubModule:GetSubModuleSystem("WantedPosterReviveUI")
  if not self.ReviveUISystem then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_RolePopup : ReviveUISystem is nil")
    return
  end
  self.CostType, self.CostTypePath = self.ReviveUISystem:GetShopCostTypeAndPath()
  self.popup = self:GetOtherSubModule("Popup")
  if not self.popup then
    _SP.Logger.LogError("c_UMG_BW_WPUI_RolePopup:InitCoin popup is nil")
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_RolePopup : PlayerDetailDataModule is nil")
    return
  end
  self.PlayerDetailSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_RolePopup : PlayerDetailSystem is nil")
    return
  end
  self.ReviveSubModule = self:GetOtherSubModule("WantedPosterRevive")
  if not self.ReviveSubModule then
    _SP.Logger.LogError("c_UMG_BW_WPUI_RolePopup : ReviveSubModule is nil")
    return
  end
  self.RevivePopupCloseHandle = self.ReviveSubModule:RegisterRevivePopupClose(self, self.RevivePopupClose)
  self.CharacterListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Item.BP_OnEntryInitialized, self, self.OnCharacterListEntryInitialized)
  self.CharacterListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Item.BP_OnEntryReleased, self, self.OnCharacterListEntryReleased)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_BW_WPUI_RolePopup:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CharacterListInitHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CharacterListReleaseHandle)
  self.ReviveSubModule:UnregisterRevivePopupClose(self.RevivePopupCloseHandle)
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for Index, v in pairs(self.CharacterButtonBinds) do
    self:ClearButtonEvent(Index)
  end
  self.TutorialButtonBinds = {}
  self.CharacterSelectInfo = {}
  self.CharacterIDList = {}
end

function c_UMG_BW_WPUI_RolePopup:OnShow()
  self.CharacterIDList = self.ReviveUISystem:GetReviveCharacterIDInfo()
  self.WidgetBP.List_Item:BP_SetListItems(#self.CharacterIDList)
  self:InitCoin()
  self:InitRevive()
  self:AddOperation()
end

function c_UMG_BW_WPUI_RolePopup:OnHidden()
  if self.popup and self.bindCurrencyCreateHandle then
    self.popup:UnRegisterOnCurrencyCreateFinished(self.bindCurrencyCreateHandle)
    self.bindCurrencyCreateHandle = nil
    self.popup:OnDestroyCreatedUserWidget(self.WidgetName)
  end
  self:RemoveOperation()
end

function c_UMG_BW_WPUI_RolePopup:InitRevive()
  self.OwnedThoughtSand = _SP.NetWork:GetMoneyAmount(self.CostType)
  self.WidgetBP.UMG_Common_Popup.Button_Cancel:SetVisibility(UE.ESlateVisibility.Hidden)
  self.WidgetBP.UMG_Common_Popup.Button_Confirm:SetVisibility(UE.ESlateVisibility.Hidden)
  self:SetWidgetLuaBindingValue("Vis_ConfirmButton", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Vis_ConfirmGrey", UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingValue("Vis_OverlayTips", UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingLocalizedText("TextConfirm", 1700000029)
  self:SetWidgetLuaBindingLocalizedText("Btn_Grey_ButtonText_Text", 1700000029)
  self:SetWidgetLuaBindingLocalizedText("TextCancel", 1700000030)
  self:SetWidgetLuaBindingLocalizedText("TextTitle", 1910000083)
  self:UpdateReviveSelectInfo()
end

function c_UMG_BW_WPUI_RolePopup:ClearButtonEvent(Index)
  local BindInfo = self.CharacterButtonBinds[Index]
  if not BindInfo then
    return
  end
  if BindInfo.OnClicked then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.OnClicked)
  end
  if BindInfo.OnHovered then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.OnHovered)
  end
  if BindInfo.OnUnhovered then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.OnUnhovered)
  end
  self.CharacterButtonBinds[Index] = nil
end

function c_UMG_BW_WPUI_RolePopup:OnCharacterListEntryInitialized(delegateID, Index, Widget)
  local TableIndex = Index + 1
  local CharacterInstID = self.CharacterIDList[TableIndex]
  local RoleBaseInfo = self.PlayerDetailSystem:GetCharacterBaseInfo(CharacterInstID)
  local HeadIconPath = _SP.UIManager.UIIconManager:GetCharacterCardIcon(RoleBaseInfo.character_id)
  local IconPath = HeadIconPath
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIconMaterial, Index)
  local Level = RoleBaseInfo.level
  local ElementType = RoleBaseInfo.Element_Type
  local RareType = RoleBaseInfo.Rare_Type
  local RareIconPathId = RareType or 1
  local BGPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Mid_2K, RareIconPathId)
  self.IconLoader:LoadIcon(BGPath, self, self.OnLoadIcon, Index, "Image_BG")
  local ElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, ElementType)
  self.IconLoader:LoadIcon(ElementInfo.ElementIcon, self, self.OnLoadIcon, Index, "Image_Attribute")
  if self.CharacterButtonBinds[TableIndex] == nil then
    self.CharacterButtonBinds[TableIndex] = {}
    self.CharacterButtonBinds[TableIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnClicked, self, self.OnCharacterClick, TableIndex)
    self.CharacterButtonBinds[TableIndex].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnHovered, self, self.OnCharacterHoverd, TableIndex)
    self.CharacterButtonBinds[TableIndex].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnUnhovered, self, self.OnCharacterUnhoverd, TableIndex)
  end
  self.CharacterSelectInfo[TableIndex] = {}
  self.CharacterSelectInfo[TableIndex].CharacterID = CharacterInstID
  self.CharacterSelectInfo[TableIndex].CheckState = false
  self.CharacterSelectInfo[TableIndex].Widget = Widget
  Widget.Text_Level:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(Level))
  Widget.Image_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_BW_WPUI_RolePopup:OnCharacterListEntryReleased(delegateID, Index, Widget)
  self:ClearButtonEvent(Index + 1)
end

function c_UMG_BW_WPUI_RolePopup:UpdateReviveSelectInfo()
  local SelectNum = 0
  for i, v in ipairs(self.CharacterSelectInfo) do
    if v.CheckState == true then
      SelectNum = SelectNum + 1
    end
  end
  local CostMoney = self.ReviveUISystem:GetReviveCostMoney(SelectNum)
  local CostText = _SP.MultiLanguageManager:GetLanguageTransData(1910000085)
  if CostMoney > self.OwnedThoughtSand then
    CostText = CostText .. "<img id=\"Currency_ThoughtSand\"></>" .. "<S_Warn18>" .. CostMoney .. "</>"
  else
    CostText = CostText .. "<img id=\"Currency_ThoughtSand\"></>" .. CostMoney
  end
  self:SetWidgetLuaBindingValue("TextCost", CostText)
  local SelectNumText = string.format("<S_Highlight21>%s</>", tostring(SelectNum))
  self:SetWidgetLuaBindingLocalizedText("TextSelectTips", 1910000084, nil, SelectNumText, #self.CharacterIDList)
  if 0 == SelectNum then
    self.ReviveButtonClickState = 1
    self:SetWidgetLuaBindingValue("Vis_ConfirmButton", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Vis_ConfirmGrey", UE.ESlateVisibility.Visible)
  elseif CostMoney > self.OwnedThoughtSand then
    self.ReviveButtonClickState = 2
    self:SetWidgetLuaBindingValue("Vis_ConfirmButton", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Vis_ConfirmGrey", UE.ESlateVisibility.Visible)
  else
    self.ReviveButtonClickState = 0
    self:SetWidgetLuaBindingValue("Vis_ConfirmButton", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingValue("Vis_ConfirmGrey", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BW_WPUI_RolePopup:InitCoin()
  self.popup:OnCreateCurrencyWidget(self.WidgetName)
  self.bindCurrencyCreateHandle = self.popup:RegisterOnCurrencyCreateFinished(self, self.OnShowCurrencyWidget)
end

function c_UMG_BW_WPUI_RolePopup:OnShowCurrencyWidget()
  local UMG_Common_CurrencyList = self.popup:OnGetCurrencyWidgetByTag(self.WidgetName)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Ol_StaminaCurrency, self.WidgetBP, self.ControllerID, UMG_Common_CurrencyList.WidgetBP, UMG_Common_CurrencyList.ControllerID)
  local currencyTypeList = {}
  currencyTypeList[1] = self.CostType
  UMG_Common_CurrencyList:OnShowListCurrency(currencyTypeList)
  self.popup:GetViewModel():OpenWidgetByID(UMG_Common_CurrencyList.ControllerID)
end

function c_UMG_BW_WPUI_RolePopup:OnLoadIconMaterial(Texture, Index)
  if not Texture then
    return
  end
  local Widget = self.WidgetBP.List_Item:GetEntryWidgetFromItem(Index)
  if not Widget then
    return
  end
  local ImageMaterial = Widget.Image_Head:GetDynamicMaterial()
  if not ImageMaterial then
    return
  end
  ImageMaterial:SetTextureParameterValue("BaseTexture", Texture)
end

function c_UMG_BW_WPUI_RolePopup:OnLoadIcon(Texture, Index, NodeWidget)
  if not Texture then
    return
  end
  local Widget = self.WidgetBP.List_Item:GetEntryWidgetFromItem(Index)
  if not Widget then
    return
  end
  Widget[NodeWidget]:SetBrushFromTexture(Texture)
end

function c_UMG_BW_WPUI_RolePopup:OnCharacterHoverd(DelegateID, TableIndex)
  self.HoveredCharacterDelegateID = DelegateID
  self.HoveredCharacterIndex = TableIndex
end

function c_UMG_BW_WPUI_RolePopup:OnCharacterUnhoverd(DelegateID, TableIndex)
  if self.HoveredCharacterDelegateID == DelegateID and self.HoveredCharacterIndex == TableIndex then
    self.HoveredCharacterDelegateID = nil
    self.HoveredCharacterIndex = nil
  end
end

function c_UMG_BW_WPUI_RolePopup:OnCharacterClick(DelegateID, TableIndex, CheckInputDevice)
  if nil == CheckInputDevice and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    if 1 == self.ReviveButtonClickState or 2 == self.ReviveButtonClickState then
      self:Button_Grey_OnButtonClicked()
    else
      self:Button_Confirm_OnButtonClicked()
    end
    return
  end
  local CharacterSelectInfo = self.CharacterSelectInfo[TableIndex]
  local CheckState = CharacterSelectInfo.CheckState
  local Widget = CharacterSelectInfo.Widget
  if true == CheckState then
    Widget.Image_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.Image_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.CharacterSelectInfo[TableIndex].CheckState = not CheckState
  self:UpdateReviveSelectInfo()
end

function c_UMG_BW_WPUI_RolePopup:Button_Confirm_OnButtonClicked()
  if 0 == self.ReviveButtonClickState then
    local SelectReviveCharacterIDs = {}
    for i, v in ipairs(self.CharacterSelectInfo) do
      if v.CheckState == true then
        SelectReviveCharacterIDs[#SelectReviveCharacterIDs + 1] = v.CharacterID
      end
    end
    self.ReviveUISystem:ReviveCharacters(SelectReviveCharacterIDs)
  end
end

function c_UMG_BW_WPUI_RolePopup:Button_Cancel_OnButtonClicked()
  self.ReviveUISystem:TryExitSystem()
end

function c_UMG_BW_WPUI_RolePopup:Button_Close_OnButtonClicked()
  self.ReviveUISystem:TryExitSystem()
end

function c_UMG_BW_WPUI_RolePopup:Button_Grey_OnButtonClicked()
  if 1 == self.ReviveButtonClickState then
    self.popup:ShowToastWidgetByID(1910000105)
  elseif 2 == self.ReviveButtonClickState then
    self.popup:ShowToastWidgetByID(1910000095)
  end
end

function c_UMG_BW_WPUI_RolePopup:RevivePopupClose(CloseReason)
  if 1 == CloseReason then
  end
end

function c_UMG_BW_WPUI_RolePopup:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    if true == bIsTrigger then
      self:Button_Cancel_OnButtonClicked()
    end
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A then
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_X then
    if true == bIsTrigger then
      self:OnCharacterClick(nil, self.HoveredCharacterIndex, false)
    end
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Left then
    if true == bIsTrigger then
      local NewHoveredCharacterIndex = self.HoveredCharacterIndex - 1
      if NewHoveredCharacterIndex >= 1 then
        _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_Item, NewHoveredCharacterIndex - 1)
      end
    end
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Right then
    if true == bIsTrigger then
      local NewHoveredCharacterIndex = self.HoveredCharacterIndex + 1
      if NewHoveredCharacterIndex < #self.CharacterSelectInfo then
        _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_Item, NewHoveredCharacterIndex - 1)
      end
    end
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RS then
    return false
  end
  return true
end

function c_UMG_BW_WPUI_RolePopup:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_BW_WPUI_RolePopup:OnOperationLoaded(Controller)
  self.OperationController = Controller
  if self.WidgetBP.Overlay_Operation then
    local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
    OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
    OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  end
  local OperationList_Gamepad = {
    {DescID = 1910000176}
  }
  self.OperationController:SetOperationOnGamepad(OperationList_Gamepad)
end

function c_UMG_BW_WPUI_RolePopup:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

return c_UMG_BW_WPUI_RolePopup
