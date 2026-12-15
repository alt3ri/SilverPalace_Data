local c_UMG_Reputation_Level_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Reputation_Level_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Level_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BindRewardUpdate = self.ParentSubModule:RegisterClaimActivityLevelRewardUIDelegate(self, self.UpdateSingleRewardInfo)
  self.BindActivityDataUpdate = self.ParentSubModule:RegisterActivityLevelDataUpdateUIDelegate(self, self.OnActivityDataUpdate)
  self.ActivityTaskSystem = self:GetOtherSubModule("ActivityTask")
  self.DataSystem = self:GetSubModuleSystem("ActivityLevelUIDataSystem")
  self.RewardTipsBind = {}
  self.RewardClickBind = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.RewardRedDotHandles = {}
end

function c_UMG_Reputation_Level_Main:OnUnInitialize()
  if self.BindActivityDataUpdate ~= nil then
    self.ParentSubModule:UnRegisterActivityLevelDataUpdateUIDelegate(self.BindActivityDataUpdate)
    self.BindActivityDataUpdate = nil
  end
  if nil ~= self.BindRewardUpdate then
    self.ParentSubModule:UnRegisterClaimActivityLevelRewardUIDelegate(self.BindRewardUpdate)
    self.BindRewardUpdate = nil
  end
end

function c_UMG_Reputation_Level_Main:OnShow()
  if self.DataSystem then
    local ActivitySubModule = self.DataSystem:GetOtherSubModule("Activity")
    if nil ~= ActivitySubModule then
      ActivitySubModule:OnOtherActivitySubSystemActive(0, self)
    end
  end
  self.TitleController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Common_Title)
  self.WidgetBP.Txt_Level:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1030000296))
  self.WidgetBP:SetIsPC(true)
  self:UpdatePlayerLevel()
  self:UpdateInfo()
  self:UpdateFocusItem()
end

function c_UMG_Reputation_Level_Main:OnActivityDataUpdate()
  self:UpdateInfo()
  self:UpdateFocusItem()
end

function c_UMG_Reputation_Level_Main:UpdateInfo(index)
  if not index or index <= 0 then
    local RewardLen = self.DataSystem:GetTaskLenght()
    for i = 1, RewardLen do
      self:UpdateInfoByIndex(i)
    end
  else
    self:UpdateInfoByIndex(index)
  end
  self.bSetNavigation = nil
  if self.TitleController then
    local TitleId = self.DataSystem:GetActivityTitle()
    local DescId = self.DataSystem:GetActivityDesc()
    local ActivityData = self.DataSystem.ActivityData
    local StartTime = ActivityData and ActivityData.StartTime or 0
    local EndTime = self.DataSystem:GetActivityEndTime() or 0
    self.TitleController:SetContent(TitleId or 0, DescId or 0, StartTime, EndTime)
  end
end

function c_UMG_Reputation_Level_Main:UpdateFocusItem()
  local SelectIndex = self:GetDefaultFocusIndex()
  local TargetWidget = self.WidgetBP["Reputation_Level_" .. SelectIndex]
  if TargetWidget then
    _SP.UIManager:SetCurrentNavigationChild(self.WidgetBP, TargetWidget, true)
  end
end

function c_UMG_Reputation_Level_Main:UpdateSingleRewardInfo()
  self:UpdateInfo()
  self:UpdateFocusItem()
end

