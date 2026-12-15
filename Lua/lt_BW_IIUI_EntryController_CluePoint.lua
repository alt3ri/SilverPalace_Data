local lt_BW_IIUI_EntryController_CluePoint = {}

function lt_BW_IIUI_EntryController_CluePoint:OnConstruct(Clue, ParentController)
  self.bIsShow = false
  self.ClueID = Clue.ID
  self.Clue = Clue
  self.ParentController = ParentController
  self.bHover = false
  self.Timer_OnCollectedAnimationEnd = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_OnCollectedAnimationEnd:Bind(self, self.OnCollectedAnimationEnd)
  self.ViewModel = self.ParentController.ViewModel
  self.InspectItemUISystem = self.ParentController:GetSubModuleSystem("InspectItemUISystem")
  self.OnClueStageChangeHandle = self.InspectItemUISystem:RegisterOnClueStateChangeMultiDelegate(self, self.OnClueStateChange)
  self.OnFocusClueChangeHandle = self.InspectItemUISystem:RegisterOnFocusClueChangeMultiDelegate(self, self.OnFocusClueChange)
  self.OnPressClueHandle = self.InspectItemUISystem:RegisterOnPressClueMultiDelegate(self, self.OnPressClue)
end

function lt_BW_IIUI_EntryController_CluePoint:OnDestruct()
  if self.WidgetBP then
    self.WidgetBP:StopAllAnimations()
  end
  if self.OnClueStageChangeHandle then
    self.InspectItemUISystem:UnRegisterOnClueStateChangeMultiDelegate(self.OnClueStageChangeHandle)
    self.OnClueStageChangeHandle = nil
  end
  if self.OnFocusClueChangeHandle then
    self.InspectItemUISystem:UnRegisterOnFocusClueChangeMultiDelegate(self.OnFocusClueChangeHandle)
    self.OnFocusClueChangeHandle = nil
  end
  if self.OnButtonClickedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnButtonClickedHandle)
    self.OnButtonClickedHandle = nil
  end
  if self.OnButtonHoveredHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnButtonHoveredHandle)
    self.OnButtonHoveredHandle = nil
  end
  if self.OnButtonUnhoveredHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnButtonUnhoveredHandle)
    self.OnButtonUnhoveredHandle = nil
  end
  if self.OnPressClueHandle then
    self.InspectItemUISystem:UnRegisterOnPressClueMultiDelegate(self.OnPressClueHandle)
    self.OnPressClueHandle = nil
  end
end

function lt_BW_IIUI_EntryController_CluePoint:SetWidgetBP(WidgetBP, TrackID)
  self.WidgetBP = WidgetBP
  if WidgetBP then
    self.TrackID = TrackID
    self:InitView()
  end
end

function lt_BW_IIUI_EntryController_CluePoint:OnCoreTick(DeltaTime)
  self.Timer_OnCollectedAnimationEnd:TickEvent(DeltaTime)
end

function lt_BW_IIUI_EntryController_CluePoint:InitView()
  local Desc = _SP.MultiLanguageManager:GetLanguageTransData(self.Clue.ClueDescID)
  Desc = _SP.RichTextUtil.TryRichTextConversation(Desc)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Reset)
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
  self.WidgetBP.SPTextBlock_Content:SetText(Desc)
  self.WidgetBP.WidgetSwitcher_Icon:SetActiveWidgetIndex(0)
  if self.Clue.bCollected then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Clue_Collect, self.WidgetBP.Clue_Collect:GetEndTime() - self.WidgetBP.Reset:GetEndTime())
    self.WidgetBP.Btn_CluePoint:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.WidgetBP.Btn_CluePoint:SetVisibility(UE.ESlateVisibility.Visible)
  end
  self.WidgetBP.CanvasPanel_Tip:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.SPRichTextBlock_Tip:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1080100024))
  self.OnButtonClickedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_CluePoint.OnClicked, self, self.OnButtonClicked)
  self.OnButtonHoveredHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_CluePoint.OnHovered, self, self.OnHovered)
  self.OnButtonUnhoveredHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_CluePoint.OnUnhovered, self, self.OnUnhovered)
  if self.ClueID == self.InspectItemUISystem:GetCurFocusClueID() then
    self:OnFocus()
  end
  if self.bIsShow then
    self:ForceShow()
  else
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
  end
end

function lt_BW_IIUI_EntryController_CluePoint:OnCollected()
  self.bInCrosshairArea = false
  if self.WidgetBP then
    self.WidgetBP.Btn_CluePoint:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Clue_Collect)
    self.Timer_OnCollectedAnimationEnd:Start(false, self.WidgetBP.Clue_Collect:GetEndTime())
    _SP.AudioUtil.PlayAudioAt2DSync(14300)
  else
    self:OnCollectedAnimationEnd()
  end
  local InputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 1 == InputDevice and self.WidgetBP then
    self.WidgetBP.Btn_CluePoint.OnUnhovered:Broadcast()
  end
