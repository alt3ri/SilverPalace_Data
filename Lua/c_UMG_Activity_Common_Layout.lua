local c_UMG_Activity_Common_Layout = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Activity_Common_Layout:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Button_Long_Gold_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Button_Long_Gold_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ActivityInfoSystem = self:GetSubModuleSystem("ActivityInfo")
  self.ActivityModule = self:GetOtherSubModule("Activity")
  self.ActivityUnlockResultBind = self.ActivityModule:RegisterActivityUnlockResultDelegate(self, self.OnActivityUnlockResult)
  self.ViewBtnClickBind = nil
  self.SwitchBtnClickBind = nil
end

function c_UMG_Activity_Common_Layout:OnUnInitialize()
  if self.ViewBtnClickBind ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ViewBtnClickBind)
    self.ViewBtnClickBind = nil
  end
  if nil ~= self.SwitchBtnClickBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SwitchBtnClickBind)
    self.SwitchBtnClickBind = nil
  end
  if nil ~= self.ActivityUnlockResultBind then
    self.ActivityModule:UnRegisterActivityUnlockResultDelegate(self.ActivityUnlockResultBind)
    self.ActivityUnlockResultBind = nil
  end
end

function c_UMG_Activity_Common_Layout:OnShow()
  if self.ActivityModule ~= nil then
    self.ActivityModule:OnOtherActivitySubSystemActive(0, self)
  end
  if nil ~= self.ActivityInfoSystem then
    self.ActivityInfoSystem.Delegate_UpdateInfo:Bind(self, self.UpdateInfo)
  end
  self:UpdateInfo()
end

function c_UMG_Activity_Common_Layout:OnHidden()
  self.ViewModel:CloseWidget("UMG_Activity_Common_Reward")
  self.ViewModel:CloseWidget("UMG_Activity_Common_UnlockTipsYellow")
  self.ViewModel:CloseWidget("UMG_Activity_Common_UnlockTipsRed")
  self.ActivityInfoSystem.Delegate_UpdateInfo:UnBind()
end

