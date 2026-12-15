local c_UMG_WPUI_SecondComfirm_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_SecondComfirm_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_SecondTip = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SecondComfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SecondCancel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SecondTitle = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.SettlementUISystem = self.ParentSubModule:GetSubModuleSystem("WantedPosterSettlementUI")
  self.AwardList = {}
  self.ShowItemBPDelegateList = {}
  self.ItemClickedBind = {}
end

function c_UMG_WPUI_SecondComfirm_V2:OnUnInitialize()
  self.AwardList = {}
  self.WidgetBP.List_Award:ClearItems()
  self:ClearBind()
end

function c_UMG_WPUI_SecondComfirm_V2:OnShow()
end

function c_UMG_WPUI_SecondComfirm_V2:OnHidden()
  self:ClearBind()
end

function c_UMG_WPUI_SecondComfirm_V2:ClearBind()
  for key, value in pairs(self.ShowItemBPDelegateList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(value)
  end
  for k, v in pairs(self.ItemClickedBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.ItemClickedBind = {}
end

function c_UMG_WPUI_SecondComfirm_V2:InitData(Params)
  if Params and Params.StepUniID then
    self.AwardList = self.SettlementUISystem:AnalysisReward(Params.StepUniID, Params.HistoryUnlimitedNum)
    self.WidgetBP.List_Award:BP_ResetItems(#self.AwardList)
  else
    _SP.Logger.LogWarn("c_UMG_WPUI_SecondComfirm_V2 InitData() Params are not Enough")
  end
  self:SetWidgetLuaBindingLocalizedText("Text_SecondTitle", 1910000041)
  self:SetWidgetLuaBindingLocalizedText("Text_SecondTip", 1910000042)
  self:SetWidgetLuaBindingLocalizedText("Text_SecondComfirm", 1910000043)
  self:SetWidgetLuaBindingLocalizedText("Text_SecondCancel", 1910000044)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text", 1000001004)
  if self.AwardList and #self.AwardList > 0 then
    self.WidgetBP.List_Award:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.List_Award:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingLocalizedText("Text_SecondTip", 1910000248)
  end
end

function c_UMG_WPUI_SecondComfirm_V2:OnRewardInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local RewardInfo = self.AwardList[TableIndex]
  local ItemID = tonumber(RewardInfo.ItemID)
  local ItemNum = tonumber(RewardInfo.Num)
  local Args = {
    bShowMarkers = false,
    bShowItemNum = true,
    bShowSatiety = false,
    Num = ItemNum
  }
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mid_2K, ItemID, ItemNum, nil, true)
  self.ItemClickedBind[TableIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnItemClick, TableIndex)
end

function c_UMG_WPUI_SecondComfirm_V2:OnEntryReleased(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  if self.ItemClickedBind[TableIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickedBind[TableIndex])
    self.ItemClickedBind[TableIndex] = nil
  end
end

function c_UMG_WPUI_SecondComfirm_V2:OnItemClick(Index)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_WPUI_SecondComfirm_V2 : Popup is nil")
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

function c_UMG_WPUI_SecondComfirm_V2:Button_Comfirm_OnButtonClicked()
  self:CloseSelfPopup(true)
end

function c_UMG_WPUI_SecondComfirm_V2:Button_Cancel_OnButtonClicked()
  self:CloseSelfPopup(false)
end

function c_UMG_WPUI_SecondComfirm_V2:Close_Btn_OnButtonClicked()
  self:CloseSelfPopup(false)
end

function c_UMG_WPUI_SecondComfirm_V2:CloseSelfPopup(bComfirm)
  self.ViewModel:CloseWidget(self.WidgetName)
  if bComfirm then
    self.ParentSubModule:OnConfirmExitSecond()
  else
    self.ParentSubModule:OnCancelExitSecond()
  end
end

function c_UMG_WPUI_SecondComfirm_V2:UpdateDeviceView(DeviceType)
end

function c_UMG_WPUI_SecondComfirm_V2:BindEvent_List_Award_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
  Index = Index + 1
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryWidgetControllerID)
  if EntryController then
    local RewardInfo = self.AwardList[Index]
    if RewardInfo then
      local ItemID = tonumber(RewardInfo.ItemID)
      local ItemNum = tonumber(RewardInfo.Num)
      EntryController:SetItemID(ItemID, ItemNum)
      EntryController:BindClickedEvent_Btn_ClickArea(self, self.OnItemClick, Index)
    end
  else
    _SP.Logger.LogWarn("c_UMG_WPUI_SecondComfirm_V2 BindEvent_List_Award_BP_OnEntryInitialized EntryController is nil Index:%s", Index)
  end
end

function c_UMG_WPUI_SecondComfirm_V2:BindEvent_List_Award_BP_OnEntryReleased(Index, Widget, EntryWidgetControllerID)
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryWidgetControllerID)
  if EntryController then
    EntryController:UnBindClickedEvent_Btn_ClickArea()
  end
end

return c_UMG_WPUI_SecondComfirm_V2
