local c_UMG_WPUI_SecondComfirm = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_SecondComfirm:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_SecondTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SecondCancel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SecondComfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SecondTip = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.SettlementUISystem = self.ParentSubModule:GetSubModuleSystem("WantedPosterSettlementUI")
  self.AwardList = {}
  self.RewardListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Award.BP_OnEntryInitialized, self, self.OnRewardInitialized)
  self.UniFallViewReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Award.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.ShowItemBPDelegateList = {}
  self.ItemClickedBind = {}
end

function c_UMG_WPUI_SecondComfirm:OnUnInitialize()
  self.AwardList = {}
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardListHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewReleaseHandle)
  self.WidgetBP.List_Award:ClearItems()
  self:ClearBind()
end

function c_UMG_WPUI_SecondComfirm:OnShow()
  self.OnInputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.UpdateDeviceView)
  self:UpdateDeviceView(_SP.GameSettingSystem:GetCurrentInputDevice())
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Popup.Button_Cancel, 2)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Popup.Button_Confirm, 1)
end

function c_UMG_WPUI_SecondComfirm:OnHidden()
  if self.OnInputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnInputDeviceChangedHandle)
    self.OnInputDeviceChangedHandle = nil
  end
  self:ClearBind()
end

function c_UMG_WPUI_SecondComfirm:ClearBind()
  for key, value in pairs(self.ShowItemBPDelegateList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(value)
  end
  for k, v in pairs(self.ItemClickedBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.ItemClickedBind = {}
end

function c_UMG_WPUI_SecondComfirm:InitData(Params)
  if Params and Params.StepUniID then
    self.AwardList = self.SettlementUISystem:AnalysisReward(Params.StepUniID, Params.HistoryUnlimitedNum)
    self.WidgetBP.List_Award:BP_SetListItems(#self.AwardList)
  else
    _SP.Logger.LogWarn("c_UMG_WPUI_SecondComfirm InitData() Params are not Enough")
  end
  self:SetWidgetLuaBindingLocalizedText("Text_SecondTitle", 1910000041)
  self:SetWidgetLuaBindingLocalizedText("Text_SecondTip", 1910000042)
  self:SetWidgetLuaBindingLocalizedText("Text_SecondComfirm", 1910000043)
  self:SetWidgetLuaBindingLocalizedText("Text_SecondCancel", 1910000044)
  if self.AwardList and #self.AwardList > 0 then
    self.WidgetBP.List_Award:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.List_Award:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingLocalizedText("Text_SecondTip", 1910000248)
  end
end

function c_UMG_WPUI_SecondComfirm:OnRewardInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local RewardInfo = self.AwardList[TableIndex]
  local ItemID = tonumber(RewardInfo.ItemID)
  local ItemNum = tonumber(RewardInfo.Num)
  local Args = {
    bShowMarkers = false,
    bShowItemNum = true,
    bShowSatiety = false
  }
  if self.ShowItemBPDelegateList[TableIndex] then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.ShowItemBPDelegateList[TableIndex])
  end
  self.ShowItemBPDelegateList[TableIndex] = _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, Widget, ItemID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mid_2K, Args)
  Widget.TextBlock_ItemNum:SetText(ItemNum)
  self.ItemClickedBind[TableIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_OnSele.OnClicked, self, self.OnItemClick, TableIndex)
end

function c_UMG_WPUI_SecondComfirm:OnEntryReleased(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  if self.ItemClickedBind[TableIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickedBind[TableIndex])
    self.ItemClickedBind[TableIndex] = nil
  end
end

function c_UMG_WPUI_SecondComfirm:OnItemClick(DelegateID, Index)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_WPUI_SecondComfirm : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local a = {}
  for _, v in pairs(self.AwardList) do
    a[#a + 1] = tonumber(v.ItemID)
  end
  local args = {ItemListIds = a, CurClickIndex = Index}
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_WPUI_SecondComfirm:Button_Comfirm_OnButtonClicked()
  self:CloseSelfPopup(true)
end

function c_UMG_WPUI_SecondComfirm:Button_Cancel_OnButtonClicked()
  self:CloseSelfPopup(false)
end

function c_UMG_WPUI_SecondComfirm:Close_Btn_OnButtonClicked()
  self:CloseSelfPopup(false)
end

function c_UMG_WPUI_SecondComfirm:CloseSelfPopup(bComfirm)
  self.ViewModel:CloseWidget(self.WidgetName)
  self.ParentSubModule:OnConfirmExitSecond()
end

function c_UMG_WPUI_SecondComfirm:UpdateDeviceView(DeviceType)
end

return c_UMG_WPUI_SecondComfirm
