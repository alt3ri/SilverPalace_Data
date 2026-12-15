local c_UMG_ActivityWantedPoster_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActivityWantedPoster_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Bar_Fill_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Subtitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tex_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_1_SW_RewardBox_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Reward_Box_Item_1_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reward_Box_Item_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reward_Box_Item_2_SW_RewardBox_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Reward_Box_Item_2_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reward_Box_Item_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reward_Box_Item_3_SW_RewardBox_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Reward_Box_Item_3_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reward_Box_Item_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reward_Box_Item_4_SW_RewardBox_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Reward_Box_Item_4_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reward_Box_Item_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BattlePass_Entrance_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BattlePass_Entrance_Item_Tex_Tips_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BattlePass_Entrance_Item_Tex_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_4_Tex_Num_Grey_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_4_Tex_Num_NotReceived_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_4_Tex_Num_Receive_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_3_Tex_Num_Grey_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_3_Tex_Num_NotReceived_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_3_Tex_Num_Receive_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_2_Tex_Num_Grey_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_2_Tex_Num_NotReceived_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_2_Tex_Num_Receive_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_1_Tex_Num_Grey_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_1_Tex_Num_NotReceived_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_1_Tex_Num_Receive_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Comfirm_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BattlePass_Entrance_Item_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Comfirm_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Activity_Common_Reward_UMG_Common_IntroductionTitle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Activity_Common_Reward_UMG_Common_IntroductionTitle_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Activity_Common_UnlockTips_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UIystem = self:GetSubModuleSystem("ActivityExposureSystem")
  self.ActivityModule = self:GetOtherSubModule("Activity")
  self.BindActivityTaskDataUpdateUIDelegate = self.UIystem:RegisterActivityTaskDataUpdateUIDelegate(self, self.UpdateInfo, false)
  self.BindActivityTaskRewardUIDelegate = self.UIystem:RegisterActivityTaskRewardUIDelegate(self, self.UpdateTaskInfo, false)
  self.bObtainItemsUIOpen = false
  self.ObtainItemsPopup = self:GetOtherSubModule("ObtainItemsPopup")
  if self.ObtainItemsPopup then
    self.ObtainItemsUIOpenBindID = self.ObtainItemsPopup:RegisterOnObtainItemsUIOpenDelegate(self, self.OnObtainItemsUIOpen)
    self.ObtainItemsUIClosedBindID = self.ObtainItemsPopup:RegisterOnObtainItemsUIClosedDelegate(self, self.OnObtainItemsUIClosed)
  end
  self.ActivityID = 0
  self._GoButtonCooldownTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self._GoButtonCooldownTimer:Bind(self, self._OnGoButtonCooldownEnd)
  self.LastFinishedIndex = 0
  self.LastUnClaimedIndex = 0
  self.rewardIndex2ItemIndex = {}
  self.itemIndex2RewardIndex = {}
  self:InitButtonsEvent()
  self:SetWidgetLuaBindingLocalizedText("BattlePass_Entrance_Item_InputPrompt_WBPText", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("Btn_Comfirm_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_Activity_Common_Reward_UMG_Common_IntroductionTitle_UMG_InputPrompt_WBPText", 1000001025)
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.RewardRedDotHandles = {}
  self.BtnConfirmRedDotHandle = nil
  self.BattlePassRedDotHandle = nil
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule and PopupModule.RegisterOnCurrencyListRuleBtnClicked then
    self.BindIDOnCurrencyListRuleBtnClicked = PopupModule:RegisterOnCurrencyListRuleBtnClicked(self, self.OnCurrencyListRuleBtnClicked)
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_ActivityWantedPoster_Main:OnUnInitialize()
  self:_OnGoButtonCooldownEnd()
  self._GoButtonCooldownTimer:Reset()
  self._GoButtonCooldownTimer:UnBind()
  self._GoButtonCooldownTimer = nil
  if self.ObtainItemsUIOpenBindID then
    self.ObtainItemsPopup:UnRegisterOnObtainItemsUIOpenDelegate(self.ObtainItemsUIOpenBindID)
    self.ObtainItemsUIOpenBindID = nil
  end
  if self.ObtainItemsUIClosedBindID then
    self.ObtainItemsPopup:UnRegisterOnObtainItemsUIClosedDelegate(self.ObtainItemsUIClosedBindID)
    self.ObtainItemsUIClosedBindID = nil
  end
  self.ObtainItemsPopup = nil
  self.bObtainItemsUIOpen = nil
  if self.BindActivityTaskDataUpdateUIDelegate then
    self.UIystem:UnRegisterActivityTaskDataUpdateUIDelegate(self.BindActivityTaskDataUpdateUIDelegate)
    self.BindActivityTaskDataUpdateUIDelegate = nil
  end
  if self.BindActivityTaskRewardUIDelegate then
    self.UIystem:UnRegisterActivityTaskRewardUIDelegate(self.BindActivityTaskRewardUIDelegate)
    self.BindActivityTaskRewardUIDelegate = nil
  end
  if self.FloatingWindowRegisterID then
    local OtherSubModule = self:GetOtherSubModule("GlobalFloatingPrompt")
    if OtherSubModule then
      OtherSubModule:UnRegisterFloatingWindowCloseCallBack(self.FloatingWindowRegisterID)
      self.FloatingWindowRegisterID = nil
    end
  end
  if self.BindIDOnCurrencyListRuleBtnClicked then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule and PopupModule.UnRegisterOnCurrencyListRuleBtnClicked then
      PopupModule:UnRegisterOnCurrencyListRuleBtnClicked(self.BindIDOnCurrencyListRuleBtnClicked)
    end
    self.BindIDOnCurrencyListRuleBtnClicked = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_ActivityWantedPoster_Main:OnObtainItemsUIOpen()
  self.bObtainItemsUIOpen = true
  if self.FloatingWindowRegisterID then
    self:CloseRewardPopuoInfo()
  end
end

function c_UMG_ActivityWantedPoster_Main:OnObtainItemsUIClosed()
  self.bObtainItemsUIOpen = false
end

function c_UMG_ActivityWantedPoster_Main:InitButtonsEvent()
  for i = 1, 4 do
    self[table.concat({
      "BindEvent_Reward_Box_Item_",
      i,
      "_Btn_ClickArea_OnClicked"
    })] = function()
      if self.itemIndex2RewardIndex[i] then
        self:OnClickRewardItem(self.itemIndex2RewardIndex[i])
      end
    end
    self[table.concat({
      "BindEvent_Reward_Box_Item_",
      i,
      "_Btn_ClickArea_1_OnClicked"
    })] = function()
      if self.itemIndex2RewardIndex[i] then
        self:OnClickRewardItem_Navigation_ShowReward(self.itemIndex2RewardIndex[i], true)
      end
    end
    self[table.concat({
      "BindEvent_Reward_Box_Item_",
      i,
      "_Btn_ClickArea_2_OnClicked"
    })] = function()
      if self.itemIndex2RewardIndex[i] then
        self:OnClickRewardItem_Navigation_ShowReward(self.itemIndex2RewardIndex[i], false)
      end
    end
  end
end

function c_UMG_ActivityWantedPoster_Main:OnClickRewardItem(RewardIndex)
  if not self.bIsShow or self.bObtainItemsUIOpen or _SP.SystemFunctionController:IsGroupSwitching("CommonPropsTips") or _SP.SystemFunctionController:IsActiveGroup("CommonPropsTips") then
    return
  end
  local taskData = self.UIystem:GetTaskData(RewardIndex)
  if not taskData then
    return
  end
  local SMC = self.ParentSubModule.SubModuleConfig
  if taskData.bClaimed then
    self:_ReportRewardPreview(taskData, SMC.TrackTaskStatus.Received)
    self:ShowRewardPopuoInfo(RewardIndex)
  elseif taskData.bFinished then
    self:_ReportClickTask(taskData)
    self.UIystem:GetTaskReward(taskData.TaskID)
    return
  else
    self:_ReportRewardPreview(taskData, SMC.TrackTaskStatus.Locked)
    self:ShowRewardPopuoInfo(RewardIndex)
  end
end

function c_UMG_ActivityWantedPoster_Main:OnClickRewardItem_Navigation_ShowReward(RewardIndex, bOpen)
  if not self.bIsShow or self.bObtainItemsUIOpen or _SP.SystemFunctionController:IsGroupSwitching("CommonPropsTips") or _SP.SystemFunctionController:IsActiveGroup("CommonPropsTips") then
    return
  end
  local taskData = self.UIystem:GetTaskData(RewardIndex)
  if not taskData then
    return
  end
  local SMC = self.ParentSubModule.SubModuleConfig
  if taskData.bClaimed then
    if bOpen then
      self:_ReportRewardPreview(taskData, SMC.TrackTaskStatus.Received)
      self:ShowRewardPopuoInfo(RewardIndex)
    else
      self:CloseRewardPopuoInfo(RewardIndex)
    end
  elseif taskData.bFinished then
  elseif bOpen then
    self:_ReportRewardPreview(taskData, SMC.TrackTaskStatus.Locked)
    self:ShowRewardPopuoInfo(RewardIndex)
  else
    self:CloseRewardPopuoInfo(RewardIndex)
  end
end

function c_UMG_ActivityWantedPoster_Main:ShowRewardPopuoInfo(RewardIndex)
  if not self.bIsShow or self.bObtainItemsUIOpen or _SP.SystemFunctionController:IsGroupSwitching("CommonPropsTips") or _SP.SystemFunctionController:IsActiveGroup("CommonPropsTips") then
    return
  end
  local itemIndex = self.rewardIndex2ItemIndex[RewardIndex]
  if not itemIndex then
    _SP.Logger.LogError("c_UMG_ActivityWantedPoster_Main: ShowRewardPopuoInfo itemIndex is nil")
    return
  end
  local Widget = self.WidgetBP["Reward_Box_Item_" .. itemIndex]
  if not Widget then
    _SP.Logger.LogError("c_UMG_ActivityWantedPoster_Main: ShowRewardPopuoInfo Widget is nil")
    return
  end
  local taskData = self.UIystem:GetTaskData(RewardIndex)
  if not taskData then
    _SP.Logger.LogError("c_UMG_ActivityWantedPoster_Main: ShowRewardPopuoInfo taskData is nil")
    return
  end
  local OtherSubModule = self:GetOtherSubModule("GlobalFloatingPrompt")
  if OtherSubModule then
    local DisplayDirectionTypeMap = {
      [1] = _SP.DataManager.DataEnumTypeConfig.DisplayDirectionType.CenteredBelow,
      [2] = _SP.DataManager.DataEnumTypeConfig.DisplayDirectionType.CenteredBelow,
      [3] = _SP.DataManager.DataEnumTypeConfig.DisplayDirectionType.CenteredBelow,
      [4] = _SP.DataManager.DataEnumTypeConfig.DisplayDirectionType.BelowRight
    }
    local OtherConfig = {
      SubModuleName = "ActivityExposure",
      UMGItemName = "UMG_ActivityWantedPoster_Reward_Popup",
      DisplayDirectionType = DisplayDirectionTypeMap[itemIndex],
      DisplayModeType = _SP.DataManager.DataEnumTypeConfig.DisplayModeType.OnlyPointing,
      BorderStyleID = tonumber(1),
      Offset = nil
    }
    OtherSubModule:AddFloatingWindowToTarget(Widget, 10001, OtherConfig, taskData.RewardDatas, taskData.bClaimed)
    if not self.FloatingWindowRegisterID then
      self.FloatingWindowRegisterID = OtherSubModule:RegisterFloatingWindowCloseCallBack(self, self.ResetNavigationContext)
    end
    self:SetRewardNavigationButtonsVisible(true)
    for i = 1, 4 do
      local RewardItem = self.WidgetBP["Reward_Box_Item_" .. i]
      if RewardItem then
        _SP.UIManager:SetNavigationContextId(RewardItem, 1)
      end
    end
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1)
    _SP.UIManager:SwitchFocus(Widget, true)
  end
