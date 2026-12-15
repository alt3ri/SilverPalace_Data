local IsFinish = require("Module.CommonSubModule.SubModule_SystemFunctionController.SubModuleGroupSwitcher.Normal.lt_SystemFunctionSubModuleGroupSwitcher_SysNormal").IsFinish
local c_UMG_ActivityExpose_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActivityExpose_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Subtitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Weapon_Reward_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_UnlockTips_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Widget_Rewards_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Widget_Go_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Btn_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Reward_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UISystem = self:GetSubModuleSystem("ActivityExposureSystem")
  if self.UISystem and self.UISystem.RegisterActivityTaskDataUpdateUIDelegate then
    self.BindActivityTaskDataUpdateUIDelegate = self.UISystem:RegisterActivityTaskDataUpdateUIDelegate(self, self.OnActivityDataUpdate)
  end
end

function c_UMG_ActivityExpose_Main:OnUnInitialize()
  if self.BindActivityTaskDataUpdateUIDelegate and self.UISystem.UnRegisterActivityTaskDataUpdateUIDelegate then
    self.UISystem:UnRegisterActivityTaskDataUpdateUIDelegate(self.BindActivityTaskDataUpdateUIDelegate)
    self.BindActivityTaskDataUpdateUIDelegate = nil
  end
  self.UISystem = nil
end

function c_UMG_ActivityExpose_Main:UnInitWidgetController()
  self.RewardController = nil
  self.WeaponRewardsController = nil
  self:_UpdateTaskUnlockTips(0)
  self.UnlockTipsController = nil
  if self.AvatarListController then
    if self.AvatarListController.ClearData then
      self.AvatarListController:ClearData(self.AvatarListBtnClickedHandle)
      self.AvatarListBtnClickedHandle = nil
    elseif self.AvatarListBtnClickedHandle and self.AvatarListController.UnRegisterOnItemClicked then
      self.AvatarListController:UnRegisterOnItemClicked(self.AvatarListBtnClickedHandle)
      self.AvatarListBtnClickedHandle = nil
    end
    self.AvatarListController = nil
  end
  self.TitleController = nil
end

function c_UMG_ActivityExpose_Main:_UpdateTaskUnlockTips(UnlockTaskID, UnlockTaskDesc)
  if self.UnlockTipsController and self.UnlockTipsController.SetTaskUnlockTipsData then
    self.UnlockTipsController:SetTaskUnlockTipsData(UnlockTaskID or 0, UnlockTaskDesc or 0)
  end
end

function c_UMG_ActivityExpose_Main:_ClearAvatarTaskListData(bKeepClickBinding)
  if not self.AvatarListController or not self.AvatarListController.ClearData then
    return
  end
  self.AvatarListController:ClearData(self.AvatarListBtnClickedHandle)
  self.AvatarListBtnClickedHandle = nil
  if bKeepClickBinding and self.AvatarListController.RegisterOnItemClicked then
    self.AvatarListBtnClickedHandle = self.AvatarListController:RegisterOnItemClicked(self, self.OnAvatarListBtnClicked)
  end
end

function c_UMG_ActivityExpose_Main:InitWidgetController()
  self.UnlockTipsController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_UnlockTips)
  self.WeaponRewardsController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Weapon_Reward)
  self.RewardController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Reward)
  self.AvatarListController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Avatar_List)
  if self.AvatarListController and self.AvatarListController.RegisterOnItemClicked then
    self.AvatarListBtnClickedHandle = self.AvatarListController:RegisterOnItemClicked(self, self.OnAvatarListBtnClicked)
  end
  self.TitleController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Common_Title)
  if not (self.WeaponRewardsController and self.UnlockTipsController and self.AvatarListController and self.RewardController) or not self.TitleController then
    _SP.Logger.Log("[ActivityExpose] c_UMG_ActivityExpose_Main:InitWidgetController: ControllerList is nil !")
  end
end

