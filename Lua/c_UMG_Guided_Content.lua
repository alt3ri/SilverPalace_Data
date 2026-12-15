local c_UMG_Guided_Content = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Guided_Content:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BindHendles = {}
  self.DataSystem = self:GetSubModuleSystem("ActivityTaskUIDataSystem")
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    self.List_RewardController = PlatformUIModule:GetWidgetController("UniFallView", self.WidgetBP.List_Reward)
    self.List_RewardController:RegisterUniFallViewBind({
      LuaObject = self,
      BP_OnEntryInitialized = self.OnRewardEntryInitialized,
      ItemBindFunc = self.ItemBindFunc,
      ItemUnBindFunc = self.ItemUnBindFunc
    })
    self.TitleController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Common_Title)
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader("UMG_ItemCompose")
  self:SetWidgetLuaBindingLocalizedText("Text_Content_Text", 1030000253)
  self.bCoreTick = false
end

function c_UMG_Guided_Content:OnUnInitialize()
  if self.List_RewardController then
    self.List_RewardController:Release()
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Guided_Content:ItemBindFunc(Index, Widget)
  self.BindHendles[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_Item_Small.Btn_ClickArea.OnPressed, self, self.OnPressedItem, Index)
end

function c_UMG_Guided_Content:ItemUnBindFunc(Index, Widget)
  if self.BindHendles[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHendles[Index])
    self.BindHendles[Index] = nil
  end
end

function c_UMG_Guided_Content:OnRewardEntryInitialized(Index, Widget)
  local WidgetData = self.TackData[Index]
  if nil == WidgetData then
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  Widget.Text_Name:SetText(self:GetTextUseID(WidgetData.Title or 0))
  Widget.Text_Explain:SetText(self:GetTextUseID(WidgetData.Desc or 0))
  local ItemData = WidgetData.RewardDatas and WidgetData.RewardDatas[1] or nil
  local bRewardConfigured = nil ~= ItemData and nil ~= ItemData.ItemID and 0 ~= ItemData.ItemID
  local Visible = UE.ESlateVisibility.SelfHitTestInvisible
  local Collapsed = UE.ESlateVisibility.Collapsed
  if not bRewardConfigured then
    _SP.UIManager:SetNavigationContextId(Widget, 1)
    Widget.UMG_Common_Item_Small:SetVisibility(Collapsed)
    Widget.Img_Finished:SetVisibility(WidgetData.bFinished and Visible or Collapsed)
    Widget.Img_Check:SetVisibility(WidgetData.bFinished and Visible or Collapsed)
  else
    _SP.UIManager:SetNavigationContextId(Widget, 0)
    Widget.UMG_Common_Item_Small:SetVisibility(Visible)
    Widget.Img_Finished:SetVisibility(WidgetData.bFinished and Visible or Collapsed)
    Widget.Img_Check:SetVisibility(Collapsed)
    local ItemID = ItemData.ItemID
    local ItemNmuber = tostring(ItemData.ItemCount or 0)
    local ItemInfo = self.DataSystem:GetItemDataByID(ItemID)
    if ItemInfo and (ItemInfo.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard or ItemInfo.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive) then
      ItemNmuber = nil
    end
    _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget.UMG_Common_Item_Small, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemID, ItemNmuber, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
    local State = WidgetData.bFinished and _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received or _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
    _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget.UMG_Common_Item_Small, State)
  end
end

function c_UMG_Guided_Content:OnPressedItem(delegateID, Index)
  local TaskItem = self.TackData[Index]
  local RewardData = TaskItem and TaskItem.RewardDatas[1]
  if nil == RewardData then
    return
  end
  if self.DataSystem and TaskItem then
    self.DataSystem:TrackDataReport_Activity_ActivityClickGuide({
      button_name = self.DataSystem.SubModuleConfig.TrackButtonName.RewardPreview,
      task_id = TaskItem.TaskID
    })
  end
  local ItemData = self.DataSystem:GetItemDataByID(RewardData.ItemID)
  if ItemData and ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    if not _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow) then
      local PopupModule = self:GetOtherSubModule("Popup")
      if PopupModule then
        local PopupSystem = PopupModule:GetSubModuleSystem("PopupSystem")
        if PopupSystem then
          PopupSystem:ShowToastWidgetByID(1010900093)
        end
      end
      return
    end
    self.SwitcherHandle = self.DataSystem:PreviewCharacter(ItemData.Param[1] or 0)
  else
    local RewardIdList = {
      RewardData.ItemID or 0
    }
    local args = {ItemListIds = RewardIdList, CurClickIndex = 1}
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      local PopupSystem = PopupModule:GetSubModuleSystem("PopupSystem")
      if PopupSystem then
        PopupSystem:OnShowPropsTips(args)
      end
    end
  end
end

function c_UMG_Guided_Content:OnCoreTick(delta_time)
  if not self.bCoreTick then
    return
  end
end

function c_UMG_Guided_Content:OnShow()
  local ActivitySubModule = self.DataSystem:GetOtherSubModule("Activity")
  if nil ~= ActivitySubModule then
    ActivitySubModule:OnOtherActivitySubSystemActive(0, self)
  end
  self:UpdataActivityDate()
  self.bCoreTick = true
end

function c_UMG_Guided_Content:OnHidden()
  self.bCoreTick = false
end

function c_UMG_Guided_Content:UpdataActivityDate()
  self.TackData = self.DataSystem:GetTaskInfo()
  local ActivityTaskSystem = self:GetOtherSubModule("ActivityTask")
  local ActivityInfo = ActivityTaskSystem and ActivityTaskSystem:GetCurrentActivityData()
  local ActivityData = ActivityInfo and ActivityInfo.ActivityData
  if self.TitleController and ActivityData then
    self.TitleController:SetContent(ActivityData.Name or 0, ActivityData.Desc or 0, ActivityData.StartTime or 0, ActivityData.EndTime or 0, true)
  end
  local Len = self.DataSystem:GetTaskLenght()
  self.List_RewardController:BP_ResetItems(Len)
end

function c_UMG_Guided_Content:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  for index, value in ipairs({
    ...
  }) do
    Text = string.gsub(Text, "{" .. index - 1 .. "}", tostring(value or ""))
  end
  return Text
end

return c_UMG_Guided_Content
