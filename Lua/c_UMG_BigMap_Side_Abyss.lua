local c_UMG_BigMap_Side_Abyss = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")

function c_UMG_BigMap_Side_Abyss:OnInitialize_SubClass()
  self.RewardIDNumTable = {}
  self.RewardItemClickedBindID = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  if self.WidgetBP and self.WidgetBP.List_Reward and self.WidgetBP.List_Reward.BP_OnEntryInitialized then
    self.BindId_ListReward_EntryInit = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryInitialized, self, self.RefreshRewardList)
  end
  if self.WidgetBP and self.WidgetBP.List_Reward and self.WidgetBP.List_Reward.BP_OnEntryReleased then
    self.BindId_ListReward_EntryReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryReleased, self, self.OnRewardEntryReleased)
  end
end

function c_UMG_BigMap_Side_Abyss:OnUnInitialize_SubClass()
  self:CleanupRewardItemDelegates()
  if self.BindId_ListReward_EntryInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindId_ListReward_EntryInit)
    self.BindId_ListReward_EntryInit = nil
  end
  if self.BindId_ListReward_EntryReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindId_ListReward_EntryReleased)
    self.BindId_ListReward_EntryReleased = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_BigMap_Side_Abyss:OnHidden_SubClass()
  self:CleanupRewardItemDelegates()
  self.RewardIDNumTable = {}
end

function c_UMG_BigMap_Side_Abyss:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
  local AbyssModule = self:GetOtherSubModule("AbyssSystem")
  if not AbyssModule then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_Abyss:OnLoadData, AbyssSystem is nil")
    return nil
  end
  AbyssModule:InitNetData(WaitingList)
end

function c_UMG_BigMap_Side_Abyss:OnShow_SubClass()
  self:TrackOnOpen()
  self:SetStaticContent()
  local AbyssModule = self:GetOtherSubModule("AbyssSystem")
  if not AbyssModule then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_Abyss:OnShow_SubClass, AbyssSystem is nil")
    self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local CurrentRotationAbyssID = AbyssModule:GetActiveRotationAbyssID()
  if not CurrentRotationAbyssID then
    _SP.Logger.Log("c_UMG_BigMap_Side_Abyss:OnShow_SubClass, CurrentRotationAbyssID is nil")
    self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  self.AbyssInfo = AbyssModule:GetAbyssInfoByID(CurrentRotationAbyssID)
  if not self.AbyssInfo then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_Abyss:OnShow_SubClass, AbyssInfo is nil, AbyssID=%s", tostring(CurrentRotationAbyssID))
    self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetRewardVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.C_AbyssData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AbyssTable, self.AbyssInfo.ID)
  if not self.C_AbyssData then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_Abyss:OnShow_SubClass, C_AbyssData is nil, AbyssID=%s", tostring(self.AbyssInfo.ID))
    self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  self:InitLastTime()
  self:InitRewardList()
  local AbyssProgressController = self:GetCompControllerByType(self.ParentSubModule.SubModuleConfig.SideComponentType.AbyssProgress)
  if AbyssProgressController then
    AbyssProgressController:OnShow()
  end
end

function c_UMG_BigMap_Side_Abyss:SetStaticContent()
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Name_Text", 1880000171)
  self:SetWidgetLuaBindingLocalizedText("Txt_RewardTitle_Text", 1880000192)
  self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", 1011020040)
  self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetTitleIcon(self.TagInfo)
  local NPCTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, self.TagInfo.TagID)
  if NPCTable then
    self:SetPositionText(NPCTable.MapID)
  end
  local TransmitID = self:GetNPCTransmitID(self.TagInfo.TagID)
  if TransmitID then
    self:SetupTransmitButton_Default(TransmitID)
  end
end

