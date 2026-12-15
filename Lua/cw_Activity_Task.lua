local cw_Activity_Task = {}

function cw_Activity_Task:OnConstruct(PrtCtrl)
  self.PrtCtrl = PrtCtrl
  self.ButtonBinds = {}
  self.TaskData = nil
  self.Widget = nil
  self.RedDotHandle = nil
end

function cw_Activity_Task:LoadWidget(Widget)
  self:UnLoadWidget()
  if nil == Widget then
    _SP.Logger.LogError("cw_Activity_Task:LoadWidget() Widget is nil")
    return
  end
  self.RewardInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.List_Reward.BP_OnEntryInitialized, self, self.OnRewardInitialized)
  self.RewardReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.List_Reward.BP_OnEntryReleased, self, self.OnRewardReleased)
  self.EnterButtonBindHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_GO.Btn_ClickArea.OnClicked, self, self.OnClickedEnter)
  self.ClaimButtonBindHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Claim.Btn_ClickArea.OnClicked, self, self.OnClickedClaim)
  self.Widget = Widget
  Widget.HandleKey:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001025))
  _SP.UIManager:SetNavigationContextId(Widget.Btn_GO, 1, false)
end

function cw_Activity_Task:UnLoadWidget()
  if self.RewardInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardInitHandle)
    self.RewardInitHandle = nil
  end
  if self.RewardReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardReleaseHandle)
    self.RewardReleaseHandle = nil
  end
  if self.EnterButtonBindHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EnterButtonBindHandle)
    self.EnterButtonBindHandle = nil
  end
  if self.ClaimButtonBindHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ClaimButtonBindHandle)
    self.ClaimButtonBindHandle = nil
  end
  for Index, v in pairs(self.ButtonBinds) do
    self:ClearButtonEvent(Index)
  end
  self.ButtonBinds = {}
  local RedDotUIModule = self.PrtCtrl and self.PrtCtrl.RedDotUIModule
  if RedDotUIModule and self.RedDotHandle then
    RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotHandle)
    self.RedDotHandle = nil
  end
  self.Widget = nil
  self.TaskData = nil
end

function cw_Activity_Task:ClearButtonEvent(Index)
  local BindInfo = self.ButtonBinds[Index]
  if not BindInfo then
    return
  end
  if BindInfo.OnClicked then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.OnClicked)
  end
end

function cw_Activity_Task:GetWidget()
  return self.Widget
end

function cw_Activity_Task:SetTaskData(TaskData)
  local ShowText = ""
  if TaskData.Title and 0 ~= TaskData.Title then
    ShowText = _SP.MultiLanguageManager:GetLanguageTransData(TaskData.Title)
  elseif TaskData.Desc and 0 ~= TaskData.Desc then
    if TaskData.Args then
      ShowText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(TaskData.Desc), tostring(TaskData.Target), table.unpack(TaskData.Args))
    else
      ShowText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(TaskData.Desc), tostring(TaskData.Target))
    end
  end
  self.Widget.Txt_Title:SetText(ShowText)
  self.Widget.Txt_Pro:SetText(string.format("<Highlight>%s</>/%s", TaskData.Progress or 0, TaskData.Target or 0))
  local StateVal = 0
  if TaskData.bFinished then
    if TaskData.bClaimed then
      StateVal = 3
      self.Widget.Txt_Claimed:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1030000208))
    else
      StateVal = 0
      self.Widget.Btn_Claim.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011400007))
    end
  elseif TaskData.JumpSystemID > 0 then
    StateVal = 1
    self.Widget.Btn_GO.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010600028))
  else
    StateVal = 2
    self.Widget.Txt_NotAchieved:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011400006))
  end
  self.Widget:SetState(StateVal)
  self.TaskData = TaskData
  local Length = _SP.SPUtil.CountTableNum(TaskData.RewardDatas)
  self.Widget.List_Reward:BP_SetListItems(Length)
  local RedDotUIModule = self.PrtCtrl and self.PrtCtrl.RedDotUIModule
  if RedDotUIModule then
    local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
    if self.RedDotHandle then
      RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotHandle)
      self.RedDotHandle = nil
    end
    self.RedDotHandle = RedDotUIModule:RegisterRedDotWidget(RedDotClientConfigType.ActivityTask_Reward_Claimable, self.Widget.UMG_Common_RedDot, TaskData.TaskID)
  end
  self.Widget.Btn_Claim.Key_Console:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
  self.Widget.Btn_GO.Key_Console:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