function c_UMG_ActivityExpose_Main:OnShow()
  self:InitWidgetController()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_UnlockTips_UMG_InputPrompt_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Reward_UMG_InputPrompt_WBPText", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("UMG_Weapon_Reward_UMG_InputPrompt_WBPText", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Text_Info_Text", 1030000106)
  self:SetWidgetLuaBindingLocalizedText("UMG_LimitedText_Text_Limited_Text", 1030000323)
  self.ActivityModule = self:GetOtherSubModule("Activity")
  if self.ActivityModule ~= nil then
    self.ActivityModule:OnOtherActivitySubSystemActive(0, self, true)
  end
  self.CutTaskInfo = nil
  self.ActivitySubType = nil
  self:RefreshDisplayInfo()
end

function c_UMG_ActivityExpose_Main:OnHidden()
  self:UnInitWidgetController()
  self.curActivityUIData = {}
  self:UnLoadBackgroundBlueprint()
end

function c_UMG_ActivityExpose_Main:OnActivityDataUpdate(ActivityID, bRefreshAll)
  if not self.bIsShow then
    return
  end
  if bRefreshAll then
    self:RefreshDisplayInfo()
    return
  end
  if ActivityID ~= self.ActivityID then
    return
  end
  self:_RefreshTaskData()
end

function c_UMG_ActivityExpose_Main:_RefreshTaskData()
  local curActivityUIData = self.UISystem and self.UISystem.CurrentActivityUIData
  if not curActivityUIData or curActivityUIData.ActivityID ~= self.ActivityID then
    return
  end
  local SelectedActivityTaskID = self.CutTaskInfo and self.CutTaskInfo.ActivityTaskID
  self.curActivityUIData = curActivityUIData
  self.ActivitySubType = curActivityUIData.SubType
  self:_RefreshMissionData(curActivityUIData, SelectedActivityTaskID)
end

function c_UMG_ActivityExpose_Main:_RefreshMissionData(ActivityUIData, SelectedActivityTaskID)
  local TaskInfo = ActivityUIData.MissionData
  local TaskInfoList = ActivityUIData.MissionTabs or {}
  local IsMultiTask = nil == TaskInfo and #TaskInfoList > 0
  local SelectedTaskIndex = 1
  if IsMultiTask and SelectedActivityTaskID then
    for Index, MissionData in ipairs(TaskInfoList) do
      if MissionData.ActivityTaskID == SelectedActivityTaskID then
        SelectedTaskIndex = Index
        break
      end
    end
  end
  self.CutTaskInfo = IsMultiTask and TaskInfoList[SelectedTaskIndex] or TaskInfo
  self:RefreshMultiTaskPanel(IsMultiTask, SelectedTaskIndex)
end

function c_UMG_ActivityExpose_Main:RefreshDisplayInfo()
  self:PlaySelfCommonInAnim()
  local curActivityUIData = self.UISystem.CurrentActivityUIData
  if not curActivityUIData then
    _SP.Logger.Log("[ActivityExpose] c_UMG_ActivityExpose_Main:UpdateInfo: curActivityUIData is nil !")
    self.CutTaskInfo = nil
    self.TaskInfoList = {}
    self.CharacterList = {}
    if self.AvatarListController then
      self:_ClearAvatarTaskListData(true)
    end
    self:SetWidgetLuaBindingValue("Widget_Go_ActiveWidgetIndex", 0)
    self:_UpdateTaskUnlockTips(0)
    return
  end
  self.curActivityUIData = curActivityUIData
  self.ActivityID = curActivityUIData.ActivityID
  self.BgUMGName = curActivityUIData.BgUMGName
  self.ActivitySubType = curActivityUIData.SubType
  self:_RefreshMissionData(curActivityUIData)
  self:LoadBackgroundBlueprint()
end