function c_UMG_Activity_Common_Layout:UpdateInfo()
  self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  local ActivityData = self.ActivityInfoSystem:GetCurActivityData()
  if nil == ActivityData then
    return
  end
  local TitleObject = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Activity_Common_Title)
  local RewardObject = self.ViewModel:GetWidgetLuaObject("UMG_Activity_Common_Reward")
  local RedTipObject = self.ViewModel:GetWidgetLuaObject("UMG_Activity_Common_UnlockTipsRed")
  local YellowTipObject = self.ViewModel:GetWidgetLuaObject("UMG_Activity_Common_UnlockTipsYellow")
  if nil ~= TitleObject then
    TitleObject:SetContent(ActivityData.Name, ActivityData.Desc, ActivityData.StartTime, ActivityData.EndTime)
  end
  local bHasReward = _SP.CountOfTableValue(ActivityData.RewardDatas) > 0
  if nil ~= RewardObject and bHasReward then
    _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_Reward, self.WidgetBP, self.ControllerID, RewardObject.WidgetBP, RewardObject.ControllerID)
    RewardObject:SetItemData(ActivityData.RewardDatas)
    self.ViewModel:OpenWidget("UMG_Activity_Common_Reward")
  end
  local TaskUnlockState = self.ActivityInfoSystem:CheckUnlockState()
  local ValidStates = {
    [1] = false,
    [2] = false,
    [3] = true,
    [4] = true
  }
  local bShowRed = ValidStates[TaskUnlockState]
  if nil ~= RedTipObject and bShowRed then
    local Content = ""
    if 4 == TaskUnlockState then
      local LocIDs = self.ParentSubModule.SubModuleConfig.LocIDs
      Content = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockPreTask)
      local TaskContent = self.ActivityInfoSystem:GetTaskContentByID(ActivityData.PreUnlockTaskID)
      Content = _SP.LocalizeUtil.FormatText(Content, TaskContent)
    else
      local UnlockTaskInfo = self.ActivityModule:GetActivityUnlockTaskInfo(ActivityData.ActivityID)
      Content = self:BuildUnlockTipsContent(UnlockTaskInfo)
    end
    if nil ~= self.ViewBtnClickBind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ViewBtnClickBind)
      self.ViewBtnClickBind = nil
    end
    RedTipObject:SetContent(true, true, Content)
    _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_Tips_Red, self.WidgetBP, self.ControllerID, RedTipObject.WidgetBP, RedTipObject.ControllerID)
    local RedTipWidget = self.ViewModel:GetWidgetBlueprintObject("UMG_Activity_Common_UnlockTipsRed")
    self.ViewBtnClickBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(RedTipWidget.UMG_Common_Button_Circle.Btn_ClickArea.OnClicked, self, self.BindEvent_View_Button_OnClicked)
    self.ViewModel:OpenWidget("UMG_Activity_Common_UnlockTipsRed")
  elseif self.WidgetBP.Slot_Tips_Red:HasAnyChildren() then
    _SP.UIUtil.RemoveChildFromPanel(self.WidgetBP.Slot_Tips_Red, RedTipObject.WidgetBP, RedTipObject.ControllerID)
  end
  local bShowYellow = self.ActivityInfoSystem:CanShowRecommendTask()
  if nil ~= YellowTipObject and bShowYellow then
    local TaskContent = self.ActivityInfoSystem:GetTaskContentByID(ActivityData.RecommendTaskID)
    local Content = _SP.MultiLanguageManager:GetLanguageTransData(1030000309)
    Content = string.gsub(Content, "{0}", TaskContent)
    if nil ~= self.SwitchBtnClickBind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SwitchBtnClickBind)
      self.SwitchBtnClickBind = nil
    end
    YellowTipObject:SetContent(false, true, Content)
    _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_Tips_Yellow, self.WidgetBP, self.ControllerID, YellowTipObject.WidgetBP, YellowTipObject.ControllerID)
    local YellowTipWidget = self.ViewModel:GetWidgetBlueprintObject("UMG_Activity_Common_UnlockTipsYellow")
    self.SwitchBtnClickBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(YellowTipWidget.UMG_Common_Button_Circle.Btn_ClickArea.OnClicked, self, self.BindEvent_Switch_Btn_OnClicked)
    self.ViewModel:OpenWidget("UMG_Activity_Common_UnlockTipsYellow")
  elseif self.WidgetBP.Slot_Tips_Yellow:HasAnyChildren() then
    _SP.UIUtil.RemoveChildFromPanel(self.WidgetBP.Slot_Tips_Yellow, YellowTipObject.WidgetBP, YellowTipObject.ControllerID)
  end
  local BtnTextId = 1 == TaskUnlockState and 1030000106 or 1030000247
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Button_Long_Gold_ButtonText_Text", BtnTextId)
  self.WidgetBinding.UMG_Common_Button_Long_Gold_Visibility = not bShowRed and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
end

function c_UMG_Activity_Common_Layout:BuildUnlockTipsContent(UnlockTaskInfo)
  local LocIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local LevelContent
  local TaskContents = {}
  local FeatureContent
  for _, TaskInfo in ipairs(UnlockTaskInfo or {}) do
    if not TaskInfo.bFinished then
      if TaskInfo.bIsFeature then
        local FeatureName = self:GetFeatureNameByID(TaskInfo.TaskID)
        FeatureContent = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockFeature)
        FeatureContent = _SP.LocalizeUtil.FormatText(FeatureContent, FeatureName)
      elseif TaskInfo.bIsLevel then
        LevelContent = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockLevel)
        LevelContent = _SP.LocalizeUtil.FormatText(LevelContent, TaskInfo.TaskID)
      else
        TaskContents[#TaskContents + 1] = self.ActivityInfoSystem:GetTaskContentByID(TaskInfo.TaskID)
      end
    end
  end
  local Conditions = {}
  if LevelContent then
    Conditions[#Conditions + 1] = LevelContent
  end
  if #TaskContents > 0 then
    local Separator = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockTaskSeparator)
    local TaskContent = table.concat(TaskContents, Separator)
    local TaskCondition = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockTask)
    Conditions[#Conditions + 1] = _SP.LocalizeUtil.FormatText(TaskCondition, TaskContent)
  end
  if FeatureContent then
    Conditions[#Conditions + 1] = FeatureContent
  end
  local CombinedContent = Conditions[1] or ""
  if 2 == #Conditions then
    local Template = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockTwoConditions)
    CombinedContent = _SP.LocalizeUtil.FormatText(Template, Conditions[1], Conditions[2])
  elseif 3 == #Conditions then
    local Template = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockThreeConditions)
    CombinedContent = _SP.LocalizeUtil.FormatText(Template, Conditions[1], Conditions[2], Conditions[3])
  elseif 0 == #Conditions then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_Layout:BuildUnlockTipsContent no unfinished condition for locked ActivityID:%s", tostring(self.ActivityInfoSystem:GetCurActivityData().ActivityID))
  end
  local Content = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockAfter)
  return _SP.LocalizeUtil.FormatText(Content, CombinedContent)