end

function cw_Activity_Task:OnRewardInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local RewardItemData = self.TaskData.RewardDatas[TableIndex]
  if not RewardItemData then
    return
  end
  if RewardItemData.ItemID then
    local ItemID = RewardItemData.ItemID
    local ItemNmuber = tostring(RewardItemData.ItemCount or 0)
    local ItemData = self.PrtCtrl.DataSystem:GetItemDataByID(ItemID)
    if not ItemData then
      return
    end
    if ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard or ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
      ItemNmuber = nil
    end
    _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.PrtCtrl.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemID, ItemNmuber, nil, true)
  end
  local State = self.TaskData.bClaimed and _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received or _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, State)
  if self.ButtonBinds[TableIndex] == nil then
    self.ButtonBinds[TableIndex] = {}
    self.ButtonBinds[TableIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, function()
      self:AwardItem_ButtonClickedEvent(TableIndex)
    end)
  end
  _SP.UIManager:SetNavigationContextId(Widget, 1, false)
end

function cw_Activity_Task:OnRewardReleased(DelegateID, Index, Widget)
  self:ClearButtonEvent(Index + 1)
  self.ButtonBinds[Index + 1] = nil
end

function cw_Activity_Task:AwardItem_ButtonClickedEvent(TableIndex)
  local RewardInfo = self.TaskData.RewardDatas[TableIndex]
  if not RewardInfo then
    return
  end
  local DataSystem = self.PrtCtrl and self.PrtCtrl.DataSystem
  if DataSystem and self.TaskData then
    DataSystem:TrackDataReport_Activity_ActivityClickTask({
      button_name = DataSystem.SubModuleConfig.TrackButtonName.RewardPreview,
      task_id = self.TaskData.TaskID
    })
  end
  local ItemData = self.PrtCtrl.DataSystem:GetItemDataByID(RewardInfo.ItemID)
  if ItemData and ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    if _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow) then
      _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", {
        CharacterID = ItemData.Param[1] or 0
      }, "Preview")
    end
    return
  end
  local Len = #self.TaskData.RewardDatas or 0
  if Len <= 0 then
    return
  end
  local RewardIdList = {}
  for i = 1, Len do
    local RewardInfo = self.TaskData.RewardDatas[i]
    if RewardInfo then
      table.insert(RewardIdList, RewardInfo.ItemID)
    end
  end
  local args = {ItemListIds = RewardIdList, CurClickIndex = TableIndex}
  if self.PrtCtrl.PopupSystem then
    self.PrtCtrl.PopupSystem:OnShowPropsTips(args, "UMG_Activity_Task_Main")
  end
end

function cw_Activity_Task:OnClickedEnter()
  self:ReportTaskClick()
  _SP.SystemFunctionController:ExecuteSystemJump(self.TaskData.JumpSystemID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

function cw_Activity_Task:OnClickedClaim()
  self:ReportTaskClick()
  self.PrtCtrl.DataSystem:RequestActivityTaskReward(self.TaskData.TaskID)
end

function cw_Activity_Task:ReportTaskClick()
  local DataSystem = self.PrtCtrl and self.PrtCtrl.DataSystem
  if not DataSystem or not self.TaskData then
    return
  end
  DataSystem:TrackDataReport_Activity_ActivityClickTask({
    button_name = DataSystem.SubModuleConfig.TrackButtonName.Task,
    task_id = self.TaskData.TaskID,
    status = DataSystem:GetTrackTaskStatus(self.TaskData.TaskID),
    red_dot = DataSystem:GetTrackTaskRedDot(self.TaskData.TaskID)
  })
end

return cw_Activity_Task
