local c_UMG_Dungeon_SelectReward_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Dungeon_SelectReward_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.RewardListInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryInitialized, self, self.OnRewardEntryInitialized)
  self.RewardListReleasedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryReleased, self, self.OnRewardEntryReleased)
  self.RewardListHandle = {}
  self.ItemListHandle = {}
  self.CurSelectRewardListIndex = 1
end

function c_UMG_Dungeon_SelectReward_Popup:OnUnInitialize()
  if self.RewardListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardListReleasedHandle)
    self.RewardListReleasedHandle = nil
  end
  if self.RewardListInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardListInitHandle)
    self.RewardListInitHandle = nil
  end
end

function c_UMG_Dungeon_SelectReward_Popup:OnShow()
  self.CurSelectRewardListIndex = 1
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1010610031)
  self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", 1010610028)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1010610030)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1010610029)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingValue("UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Dungeon_SelectReward_Popup:OnHidden()
  for _, HandleList in pairs(self.RewardListHandle) do
    if HandleList then
      if HandleList.InitHandle then
        _SP.DelegateEntry:UnRegisterCppDelegate(HandleList.InitHandle)
        HandleList.InitHandle = nil
      end
      if HandleList.ReleasedHandle then
        _SP.DelegateEntry:UnRegisterCppDelegate(HandleList.ReleasedHandle)
        HandleList.ReleasedHandle = nil
      end
      if HandleList.BtnHandle then
        _SP.DelegateEntry:UnRegisterCppDelegate(HandleList.BtnHandle)
        HandleList.BtnHandle = nil
      end
    end
  end
  self.RewardListHandle = {}
  if self.ItemListHandle and type(self.ItemListHandle) == "table" then
    for j = 1, #self.ItemListHandle do
      if self.ItemListHandle[j] and type(self.ItemListHandle[j]) == "table" then
        for i = 1, #self.ItemListHandle[j] do
          if self.ItemListHandle[j][i] then
            _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemListHandle[j][i])
            self.ItemListHandle[j][i] = nil
          end
        end
        self.ItemListHandle[j] = {}
      end
    end
  end
end

function c_UMG_Dungeon_SelectReward_Popup:CloseSelf()
  self.DungeonSelectRewardSystem = self:GetSubModuleSystem("DungeonSelectReward")
  if self.DungeonSelectRewardSystem and self.DungeonSelectRewardSystem.CloseThisWidget then
    self.DungeonSelectRewardSystem:CloseThisWidget()
    self.CurSelectDropID = 0
    self.ShowRewardList = {}
    self.CutDungeonID = 0
    self.WidgetBP.List_Reward:ClearItems()
  else
    _SP.Logger.LogWarn("[DungeonSelectReward]c_UMG_Dungeon_SelectReward_Popup:CloseSelf CloseThisWidget is nil !")
  end
end

function c_UMG_Dungeon_SelectReward_Popup:UpdateRewardList(ShowRewardList, DungeonID, CurSelectDropID, CutSelectDropIndex)
  self.CurSelectDropID = CurSelectDropID or 0
  self.ShowRewardList = ShowRewardList or {}
  self.CutDungeonID = DungeonID
  self.WidgetBP.List_Reward:BP_SetListItems(#self.ShowRewardList)
  self.WidgetBP.List_Reward:BP_ScrollItemIntoTop(CutSelectDropIndex - 1)
end

function c_UMG_Dungeon_SelectReward_Popup:OnRewardEntryInitialized(delegateID, itemIndex, itemWidget)
  itemIndex = itemIndex + 1
  local CutDropData = self.ShowRewardList[itemIndex]
  if CutDropData and CutDropData.RewardDataList then
    local RewardTextList = self.ParentSubModule.SubModuleConfig.RewardTextList or {}
    if itemWidget.Txt_Reward then
      itemWidget.Txt_Reward:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(RewardTextList[itemIndex] or 1010610032))
    end
    local CurrentSelected = self.CurSelectDropID == CutDropData.DropID
    self.CurSelectRewardListIndex = CurrentSelected and itemIndex or self.CurSelectRewardListIndex
    if itemWidget.Img_Select then
      itemWidget.Img_Select:SetVisibility(CurrentSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
    if itemWidget.CheckBox_Single and itemWidget.CheckBox_Single.Img_Select then
      itemWidget.CheckBox_Single.Img_Select:SetVisibility(CurrentSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
    if self.RewardListHandle[itemIndex] and self.RewardListHandle[itemIndex].InitHandle then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardListHandle[itemIndex].InitHandle)
    end
    if self.RewardListHandle[itemIndex] and self.RewardListHandle[itemIndex].ReleasedHandle then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardListHandle[itemIndex].ReleasedHandle)
    end
    if self.RewardListHandle[itemIndex] and self.RewardListHandle[itemIndex].BtnHandle then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardListHandle[itemIndex].BtnHandle)
    end
    self.RewardListHandle[itemIndex] = {}
    if itemWidget.List_Item then
      self.RewardListHandle[itemIndex].InitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(itemWidget.List_Item.BP_OnEntryInitialized, self, self.OnItemEntryInitialized, itemIndex)
      itemWidget.List_Item:BP_SetListItems(#CutDropData.RewardDataList)
    end
    if itemWidget.Btn_Dungeon then
      self.RewardListHandle[itemIndex].BtnHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_Dungeon.OnClicked, self, self.OnChangeSelectReward, itemIndex)
    end
  end