end

function c_UMG_Activity_Common_Layout:GetFeatureNameByID(FeatureID)
  local FeatureInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockFeatureTable, FeatureID)
  if nil == FeatureInfo then
    _SP.Logger.LogCfgError("P_UnlockFeatureTable", FeatureID, nil, "c_UMG_Activity_Common_Layout:GetFeatureNameByID FeatureID:%d not exist", FeatureID)
    return tostring(FeatureID)
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(FeatureInfo.FeatureName)
end

function c_UMG_Activity_Common_Layout:BindEvent_Confirm_Button_OnClicked()
  local ActivityData = self.ActivityInfoSystem:GetCurActivityData()
  local TaskUnlockState = self.ActivityInfoSystem:CheckUnlockState()
  if 2 == TaskUnlockState then
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil == PopupModule then
      return
    end
    local Popup = PopupModule:GetSubModuleSystem("PopupSystem")
    local args = {}
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
    args.content = _SP.MultiLanguageManager:GetLanguageTransData(1030000245)
    args.confirmCallBack = self.OnConfirmClick
    args.cancelCallBack = self.OnClickCancel
    args.luaObject = self
    if nil ~= Popup then
      Popup:OnOpenDialog(args)
    end
    return
  end
  if ActivityData.JumpSystemID and 0 ~= ActivityData.JumpSystemID then
    if self.ActivityModule:CanExecuteActivityJump(ActivityData.ActivityID) then
      self.ActivityInfoSystem:ExecuteActivityJump(ActivityData.ActivityID)
    else
      _SP.Logger.LogWarn("c_UMG_Activity_Common_Layout : BindEvent_Confirm_Button_OnClicked Can not ExecuteActivityJump")
    end
  end
end

function c_UMG_Activity_Common_Layout:BindEvent_Switch_Btn_OnClicked()
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil == PopupModule then
    return
  end
  local Popup = PopupModule:GetSubModuleSystem("PopupSystem")
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1030000246)
  args.confirmCallBack = self.OnSwitchConfirmClick
  args.cancelCallBack = self.OnClickCancel
  args.luaObject = self
  if nil ~= Popup then
    Popup:OnOpenDialog(args)
  end
end

function c_UMG_Activity_Common_Layout:BindEvent_View_Button_OnClicked()
  local ActivityData = self.ActivityInfoSystem:GetCurActivityData()
  if nil == ActivityData or nil == ActivityData.ActivityID then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_Layout:BindEvent_View_Button_OnClicked CurActivityData \231\188\186 ActivityID")
    return
  end
  self.ParentSubModule:ShowActivityPopUp(ActivityData.ActivityID)
end

function c_UMG_Activity_Common_Layout:OnClickCancel()
end

function c_UMG_Activity_Common_Layout:OnConfirmClick()
  local ActivityData = self.ActivityInfoSystem:GetCurActivityData()
  self.ActivityInfoSystem:RequestUnlockActivity(ActivityData.ActivityID)
end

function c_UMG_Activity_Common_Layout:OnSwitchConfirmClick()
  local ActivityData = self.ActivityInfoSystem:GetCurActivityData()
  if nil == ActivityData or 0 == ActivityData.RecommendTaskID then
    return
  end
  self.ActivityInfoSystem:OpenRecommendTask(ActivityData.RecommendTaskID)
end

function c_UMG_Activity_Common_Layout:OnActivityUnlockResult(ActivityID, bSucceed)
  _SP.Logger.LogFormat("c_UMG_Activity_Common_Layout : OnActivityUnlockResult %s-%s", ActivityID, bSucceed)
  local ActivityData = self.ActivityInfoSystem:GetCurActivityData()
  if bSucceed and nil ~= ActivityData and ActivityData.ActivityID == ActivityID then
    self.ActivityInfoSystem:SetActivityID(ActivityID)
  end
end

return c_UMG_Activity_Common_Layout