end

function c_UMG_ActivityWantedPoster_Main:CloseRewardPopuoInfo(RewardIndex)
  local itemIndex = RewardIndex and self.rewardIndex2ItemIndex[RewardIndex]
  if RewardIndex and not itemIndex then
    _SP.Logger.LogError("c_UMG_ActivityWantedPoster_Main: CloseRewardPopuoInfo itemIndex is nil")
    return
  end
  self:SetRewardNavigationButtonsVisible(false)
  local OtherSubModule = self:GetOtherSubModule("GlobalFloatingPrompt")
  if OtherSubModule then
    if self.FloatingWindowRegisterID then
      OtherSubModule:UnRegisterFloatingWindowCloseCallBack(self.FloatingWindowRegisterID)
      self.FloatingWindowRegisterID = nil
    end
    OtherSubModule:CloseFloatingWindow()
  end
  local currentSelectItem
  for i = 1, 4 do
    local RewardItem = self.WidgetBP["Reward_Box_Item_" .. i]
    if RewardItem then
      if itemIndex == i then
        currentSelectItem = RewardItem
      end
      _SP.UIManager:SetNavigationContextId(RewardItem, 0)
    end
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0)
  if currentSelectItem then
    _SP.UIManager:SwitchFocus(currentSelectItem, true)
  end
