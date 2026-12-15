local c_UMG_WantedPoster_Background = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WantedPoster_Background:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_Refresh_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Refresh_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Refresh_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Refresh_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Refresh_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_RefreshCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Img_BgMask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Confirm_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Confirm_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Confirm_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Confirm_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Refresh_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  self.WidgetBinding.UMG_Common_Top_WBP_Common_Btn_CloseGroup_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.WidgetSwitcher_Bg_ActiveWidgetIndex = 0
  self.WidgetBinding.Img_BgMask_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_Common_Top_Visibility = UE.ESlateVisibility.Hidden
  self.WidgetBinding.UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = ""
  self.WidgetBinding.UMG_Common_Top_WBP_Common_Title_Txt_System_Text = ""
  self.WidgetBinding.Text_Cost_Text = ""
  self.WidgetBinding.Text_RefreshCount_Text = ""
  self.WidgetBinding.UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = ""
  self.bConfirmButtonDisable = false
  self:SetWidgetLuaBindingLocalizedText("Btn_Refresh_WBPText", 1910000238)
  self:SetWidgetLuaBindingLocalizedText("Btn_Confirm_WBPText", 1910000172)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText", 1000001026)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:LoadCurrencyIcon()
  self.EEventType = self.ParentSubModule.SubModuleConfig.EEventType
  self.EEventTypeToBriefEnumType = self.ParentSubModule.SubModuleConfig.EEventTypeToBriefEnumType
  self.TimeOfBanConfirm = 0.5
  self.Timer_BanConfirm = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_BanConfirm:Bind(self, self.OnBanConfirmEnd)
  self.WantedPosterBackgroundSystem = self:GetSubModuleSystem("WantedPosterBackground")
  self.SM_WantedPosterGameplay = self:GetOtherSubModule("WantedPosterGameplay")
  if not self.SM_WantedPosterGameplay then
    _SP.Logger.LogError("c_UMG_WantedPoster_Background:OnConstruct_Extend SM_WantedPosterGameplay is nil pls check")
    return
  end
  if self.WidgetBP.UMG_Common_Top and self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 0, false)
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:AlwaysShowBtnKeyConsole(true)
  self:SetWidgetLuaBindingValue("Btn_Confirm_Key_Console_Txt_Key_Visibility", UE.ESlateVisibility.HitTestInvisible)
  self:SetWidgetLuaBindingValue("Btn_Refresh_Key_Console_Txt_Key_Visibility", UE.ESlateVisibility.HitTestInvisible)
  self:SetWidgetLuaBindingLocalizedText("Btn_Confirm_Key_Console_WBPText", 1910000346)
  self:SetWidgetLuaBindingLocalizedText("Btn_Refresh_Key_Console_WBPText", 1910000347)
end

function c_UMG_WantedPoster_Background:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:UnRegisterCoreTick()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_WantedPoster_Background:OnShow()
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_WantedPoster_Background:Open()
  self:InitData()
  self:InitView()
  self.Timer_BanConfirm:Start(false, self.TimeOfBanConfirm)
  self:RegisterCoreTick()
  self.ViewModel:OpenWidget(self.WidgetName)
  if self.ParentSubModule then
    self.ParentSubModule:TryCloseAllTips()
  end
end

function c_UMG_WantedPoster_Background:OnHidden()
  self:UnRegisterCoreTick()
  if self.ParentSubModule then
    self.ParentSubModule:TryCloseAllTips()
  end
end

function c_UMG_WantedPoster_Background:RegisterCoreTick()
  self:UnRegisterCoreTick()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_WantedPoster_Background:UnRegisterCoreTick()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_WantedPoster_Background:OnCoreTick(DeltaTime)
  self.Timer_BanConfirm:TickEvent(DeltaTime)
end

function c_UMG_WantedPoster_Background:InitData()
  self.CurEventType = self.WantedPosterBackgroundSystem:GetCurEventType()
  self.CurBackgroundConfig = self.ParentSubModule.SubModuleConfig.EventTypeToBackgroundConfig[self.CurEventType]
  self.bConfirmBtnClickDisable = false
end

function c_UMG_WantedPoster_Background:InitView()
  self:InitBg()
  self:InitTop()
  self:InitRefreshButton()
  self:InitConfirmButton()
end

function c_UMG_WantedPoster_Background:InitRefreshButton()
  local RefreshInfo = self.WantedPosterBackgroundSystem:GetRefreshInfo()
  if RefreshInfo then
    local CurRefreshCount = RefreshInfo.RefreshNum
    local MaxRefreshCount = RefreshInfo.RefreshMax
    if CurRefreshCount <= 0 then
      self.WidgetBinding.SizeBox_Refresh_Visibility = UE.ESlateVisibility.Collapsed
      return
    end
    self.WidgetBinding.SizeBox_Refresh_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    local bIsEnoughCurrency = self:IsCurrencyEnoughForRefresh(RefreshInfo.RefreshCost)
    if bIsEnoughCurrency then
      self:SetWidgetLuaBindingValue("Text_Cost_Text", RefreshInfo.RefreshCost)
    else
      self:SetWidgetLuaBindingValue("Text_Cost_Text", "<H_Red34_A>" .. tostring(RefreshInfo.RefreshCost) .. "</>")
    end
    self:SetWidgetLuaBindingLocalizedText("Text_RefreshCount_Text", 1910000239, nil, CurRefreshCount, MaxRefreshCount)
  else
    self.WidgetBinding.SizeBox_Refresh_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_WantedPoster_Background:IsCurrencyEnoughForRefresh(Cost)
  if not Cost or type(Cost) ~= "number" then
    return false
  end
  local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  local PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not WantedPosterGameplayModule or not PlayerDetailModule then
    return false
  end
  local CurrencyID = WantedPosterGameplayModule:GetWPCurrencyID()
  if not CurrencyID then
    return false
  end
  local ItemCount = PlayerDetailModule:GetItemCount(CurrencyID) or 0
  return Cost <= ItemCount
