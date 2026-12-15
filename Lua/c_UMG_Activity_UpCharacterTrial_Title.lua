local c_UMG_Activity_UpCharacterTrial_Title = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Activity_UpCharacterTrial_Title:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Countdown_Txt_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_PoolDes_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Avatar_List_List_Avatar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Avatar_List_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.CountdownController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Countdown)
  if not self.CountdownController then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Title:OnInitialize() CountdownController is nil")
    return
  end
  self.AvatarListController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Avatar_List)
  if not self.AvatarListController then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Title:OnInitialize() AvatarListController is nil")
    return
  end
  self.RewardStateConfig = self.ParentSubModule.SubModuleConfig.RewardState
  self:ResetParam()
  self.AvatarListController:SetEntryRedDotBinder(function(Widget, CharacterData)
    local TaskID = CharacterData and CharacterData.TaskID
    if Widget and Widget.UMG_Common_RedDot and TaskID then
      return self.ParentSubModule:RegisterTaskRewardRedDotWidget(Widget.UMG_Common_RedDot, TaskID)
    end
  end, function(RegisterID)
    self.ParentSubModule:UnRegisterTaskRewardRedDotWidget(RegisterID)
  end)
  self.AvatarListBtnClickedHandle = self.AvatarListController:RegisterOnItemClicked(self, self.OnAvatarListWidgetClickCallBack)
end

function c_UMG_Activity_UpCharacterTrial_Title:OnUnInitialize()
  if self.AvatarListBtnClickedHandle then
    self.AvatarListController:UnRegisterOnItemClicked(self.AvatarListBtnClickedHandle)
    self.AvatarListBtnClickedHandle = nil
  end
end

function c_UMG_Activity_UpCharacterTrial_Title:OnShow()
end

function c_UMG_Activity_UpCharacterTrial_Title:OnHidden()
  self:ResetParam()
end

function c_UMG_Activity_UpCharacterTrial_Title:ResetParam()
  self.SelectIndex = 1
end

function c_UMG_Activity_UpCharacterTrial_Title:UpdateTitleUIInfo(CharacterTrialList, SelectedIndex)
  self.CharacterTrialList = CharacterTrialList or self.ParentSubModule:GetCharacterTrialList()
  if not self.CharacterTrialList then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Title:UpdateTitleUIInfo() CharacterTrialList is nil")
    return
  end
  local ActivityInfo = self.ParentSubModule:GetActivityInfo()
  if not ActivityInfo then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Title:UpdateTitleUIInfo() ActivityInfo is nil")
    return
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", ActivityInfo.Title)
  local StartTime = self.ParentSubModule:GetActivityStartTime()
  local EndTime = self.ParentSubModule:GetActivityEndTime()
  self.CountdownController:SetTime(StartTime, EndTime)
  self.SelectIndex = self:_GetValidSelectIndex(SelectedIndex)
  if #self.CharacterTrialList <= 1 then
    self:SetWidgetLuaBindingValue("UMG_Avatar_List_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("UMG_Avatar_List_Visibility", UE.ESlateVisibility.Visible)
    local CharacterList = {}
    for _, CharacterTrialData in ipairs(self.CharacterTrialList) do
      CharacterList[#CharacterList + 1] = {
        CharacterID = CharacterTrialData.CharacterID,
        bFinished = CharacterTrialData.RewardState == self.RewardStateConfig.Claimed,
        TaskID = CharacterTrialData.TaskID
      }
    end
    self.AvatarListController:SetTableData(CharacterList, self.SelectIndex)
  end
  self:UpdateCharacterUIInfo()
end

function c_UMG_Activity_UpCharacterTrial_Title:_GetValidSelectIndex(SelectedIndex)
  local SelectIndex = tonumber(SelectedIndex) or self.SelectIndex or 1
  if self.CharacterTrialList and self.CharacterTrialList[SelectIndex] then
    return SelectIndex
  end
  return 1
end

function c_UMG_Activity_UpCharacterTrial_Title:UpdateCharacterUIInfo()
  local CharacterTrialData = self.CharacterTrialList and self.CharacterTrialList[self.SelectIndex] or nil
  if not CharacterTrialData then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Title:UpdateCharacterUIInfo() CharacterTrialData is nil")
    return
  end
  self:SetWidgetLuaBindingLocalizedText("Text_PoolDes_Text", CharacterTrialData.Desc)
end

function c_UMG_Activity_UpCharacterTrial_Title:OnAvatarListWidgetClickCallBack(TableIndex)
  TableIndex = tonumber(TableIndex) or 0
  local CharacterTrialData = self.CharacterTrialList and self.CharacterTrialList[TableIndex] or nil
  if not CharacterTrialData then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Title:OnAvatarListWidgetClickCallBack() CharacterTrialData is nil")
    return
  end
  self.SelectIndex = TableIndex
  local TaskID = tonumber(CharacterTrialData.TaskID) or 0
  if not self.ParentSubModule:SelectCharacterTrialByTaskID(TaskID) then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Title:OnAvatarListWidgetClickCallBack() SelectCharacterTrialByTaskID failed, TaskID:%d", TaskID)
  end
  self:UpdateCharacterUIInfo()
  self:PlayAnimation("Switch_In")
  local MainController = self.ViewModel:GetWidgetLuaObject("UMG_Activity_UpCharacterTrial_Main")
  if not MainController then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Title:OnAvatarListWidgetClickCallBack() MainController is nil")
    return
  end
  MainController:SetSelectTableIndex(self.SelectIndex)
end

return c_UMG_Activity_UpCharacterTrial_Title