end

function c_UMG_ActivityWantedPoster_Main:SetRewardNavigationButtonsVisible(bVisible)
  local visibility = bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  for i = 1, 4 do
    local RewardItem = self.WidgetBP["Reward_Box_Item_" .. i]
    if RewardItem then
      for buttonIndex = 1, 2 do
        local Button = RewardItem["Btn_ClickArea_" .. buttonIndex]
        if Button then
          Button:SetVisibility(visibility)
        end
      end
    end
  end
end

function c_UMG_ActivityWantedPoster_Main:ResetNavigationContext()
  self:SetRewardNavigationButtonsVisible(false)
  for i = 1, 4 do
    local RewardItem = self.WidgetBP["Reward_Box_Item_" .. i]
    if RewardItem then
      _SP.UIManager:SetNavigationContextId(RewardItem, 0)
    end
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0)
end

function c_UMG_ActivityWantedPoster_Main:OnShow()
  self:SetRewardNavigationButtonsVisible(false)
  self.ActivityID = self.UIystem:GetActivityID()
  if self.ActivityModule ~= nil then
    self.ActivityModule:OnOtherActivitySubSystemActive(0, self)
  end
  self.WidgetBP.Btn_Comfirm:WBPSetText((_SP.MultiLanguageManager:GetLanguageTransData(1030000106)))
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  self.UnlockTipsController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Activity_Common_UnlockTips)
  if nil == self.UnlockTipsController then
    _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main:OnShow UnlockTips child controller not found")
  end
  self.RewardController = PlatformUIModule:GetWidgetController("Activity_Reward", self.WidgetBP.UMG_Activity_Common_Reward)
  self.TitleController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Activity_Common_Title)
  if self.RewardController and self.RewardController.RegisterOnRewardClicked then
    self.BindIDOnCommonRewardClicked = self.RewardController:RegisterOnRewardClicked(self, self.OnCommonRewardClicked)
  end
  if self.RedDotUIModule then
    local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
    self.BtnConfirmRedDotHandle = self.RedDotUIModule:RegisterRedDotWidget(RedDotClientConfigType.ActivityWantedPoster_Shadow_WeeklyCredit, self.WidgetBP.Btn_Comfirm.UMG_Common_RedDot, self.ActivityID)
  end
  self:UpdateInfo()