function c_UMG_Reputation_Level_Main:UpdateInfoByIndex(index)
  local TaskData = self.DataSystem:GetTaskDataByIndex(index)
  if not TaskData then
    return
  end
  local Widget = self.WidgetBP["Reputation_Level_" .. index]
  if not Widget then
    return
  end
  Widget.Txt_Level:SetText(TaskData:GetTarget() or "")
  Widget.Txt_Claim:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1030000297))
  Widget.handle_LS:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001025))
  Widget.handle_A:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
  for k = 1, 2 do
    local RewardData = TaskData.RewardDatas[k]
    if RewardData then
      Widget["Reward_" .. k]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget["Reward_" .. k], _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardData.ItemID, RewardData.ItemCount, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
      local BindKey = index * 100 + k
      if not self.RewardTipsBind[BindKey] then
        self.RewardTipsBind[BindKey] = {}
      end
      if self.RewardTipsBind[BindKey].OnClicked ~= nil then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardTipsBind[BindKey].OnClicked)
        self.RewardTipsBind[BindKey].OnClicked = nil
      end
      if nil ~= self.RewardTipsBind[BindKey].OnHovered then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardTipsBind[BindKey].OnHovered)
        self.RewardTipsBind[BindKey].OnHovered = nil
      end
      if nil ~= self.RewardTipsBind[BindKey].OnUnhovered then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardTipsBind[BindKey].OnUnhovered)
        self.RewardTipsBind[BindKey].OnUnhovered = nil
      end
      self.RewardTipsBind[BindKey].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget["Reward_" .. k].Btn_ClickArea.OnClicked, self, self.ClickRewardItem, index, k)
      self.RewardTipsBind[BindKey].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget["Reward_" .. k].Btn_ClickArea.OnHovered, self, self.HoverRewardItem, index)
      self.RewardTipsBind[BindKey].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget["Reward_" .. k].Btn_ClickArea.OnUnhovered, self, self.UnhoverRewardItem, index)
      Widget["Reward_" .. k].Slot_State:SetVisibility(UE.ESlateVisibility.Collapsed)
      if self.ActivityTaskSystem:IsTaskClaimed(TaskData.TaskID, TaskData.ActivityID) then
        Widget["Reward_" .. k].Slot_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        Widget["Reward_" .. k].Slot_State:SetActiveByTag("Received")
        local receivedWidget = Widget["Reward_" .. k].Slot_State:GetActiveChildWidget()
        if receivedWidget then
          receivedWidget:NativeSetState(0)
        end
      end
    else
      Widget["Reward_" .. k]:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  if not self.RewardClickBind[index] then
    self.RewardClickBind[index] = {}
  end
  if nil ~= self.RewardClickBind[index].OnClicked then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardClickBind[index].OnClicked)
    self.RewardClickBind[index].OnClicked = nil
  end
  if nil ~= self.RewardClickBind[index].OnHovered then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardClickBind[index].OnHovered)
    self.RewardClickBind[index].OnHovered = nil
  end
  if nil ~= self.RewardClickBind[index].OnUnhovered then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardClickBind[index].OnUnhovered)
    self.RewardClickBind[index].OnUnhovered = nil
  end
  self.RewardClickBind[index].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Claim.OnClicked, self, self.ClickClaim, index, 1)
  self.RewardClickBind[index].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Claim.OnHovered, self, self.HoverRewardItem, index)
  self.RewardClickBind[index].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Claim.OnUnhovered, self, self.UnhoverRewardItem, index)
  if self.ActivityTaskSystem:IsTaskClaimed(TaskData.TaskID, TaskData.ActivityID) then
    Widget:SetState(0)
    _SP.UIManager:SetNavigationContextId(Widget, 0, false)
  elseif self.ActivityTaskSystem:IsTaskFinished(TaskData.TaskID, TaskData.ActivityID) then
    Widget:SetState(1)
    _SP.UIManager:SetNavigationContextId(Widget, 1, false)
  else
    Widget:SetState(2)
    _SP.UIManager:SetNavigationContextId(Widget, 0, false)
  end
  if self.RedDotUIModule then
    local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
    if self.RewardRedDotHandles[index] then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RewardRedDotHandles[index])
      self.RewardRedDotHandles[index] = nil
    end
    self.RewardRedDotHandles[index] = self.RedDotUIModule:RegisterRedDotWidget(RedDotClientConfigType.ActivityTask_Reward_Claimable, Widget.UMG_Common_RedDot, TaskData.TaskID)
  end
end