function c_UMG_BigMap_Side_Abyss:InitLastTime()
  if not self.AbyssInfo then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_Abyss:InitLastTime, AbyssInfo is nil")
    return
  end
  local EndTime = self.AbyssInfo.EndTime
  if not EndTime then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_Abyss:InitLastTime, EndTime is nil")
    return
  end
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    return
  end
  local CurrentTimeSeconds = _SP.GameTimeClockSystem:GetCurrentTimeInSeconds()
  local LastTime = EndTime - CurrentTimeSeconds
  local CountdownText = _SP.GameTimeClockSystem:GetRemainingTimeShowStringByRestTime(LastTime, 3, 1880000200)
  if CountdownText then
    self:SetWidgetLuaBindingValue("HorizontalBox_Time_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Text_Time_Text", CountdownText)
  else
    self:SetWidgetLuaBindingValue("HorizontalBox_Time_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BigMap_Side_Abyss:GetCountdownText(TimeInSeconds)
  if TimeInSeconds <= 0 then
    return
  end
  local Day = math.floor(TimeInSeconds / 86400)
  local Hour = math.floor((TimeInSeconds - Day * 86400) / 3600)
  local Minute = math.floor((TimeInSeconds - Day * 86400 - Hour * 3600) / 60)
  if Day > 0 then
    return string.format("<Time d=%d h=%d></Time>", Day, Hour)
  elseif Hour > 0 then
    return string.format("<Time h=%d m=%d></Time>", Hour, Minute)
  elseif Minute > 0 then
    return string.format("<Time m=%d></Time>", Minute)
  else
    return _SP.MultiLanguageManager:GetLanguageTransData(1880000200)
  end
  return
end

function c_UMG_BigMap_Side_Abyss:InitRewardList()
  if not self.C_AbyssData then
    return
  end
  local AwardDisplay = self.C_AbyssData.AwardDisplay
  if not AwardDisplay then
    return
  end
  self.RewardIDNumTable = {}
  local RewardItemList = self:_ParseAwardDisplayToList(AwardDisplay)
  for i, v in ipairs(RewardItemList) do
    self.RewardIDNumTable[i] = {
      ID = v.ID,
      Num = v.Num
    }
  end
  self.WidgetBP.List_Reward:BP_SetListItems(#RewardItemList)
end

function c_UMG_BigMap_Side_Abyss:_ParseAwardDisplayToList(AwardDisplay)
  local RewardList = {}
  for _, ItemStr in pairs(AwardDisplay) do
    local RewardID, RewardNum = ItemStr:match("^(.-)=(.*)$")
    local ItemID = tonumber(RewardID) or 0
    local ItemNum = tonumber(RewardNum) or 1
    if ItemID > 0 then
      table.insert(RewardList, {ID = ItemID, Num = ItemNum})
    end
  end
  return RewardList
end

function c_UMG_BigMap_Side_Abyss:RefreshRewardList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local RewardItemList = self.RewardIDNumTable[IndexNum]
  if not RewardItemList or not itemWidget then
    return
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, itemWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardItemList.ID, RewardItemList.Num and RewardItemList.Num > 0 and tostring(RewardItemList.Num) or nil, nil, true)
  if itemWidget and itemWidget.Btn_ClickArea then
    if self.RewardItemClickedBindID[itemWidget] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardItemClickedBindID[itemWidget])
      self.RewardItemClickedBindID[itemWidget] = nil
    end
    self.RewardItemClickedBindID[itemWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnClicked, self, self.OnRewardItemClicked, RewardItemList.ID, IndexNum)
  end
end

function c_UMG_BigMap_Side_Abyss:OnRewardEntryReleased(delegateID, itemIndex, itemWidget)
  local ClickWidget = itemWidget
  if self.RewardItemClickedBindID[ClickWidget] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardItemClickedBindID[ClickWidget])
    self.RewardItemClickedBindID[ClickWidget] = nil
  end
end

function c_UMG_BigMap_Side_Abyss:OnRewardItemClicked(DelegateID, RewardItemID, Index)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_Abyss:OnRewardItemClicked Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local RewardItem = self.RewardIDNumTable[Index]
  if not RewardItem then
    return
  end
  local ItemListID = {}
  local ItemListNum = {}
  for _, value in pairs(self.RewardIDNumTable) do
    ItemListID[#ItemListID + 1] = value.ID
    ItemListNum[#ItemListNum + 1] = value.Num
  end
  local args = {
    ItemListIds = ItemListID,
    CurClickIndex = Index,
    ItemNumList = ItemListNum
  }
  PopupSystem:OnShowPropsTips(args, "BigMapPanel")
end

function c_UMG_BigMap_Side_Abyss:CleanupRewardItemDelegates()
  for _, v in pairs(self.RewardItemClickedBindID or {}) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.RewardItemClickedBindID = {}
end

function c_UMG_BigMap_Side_Abyss:BindEvent_Btn_Left_Button_OnClicked()
  self:TrackOnClickQuickMove()
  if self.RelateTransmitID then
    self:TeleportToTransmitID()
  else
    self:OpenTransmitConfirmDialog()
  end
end

function c_UMG_BigMap_Side_Abyss:TrackOnOpen()
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("Abyss")
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Abyss, _SP.TrackSystem.Config.SubCategoryType.Battle_Secondary_Interface_Enter, event_data)
end

function c_UMG_BigMap_Side_Abyss:TrackOnClickQuickMove()
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("Abyss")
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Abyss, _SP.TrackSystem.Config.SubCategoryType.Quick_Move_Click, event_data)
end

return c_UMG_BigMap_Side_Abyss