end

function c_UMG_ActivityWantedPoster_Main:OnHidden()
  if self.FloatingWindowRegisterID then
    self:CloseRewardPopuoInfo()
  end
  self.UnlockTipsController = nil
  if self.RewardController then
    if self.BindIDOnCommonRewardClicked and self.RewardController.UnRegisterOnRewardClicked then
      self.RewardController:UnRegisterOnRewardClicked(self.BindIDOnCommonRewardClicked)
      self.BindIDOnCommonRewardClicked = nil
    end
    self.RewardController:Release()
    self.RewardController = nil
  end
  if self.RedDotUIModule then
    if self.BtnConfirmRedDotHandle then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.BtnConfirmRedDotHandle)
      self.BtnConfirmRedDotHandle = nil
    end
    if self.BattlePassRedDotHandle then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.BattlePassRedDotHandle)
      self.BattlePassRedDotHandle = nil
    end
    for k, handle in pairs(self.RewardRedDotHandles or {}) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(handle)
    end
    self.RewardRedDotHandles = {}
  end
  self.ActivityID = 0
end

function c_UMG_ActivityWantedPoster_Main:OnInputDeviceChanged(DeviceType)
  self:CloseRewardPopuoInfo()
end

function c_UMG_ActivityWantedPoster_Main:UpdateInfo(ActivityID)
  if ActivityID and self.ActivityID and ActivityID ~= self.ActivityID then
    return
  end
  local curActivityUIData = self.UIystem.CurrentActivityUIData
  if not curActivityUIData then
    return
  end
  if self.UnlockTipsController then
    self.UnlockTipsController:SetUnlockTipsData(curActivityUIData.ActivityID, true)
    local unlockState = self.UnlockTipsController:CheckUnlockState()
    if unlockState and unlockState >= 3 then
      self:SetWidgetLuaBindingValue("SW_Btn_ActiveWidgetIndex", 1)
      self:SetWidgetLuaBindingValue("BattlePass_Entrance_Item_Visibility", UE.ESlateVisibility.Collapsed)
    else
      self:SetWidgetLuaBindingValue("SW_Btn_ActiveWidgetIndex", 0)
      self:UpdateExtraInfo()
    end
  else
    self:SetWidgetLuaBindingValue("SW_Btn_ActiveWidgetIndex", 0)
    self:UpdateExtraInfo()
  end
  self:SetTitleContent(curActivityUIData.Name, curActivityUIData.Desc, curActivityUIData.StartTime, curActivityUIData.EndTime, true)
  if self.RewardController then
    self.RewardController:SetRewardData(curActivityUIData.RewardDatas, nil, 1)
  end
  self:UpdateTask(curActivityUIData.TaskList, curActivityUIData.TaskNum, curActivityUIData.Desc)
