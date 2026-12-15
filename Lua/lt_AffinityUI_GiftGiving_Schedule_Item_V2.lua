local lt_AffinityUI_GiftGiving_Schedule_Item_V2 = {}

function lt_AffinityUI_GiftGiving_Schedule_Item_V2:OnConstruct(ViewModel, ParentController, WidgetBP)
  self.ViewModel = ViewModel
  self.ParentController = ParentController
  self.WidgetBP = WidgetBP
  self.AffinityMainUI = self.ParentController:GetSubModuleSystem("AffinityMainUI")
  local AffinitySubModule = self.ParentController:GetOtherSubModule("Affinity")
  if AffinitySubModule then
    self.AffinitySystem = AffinitySubModule:GetSubModuleSystem("Affinity")
  end
  self.LabelIconPathList = self.AffinityMainUI.SubModuleConfig.LabelIconPathList
  self.IconLoader = _SP.UIManager:CreateIconLoader(ParentController.WidgetName)
  self.OnSwitchCharacterShowDeleID = self.AffinityMainUI:RegisterOnSwitchCharacterShow(self, self.OnSwitchCharacterShow)
  self.RedDotUIModule = self.ParentController:GetOtherSubModule("RedDotUI")
  self.ImpressionRedDotRegID = nil
  self.BindEvents = {}
  self:RegisterBindEvents()
  self:RefreshImpressionRedDot()
end

function lt_AffinityUI_GiftGiving_Schedule_Item_V2:OnDestruct()
  self:UnRegisterImpressionRedDot()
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

function lt_AffinityUI_GiftGiving_Schedule_Item_V2:OnSwitchCharacterShow()
  self:RefreshPanel()
  self:RefreshImpressionRedDot()
end

function lt_AffinityUI_GiftGiving_Schedule_Item_V2:RefreshImpressionRedDot()
  self:UnRegisterImpressionRedDot()
  if not self.RedDotUIModule then
    return
  end
  local RedDotWidget = self.WidgetBP and self.WidgetBP.UMG_Common_RedDot
  local CharUID = self.AffinityMainUI and self.AffinityMainUI:GetCurrentCharacterUID() or 0
  if not RedDotWidget or CharUID <= 0 then
    return
  end
  self.ImpressionRedDotRegID = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_ImpressionItem, RedDotWidget, CharUID)
end

function lt_AffinityUI_GiftGiving_Schedule_Item_V2:UnRegisterImpressionRedDot()
  if self.RedDotUIModule and self.ImpressionRedDotRegID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.ImpressionRedDotRegID)
  end
  self.ImpressionRedDotRegID = nil
end

