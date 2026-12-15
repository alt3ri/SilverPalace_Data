local c_UMG_ChooseReward = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local CheckLongPressedTime = 0.5

function c_UMG_ChooseReward:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ChooseRewardSystem = self:GetSubModuleSystem("ChooseRewardSystem")
  self.RewardIconInitializedDelegate = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_List.BP_OnEntryInitialized, self, self.OnRewardIconInitialized)
  self.RewardIconReleasedDelegate = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_List.BP_OnEntryReleased, self, self.OnRewardIconlReleased)
  self.TweenTool = self:GetOtherSubModule("TweenTool")
  if self.TweenTool then
    self.TweenToolRegisterID = self.TweenTool:RegisterTweenTool(self)
  end
  self.BtnEventBindIDList = {}
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1, 3, false)
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_ChooseReward:OnUnInitialize()
  for _, v in pairs(self.BtnEventBindIDList or {}) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnPressed)
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnReleased)
    end
  end
  if self.RewardIconInitializedDelegate then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardIconInitializedDelegate)
    self.RewardIconInitializedDelegate = nil
  end
  if self.RewardIconReleasedDelegate then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardIconReleasedDelegate)
    self.RewardIconReleasedDelegate = nil
  end
  if self.TweenTool then
    self.TweenTool:UnregisterTweenTool(self.TweenToolRegisterID)
    self.TweenTool = nil
  end
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
    self.OnDeviceChangedHandle = nil
  end
  self.BtnEventBindIDList = {}
end

function c_UMG_ChooseReward:OnShow()
  if not self.ChooseRewardSystem then
    return
  end
  self.RewardInfoList = self.ChooseRewardSystem:GetCanChooseRewardList()
  self.WidgetBP.UniFallView_List:BP_SetListItems(#self.RewardInfoList)
  self.WidgetBP.Btn_Clear:WBPSetDisable(false)
  self:InitStaticTrans()
  self:UpdateSelectCount()
end

function c_UMG_ChooseReward:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1910000362)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1910000361)
  self:SetWidgetLuaBindingLocalizedText("Text_Tips_Text", 1910000363)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1951000029)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1700000029)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Txt_Key_Text", 1000001005)
end

function c_UMG_ChooseReward:OnRewardIconInitialized(delegate_id, index, widget)
  if not self.RewardInfoList then
    return
  end
  index = index + 1
  self:InitRewardIcon(widget, self.RewardInfoList[index], index)
end

function c_UMG_ChooseReward:OnRewardIconlReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.BtnEventBindIDList and self.BtnEventBindIDList[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnEventBindIDList[Index].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnEventBindIDList[Index].OnPressed)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnEventBindIDList[Index].OnReleased)
  end
end

function c_UMG_ChooseReward:OnHidden()
  self.CurSubIndex = 0
  self.CurSelectMonsterSlotID = 0
end

function c_UMG_ChooseReward:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  local ParentModule = self:GetParentSubModule()
  if ParentModule then
    ParentModule:TryExitSystem()
  end
  self.ChooseRewardSystem:TryDoCancelCallback()
end

function c_UMG_ChooseReward:InitRewardIcon(itemWidget, RewardInfo, index)
  if not itemWidget then
    return
  end
  if not self.ChooseRewardSystem then
    return
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, itemWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardInfo.ItemID, 0 ~= RewardInfo.ItemCount and RewardInfo.ItemCount or nil, nil, true, nil)
  if self.BtnEventBindIDList and self.BtnEventBindIDList[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnEventBindIDList[index].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnEventBindIDList[index].OnPressed)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnEventBindIDList[index].OnReleased)
  end
  if not self.BtnEventBindIDList then
    self.BtnEventBindIDList = {}
  end
  if not self.BtnEventBindIDList[index] then
    self.BtnEventBindIDList[index] = {}
  end
  self.BtnEventBindIDList[index].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnClicked, self, self.OnClickedReward, index)
  self.BtnEventBindIDList[index].OnPressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnPressed, self, self.OnPressedReward, index)
  self.BtnEventBindIDList[index].OnReleased = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnReleased, self, self.OnReleasedReward, index)
  itemWidget.Slot_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
  itemWidget.Slot_State:SetVisibility(UE.ESlateVisibility.Collapsed)
  if self.ChooseRewardSystem:IsRewardChosen(index) then
    itemWidget.Slot_Marked:SetActiveByTag("Selected")
    itemWidget.Slot_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    local ChooseCount = self.ChooseRewardSystem:HasChooseRewardCount()
    local MaxCount = self.ChooseRewardSystem:GetCanChooseMaxCount()
    if ChooseCount >= MaxCount then
      itemWidget.Slot_State:SetActiveByTag("Ban")
      itemWidget.Slot_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function c_UMG_ChooseReward:OnClickedReward(DelegateID, LuaIndex)
  if self.bHasPressedRewardFinished then
    return
  end
  if not self.ChooseRewardSystem then
    return
  end
  local bChosen = self.ChooseRewardSystem:IsRewardChosen(LuaIndex)
  if not bChosen then
    local HasChooseRewardCount = self.ChooseRewardSystem:HasChooseRewardCount()
    local MaxCount = self.ChooseRewardSystem:GetCanChooseMaxCount()
    if HasChooseRewardCount >= MaxCount then
      return
    end
  end
  self.ChooseRewardSystem:SetRewardIndexChoose(LuaIndex, not bChosen)
  local itemWidget = self.WidgetBP.UniFallView_List:GetEntryWidgetFromItem(LuaIndex - 1)
  itemWidget.Slot_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
  if self.ChooseRewardSystem:IsRewardChosen(LuaIndex) then
    itemWidget.Slot_Marked:SetActiveByTag("Selected")
    itemWidget.Slot_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local ChooseCount = self.ChooseRewardSystem:HasChooseRewardCount()
  local MaxCount = self.ChooseRewardSystem:GetCanChooseMaxCount()
  for i = 1, #self.RewardInfoList do
    local itemWidget = self.WidgetBP.UniFallView_List:GetEntryWidgetFromItem(i - 1)
    itemWidget.Slot_State:SetVisibility(UE.ESlateVisibility.Collapsed)
    if ChooseCount >= MaxCount and not self.ChooseRewardSystem:IsRewardChosen(i) then
      itemWidget.Slot_State:SetActiveByTag("Ban")
      itemWidget.Slot_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  self:UpdateSelectCount()