end

function c_UMG_ActivityWantedPoster_Main:UpdateTaskInfo(ActivityID)
  if ActivityID and self.ActivityID and ActivityID ~= self.ActivityID then
    return
  end
  local curActivityUIData = self.UIystem.CurrentActivityUIData
  if not curActivityUIData then
    return
  end
  self:UpdateTask(curActivityUIData.TaskList, curActivityUIData.TaskNum, curActivityUIData.Desc)
end

function c_UMG_ActivityWantedPoster_Main:UpdateExtraInfo()
  local extraParams = self.UIystem:GetActivityTaskExtraParams()
  if not extraParams then
    return
  end
  if extraParams[1] then
    self.battlePassParams = {}
    self.battlePassParams.JumpSysID = extraParams[1].SystemJumpID
    self.battlePassParams.SysFuncID = extraParams[1].SystemFunctionType
    local battlePassID, battlePassTransID = self.UIystem:GetBattlePassTransID(self.battlePassParams.JumpSysID)
    local battlePassData = self.UIystem:GetExtraDataBySystemFunctionType(self.battlePassParams.SysFuncID, battlePassID)
    if battlePassData then
      self.battlePassParams.Level = battlePassData.Level
      self:SetWidgetLuaBindingValue("BattlePass_Entrance_Item_Tex_Num_Text", battlePassData.Level)
      self:SetWidgetLuaBindingLocalizedText("BattlePass_Entrance_Item_Tex_Tips_Content_Text", battlePassTransID)
    end
    self:SetWidgetLuaBindingValue("BattlePass_Entrance_Item_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    if self.RedDotUIModule then
      local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
      if self.BattlePassRedDotHandle then
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.BattlePassRedDotHandle)
        self.BattlePassRedDotHandle = nil
      end
      self.BattlePassRedDotHandle = self.RedDotUIModule:RegisterRedDotWidget(RedDotClientConfigType.ActivityWantedPoster_Shadow_WantedPoster_BattleButton, self.WidgetBP.BattlePass_Entrance_Item.UMG_Common_RedDot, self.ActivityID)
    end
  else
    self:SetWidgetLuaBindingValue("BattlePass_Entrance_Item_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ActivityWantedPoster_Main:UpdateTask(TaskList, TaskNum, DescID)
  if not TaskList or not TaskList[TaskNum] then
    _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main: UpdateTask TaskList or TaskList[TaskNum] is nil")
    return
  end
  local curCount = TaskList[TaskNum].CurCount
  local maxCount = TaskList[TaskNum].MaxCount
  self:SetWidgetLuaBindingLocalizedText("Text_Reward_Text", DescID, nil, maxCount)
  self:SetWidgetLuaBindingValue("Tex_Progress_Text", table.concat({
    "<_S_Yellow58_A>",
    curCount,
    "</>/",
    maxCount
  }))
  if 3 == TaskNum then
    self.rewardIndex2ItemIndex = {
      [1] = 1,
      [2] = 2,
      [3] = 4
    }
    self.itemIndex2RewardIndex = {
      [1] = 1,
      [2] = 2,
      [4] = 3
    }
    self:SetWidgetLuaBindingValue("Reward_Box_Item_3_Visibility", UE.ESlateVisibility.Collapsed)
  elseif 4 == TaskNum then
    self.rewardIndex2ItemIndex = {
      [1] = 1,
      [2] = 2,
      [3] = 3,
      [4] = 4
    }
    self.itemIndex2RewardIndex = {
      [1] = 1,
      [2] = 2,
      [3] = 3,
      [4] = 4
    }
    self:SetWidgetLuaBindingValue("Reward_Box_Item_3_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main: UpdateTask with wrong TaskNum, TaskNum must be 3 or 4!!!")
    return
  end
  self.FocusRewardItemState = false
  self.LastFinishedIndex = 0
  self.LastUnClaimedIndex = 0
  for i = 1, TaskNum do
    self:UpdateRewardItem(i, TaskList[i])
  end
  if 0 ~= self.LastFinishedIndex then
    self:SetWidgetLuaBindingValue("Bar_Fill_Percent", (self.LastFinishedIndex - 1) / (TaskNum - 1))
  else
    self:SetWidgetLuaBindingValue("Bar_Fill_Percent", 0)
  end
  if self.UIystem:ShouldShowTotalRewardDescription() then
    local rewardCount = self.UIystem:CalculateTotalRewardCount()
    local subtitleText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1030000263), maxCount, "<img id=\"Currency_RMBDiamond\"/>", rewardCount)
    self:SetWidgetLuaBindingValue("Text_Subtitle_Text", subtitleText)
  else
    self:SetWidgetLuaBindingValue("Text_Subtitle_Text", "")
  end