function lt_AffinityUI_GiftGiving_Schedule_Item_V2:RefreshPanel()
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if CurrDetailData then
    self.WidgetBP:StopAnimation(self.WidgetBP.Common_In)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
    self.WidgetBP.SPTextBlock_Grade_Number:SetText(CurrDetailData.AffinityLevel)
    self.WidgetBP.SPTextBlock_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CurrDetailData.CharacterNameRevealed))
    self.WidgetBP.Text_Impression:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000015))
    local Birthday = _SP.MultiLanguageManager:GetLanguageTransData(CurrDetailData.Birthday)
    self.WidgetBP.Text_Birthday:SetText(Birthday)
    self.WidgetBP.Text_Level:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000228))
    local ExpTxt = string.format("(%d/%d)", CurrDetailData.AffinityExp, CurrDetailData.AffinityLevelMaxExp)
    local Rewards = CurrDetailData.Rewards or {}
    local AffinityLevel = CurrDetailData.AffinityLevel
    if CurrDetailData.bMaxLevel then
      self.WidgetBP.RichText_Check:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.Text_Affinity_Num:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000011))
    else
      self.WidgetBP.RichText_Check:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      AffinityLevel = AffinityLevel + 1
      self.WidgetBP.Text_Affinity_Num:SetText(ExpTxt)
      local UnlockFunctions = {}
      local RewardText = 0
      for i = 1, #Rewards do
        UnlockFunctions = Rewards[AffinityLevel] and Rewards[AffinityLevel].UnlockFunctions or {}
        if UnlockFunctions then
          _, RewardText = next(UnlockFunctions)
          if nil ~= RewardText then
            break
          end
          AffinityLevel = AffinityLevel + 1
        end
      end
      if not RewardText or 0 == RewardText then
        self.WidgetBP.RichText_Check:SetVisibility(UE.ESlateVisibility.Collapsed)
      else
        RewardText = _SP.MultiLanguageManager:GetLanguageTransData(RewardText)
        local UnlockText = _SP.MultiLanguageManager:TryGetLocalizedText(1951000194, false, AffinityLevel, RewardText)
        self.WidgetBP.RichText_Check:SetText(UnlockText)
      end
    end
    local AffinityUIIcon = self.AffinityMainUI.SubModuleConfig.AffinityUIIcon
    local rawColorIndex = CurrDetailData.Stage
    local AffinityUIIconImg = AffinityUIIcon[rawColorIndex]
    self.IconLoader:LoadIcon(AffinityUIIconImg, self, self.OnLoadIcon, self.WidgetBP, "Image_IconColor")
    local curAffinityProgressData = self.AffinitySystem:GetUIAffinityProgressData(CurrDetailData.UniqueID)
    if curAffinityProgressData.bNeedFinishTask and 0 ~= curAffinityProgressData.BreakTaskID then
      self.WidgetBP.SPTextBlock_Grade_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000012))
    end
    local DisplayData = CurrDetailData.Impression
    local LabelIconPath = self.LabelIconPathList[CurrDetailData.Stage]
    self.WidgetBP.WidgetSwitcher_Bg:SetActiveWidgetIndex(CurrDetailData.Stage - 1)
    local DisplayText = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(DisplayData))
    self.WidgetBP.SPTextBlock_Label:SetText(DisplayText)
    self.IconLoader:LoadIcon(LabelIconPath, self, self.OnLoadLabelIcon, self.WidgetBP.Image_Label)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Icon_Loop, 0, 0)
  end
end

function lt_AffinityUI_GiftGiving_Schedule_Item_V2:RegisterBindEvents()
  self:UnRegisterBindEvents()
  self.BindEvents = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_Btn_CircleL.Btn_ClickArea.OnClicked, self, self.OnTaskJumpBtn)
  }
end

function lt_AffinityUI_GiftGiving_Schedule_Item_V2:UnRegisterBindEvents()
  if _SP.SPUtil.CountTableNum(self.BindEvents) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindEvents.OnClicked)
  end
  self.BindEvents = nil
end

function lt_AffinityUI_GiftGiving_Schedule_Item_V2:OnTaskJumpBtn()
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

function lt_AffinityUI_GiftGiving_Schedule_Item_V2:SecondConfirm()
  local TaskNavModule = self.ParentController:GetOtherSubModule("TaskNavModule")
  if TaskNavModule then
    TaskNavModule:SetCurTrackTask(self.CurBreakTaskID)
  end
  if self.AffinityMainUI then
    self.AffinityMainUI:TryExitSystemToCriticalGroup()
  end
end

function lt_AffinityUI_GiftGiving_Schedule_Item_V2:OnLoadLabelIcon(Image, Widget)
  if Image and Widget then
    Widget:SetBrushFromMaterial(Image)
  end
end

function lt_AffinityUI_GiftGiving_Schedule_Item_V2:OnLoadIcon(IconObject, ImgWidget, ImgWidgetIconName)
  if not IconObject then
    return
  end
  if ImgWidget[ImgWidgetIconName] then
    ImgWidget[ImgWidgetIconName]:SetBrushFromTexture(IconObject)
  end
end

return lt_AffinityUI_GiftGiving_Schedule_Item_V2
