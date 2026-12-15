local FVC_GMUI = require("Module.CommonSubModule.SubModule_GM.FVC_GMUI")
local c_UMG_GuideList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideList:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextBlock_TaskTitle = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.GuideID = -1
  self.GuideItemInfoList = {}
  self.GuideItemTimerBinds = {}
  self.GuideFinishedState = false
  self.GuideCheckListSubModule = self:GetOtherSubModule("GuideCheckList")
  if not self.GuideCheckListSubModule then
    _SP.Logger.LogError("c_UMG_GuideList : GuideCheckListSubModule is nil")
    return
  end
  self.GuideCheckListUISystem = self.ParentSubModule:GetSubModuleSystem("GuideCheckListUI")
  if not self.GuideCheckListUISystem then
    _SP.Logger.LogWarn("c_UMG_GuideList : GuideCheckListUISystem is nil")
    return
  end
  self.GuideHandle = self.GuideCheckListSubModule:RegisterGuideEndDelegate(self, self.OnGuideFinished)
  self.GuideGroupHandle = self.GuideCheckListSubModule:RegisterGuideGroupTriggerDelegate(self, self.OnGuideGroupFinished)
  self.GuideItemHandle = self.GuideCheckListSubModule:RegisterGuideItemTriggerDelegate(self, self.OnGuideItemChanged)
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.TaskListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Task.BP_OnEntryInitialized, self, self.OnTaskListEntryInitialized)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.EnterWorldState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_GuideList:OnUnInitialize()
  self.GuideCheckListSubModule:UnRegisterGuideEndDelegate(self.GuideHandle)
  self.GuideCheckListSubModule:UnRegisterGuideGroupTriggerDelegate(self.GuideGroupHandle)
  self.GuideCheckListSubModule:UnRegisterGuideItemTriggerDelegate(self.GuideItemHandle)
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TaskListInitHandle)
  _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.EnterWorldState)
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_GuideList:OnShow()
end

function c_UMG_GuideList:OnHidden()
end

function c_UMG_GuideList:SetGuideInfo()
  if -1 == self.GuideID then
    _SP.Logger.LogError("c_UMG_GuideList : OnShow failed GuideID is Error")
    return
  end
  local CheckListGuideInfo, SortedGroupIDs = self.GuideCheckListUISystem:GetCheckListGuideInfo(self.GuideID)
  if next(CheckListGuideInfo) == nil then
    _SP.Logger.LogError("c_UMG_GuideList : OnShow failed CheckListGuideInfo is Null")
  end
  self.SortedGroupIDs = SortedGroupIDs
  self.IconLoader:LoadIcon(CheckListGuideInfo.IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_Task_Icon)
  local Title = CheckListGuideInfo.Title
  self:SetWidgetLuaBindingLocalizedText("TextBlock_TaskTitle", Title)
  self.SubGuideInfoList = CheckListGuideInfo.SubGuideInfoList
  self:SetGuideGroupInfo()
end

function c_UMG_GuideList:SetGuideGroupInfo()
  self.GuideGroupFinishedState = false
  local GroupID = self.SortedGroupIDs[self.CurrentGroupIndex]
  self.GuideItemInfoList = {}
  for _, Timer in pairs(self.GuideItemTimerBinds) do
    Timer:UnBind()
  end
  self.GuideItemTimerBinds = {}
  self.FinishItemNum = 0
  self.GroupItemNum = #self.SubGuideInfoList[GroupID]
  self.WidgetBP.List_Task:BP_SetListItems(self.GroupItemNum)
end