end

function c_UMG_ActivityWantedPoster_Main:UpdateRewardItem(RewardIndex, RewardData)
  local ItemIndex = self.rewardIndex2ItemIndex[RewardIndex]
  self:SetWidgetLuaBindingValue(table.concat({
    "Reward_Box_Item_",
    ItemIndex,
    "_Tex_Num_Grey_Text"
  }), RewardData.MaxCount)
  self:SetWidgetLuaBindingValue(table.concat({
    "Reward_Box_Item_",
    ItemIndex,
    "_Tex_Num_Receive_Text"
  }), RewardData.MaxCount)
  self:SetWidgetLuaBindingValue(table.concat({
    "Reward_Box_Item_",
    ItemIndex,
    "_Tex_Num_NotReceived_Text"
  }), RewardData.MaxCount)
  if RewardData.bClaimed then
    self:SetWidgetLuaBindingValue(table.concat({
      "Reward_Box_Item_",
      ItemIndex,
      "_SW_RewardBox_ActiveWidgetIndex"
    }), 1)
    self:PlaySubWidgetAnim(self.WidgetBP["Reward_Box_Item_" .. ItemIndex], "Receive_Loop", false)
    self.LastFinishedIndex = RewardIndex
  elseif RewardData.bFinished then
    self:SetWidgetLuaBindingValue(table.concat({
      "Reward_Box_Item_",
      ItemIndex,
      "_SW_RewardBox_ActiveWidgetIndex"
    }), 0)
    self:PlaySubWidgetAnim(self.WidgetBP["Reward_Box_Item_" .. ItemIndex], "Receive_Loop", true)
    self.LastFinishedIndex = RewardIndex
    self.LastUnClaimedIndex = RewardIndex
    if not self.FocusRewardItemState then
      _SP.UIManager:SetCurrentNavigationChild(self.WidgetBP.HorizontalBox_Reward_Box, self.WidgetBP["Reward_Box_Item_" .. ItemIndex])
      self.FocusRewardItemState = true
    end
  else
    self:SetWidgetLuaBindingValue(table.concat({
      "Reward_Box_Item_",
      ItemIndex,
      "_SW_RewardBox_ActiveWidgetIndex"
    }), 2)
    self:PlaySubWidgetAnim(self.WidgetBP["Reward_Box_Item_" .. ItemIndex], "Receive_Loop", false)
  end
  if self.RedDotUIModule then
    local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
    local taskData = self.UIystem:GetTaskData(RewardIndex)
    if taskData then
      if self.RewardRedDotHandles[ItemIndex] then
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RewardRedDotHandles[ItemIndex])
        self.RewardRedDotHandles[ItemIndex] = nil
      end
      self.RewardRedDotHandles[ItemIndex] = self.RedDotUIModule:RegisterRedDotWidget(RedDotClientConfigType.ActivityTask_Reward_Claimable, self.WidgetBP["Reward_Box_Item_" .. ItemIndex].UMG_Common_RedDot, taskData.TaskID)
    end
  end