function c_UMG_ActivityExpose_Main:RefreshTaskInfoDisplay()
  local TaskInfo = self.CutTaskInfo
  local bActivityAvailable = false
  if self.ActivityID and self.ActivityID > 0 and self.UnlockTipsController and self.UnlockTipsController.SetUnlockTipsData and self.UnlockTipsController.CheckUnlockState then
    self.UnlockTipsController:SetUnlockTipsData(self.ActivityID, true)
    local ActivityUnlockState = self.UnlockTipsController:CheckUnlockState()
    bActivityAvailable = nil ~= ActivityUnlockState and ActivityUnlockState < 3
  end
  if not TaskInfo then
    self:SetWidgetLuaBindingValue("Widget_Go_ActiveWidgetIndex", 0)
    self:_UpdateTaskUnlockTips(0)
    local TitleTagSlot = self.WidgetBP.Common_Title and self.WidgetBP.Common_Title.SPNamedSlot_Tag
    if TitleTagSlot then
      TitleTagSlot:ClearActive()
      TitleTagSlot:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    return
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Subtitle_Text", TaskInfo.Desc)
  self:SetTitleDisPlay()
  local RewardDatas = TaskInfo.RewardDatas
  local MotiveItemID = self:CheckHasMotiveReward(RewardDatas)
  if nil ~= MotiveItemID then
    self:SetWidgetLuaBindingValue("Widget_Rewards_ActiveWidgetIndex", 0)
    self.WidgetBP.UMG_Weapon_Reward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self.WeaponRewardsController then
      self.WeaponRewardsController:SetRewardData(RewardDatas, MotiveItemID, TaskInfo.bFinished, nil, 1)
    end
  else
    self:SetWidgetLuaBindingValue("Widget_Rewards_ActiveWidgetIndex", 1)
    if self.RewardController then
      self.RewardController:SetRewardData(RewardDatas, TaskInfo.bFinished, nil, 1)
    end
  end
  local ActiveWidgetIndex = 0
  if bActivityAvailable then
    if TaskInfo.bFinished then
      ActiveWidgetIndex = 2
      self:_UpdateTaskUnlockTips(0)
    elseif TaskInfo.bUnlock == true then
      ActiveWidgetIndex = 1
      self:_UpdateTaskUnlockTips(0)
    else
      self:_UpdateTaskUnlockTips(TaskInfo.UnlockTaskID or 0, TaskInfo.UnlockTaskDesc or 0)
    end
  else
    self:_UpdateTaskUnlockTips(0)
  end
  self:SetWidgetLuaBindingValue("Widget_Go_ActiveWidgetIndex", ActiveWidgetIndex)
end

function c_UMG_ActivityExpose_Main:OnAvatarListBtnClicked(EntryIndex)
  if self.TaskInfoList then
    self.CutTaskInfo = self.TaskInfoList[EntryIndex]
    if self.CutTaskInfo then
      self:RefreshTaskInfoDisplay()
      self:SwitchBgCharacterDisplay()
    end
  end
  self:PlayCharacterSwitchAnimation(self.BgController)
end

function c_UMG_ActivityExpose_Main:RefreshMultiTaskPanel(IsMultiTask, SelectedTaskIndex)
  if IsMultiTask then
    self.WidgetBP.UMG_Avatar_List:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.UMG_Avatar_List:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if IsMultiTask and self.AvatarListController then
    self.TaskInfoList = self.curActivityUIData.MissionTabs or {}
    self.CharacterList = {}
    for i = 1, #self.TaskInfoList do
      local MissionData = self.TaskInfoList[i]
      local CharacterID = MissionData and MissionData.CharacterID
      if 0 ~= (CharacterID or 0) then
        self.CharacterList[#self.CharacterList + 1] = {
          CharacterID = CharacterID,
          bFinished = MissionData.bFinished
        }
      end
    end
    if #self.CharacterList > 0 then
      self.AvatarListController:SetTableData(self.CharacterList, SelectedTaskIndex or 1)
    else
      self:_ClearAvatarTaskListData(true)
    end
  elseif self.AvatarListController then
    self.TaskInfoList = {}
    self.CharacterList = {}
    self:_ClearAvatarTaskListData(true)
  end
  self:RefreshTaskInfoDisplay()
end

function c_UMG_ActivityExpose_Main:BindEvent_UMG_Common_Btn_ButtonClickedEvent()
  if not self.CutTaskInfo or self.CutTaskInfo.bFinished or self.CutTaskInfo.bUnlock ~= true then
    return
  end
  if self.CutTaskInfo.JumpSystemID and self.ActivityModule then
    self.UISystem:ExecuteSystemJump(self.CutTaskInfo.JumpSystemID)
  end
