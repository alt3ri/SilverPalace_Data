local c_UMG_BigMap_Popup_Horde = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Comp_Base")

function c_UMG_BigMap_Popup_Horde:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextRewardPreview_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SRichTextHighestScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BoxFirstReward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FirstRewardsTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarProgress1_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    StarProgress2_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    StarProgress3_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_StarIcon1_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon2_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon3_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    BoxRepeatReward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RepeatRewardsTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon1_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon1_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon3_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon3_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.RewardIdIntTab = {}
  self.RewardIdFistIntTab = {}
  self.StarAward = 0
  self.RewardItemClickedBindID = {}
  self.RewardItemHoveredBindID = {}
  self.FirstRewardItemHoveredBindID = {}
  self.FirstHoverItemIndex = nil
  self.HoverItemIndex = nil
  if self.WidgetBP and self.WidgetBP.FirstRewardsList and self.WidgetBP.FirstRewardsList.BP_OnEntryInitialized then
    self.BindId_FirstRewardsList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.FirstRewardsList.BP_OnEntryInitialized, self, self.RefreshFirstRewardsList)
  end
  if self.WidgetBP and self.WidgetBP.RepeatRewardList and self.WidgetBP.RepeatRewardList.BP_OnEntryInitialized then
    self.BindId_RepeatRewardList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.RepeatRewardList.BP_OnEntryInitialized, self, self.RefreshRepeatRewardList)
  end
  self:SetWidgetLuaBindingLocalizedText("FirstRewardsTitle_Text", 1930200009)
  self:SetWidgetLuaBindingLocalizedText("RepeatRewardsTitle_Text", 1930200010)
  self:SetWidgetLuaBindingLocalizedText("TextRewardPreview_Text", 1930200007)
end