end

function c_UMG_ActivityWantedPoster_Main:PlaySubWidgetAnim(CurWidget, AnimName, bPlay)
  if not CurWidget then
    return
  end
  if bPlay then
    CurWidget:PlayAnimation(CurWidget[AnimName], 0, 0)
  else
    CurWidget:StopAnimation(CurWidget[AnimName])
  end
end

function c_UMG_ActivityWantedPoster_Main:SetTitleContent(NameID, DescID, StartTime, EndTime, bHideSubtitle)
  if self.TitleController then
    self.TitleController:SetContent(NameID, DescID, StartTime, EndTime, bHideSubtitle)
  end
end

function c_UMG_ActivityWantedPoster_Main:BindEvent_BattlePass_Entrance_Item_Btn_ClickArea_OnClicked()
  if not self.battlePassParams then
    return
  end
  self:_ReportButtonClick(self.ParentSubModule.SubModuleConfig.TrackButtonName.Wantedposter.BattlePassLevel)
  if self.battlePassParams.JumpSysID and 0 ~= self.battlePassParams.JumpSysID then
    if _SP.SystemFunctionController:CanExecuteSystemJump(self.battlePassParams.JumpSysID) then
      self.UIystem:ExecuteSystemJump(self.battlePassParams.JumpSysID)
    else
      _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main:BindEvent_BattlePass_Entrance_Item_Btn_ClickArea_OnClicked Can not ExecuteSystemJump")
    end
  end
end