function c_UMG_GuideList:OnLoadIcon(DelegateID, Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
end

function c_UMG_GuideList:OnInputDeviceChanged()
  for k, v in pairs(self.GuideItemInfoList) do
    local ActionName = _SP.MultiLanguageManager:GetLanguageTransData(v.Content)
    ActionName = _SP.RichTextUtil.TryRichTextConversation(ActionName)
    if v.FinishTimes > 1 then
      ActionName = ActionName .. "<S_Yellow22_B>" .. v.CurrentTimes .. "</>" .. "/" .. v.FinishTimes
    end
    v.Widget.Text_ActionName:SetText(ActionName)
    v.Widget.Text_ActionName_1:SetText(ActionName)
  end
end

function c_UMG_GuideList:OnEnterWorldState(fromState, toState)
  if -1 == self.GuideID then
    return
  end
  if toState.EWS == UE.EWorldState.EWS_Normal or toState.EWS == UE.EWorldState.EWS_Fight then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_GuideList:OnTaskListEntryInitialized(delegateID, Index, Widget)
  local TableIndex = Index + 1
  local GroupID = self.SortedGroupIDs[self.CurrentGroupIndex]
  local SubGuideInfo = self.SubGuideInfoList[GroupID][TableIndex]
  local SubGuideID = SubGuideInfo.SubGuideID
  local Content = SubGuideInfo.Content
  local FinishTimes = SubGuideInfo.FinishTimes
  local ActionName = _SP.MultiLanguageManager:GetLanguageTransData(Content)
  ActionName = _SP.RichTextUtil.TryRichTextConversation(ActionName)
  if FinishTimes > 1 then
    ActionName = ActionName .. "<S_Yellow22_B>" .. 0 .. "</>" .. "/" .. FinishTimes
  end
  Widget.HorizontalBox_0:SetRenderOpacity(1)
  Widget.Text_ActionName:SetText(ActionName)
  Widget.Text_ActionName_1:SetText(ActionName)
  Widget.Panel_ListGuide:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Img_ListGuide_Finish:SetVisibility(UE.ESlateVisibility.Hidden)
  self.GuideItemInfoList[SubGuideID] = {}
  self.GuideItemInfoList[SubGuideID].Widget = Widget
  self.GuideItemInfoList[SubGuideID].Content = Content
  self.GuideItemInfoList[SubGuideID].CurrentTimes = 0
  self.GuideItemInfoList[SubGuideID].FinishTimes = FinishTimes
end

function c_UMG_GuideList:OnGuideItemChanged(id, itemid, triggertime, requiretime)
  if self.GuideItemInfoList[itemid] == nil then
    self.NextGroupCache[#self.NextGroupCache + 1] = {}
    self.NextGroupCache[#self.NextGroupCache].itemid = itemid
    self.NextGroupCache[#self.NextGroupCache].triggertime = triggertime
    self.NextGroupCache[#self.NextGroupCache].requiretime = requiretime
    return
  end
  local GuideItemInfo = self.GuideItemInfoList[itemid]
  local Widget = GuideItemInfo.Widget
  local Content = GuideItemInfo.Content
  local ActionName = _SP.MultiLanguageManager:GetLanguageTransData(Content)
  ActionName = _SP.RichTextUtil.TryRichTextConversation(ActionName)
  if requiretime > 1 then
    ActionName = ActionName .. "<S_Yellow22_B>" .. triggertime .. "</>" .. "/" .. requiretime
    if triggertime == requiretime then
      Widget.Fx_HorizontalBox:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Img_ListGuide_Finish:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget:PlayAnimation(Widget.Anim_SubTask_Finished_Flash)
      local Timer = _SP.DeclarationUtil.LuaTimerEvent()
      Timer:Bind(self, self.OnGuideItemFinishedAnimEnd)
      self.GuideItemTimerBinds[#self.GuideItemTimerBinds + 1] = Timer
      Timer:Start(false, Widget.Anim_SubTask_Finished_Flash:GetEndTime())
    else
      Widget:PlayAnimation(Widget.Anim_SubTask_Update_Flash)
    end
  else
    Widget.Fx_HorizontalBox:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Img_ListGuide_Finish:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget:PlayAnimation(Widget.Anim_SubTask_Finished_Flash)
    local Timer = _SP.DeclarationUtil.LuaTimerEvent()
    Timer:Bind(self, self.OnGuideItemFinishedAnimEnd)
    self.GuideItemTimerBinds[#self.GuideItemTimerBinds + 1] = Timer
    Timer:Start(false, Widget.Anim_SubTask_Finished_Flash:GetEndTime())
  end
  Widget.Text_ActionName:SetText(ActionName)
  Widget.Text_ActionName_1:SetText(ActionName)
  self.GuideItemInfoList[itemid].CurrentTimes = triggertime
end

function c_UMG_GuideList:OnGuideGroupFinished()
  self.GuideGroupFinishedState = true
end

function c_UMG_GuideList:OnGuideFinished()
  self.GuideFinishedState = true
end

function c_UMG_GuideList:GuideFinishedProtect()
  if -1 ~= self.GuideID then
    local isPlaying = self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Task_Finished)
    if isPlaying then
      return
    end
    self:PlayAnimation_ReceiveEndByTimer("Task_Finished")
  end
end

function c_UMG_GuideList:OpenGuideList(GuideID)
  self.GuideID = GuideID
  if self.GuideFinishedState then
    self.GuideStartTimer = _SP.DeclarationUtil.LuaTimerEvent()
    self.GuideStartTimer:Bind(self, self.GuideStart)
    self.GuideStartTimer:Start(true, 0)
  else
    self:GuideStart()
  end
end

function c_UMG_GuideList:GuideStart()
  if self.GuideFinishedState == false then
    if self.GuideStartTimer then
      self.GuideStartTimer:UnBind()
    end
    self.CurrentGroupIndex = 1
    self.SubGuideInfoList = {}
    self.SortedGroupIDs = {}
    self.GuideItemInfoList = {}
    self.NextGroupCache = {}
    self:SetGuideInfo()
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:PlayAnimation_ReceiveEndByTimer("Reset")
    self.GuideCheckListUISystem:OnCurrentListAnimationEnd(self.SortedGroupIDs[self.CurrentGroupIndex])
  end
end

function c_UMG_GuideList:OnCoreTick(DeltaTime)
  for _, Timer in pairs(self.GuideItemTimerBinds) do
    Timer:TickEvent(DeltaTime)
  end
  if self.GuideFinishedProtectTimer and self.GuideFinishedProtectTimer:IsStart() then
    self.GuideFinishedProtectTimer:TickEvent(DeltaTime)
  end
  if self.GuideStartTimer and self.GuideStartTimer:IsStart() then
    self.GuideStartTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_GuideList:OnGuideItemFinishedAnimEnd()
  self.FinishItemNum = self.FinishItemNum + 1
  if self.GuideGroupFinishedState and self.FinishItemNum == self.GroupItemNum and self.CurrentGroupIndex + 1 <= #self.SortedGroupIDs then
    self.CurrentGroupIndex = self.CurrentGroupIndex + 1
    self:PlayAnimation_ReceiveEndByTimer("List_Out")
    self.GroupItemNum = 0
  end
  if self.GuideFinishedState and self.FinishItemNum == self.GroupItemNum then
    self:PlayAnimation_ReceiveEndByTimer("Task_Finished")
  end
end

function c_UMG_GuideList:List_Out_OnAnimationEnd()
  self:SetGuideGroupInfo()
  self:PlayAnimation_ReceiveEndByTimer("List_In")
end

function c_UMG_GuideList:List_In_OnAnimationEnd()
  for i, v in ipairs(self.NextGroupCache) do
    for ItemID, GuideItemInfo in pairs(self.GuideItemInfoList) do
      if ItemID == v.itemid then
        self:OnGuideItemChanged(self.GuideID, v.itemid, v.triggertime, v.requiretime)
        break
      end
    end
  end
  self.NextGroupCache = {}
  self.GuideCheckListUISystem:OnCurrentListAnimationEnd(self.SortedGroupIDs[self.CurrentGroupIndex])
end

function c_UMG_GuideList:Reset_OnAnimationEnd()
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_GuideList:Task_Finished_OnAnimationEnd()
  if self.GuideFinishedProtectTimer then
    self.GuideFinishedProtectTimer:UnBind()
  end
  if self.GuideStartTimer then
  else
    self.GuideID = -1
  end
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_GuideList:Common_Out_OnAnimationEnd()
  self.GuideFinishedState = false
end

return c_UMG_GuideList