function c_UMG_BigMap_Popup_Horde:OnShow()
  if self.InputDeviceChangedHandle then
    _SP.Logger.LogWarn("c_UMG_BigMap_Popup_Horde:OnShow InputDeviceChangedHandle exist")
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_BigMap_Popup_Horde:OnUnInitialize()
  if self.BindId_FirstRewardsList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindId_FirstRewardsList)
    self.BindId_FirstRewardsList = nil
  end
  if self.BindId_RepeatRewardList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindId_RepeatRewardList)
    self.BindId_RepeatRewardList = nil
  end
  self:CleanupRewardItemDelegates()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_BigMap_Popup_Horde:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
  self:SetWidgetLuaBindingValue("BoxFirstReward_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("BoxRepeatReward_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("StarProgress1_Percent", 0)
  self:SetWidgetLuaBindingValue("StarProgress2_Percent", 0)
  self:SetWidgetLuaBindingValue("StarProgress3_Percent", 0)
  self:SetWidgetLuaBindingValue("UMG_StarIcon1_StateSwitch_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingValue("UMG_StarIcon2_StateSwitch_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingValue("UMG_StarIcon3_StateSwitch_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingLocalizedText("SRichTextHighestScore_Text", 1930100006, nil, 0)
  if not self.TagInfo then
    return
  end
  self:InitDungeonData()
end

function c_UMG_BigMap_Popup_Horde:OnHidden()
  self:CleanupRewardItemDelegates()
  self.FirstHoverItemIndex = nil
  self.HoverItemIndex = nil
  _SP.UIManager:ResetCurrentNavigationView()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_BigMap_Popup_Horde:InitDungeonData()
  self.RewardIdIntTab = {}
  self.RewardIdFistIntTab = {}
  self.StarAward = 0
  self:RefreshRewardInfo(self.TagInfo.TagID)
end

function c_UMG_BigMap_Popup_Horde:RefreshRewardInfo(DungeonId)
  local P_HordeTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HordeTable, DungeonId)
  if not P_HordeTableInfo then
    _SP.Logger.LogCfgError("P_HordeTable", DungeonId, nil, "c_UMG_BigMap_Popup_Horde:RefreshRewardInfo get P_HordeTable failed, DungeonId:%d", DungeonId)
    return false
  end
  local RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  if not RepeatableDungeonSystemModule then
    _SP.Logger.LogWarn("c_UMG_BigMap_Popup_Horde:RefreshRewardInfo get SubModule RepeatableDungeonSystem failed")
    return
  end
  local HordeTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HordeTable, DungeonId)
  if not HordeTableInfo then
    _SP.Logger.LogCfgError("P_HordeTable", DungeonId, nil, "c_UMG_BigMap_Popup_Horde:RefreshRewardInfo get P_HordeTable failed, DungeonId:%d", DungeonId)
    return
  end
  local KillCount, StarAward = RepeatableDungeonSystemModule:GetZombieWaveKillCountAndStarAward(DungeonId)
  self.StarAward = StarAward
  self:SetWidgetLuaBindingLocalizedText("SRichTextHighestScore_Text", 1930100006, nil, KillCount)
  local RepeatReward, FirstPassReward = 0, 0
  for i = 1, 3 do
    local RewardShow, FirstPassRewardShow
    if HordeTableInfo.CommonDrop then
      RewardShow = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(HordeTableInfo.CommonDrop[i])
    end
    if HordeTableInfo.FirstDrop then
      FirstPassRewardShow = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(HordeTableInfo.FirstDrop[i])
    end
    local ItemID, ItemNum = 0, 0
    if RewardShow and RewardShow[1] then
      ItemID, ItemNum = RewardShow[1]:match("^(.-)=(.*)$")
      self.RewardIdIntTab[i] = {
        ID = tonumber(ItemID),
        Num = tonumber(ItemNum)
      }
      RepeatReward = RepeatReward + 1
    end
    if FirstPassRewardShow and FirstPassRewardShow[1] then
      ItemID, ItemNum = FirstPassRewardShow[1]:match("^(.-)=(.*)$")
      self.RewardIdFistIntTab[i] = {
        ID = tonumber(ItemID),
        Num = tonumber(ItemNum)
      }
      FirstPassReward = FirstPassReward + 1
    end
  end
  if RepeatReward > 0 and self.WidgetBP and self.WidgetBP.RepeatRewardList then
    self.WidgetBP.RepeatRewardList:BP_SetListItems(RepeatReward)
    self:SetWidgetLuaBindingValue("BoxRepeatReward_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("BoxRepeatReward_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if FirstPassReward > 0 and self.WidgetBP and self.WidgetBP.FirstRewardsList then
    self.WidgetBP.FirstRewardsList:BP_SetListItems(FirstPassReward)
    self:SetWidgetLuaBindingValue("BoxFirstReward_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("BoxFirstReward_Visibility", UE.ESlateVisibility.Collapsed)
  end
  local StarProgressVal1, StarProgressVal2, StarProgressVal3 = 0, 0, 0
  local StarIconStateVal1, StarIconStateVal2, StarIconStateVal3 = 0, 0, 0
  if StarAward < 1 then
    StarProgressVal1 = KillCount / P_HordeTableInfo.KillConditon[1]
  elseif StarAward < 2 then
    StarProgressVal1 = 1
    KillCount = KillCount - P_HordeTableInfo.KillConditon[1]
    StarProgressVal2 = KillCount / (P_HordeTableInfo.KillConditon[2] - P_HordeTableInfo.KillConditon[1])
    StarIconStateVal1 = 1
  elseif StarAward < 3 then
    StarProgressVal1 = 1
    StarProgressVal2 = 1
    KillCount = KillCount - P_HordeTableInfo.KillConditon[2]
    StarProgressVal3 = KillCount / (P_HordeTableInfo.KillConditon[3] - P_HordeTableInfo.KillConditon[2])
    StarIconStateVal1 = 1
    StarIconStateVal2 = 1
  else
    StarProgressVal1 = 1
    StarProgressVal2 = 1
    StarProgressVal3 = 1
    StarIconStateVal1 = 1
    StarIconStateVal2 = 1
    StarIconStateVal3 = 1
  end
  self:SetWidgetLuaBindingValue("StarProgress1_Percent", StarProgressVal1)
  self:SetWidgetLuaBindingValue("StarProgress2_Percent", StarProgressVal2)
  self:SetWidgetLuaBindingValue("StarProgress3_Percent", StarProgressVal3)
  local KillConditon = P_HordeTableInfo.KillConditon
  self:SetWidgetLuaBindingValue("UMG_StarIcon1_Text_FinishNum_Text", tostring(KillConditon[1]))
  self:SetWidgetLuaBindingValue("UMG_StarIcon2_Text_FinishNum_Text", tostring(KillConditon[2]))
  self:SetWidgetLuaBindingValue("UMG_StarIcon3_Text_FinishNum_Text", tostring(KillConditon[3]))
  self:SetWidgetLuaBindingValue("UMG_StarIcon1_Text_UndoneNum_Text", tostring(KillConditon[1]))
  self:SetWidgetLuaBindingValue("UMG_StarIcon2_Text_UndoneNum_Text", tostring(KillConditon[2]))
  self:SetWidgetLuaBindingValue("UMG_StarIcon3_Text_UndoneNum_Text", tostring(KillConditon[3]))
  self:SetWidgetLuaBindingValue("UMG_StarIcon1_StateSwitch_ActiveWidgetIndex", StarIconStateVal1)
  self:SetWidgetLuaBindingValue("UMG_StarIcon2_StateSwitch_ActiveWidgetIndex", StarIconStateVal2)
  self:SetWidgetLuaBindingValue("UMG_StarIcon3_StateSwitch_ActiveWidgetIndex", StarIconStateVal3)
end

function c_UMG_BigMap_Popup_Horde:RefreshFirstRewardsList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local RewardIdIntTab = self.RewardIdFistIntTab and self.RewardIdFistIntTab[IndexNum]
  if not RewardIdIntTab or not itemWidget then
    return
  end
  if itemWidget.UMG_Common_Item then
    local args = {
      bShowMarkers = false,
      bShowItemNum = RewardIdIntTab.Num and RewardIdIntTab.Num > 0,
      bShowSatiety = false
    }
    _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, itemWidget.UMG_Common_Item, RewardIdIntTab.ID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mini_2K, args)
    if RewardIdIntTab.Num and RewardIdIntTab.Num > 0 and itemWidget.UMG_Common_Item.TextBlock_ItemNum then
      itemWidget.UMG_Common_Item.TextBlock_ItemNum:SetText(tostring(RewardIdIntTab.Num))
    end
  end
  if itemWidget.BoxCompleted then
    if IndexNum <= self.StarAward then
      itemWidget.BoxCompleted:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      itemWidget.BoxCompleted:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  if itemWidget.UMG_Common_Item and itemWidget.UMG_Common_Item.Btn_ClickArea then
    if self.RewardItemClickedBindID[itemWidget] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardItemClickedBindID[itemWidget])
      self.RewardItemClickedBindID[itemWidget] = nil
    end
    if self.FirstRewardItemHoveredBindID[itemWidget] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FirstRewardItemHoveredBindID[itemWidget])
      self.FirstRewardItemHoveredBindID[itemWidget] = nil
    end
    self.RewardItemClickedBindID[itemWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.UMG_Common_Item.Btn_ClickArea.OnClicked, self, self.OnClicked_FirstRewardListChild, IndexNum)
    self.FirstRewardItemHoveredBindID[itemWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.UMG_Common_Item.Btn_ClickArea.OnHovered, self, self.OnRewardItemHovered, IndexNum, true)
  end