function c_UMG_Reputation_Level_Main:ClickClaim(DelegateID, DayIndex, RewardIndex)
  local TaskData = self.DataSystem:GetTaskDataByIndex(DayIndex)
  if not TaskData then
    return
  end
  self.DataSystem:ReportTrackTaskClick(TaskData)
  if not TaskData.RewardDatas then
    return
  end
  local RewardData = TaskData.RewardDatas[RewardIndex]
  if not RewardData then
    return
  end
  if not self.ActivityTaskSystem:IsTaskRewardClaimable(TaskData.TaskID, TaskData.ActivityID) then
    local Popup = self:GetOtherSubModule("Popup")
    if not Popup then
      _SP.Logger.LogWarn("c_UMG_7DaySign_Main : Popup is nil")
      return
    end
    self.DataSystem:ReportTrackRewardPreviewClick(TaskData)
    local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
    local ItemIDList = {}
    for k, v in ipairs(TaskData.RewardDatas) do
      ItemIDList[#ItemIDList + 1] = v.ItemID
    end
    PopupSystem:OnShowPropsTips({ItemListIds = ItemIDList, CurClickIndex = RewardIndex})
  else
    self.DataSystem:RequestActivityTaskReward(TaskData.TaskID)
  end
end

function c_UMG_Reputation_Level_Main:ClickRewardItem(DelegateID, DayIndex, RewardIndex)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    local TaskData = self.DataSystem:GetTaskDataByIndex(DayIndex)
    if not TaskData then
      return
    end
    if not TaskData.RewardDatas then
      return
    end
    local Popup = self:GetOtherSubModule("Popup")
    if not Popup then
      _SP.Logger.LogWarn("c_UMG_7DaySign_Main : Popup is nil")
      return
    end
    self.DataSystem:ReportTrackRewardPreviewClick(TaskData)
    local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
    local ItemIDList = {}
    for k, v in ipairs(TaskData.RewardDatas) do
      ItemIDList[#ItemIDList + 1] = v.ItemID
    end
    PopupSystem:OnShowPropsTips({ItemListIds = ItemIDList, CurClickIndex = RewardIndex})
  else
    self:ClickClaim(DelegateID, DayIndex, RewardIndex)
  end
end

function c_UMG_Reputation_Level_Main:HoverRewardItem(DelegateID, DayIndex)
  local TaskData = self.DataSystem:GetTaskDataByIndex(DayIndex)
  if not TaskData then
    return
  end
  if not TaskData.RewardDatas then
    return
  end
  if not self.ActivityTaskSystem:IsTaskRewardClaimable(TaskData.TaskID, TaskData.ActivityID) then
    return
  end
  local Widget = self.WidgetBP["Reputation_Level_" .. DayIndex]
  if not Widget then
    return
  end
  Widget.Img_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Img_Select:SetRenderOpacity(1)
end

function c_UMG_Reputation_Level_Main:UnhoverRewardItem(DelegateID, DayIndex)
  local Widget = self.WidgetBP["Reputation_Level_" .. DayIndex]
  if not Widget then
    return
  end
  Widget.Img_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Img_Select:SetRenderOpacity(0)
end

function c_UMG_Reputation_Level_Main:OnHidden()
  if self.RewardTipsBind then
    for k, v in pairs(self.RewardTipsBind or {}) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnClicked)
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnHovered)
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnUnhovered)
    end
  end
  self.RewardTipsBind = {}
  if self.RewardClickBind then
    for k, v in pairs(self.RewardClickBind or {}) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnClicked)
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnHovered)
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnUnhovered)
    end
  end
  self.RewardClickBind = {}
  if self.RedDotUIModule then
    for k, handle in pairs(self.RewardRedDotHandles or {}) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(handle)
    end
    self.RewardRedDotHandles = {}
  end
end

function c_UMG_Reputation_Level_Main:UpdatePlayerLevel()
  local PlayerLevel = _SP.NetWork:GetPlayerTeamLevel()
  self:SetWidgetLuaBindingValue("Txt_Level_Num_Text", PlayerLevel)
end

function c_UMG_Reputation_Level_Main:GetNavigationCustomDefaultFocus()
  local SelectIndex = self:GetDefaultFocusIndex()
  return self.WidgetBP["Reputation_Level_" .. SelectIndex]
end

function c_UMG_Reputation_Level_Main:GetDefaultFocusIndex()
  local RewardLen = self.DataSystem:GetTaskLenght()
  for i = RewardLen, 1, -1 do
    local TaskData = self.DataSystem:GetTaskDataByIndex(i)
    if TaskData and self.ActivityTaskSystem:IsTaskRewardClaimable(TaskData.TaskID, TaskData.ActivityID) then
      return i
    end
  end
  for i = 1, RewardLen do
    local TaskData = self.DataSystem:GetTaskDataByIndex(i)
    if TaskData and not self.ActivityTaskSystem:IsTaskClaimed(TaskData.TaskID, TaskData.ActivityID) then
      return i
    end
  end
  return 1
end

return c_UMG_Reputation_Level_Main
