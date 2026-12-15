local lt_AffinityUI_GiftGiving_Schedule_Item = {}

function lt_AffinityUI_GiftGiving_Schedule_Item:OnConstruct(ViewModel, ParentController, WidgetBP)
  self.ViewModel = ViewModel
  self.ParentController = ParentController
  self.WidgetBP = WidgetBP
  self.AffinityMainUI = self.ParentController:GetSubModuleSystem("AffinityMainUI")
  local AffinitySubModule = self.ParentController:GetOtherSubModule("Affinity")
  if AffinitySubModule then
    self.AffinitySystem = AffinitySubModule:GetSubModuleSystem("Affinity")
  end
  self.OnSwitchCharacterShowDeleID = self.AffinityMainUI:RegisterOnSwitchCharacterShow(self, self.OnSwitchCharacterShow)
  self.IconLoader = _SP.UIManager:CreateIconLoader(ParentController.WidgetName)
  self.BindEvents = {}
  self:RegisterBindEvents()
end

function lt_AffinityUI_GiftGiving_Schedule_Item:OnDestruct()
  self:UnRegisterBindEvents()
  if self.OnSwitchCharacterShowDeleID then
    self.AffinityMainUI:UnRegisterOnSwitchCharacterShow(self.OnSwitchCharacterShowDeleID)
    self.OnSwitchCharacterShowDeleID = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function lt_AffinityUI_GiftGiving_Schedule_Item:OnSwitchCharacterShow()
  self:RefreshPanel()
end

function lt_AffinityUI_GiftGiving_Schedule_Item:RefreshPanel()
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if CurrDetailData then
    self.WidgetBP.SPTextBlock_Grade_Number:SetText(string.gsub(_SP.MultiLanguageManager:GetLanguageTransData(1951000014), "{0}", CurrDetailData.AffinityLevel))
    self.WidgetBP.SPTextBlock_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CurrDetailData.CharacterName))
    local ExpTxt = string.format("%d/%d", CurrDetailData.AffinityExp, CurrDetailData.AffinityLevelMaxExp)
    if CurrDetailData.bMaxLevel then
      self.WidgetBP.SPTextBlock_Grade_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000011))
    else
      self.WidgetBP.SPTextBlock_Grade_Info:SetText(ExpTxt)
    end
    local AffinityUIIcon = self.AffinityMainUI.SubModuleConfig.AffinityUIIcon
    local rawColorIndex = CurrDetailData.Stage
    local AffinityUIIconImg = AffinityUIIcon[rawColorIndex]
    self.IconLoader:LoadIcon(AffinityUIIconImg, self, self.OnLoadIcon, self.WidgetBP, "Image_IconColor")
    self.WidgetBP.SBar_Upgrade:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.SBar_Experience:SetPercent(math.min(1, CurrDetailData.AffinityExp / CurrDetailData.AffinityLevelMaxExp))
    local curAffinityProgressData = self.AffinitySystem:GetUIAffinityProgressData(CurrDetailData.UniqueID)
    if curAffinityProgressData.bNeedFinishTask and 0 ~= curAffinityProgressData.BreakTaskID then
      self.WidgetBP.SizeBox_UpTips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.SPTextBlock_Grade_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000012))
    else
      self.WidgetBP.SizeBox_UpTips:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.WidgetBP.SPTextBlock_InformationPrompt:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000013))
  end
end

function lt_AffinityUI_GiftGiving_Schedule_Item:RegisterBindEvents()
  self:UnRegisterBindEvents()
  self.BindEvents = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Button_Click.OnClicked, self, self.OnTaskJumpBtn)
  }
end

function lt_AffinityUI_GiftGiving_Schedule_Item:UnRegisterBindEvents()
  if _SP.SPUtil.CountTableNum(self.BindEvents) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindEvents.OnClicked)
  end
  self.BindEvents = nil
end

function lt_AffinityUI_GiftGiving_Schedule_Item:OnTaskJumpBtn()
  self.AffinityMainUI:ReportMainClick("14", {})
  local Popup = self.ParentController:GetOtherSubModule("Popup")
  if not Popup then
    return
  end
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrDetailData then
    return
  end
  local stageInfo = {}
  if self.AffinitySystem then
    stageInfo = self.AffinitySystem:GetCharacterAffinityStageInfo(CurrDetailData.CharacterID, CurrDetailData.AffinityLevel)
  end
  if not stageInfo then
    return
  end
  self.CurBreakTaskID = stageInfo.BreakTaskID
  local TaskModule = _SP.ModuleManager:GetSubModule("GameTaskSystem")
  if not TaskModule then
    _SP.Logger.LogError("s_CSM_AGUI_SendGiftUI:OnRequestTrackBreakTask, TaskModule is nil")
    return
  end
  local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
  if not TaskInfoSystem then
    _SP.Logger.LogError("s_CSM_AGUI_SendGiftUI:OnRequestTrackBreakTask, TaskInfoSystem is nil")
    return
  end
  local taskUICfg = TaskInfoSystem:GetTargetTaskUIConfig(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain, self.CurBreakTaskID)
  if not taskUICfg then
    _SP.Logger.LogError("s_CSM_AGUI_SendGiftUI:OnRequestTrackBreakTask, taskUICfg is nil")
    return
  end
  local Args = {}
  Args.title = _SP.MultiLanguageManager:GetLanguageTransData(1951000027)
  Args.content = string.gsub(_SP.MultiLanguageManager:GetLanguageTransData(1951000107), "{0}", _SP.MultiLanguageManager:GetLanguageTransData(taskUICfg.task_name))
  Args.luaObject = self
  
  function Args.cancelCallBack()
  end
  
  Args.confirmCallBack = self.SecondConfirm
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  PopupSystem:OnOpenDialog(Args)
end

function lt_AffinityUI_GiftGiving_Schedule_Item:SecondConfirm()
  local TaskNavModule = self.ParentController:GetOtherSubModule("TaskNavModule")
  if TaskNavModule then
    TaskNavModule:SetCurTrackTask(self.CurBreakTaskID)
  end
  if self.AffinityMainUI then
    self.AffinityMainUI:TryExitSystemToCriticalGroup()
  end
end

function lt_AffinityUI_GiftGiving_Schedule_Item:OnLoadIcon(IconObject, ImgWidget, ImgWidgetIconName)
  if not IconObject then
    return
  end
  if ImgWidget[ImgWidgetIconName] then
    ImgWidget[ImgWidgetIconName]:SetBrushFromTexture(IconObject)
  end
end

return lt_AffinityUI_GiftGiving_Schedule_Item