end

function c_UMG_WantedPoster_Background:InitBg()
  if not self.CurBackgroundConfig.bShowNegativeBg then
    self.WidgetBinding.WidgetSwitcher_Bg_ActiveWidgetIndex = 0
  else
    self.WidgetBinding.WidgetSwitcher_Bg_ActiveWidgetIndex = 1
  end
end

function c_UMG_WantedPoster_Background:GetWantedPosterBriefShowType()
  if self.EEventTypeToBriefEnumType[self.CurEventType] then
    return self.EEventTypeToBriefEnumType[self.CurEventType]
  end
  _SP.Logger.LogError("c_UMG_WantedPoster_Background:GetWantedPosterBriefShowType No BriefShowType pls check")
  return _SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem
end

function c_UMG_WantedPoster_Background:InitTop()
  if not self.CurBackgroundConfig.bShowTop then
    self.WidgetBinding.UMG_Common_Top_Visibility = UE.ESlateVisibility.Hidden
    return
  end
  self.WidgetBinding.UMG_Common_Top_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", self.CurBackgroundConfig.SystemTransID)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText", 1000001026)
  local TopInfoControllerController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  self.TopInfoControllerController = TopInfoControllerController
  if not self.CurBackgroundConfig.bShowTop then
    TopInfoControllerController:SetTag_SPNamedSlot_Custom2(nil)
    TopInfoControllerController:SetTag_SPNamedSlot_Custom3(nil)
    return
  end
  TopInfoControllerController:SetTag_SPNamedSlot_Custom2("SetUp", self.CurBackgroundConfig.ViewButtonIconPath, self.CurBackgroundConfig.ViewButtonTransID, self, self.OnCurrencyListSetUpClick)
  local bShowBriefDesc = self.SM_WantedPosterGameplay:IsDescBriefEnable(self:GetWantedPosterBriefShowType())
  TopInfoControllerController:SetTag_SPNamedSlot_Custom3("Summary_Cell", 1010900106, true == bShowBriefDesc, self, self.OnBriefDescBtnClicked)
  local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if WantedPosterGameplayModule then
    local CurrencyID = WantedPosterGameplayModule:GetWPCurrencyID()
    local CurrencyInfoList = {
      {ItemID = CurrencyID, bShowAddButton = true}
    }
    CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
  end
end

function c_UMG_WantedPoster_Background:InitConfirmButton()
  if self.CurBackgroundConfig.bShowConfirmButton then
    self.WidgetBinding.Img_BgMask_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Btn_Confirm_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.bConfirmBtnClickDisable = false
  else
    self.WidgetBinding.Img_BgMask_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Btn_Confirm_Visibility = UE.ESlateVisibility.Collapsed
    self.bConfirmBtnClickDisable = true
  end
end

function c_UMG_WantedPoster_Background:AttachWidgetToBackground(Widget, ControllerID)
  if not self.WidgetBP.SPNamedSlot_Content then
    return
  end
  if self.ChildControllerID and self.ChildWidgetBP then
    _SP.UIUtil.RemoveChildFromPanel(self.WidgetBP.SPNamedSlot_Content, self.ChildWidgetBP, self.ChildControllerID)
    self.ChildControllerID = nil
    self.ChildWidgetBP = nil
  end
  self.ChildControllerID = ControllerID
  self.ChildWidgetBP = Widget
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.SPNamedSlot_Content, self.WidgetBP, self.ControllerID, Widget, ControllerID)
end

function c_UMG_WantedPoster_Background:SetConfirmButtonDisable(bDisable)
  if not self.WidgetBP.Btn_Confirm then
    return
  end
  if self.bConfirmButtonDisable == bDisable then
    return
  end
  self.bConfirmButtonDisable = bDisable
  self.WidgetBP.Btn_Confirm:WBPSetDisable(bDisable)
  self:OnInputDeviceChanged()
end

function c_UMG_WantedPoster_Background:HideButton()
  self.WidgetBinding.Btn_Confirm_Visibility = UE.ESlateVisibility.Hidden
  self.WidgetBinding.SizeBox_Refresh_Visibility = UE.ESlateVisibility.Hidden
  self.WidgetBinding.Img_BgMask_Visibility = UE.ESlateVisibility.Hidden
  self.bConfirmBtnClickDisable = true
  if self.TopInfoControllerController then
    self.TopInfoControllerController:SetTag_SPNamedSlot_Custom2(nil)
    self.TopInfoControllerController:SetTag_SPNamedSlot_Custom3(nil)
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText", "")
end