end

function c_UMG_Dungeon_SelectReward_Popup:OnItemEntryInitialized(delegateID, itemIndex, itemWidget, RewardIndex)
  itemIndex = itemIndex + 1
  local CutDropData = self.ShowRewardList[RewardIndex]
  if not CutDropData or not CutDropData.RewardDataList then
    _SP.Logger.LogWarn("[DungeonSelectReward]c_UMG_Dungeon_SelectReward_Popup:OnItemEntryInitialized CutDropData is nil !")
    return
  end
  local RewardData = CutDropData.RewardDataList[itemIndex]
  local ItemText = RewardData.ItemCount > 0 and RewardData.ItemCount or nil
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, itemWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardData.ItemID, ItemText, nil, true)
  if self.ItemListHandle[RewardIndex] and self.ItemListHandle[RewardIndex][itemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemListHandle[RewardIndex][itemIndex])
  end
  if self.ItemListHandle[RewardIndex] == nil then
    self.ItemListHandle[RewardIndex] = {}
  end
  self.ItemListHandle[RewardIndex][itemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnClicked, self, self.OnClicked_RewardListChild, RewardIndex, itemIndex)
end

function c_UMG_Dungeon_SelectReward_Popup:OnRewardEntryReleased(delegateID, itemIndex, itemWidget)
  itemIndex = itemIndex + 1
  if self.RewardListHandle[itemIndex] then
    if self.RewardListHandle[itemIndex].InitHandle then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardListHandle[itemIndex].InitHandle)
      self.RewardListHandle[itemIndex].InitHandle = nil
    end
    if self.RewardListHandle[itemIndex].ReleasedHandle then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardListHandle[itemIndex].ReleasedHandle)
      self.RewardListHandle[itemIndex].ReleasedHandle = nil
    end
    if self.RewardListHandle[itemIndex].BtnHandle then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardListHandle[itemIndex].BtnHandle)
    end
    if self.ItemListHandle[itemIndex] and type(self.ItemListHandle[itemIndex]) == "table" then
      for i = 1, #self.ItemListHandle[itemIndex] do
        if self.ItemListHandle[itemIndex][i] then
          _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemListHandle[itemIndex][i])
          self.ItemListHandle[itemIndex][i] = nil
        end
      end
      self.ItemListHandle[itemIndex] = {}
    end
  end
  self.RewardListHandle[itemIndex] = {}
end

function c_UMG_Dungeon_SelectReward_Popup:OnChangeSelectReward(_, RewardListIndex)
  if not RewardListIndex then
    _SP.Logger.LogWarn("[DungeonSelectReward]c_UMG_Dungeon_SelectReward_Popup:OnChangeSelectReward RewardListIndex is nil !")
    return
  end
  self.CurSelectRewardListIndex = RewardListIndex
  if self.ShowRewardList[RewardListIndex] and self.ShowRewardList[RewardListIndex].DropID then
    self.CurSelectDropID = self.ShowRewardList[RewardListIndex].DropID
    local listTArray = _SP.TypeConversion.toLuaTArray(self.WidgetBP.List_Reward:GetEntryIndexArray())
    for _, Index in ipairs(listTArray) do
      local itemWidget = self.WidgetBP.List_Reward:GetEntryWidgetFromItem(Index)
      if itemWidget then
        local CurrentSelected = RewardListIndex - 1 == Index
        if itemWidget.Img_Select then
          itemWidget.Img_Select:SetVisibility(CurrentSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
        end
        if itemWidget.CheckBox_Single and itemWidget.CheckBox_Single.Img_Select then
          itemWidget.CheckBox_Single.Img_Select:SetVisibility(CurrentSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
        end
      end
    end
  end
end

function c_UMG_Dungeon_SelectReward_Popup:OnClicked_RewardListChild(delegateID, RewardIndex, itemIndex)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_Dungeon_SelectReward_Popup : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local RewardIdIntTab = {}
  if self.ShowRewardList[RewardIndex] and self.ShowRewardList[RewardIndex].RewardDataList then
    RewardIdIntTab = self.ShowRewardList[RewardIndex].RewardDataList
  end
  local Len = #RewardIdIntTab
  if Len > 0 then
    local ItemListIdsV = {}
    for i = 1, Len do
      ItemListIdsV[i] = RewardIdIntTab[i].ItemID
    end
    local args = {ItemListIds = ItemListIdsV, CurClickIndex = itemIndex}
    if self.PopupSystem and self.PopupSystem.OnShowPropsTips then
      self.PopupSystem:OnShowPropsTips(args, "DungeonRewardSelectUI")
    end
  end
end

function c_UMG_Dungeon_SelectReward_Popup:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:CloseSelf()
end

function c_UMG_Dungeon_SelectReward_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self:CloseSelf()
end

function c_UMG_Dungeon_SelectReward_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  self.DungeonSelectRewardSystem = self:GetSubModuleSystem("DungeonSelectReward")
  if self.DungeonSelectRewardSystem and self.DungeonSelectRewardSystem.ConfirmSelectedReward then
    self.DungeonSelectRewardSystem:ConfirmSelectedReward(self.CurSelectDropID)
  end
  self:CloseSelf()
end

function c_UMG_Dungeon_SelectReward_Popup:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LS then
    self:OnClicked_RewardListChild(-1, self.CurSelectRewardListIndex or 1, 1)
    return true
  end
  return false
end

return c_UMG_Dungeon_SelectReward_Popup