end

function c_UMG_BigMap_Popup_Horde:RefreshRepeatRewardList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local RewardIdIntTab = self.RewardIdIntTab and self.RewardIdIntTab[IndexNum]
  if not RewardIdIntTab or not itemWidget then
    return
  end
  if itemWidget.UMG_Common_Item then
    local args = {
      bShowMarkers = false,
      bShowItemNum = RewardIdIntTab.Num and RewardIdIntTab.Num > 0,
      bShowSatiety = false
    }
    _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, itemWidget.UMG_Common_Item, RewardIdIntTab.ID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mini_2K, args)
    if RewardIdIntTab.Num and RewardIdIntTab.Num > 0 and itemWidget.UMG_Common_Item.TextBlock_ItemNum then
      itemWidget.UMG_Common_Item.TextBlock_ItemNum:SetText(tostring(RewardIdIntTab.Num))
    end
  end
  if itemWidget.BoxCompleted then
    itemWidget.BoxCompleted:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if itemWidget.UMG_Common_Item and itemWidget.UMG_Common_Item.Btn_ClickArea then
    if self.RewardItemClickedBindID[itemWidget] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardItemClickedBindID[itemWidget])
      self.RewardItemClickedBindID[itemWidget] = nil
    end
    if self.RewardItemHoveredBindID[itemWidget] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardItemHoveredBindID[itemWidget])
      self.RewardItemHoveredBindID[itemWidget] = nil
    end
    self.RewardItemClickedBindID[itemWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.UMG_Common_Item.Btn_ClickArea.OnClicked, self, self.OnClicked_RewardListChild, IndexNum)
    self.RewardItemHoveredBindID[itemWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.UMG_Common_Item.Btn_ClickArea.OnHovered, self, self.OnRewardItemHovered, IndexNum, false)
  end