function c_UMG_WantedPoster_Background:LoadCurrencyIcon()
  local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if WantedPosterGameplayModule then
    local CurrencyID = WantedPosterGameplayModule:GetWPCurrencyID()
    local PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if PlayerDetailModule then
      local ItemInfo = PlayerDetailModule:GetOtherSubModule("ItemTableReader"):GetItemInfoById(CurrencyID)
      if ItemInfo and ItemInfo.Icon then
        self.IconLoader:LoadIcon(ItemInfo.Icon, self, self.OnLoadedIcon, self.WidgetBP.IconCost)
      end
    end
  end
end

function c_UMG_WantedPoster_Background:OnLoadedIcon(Texture, UImage)
  if not Texture or not UImage then
    return
  end
  UImage:SetBrushFromTexture(Texture)
end

function c_UMG_WantedPoster_Background:OnCurrencyListSetUpClick()
  if self.CurEventType == self.EEventType.RandomReward_Bless then
    _SP.SystemFunctionController:SwitchDependentGroup("HilbertActivatorBagDependent", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {BagType = 2, OpenTabType = 1}, false)
  elseif self.CurEventType == self.EEventType.RandomReward_Relic then
    _SP.SystemFunctionController:SwitchDependentGroup("HilbertActivatorBagDependent", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {BagType = 2, OpenTabType = 2}, false)
  elseif self.CurEventType == self.EEventType.RandomReward_Gem or self.CurEventType == self.EEventType.GemEvolution or self.CurEventType == self.EEventType.GemMerge then
    _SP.SystemFunctionController:SwitchDependentGroup("HilbertActivatorBagDependent", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {BagType = 2, OpenTabType = 0}, false)
  end
end

function c_UMG_WantedPoster_Background:BindEvent_Btn_Refresh_ButtonClickedEvent()
  self.WantedPosterBackgroundSystem:OnRefreshButtonClicked()
end

function c_UMG_WantedPoster_Background:BindEvent_Btn_Confirm_ButtonClickedEvent()
  if self.bConfirmButtonDisable then
    if self.CurBackgroundConfig.DisableTip then
      local PopupModule = self:GetOtherSubModule("Popup")
      if PopupModule then
        PopupModule:ShowToastWidgetByID(self.CurBackgroundConfig.DisableTip)
      end
    end
    return
  end
  if self.Timer_BanConfirm:IsStart() then
    _SP.Logger.LogWarn("c_UMG_WantedPoster_Background:BindEvent_Btn_Confirm_ButtonClickedEvent Timer_BanConfirm ")
    return
  end
  if self.bConfirmBtnClickDisable then
    _SP.Logger.LogWarn("c_UMG_WantedPoster_Background:BindEvent_Btn_Confirm_ButtonClickedEvent Btn_Confirm is not Visible")
    return
  end
  self.WantedPosterBackgroundSystem:OnConfirmButtonClicked()
  local SM_WantedPosterSettlement = self:GetOtherSubModule("WantedPosterSettlement")
  if not SM_WantedPosterSettlement then
    _SP.Logger.LogError("c_UMG_WantedPoster_Background:BindEvent_Btn_Confirm_ButtonClickedEvent SM_WantedPosterSettlement is nil pls check")
    return
  end
  SM_WantedPosterSettlement:CloseAllTips()
end

function c_UMG_WantedPoster_Background:OnBanConfirmEnd()
  self:UnRegisterCoreTick()
end

function c_UMG_WantedPoster_Background:OnInputDeviceChanged(InputDeviceType)
  InputDeviceType = InputDeviceType or _SP.GameSettingSystem:GetCurrentInputDevice()
  local bShowConfirmConsole = false
  local bShowRefreshmConsole = false
  if 1 == InputDeviceType or 2 == InputDeviceType then
    if not self.bConfirmButtonDisable then
      bShowConfirmConsole = true
    end
    bShowRefreshmConsole = true
  else
  end
  self.WidgetBP.Btn_Confirm.Key_Console:SetVisibility(bShowConfirmConsole and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Refresh.Key_Console:SetVisibility(bShowRefreshmConsole and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_WantedPoster_Background:AlwaysShowBtnKeyConsole(bShowBtnKeyConsole)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Confirm, bShowBtnKeyConsole and 2 or 0)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Refresh, bShowBtnKeyConsole and 2 or 0)
end

function c_UMG_WantedPoster_Background:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if 1 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  if UIInputEvent.InputLogicKey then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F then
      self:BindEvent_Btn_Confirm_ButtonClickedEvent()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_R then
      self:BindEvent_Btn_Refresh_ButtonClickedEvent()
      return true
    end
  end
end

function c_UMG_WantedPoster_Background:OnBriefDescBtnClicked()
  self.SM_WantedPosterGameplay:SwitchDescBrief(self:GetWantedPosterBriefShowType())
end

return c_UMG_WantedPoster_Background