end

function lt_BW_IIUI_EntryController_CluePoint:OnButtonClicked()
  if self.bIsShow and not self.Clue.bCollected then
    self.InspectItemUISystem:ClickedCluePoint(self.ClueID)
  end
end

function lt_BW_IIUI_EntryController_CluePoint:OnCollectedAnimationEnd()
  self.InspectItemUISystem:OnClueCollectedAnimationEnd(self.ClueID)
end

function lt_BW_IIUI_EntryController_CluePoint:OnFocus()
  if self.WidgetBP then
    self.WidgetBP.Btn_CluePoint.OnHovered:Broadcast()
  end
end

function lt_BW_IIUI_EntryController_CluePoint:OnUnFocus()
  if self.WidgetBP then
    self.WidgetBP.Btn_CluePoint.OnUnhovered:Broadcast()
  end
end

function lt_BW_IIUI_EntryController_CluePoint:OnHovered()
  if self.bIsShow and not self.Clue.bCollected then
    self.bHover = true
    self.InspectItemUISystem:SetClueHoverStateChange(self.ClueID, true)
  end
end

function lt_BW_IIUI_EntryController_CluePoint:OnUnhovered()
  self.bHover = false
  self.InspectItemUISystem:SetClueHoverStateChange(self.ClueID, false)
end

function lt_BW_IIUI_EntryController_CluePoint:Show()
  if not self.bIsShow then
    self.bIsShow = true
    self:ForceShow()
  end
end

function lt_BW_IIUI_EntryController_CluePoint:ForceShow()
  if self.WidgetBP then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP:StopAnimation(self.WidgetBP.Common_Out)
    if self.Clue.bCollected then
      self.WidgetBP.Btn_CluePoint:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      self.WidgetBP.Btn_CluePoint:SetVisibility(UE.ESlateVisibility.Visible)
    end
    if self.ClueID == self.InspectItemUISystem:GetCurFocusClueID() then
      self:OnFocus()
    end
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  end
end

function lt_BW_IIUI_EntryController_CluePoint:Hide()
  if self.bIsShow then
    self.bIsShow = false
    if self.WidgetBP then
      self.WidgetBP:StopAnimation(self.WidgetBP.Common_In)
      if self:IsInViewPort() then
        self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
      else
        self.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
      end
      self.WidgetBP.Btn_CluePoint:SetVisibility(UE.ESlateVisibility.Collapsed)
      if self.bHover then
        self.WidgetBP.Btn_CluePoint.OnUnhovered:Broadcast()
      end
    end
  end
end

function lt_BW_IIUI_EntryController_CluePoint:IsInViewPort()
  if not self.WidgetBP then
    return false
  end
  if self.bIsInViewport == nil then
    return true
  end
  return self.bIsInViewport
end

function lt_BW_IIUI_EntryController_CluePoint:SetIsInViewport(bIsInViewport)
  self.bIsInViewport = bIsInViewport
end

function lt_BW_IIUI_EntryController_CluePoint:Common_Out_OnAnimationEnd()
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
end

function lt_BW_IIUI_EntryController_CluePoint:OnClueStateChange(ClueID)
  if self.ClueID ~= ClueID then
    return
  end
  if self.Clue.bCollected then
    self:OnCollected()
  end
end

function lt_BW_IIUI_EntryController_CluePoint:IsInInspectItemMode()
  if self.ParentController then
    return self.ParentController.WidgetName == "UMG_BW_IIUI_InspectItem_New"
  end
  return false
end

function lt_BW_IIUI_EntryController_CluePoint:OnFocusClueChange(ClueID, PrevClueID)
  if self.ClueID == ClueID then
    self:OnFocus()
    if self:IsInInspectItemMode() then
      self.WidgetBP.CanvasPanel_Tip:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  elseif self.ClueID == PrevClueID then
    self:OnUnFocus()
    self.WidgetBP.CanvasPanel_Tip:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function lt_BW_IIUI_EntryController_CluePoint:OnPressClue(ClueID)
  if not self.WidgetBP then
    return
  end
  if ClueID == self.ClueID then
    self.WidgetBP.Btn_CluePoint.OnPressed:Broadcast()
  end
end

function lt_BW_IIUI_EntryController_CluePoint:SetCurAbsolutePosition(InFVector2D)
  self.CurAbsolutePosition = InFVector2D
end

function lt_BW_IIUI_EntryController_CluePoint:GetCurAbsolutePosition()
  return self.CurAbsolutePosition
end

return lt_BW_IIUI_EntryController_CluePoint