end

function c_UMG_ActivityExpose_Main:SetTitleDisPlay()
  if self.TitleController and self.curActivityUIData and self.CutTaskInfo and self.WidgetBP.Common_Title then
    local TitleText = 0 == (self.CutTaskInfo.Title or 0) and "" or self.CutTaskInfo.Title
    self.TitleController:SetContent(TitleText, "", self.curActivityUIData.StartTime, self.curActivityUIData.EndTime, true)
    local SPNamedSlot_Tag = self.WidgetBP.Common_Title.SPNamedSlot_Tag
    if SPNamedSlot_Tag then
      SPNamedSlot_Tag:ClearActive()
      SPNamedSlot_Tag:SetVisibility(UE.ESlateVisibility.Collapsed)
      local SlotTag = self.curActivityUIData.SlotTag
      if type(SlotTag) ~= "string" or "" == SlotTag then
        return
      end
      SPNamedSlot_Tag:SetActiveByTag(SlotTag)
      local FinalWidget = SPNamedSlot_Tag:GetActiveChildWidget()
      if not FinalWidget then
        _SP.Logger.LogWarn("[ActivityExpose] SetTitleDisPlay SlotTag not found! ActivityID:%s SlotTag:%s", tostring(self.ActivityID), SlotTag)
        return
      end
      SPNamedSlot_Tag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local TagName = tonumber(self.curActivityUIData.TagName) or 0
      if TagName > 0 and FinalWidget.Text_CharacterTask then
        FinalWidget.Text_CharacterTask:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TagName))
      end
    end
  end
end