end

function c_UMG_BigMap_Popup_Horde:OnClicked_FirstRewardListChild(delegateID, SelectIndex)
  self:OnClickedRewardItem(self.RewardIdFistIntTab, SelectIndex)
end

function c_UMG_BigMap_Popup_Horde:OnClicked_RewardListChild(delegateID, SelectIndex)
  self:OnClickedRewardItem(self.RewardIdIntTab, SelectIndex)
end

function c_UMG_BigMap_Popup_Horde:OnRewardItemHovered(delegateID, index, bFirst, bHovered)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  if bFirst then
    self.FirstHoverItemIndex = index
    self.HoverItemIndex = nil
  else
    self.FirstHoverItemIndex = nil
    self.HoverItemIndex = index
  end
end

function c_UMG_BigMap_Popup_Horde:OnClickedRewardItem(RewardIdTab, SelectIndex)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_BigMap_Popup_Horde : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local Len = #RewardIdTab
  if Len > 0 then
    local ItemListIdsV = {}
    local ItemNumListTmp = {}
    local bNeedNumList = true
    for i = 1, Len do
      ItemListIdsV[i] = RewardIdTab[i].ID
      if bNeedNumList then
        if RewardIdTab[i].Num and RewardIdTab[i].Num > 0 then
          ItemNumListTmp[i] = RewardIdTab[i].Num
        else
          bNeedNumList = false
        end
      end
    end
    local ItemNumListV = bNeedNumList and ItemNumListTmp or nil
    local args = {ItemListIds = ItemListIdsV, CurClickIndex = SelectIndex}
    if ItemNumListV then
      args.ItemNumList = ItemNumListV
    end
    self.PopupSystem:OnShowPropsTips(args, "BigMapPanel")
  end
end

function c_UMG_BigMap_Popup_Horde:OnInputDeviceChanged(deviceType)
  if 2 ~= deviceType then
    self.FirstHoverItemIndex = nil
    self.HoverItemIndex = nil
    _SP.UIManager:ResetCurrentNavigationView()
  end
end

function c_UMG_BigMap_Popup_Horde:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LS then
    if self.FirstHoverItemIndex then
      self:OnClickedRewardItem(self.RewardIdFistIntTab, self.FirstHoverItemIndex)
    elseif self.HoverItemIndex then
      self:OnClickedRewardItem(self.RewardIdIntTab, self.HoverItemIndex)
    end
    return true
  end
  return false
end

function c_UMG_BigMap_Popup_Horde:CleanupRewardItemDelegates()
  for _, v in pairs(self.RewardItemClickedBindID) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.RewardItemClickedBindID = {}
  for _, v in pairs(self.RewardItemHoveredBindID) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.RewardItemHoveredBindID = {}
  for _, v in pairs(self.FirstRewardItemHoveredBindID) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.FirstRewardItemHoveredBindID = {}
end

return c_UMG_BigMap_Popup_Horde
