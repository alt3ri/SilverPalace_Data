local c_UMG_Activity_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Activity_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RHSPtxt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ActivityInfoSystem = self:GetSubModuleSystem("ActivityInfo")
  self.ActivityModule = self:GetOtherSubModule("Activity")
  self:InitTabBtnListDelegates()
  self.ClickedTable = {}
  self.UnlockInfo = {}
end

function c_UMG_Activity_Popup:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ActivityListInitHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ActivityListReleasedHandle)
  for k, v in pairs(self.ClickedTable) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.TabClickBind = {}
end

function c_UMG_Activity_Popup:OnShow()
  local ActivityID = self.ParentSubModule.PendingActivityID
  self.ActivityID = ActivityID
  self.CurActivityData = self.ActivityModule and self.ActivityModule:GetActivityData(ActivityID) or nil
  self.UnlockInfo = self.ActivityModule and self.ActivityModule:GetActivityUnlockTaskInfo(ActivityID) or {}
  if self.CurActivityData == nil then
    _SP.Logger.LogWarn("c_UMG_Activity_Popup:OnShow ActivityID:%s \230\149\176\230\141\174\228\184\141\229\173\152\229\156\168", tostring(ActivityID))
    self.WidgetBP.Left_ListView_List_Item:BP_ResetItems(0)
    self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Title_Text", 1030000311)
    return
  end
  local ItemCount = _SP.CountOfTableValue(self.UnlockInfo)
  self.WidgetBP.Left_ListView_List_Item:BP_ResetItems(ItemCount)
  local ActivityName = _SP.MultiLanguageManager:GetLanguageTransData(self.CurActivityData.Name)
  self:SetWidgetLuaBindingLocalizedText("RHSPtxt_Content_Text", 1030000312, nil, ActivityName)
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Title_Text", 1030000311)
end

function c_UMG_Activity_Popup:OnHidden()
end

function c_UMG_Activity_Popup:InitTabBtnListDelegates()
  self.ActivityListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Left_ListView_List_Item.BP_OnEntryInitialized, self, self.OnListInitialized)
  self.ActivityListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Left_ListView_List_Item.BP_OnEntryReleased, self, self.OnListReleased)
end

function c_UMG_Activity_Popup:OnListInitialized(DelegateID, Index, Widget)
  local NewIndex = Index + 1
  local TaskInfo = self.UnlockInfo[NewIndex]
  if nil == TaskInfo then
    return
  end
  local LocIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local ContentID = LocIDs.PopupTask
  local TaskContent
  if TaskInfo.bIsFeature then
    ContentID = LocIDs.PopupFeature
    TaskContent = self:GetFeatureNameByID(TaskInfo.TaskID)
  elseif TaskInfo.bIsLevel then
    ContentID = LocIDs.PopupLevel
    TaskContent = TaskInfo.TaskID
  else
    TaskContent = self.ActivityInfoSystem:GetTaskContentByID(TaskInfo.TaskID)
  end
  local Content = _SP.MultiLanguageManager:GetLanguageTransData(ContentID)
  Content = _SP.LocalizeUtil.FormatText(Content, TaskContent)
  local ShowFinish = TaskInfo.bFinished and 1 or 0
  local bIsTask = not TaskInfo.bIsLevel and not TaskInfo.bIsFeature
  local bShowSwitchBtn = TaskInfo.bFinished or not TaskInfo.bFinished and bIsTask
  local Vis_SwitchBtn = bShowSwitchBtn and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local TextColor = UE.FSlateColor()
  local ColorTable = Widget.Txt_Color:ToTable()
  TextColor.SpecifiedColor = ColorTable[ShowFinish + 1]
  if bShowSwitchBtn and not TaskInfo.bIsFeature then
    self.ClickedTable[NewIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_Button_Page.Btn_ClickArea.OnClicked, self, self.BindEvent_Switch_Btn_OnClicked, TaskInfo.TaskID)
  end
  Widget.Switch_Btn:SetVisibility(Vis_SwitchBtn)
  Widget.Switch_Btn:SetActiveWidgetIndex(ShowFinish)
  Widget.RHSPtxt_Content:SetText(Content)
  Widget.RHSPtxt_Content:SetDefaultColorAndOpacity(TextColor)
end

function c_UMG_Activity_Popup:GetFeatureNameByID(FeatureID)
  local FeatureInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockFeatureTable, FeatureID)
  if nil == FeatureInfo then
    _SP.Logger.LogCfgError("P_UnlockFeatureTable", FeatureID, nil, "c_UMG_Activity_Popup:GetFeatureNameByID FeatureID:%d not exist", FeatureID)
    return tostring(FeatureID)
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(FeatureInfo.FeatureName)
end

function c_UMG_Activity_Popup:OnListReleased(DelegateID, Index, Widget)
  local NewIndex = Index + 1
  if self.ClickedTable[NewIndex] ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ClickedTable[NewIndex])
    self.ClickedTable[NewIndex] = nil
  end
end

function c_UMG_Activity_Popup:BindEvent_Close_Btn_OnClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Activity_Popup:BindEvent_Switch_Btn_OnClicked(TaskID)
  self.ActivityInfoSystem:OpenRecommendTask(TaskID)
end

return c_UMG_Activity_Popup