function c_UMG_ActivityWantedPoster_Main:BindEvent_Btn_Comfirm_ButtonClickedEvent()
  local CurrentActivityUIData = self.UIystem.CurrentActivityUIData
  if not CurrentActivityUIData then
    return
  end
  if self._GoButtonCooldownTimer:IsStart() then
    return
  end
  self._GoButtonCooldownTimer:Start(false, 1.0)
  self._GoButtonCooldownTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnGoButtonCooldownTick)
  self.UIystem:ExecuteActivityJump()
end

function c_UMG_ActivityWantedPoster_Main:_OnGoButtonCooldownTick(DeltaTime)
  self._GoButtonCooldownTimer:TickEvent(DeltaTime)
end

function c_UMG_ActivityWantedPoster_Main:_OnGoButtonCooldownEnd()
  if self._GoButtonCooldownTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._GoButtonCooldownTickHandle)
    self._GoButtonCooldownTickHandle = nil
  end
end

function c_UMG_ActivityWantedPoster_Main:SplitExtraParams(ExtraParams)
  if not ExtraParams or #ExtraParams < 1 then
    _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main:SplitExtraParams ExtraData is nil or empty")
    return {}
  end
  local result = {}
  for _, extraParam in ipairs(ExtraParams) do
    local splits = _SP.SPUtil.split(extraParam, "=")
    if #splits >= 2 then
      local SysFuncID = tonumber(splits[1])
      local JumpSysID = tonumber(splits[2])
      if SysFuncID > 0 and JumpSysID > 0 then
        result[SysFuncID] = {SysFuncID = SysFuncID, JumpSysID = JumpSysID}
      end
    end
  end
  return result
end

function c_UMG_ActivityWantedPoster_Main:OnCurrencyListRuleBtnClicked(FeatureKey)
  if _SP.SPUtil.IsNullOrEmpty(FeatureKey) then
    return
  end
  if not (self.bIsShow and self.ActivityID) or self.ActivityID <= 0 then
    return
  end
  local UIData = self.UIystem and self.UIystem.CurrentActivityUIData or nil
  if not UIData or UIData.ActivityID ~= self.ActivityID or UIData.FeatureKey ~= FeatureKey then
    return
  end
  self:_ReportButtonClick(self.ParentSubModule.SubModuleConfig.TrackButtonName.Wantedposter.RuleDesc)
end

function c_UMG_ActivityWantedPoster_Main:_ReportClickTask(taskData)
  self:_ReportButtonClick(self.ParentSubModule.SubModuleConfig.TrackButtonName.Wantedposter.ClickTask, {
    task_id = taskData.TaskID,
    status = self.ParentSubModule.SubModuleConfig.TrackTaskStatus.Receivable
  })
end

function c_UMG_ActivityWantedPoster_Main:_ReportRewardPreview(taskData, status)
  self:_ReportButtonClick(self.ParentSubModule.SubModuleConfig.TrackButtonName.Wantedposter.RewardPreview, {
    task_id = taskData and taskData.TaskID or nil,
    status = status
  })
end

function c_UMG_ActivityWantedPoster_Main:OnCommonRewardClicked(Index)
  self:_ReportRewardPreview(nil)
end

function c_UMG_ActivityWantedPoster_Main:_ReportButtonClick(ButtonName, Extra)
  Extra = Extra or {}
  local UIData = self.UIystem.CurrentActivityUIData
  local ActivityID = UIData and UIData.ActivityID or 0
  local ActivityType = UIData and UIData.ActivityType or 0
  self.UIystem:TrackDataReport_Activity_ActivityClickWantedposter({
    activity_id = ActivityID,
    activity_type = ActivityType,
    button_name = ButtonName,
    red_dot = self.UIystem:_GetActivityRedDotState(ActivityID),
    battlepass_level = self.battlePassParams and self.battlePassParams.Level or 0,
    task_id = Extra.task_id,
    status = Extra.status
  })
end

return c_UMG_ActivityWantedPoster_Main
