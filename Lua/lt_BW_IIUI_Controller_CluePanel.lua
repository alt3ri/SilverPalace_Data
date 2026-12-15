local lt_BW_IIUI_Controller_CluePanel = {}

function lt_BW_IIUI_Controller_CluePanel:OnConstruct(WidgetBP, ParentController)
  self.ParentController = ParentController
  self.WidgetBP = WidgetBP
  self.CollectedCount = 0
  self.ClueList = {}
  self.OnEntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Information.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.ViewModel = self.ParentController.ViewModel
  self.InspectItemUISystem = self.ParentController:GetSubModuleSystem("InspectItemUISystem")
  self.OnCollectAnimationFinishedHandle = self.InspectItemUISystem:RegisterOnCollectAnimationFinished(self, self.OnCollectAnimationFinished)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function lt_BW_IIUI_Controller_CluePanel:OnDestruct()
  if self.OnCollectAnimationFinishedHandle then
    self.InspectItemUISystem:UnRegisterOnCollectAnimationFinished(self.OnCollectAnimationFinishedHandle)
    self.OnCollectAnimationFinishedHandle = nil
  end
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryInitializedHandle)
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function lt_BW_IIUI_Controller_CluePanel:SetClueList(InClueList)
  self.ClueList = InClueList
  self.WidgetBP.UniFallView_Information:BP_ResetItems(#self.ClueList)
  self:UpdateProgress()
end

function lt_BW_IIUI_Controller_CluePanel:OnCollectAnimationFinished(ClueID)
  local ClueIndex = -1
  local CurClue
  for index, Clue in pairs(self.ClueList) do
    if ClueID == Clue.ID then
      ClueIndex = index
      CurClue = Clue
      break
    end
  end
  if ClueIndex <= 0 then
    return
  end
  print("lt_BW_IIUI_Controller_CluePanel:OnCollectAnimationFinished", ClueID)
  local Widget = self.WidgetBP.UniFallView_Information:GetEntryWidgetFromItem(ClueIndex - 1)
  if Widget and CurClue then
    local DescText = _SP.MultiLanguageManager:GetLanguageTransData(CurClue.ClueDescID)
    Widget.TextBlock_Content:SetText(DescText)
    Widget:PlayAnimation(Widget.Clue_Collect)
  end
  self.CollectedCount = self.CollectedCount + 1
  self.WidgetBP.Txt_Progress:SetText(self.CollectedCount)
end

function lt_BW_IIUI_Controller_CluePanel:UpdateProgress()
  local CurCount = self.InspectItemUISystem:GetCollectedClueCount(self.ClueList)
  self.CollectedCount = CurCount
  local TotalCount = #self.ClueList
  self.WidgetBP.Txt_Progress:SetText(CurCount)
  self.WidgetBP.Txt_Total:SetText("<N_Yellow24>/" .. tostring(TotalCount) .. "</>")
end

function lt_BW_IIUI_Controller_CluePanel:OnEntryInitialized(DelegateID, itemIndex, Widget)
  local Clue = self.ClueList[itemIndex + 1]
  if Clue then
    Widget:StopAnimation(Widget.Clue_Collect)
    local MarkText = _SP.MultiLanguageManager:GetLanguageTransData(1080100004)
    Widget.TextBlock_Content:SetText(MarkText)
    if Clue.bCollected then
      local DescText = _SP.MultiLanguageManager:GetLanguageTransData(Clue.ClueDescID)
      Widget.TextBlock_Content:SetText(DescText)
      Widget:PlayAnimation(Widget.Clue_Collect_NoFlash)
    end
  end
end

function lt_BW_IIUI_Controller_CluePanel:OnInputDeviceChanged(InputDeviceType)
  local TitleTransID = 1080100001
  if 2 == InputDeviceType then
    if self.ParentController.WidgetName == "UMG_BW_IIUI_Main" then
      TitleTransID = 1080100002
    elseif self.ParentController.WidgetName == "UMG_BW_IIUI_InspectItem_New" then
      TitleTransID = 1080100003
    end
  end
  self.WidgetBP.TextBlock_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TitleTransID))
end

return lt_BW_IIUI_Controller_CluePanel