end

function c_UMG_ChooseReward:OnPressedReward(DelegateID, LuaIndex)
  if not self.TweenTool then
    return
  end
  if self.OnPressedRewardTimer then
    self.TweenTool:StopTimer(self.TweenToolRegisterID, self.OnPressedRewardTimer)
  end
  self.OnPressedRewardIndex = LuaIndex
  self.bHasPressedRewardFinished = false
  self.OnPressedRewardTimer = self.TweenTool:SetTimer(self.TweenToolRegisterID, CheckLongPressedTime, false, self.OnPressedRewardFinished)
end

function c_UMG_ChooseReward:OnReleasedReward(DelegateID, LuaIndex)
  if self.OnPressedRewardTimer then
    self.TweenTool:StopTimer(self.TweenToolRegisterID, self.OnPressedRewardTimer)
  end
  self.OnPressedRewardTimer = nil
  self.OnPressedRewardIndex = nil
end

function c_UMG_ChooseReward:OnPressedRewardFinished()
  if not self.OnPressedRewardIndex then
    return
  end
  self.bHasPressedRewardFinished = true
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemListIdsV = {}
  for i = 1, #self.RewardInfoList do
    ItemListIdsV[i] = self.RewardInfoList[i].ItemID
  end
  local args = {
    ItemListIds = ItemListIdsV,
    CurClickIndex = self.OnPressedRewardIndex
  }
  PopupSystem:OnShowPropsTips(args, "ChooseRewardFrame")
end

function c_UMG_ChooseReward:OnLoadedIcon(Texture, Image)
  if not Image then
    return
  end
  Image:SetBrushFromTexture(Texture, true)
end

function c_UMG_ChooseReward:OnLoadedBgIcon(Texture, Image)
  if not Image then
    return
  end
  Image:SetBrushFromTexture(Texture, true)
end

function c_UMG_ChooseReward:UpdateSelectCount()
  if not self.ChooseRewardSystem then
    return
  end
  local ChooseCount = self.ChooseRewardSystem:HasChooseRewardCount()
  local MaxCount = self.ChooseRewardSystem:GetCanChooseMaxCount()
  local ChooseCountStr = tostring(ChooseCount)
  self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_1_Key_Console_Visibility", UE.ESlateVisibility.Collapsed)
  if ChooseCount < MaxCount then
    ChooseCountStr = "<Content3>" .. ChooseCountStr .. "</>"
    self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1:WBPSetDisable(true)
    self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1910000364)
  else
    ChooseCountStr = "<Highlight>" .. ChooseCountStr .. "</>"
    self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1:WBPSetDisable(false)
    self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1700000029)
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_1_Key_Console_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  local FinalStr = ChooseCountStr .. "/" .. tostring(MaxCount)
  self:SetWidgetLuaBindingValue("Text_Number_Text", FinalStr)
end

function c_UMG_ChooseReward:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
end

function c_UMG_ChooseReward:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  if not self.ChooseRewardSystem then
    return
  end
  local ChooseCount = self.ChooseRewardSystem:HasChooseRewardCount()
  local MaxCount = self.ChooseRewardSystem:GetCanChooseMaxCount()
  if MaxCount and MaxCount > 0 and ChooseCount < MaxCount then
    return
  end
  self.ChooseRewardSystem:TryDoConfirmCallback()
  local ParentModule = self:GetParentSubModule()
  if ParentModule then
    ParentModule:TryExitSystem()
  end
end

function c_UMG_ChooseReward:BindEvent_Btn_Clear_ButtonClickedEvent()
  if not self.ChooseRewardSystem then
    return
  end
  self.ChooseRewardSystem:ClearChooseMap()
  for i = 1, #self.RewardInfoList do
    local itemWidget = self.WidgetBP.UniFallView_List:GetEntryWidgetFromItem(i - 1)
    itemWidget.Slot_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.Slot_State:SetVisibility(UE.ESlateVisibility.Collapsed)
    if self.ChooseRewardSystem:IsRewardChosen(i) then
      itemWidget.Slot_Marked:SetActiveByTag("Selected")
      itemWidget.Slot_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      local ChooseCount = self.ChooseRewardSystem:HasChooseRewardCount()
      local MaxCount = self.ChooseRewardSystem:GetCanChooseMaxCount()
      if ChooseCount >= MaxCount then
        itemWidget.Slot_State:SetActiveByTag("Ban")
        itemWidget.Slot_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
  end
  self:UpdateSelectCount()
end

function c_UMG_ChooseReward:OnInputDeviceChanged(InputDevice)
  self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_1_Key_Console_Visibility", UE.ESlateVisibility.Collapsed)
  if 2 == InputDevice then
    local ChooseCount = self.ChooseRewardSystem:HasChooseRewardCount()
    local MaxCount = self.ChooseRewardSystem:GetCanChooseMaxCount()
    if ChooseCount >= MaxCount then
      self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_1_Key_Console_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function c_UMG_ChooseReward:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
end

return c_UMG_ChooseReward