function c_UMG_ActivityExpose_Main:SwitchBgCharacterDisplay()
  if self.CutTaskInfo and self.ActivitySubType == _SP.DataManager.DataEnumTypeConfig.ActivityExposureSubType.CharacterMission and self.BgController and self.BgController.SwitchCharacterDisplay then
    local PreviewCharacterIDList = {}
    for _, MissionData in ipairs(self.curActivityUIData and self.curActivityUIData.MissionTabs or {}) do
      PreviewCharacterIDList[#PreviewCharacterIDList + 1] = MissionData.CharacterID
    end
    if 0 == #PreviewCharacterIDList then
      PreviewCharacterIDList = {
        self.CutTaskInfo.CharacterID
      }
    end
    self.BgController:SwitchCharacterDisplay(self.CutTaskInfo.CharacterID, self.CutTaskInfo.PortraitOffset, PreviewCharacterIDList)
  end
end

function c_UMG_ActivityExpose_Main:LoadBackgroundBlueprint()
  local BgUMGName = self.BgUMGName
  local Slot_PoolBg = self.WidgetBP.Slot_PoolBg
  if nil == Slot_PoolBg then
    _SP.Logger.Log("[ActivityExpose] c_UMG_ActivityExpose_Main:LoadBackgroundBlueprint: Slot_PoolBg not found !")
    return
  end
  self:UnLoadBackgroundBlueprint()
  if type(BgUMGName) ~= "string" or "" == BgUMGName then
    return
  end
  self.BgController = self.ViewModel:GetWidgetLuaObject(BgUMGName)
  if not self.BgController or not self.BgController.WidgetBP then
    local ActivityID = self.ActivityID
    if self.UISystem and self.UISystem.EnsureBackgroundBlueprint and self.UISystem:EnsureBackgroundBlueprint(BgUMGName, function(bReady)
      if bReady and self.bIsShow and self.ActivityID == ActivityID and self.BgUMGName == BgUMGName and self.ViewModel:GetWidgetLuaObject(BgUMGName) then
        self:LoadBackgroundBlueprint()
      end
    end) then
      self.BgController = nil
      return
    end
    _SP.Logger.LogWarn("[ActivityExpose] LoadBackgroundBlueprint BgController not found! ActivityID:%s BgUMGName:%s", tostring(self.ActivityID), BgUMGName)
    self.BgController = nil
    return
  end
  if not self.UISystem or not self.UISystem.OpenBackgroundBlueprint then
    _SP.Logger.LogWarn("[ActivityExpose] LoadBackgroundBlueprint UISystem unavailable! ActivityID:%s BgUMGName:%s", tostring(self.ActivityID), BgUMGName)
    self.BgController = nil
    return
  end
  if self.ActivitySubType == _SP.DataManager.DataEnumTypeConfig.ActivityExposureSubType.CharacterMission then
    self:SwitchBgCharacterDisplay()
  end
  _SP.UIUtil.AddChildToPanel(Slot_PoolBg, self.WidgetBP, self.ControllerID, self.BgController.WidgetBP, self.BgController.ControllerID)
  self.UISystem:OpenBackgroundBlueprint(BgUMGName)
  self:PlayBackgroundBlueprintCommonInAnim(self.BgController)
end

function c_UMG_ActivityExpose_Main:UnLoadBackgroundBlueprint()
  local Slot_PoolBg = self.WidgetBP and self.WidgetBP.Slot_PoolBg
  if not Slot_PoolBg then
    self.BgController = nil
    return
  end
  if self.BgController and Slot_PoolBg:HasAnyChildren() then
    _SP.UIUtil.RemoveChildFromPanel(Slot_PoolBg, self.BgController.WidgetBP, self.BgController.ControllerID)
  end
  if self.BgController then
    if self.UISystem and self.UISystem.CloseBackgroundBlueprint then
      self.UISystem:CloseBackgroundBlueprint(self.BgController.WidgetName)
    end
    self.BgController = nil
  end
  Slot_PoolBg:ClearChildren()
end

function c_UMG_ActivityExpose_Main:CheckHasMotiveReward(RewardList)
  if self.ParentSubModule and self.ParentSubModule.GetOtherSubModule then
    self.ItemTableReaderModule = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  end
  if not self.ItemTableReaderModule then
    _SP.Logger.LogWarn("[ActivityExpose]  c_UMG_ActivityExpose_Main:CheckHasMotiveReward() : ItemTableReaderModule is nil")
    return
  end
  for i = #RewardList, 1, -1 do
    local Reward = RewardList[i]
    if Reward then
      local ItemData = self.ItemTableReaderModule:GetItemTableDataByID(Reward.ItemID)
      if nil ~= ItemData and ItemData.ShowType == self.ParentSubModule.SubModuleConfig.FakeMotiveShowType then
        return Reward.ItemID
      end
    end
  end
end

function c_UMG_ActivityExpose_Main:PlayBackgroundBlueprintCommonInAnim(BgWidgetController)
  if BgWidgetController then
    local BgWidget = BgWidgetController.WidgetBP
    if BgWidget then
      if BgWidgetController.StopUserWidgetAnimation then
        BgWidgetController:StopUserWidgetAnimation(BgWidget, "Common_In")
        BgWidgetController:StopUserWidgetAnimation(BgWidget, "Common_Loop")
      end
      if BgWidgetController.PlayUserWidgetAnimation then
        local Args = {
          WidgetBP = BgWidget,
          AnimationName = "Common_In",
          LuaObject = self,
          Callback = function()
            if BgWidget.Common_Loop then
              BgWidgetController:PlayUserWidgetAnimation({
                WidgetBP = BgWidget,
                AnimationName = "Common_Loop",
                AnimationParams = {NumLoopsToPlay = 0}
              })
            end
          end
        }
        BgWidgetController:PlayUserWidgetAnimation(Args)
      end
      if BgWidgetController and BgWidgetController.CharacterInfoController then
        BgWidgetController.CharacterInfoController:PlayCharacterInfoInAnim("Expose_In")
      end
    end
  end
end

function c_UMG_ActivityExpose_Main:PlaySelfCommonInAnim()
  if self.WidgetBP and self.WidgetBP.Common_In then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  end
end

function c_UMG_ActivityExpose_Main:PlayCharacterSwitchAnimation(BgWidgetController)
  if BgWidgetController then
    local BgWidget = BgWidgetController.WidgetBP
    if BgWidget and BgWidget.Role_Change then
      BgWidget:PlayAnimation(BgWidget.Role_Change, 0)
    end
  end
end

return c_UMG_ActivityExpose_Main
