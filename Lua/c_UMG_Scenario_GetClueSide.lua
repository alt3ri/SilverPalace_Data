local c_UMG_Scenario_GetClueSide = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_GetClueSide:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_ClueSide_Text_Case_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueSide_Text_CaseName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.Log("c_UMG_Scenario_GetClueSide:OnInitialize")
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.DisplayTimerHandle = nil
  self.OutTimerHandle = nil
  self.CurrentPlayingAnimName = nil
  self.bIsClueSidePaused = false
end

function c_UMG_Scenario_GetClueSide:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_GetClueSide:OnShow")
end

function c_UMG_Scenario_GetClueSide:RefreshClueSideSlotLayout()
  _SP.Logger.Log("c_UMG_Scenario_GetClueSide:RefreshClueSideSlotLayout")
  if not self.WidgetBP then
    _SP.Logger.Log("c_UMG_Scenario_GetClueSide:RefreshClueSideSlotLayout - WidgetBP is nil")
    return
  end
  local ClueSideWidget = self.WidgetBP.UMG_ClueSide
  if not ClueSideWidget then
    _SP.Logger.Log("c_UMG_Scenario_GetClueSide:RefreshClueSideSlotLayout - UMG_ClueSide is nil")
    return
  end
  local SourceWidget
  SourceWidget = self.WidgetBP.Panel_PC
  if not SourceWidget then
    _SP.Logger.Log("c_UMG_Scenario_GetClueSide:RefreshClueSideSlotLayout - platform source widget is nil")
    return
  end
  local ClueSideSlot = UE.UWidgetLayoutLibrary.SlotAsOverlaySlot(ClueSideWidget)
  local SourceSlot = UE.UWidgetLayoutLibrary.SlotAsOverlaySlot(SourceWidget)
  if not ClueSideSlot or not SourceSlot then
    _SP.Logger.Log("c_UMG_Scenario_GetClueSide:RefreshClueSideSlotLayout - overlay slot is nil")
    return
  end
  ClueSideSlot:SetPadding(SourceSlot.Padding)
  ClueSideSlot:SetHorizontalAlignment(SourceSlot.HorizontalAlignment)
  ClueSideSlot:SetVerticalAlignment(SourceSlot.VerticalAlignment)
end

function c_UMG_Scenario_GetClueSide:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_GetClueSide:OnHidden")
  if not self.WidgetBP then
    return
  end
  if self.WidgetBP.Visibility ~= UE.ESlateVisibility.Collapsed then
    return
  end
  local ClueSideWidget = self.WidgetBP.UMG_ClueSide
  if not ClueSideWidget then
    return
  end
  ClueSideWidget:SetVisibility(UE.ESlateVisibility.Hidden)
end

function c_UMG_Scenario_GetClueSide:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_GetClueSide:OnUnInitialize")
  self:UnRegisterReviewOpenStateChangedEvent()
  self:ClearClueSideTimers()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Scenario_GetClueSide:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_GetClueSide:OnOpenScenarioWidget")
  if OpenData and OpenData.CaseTitleTextID and OpenData.CaseContentTextID and OpenData.CaseIconPath then
    self.OpenData = OpenData
    self:ClearClueSideTimers()
    self:RegisterReviewOpenStateChangedEvent()
    self:RefreshClueSideSlotLayout()
    self:RefreshDisplay(OpenData)
    if self.WidgetBP and self.WidgetBP.UMG_ClueSide and self.WidgetBP.UMG_ClueSide.Image_Cule then
      self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
      self:LoadIcon()
    end
  end
end

function c_UMG_Scenario_GetClueSide:RefreshDisplay(InOpenData)
  _SP.Logger.Log("c_UMG_Scenario_GetClueSide:RefreshDisplay")
  if self.WidgetBP and self.WidgetBP.UMG_ClueSide and self.WidgetBP.UMG_ClueSide.UMG_InputPrompt_Text then
    self.WidgetBP.UMG_ClueSide.UMG_InputPrompt_Text:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.ViewModel:SetWidgetLuaBindingScenarioLocalized(self.ControllerID, "UMG_ClueSide_Text_Case_Text", tonumber(InOpenData.CaseTitleTextID))
  self.ViewModel:SetWidgetLuaBindingScenarioLocalized(self.ControllerID, "UMG_ClueSide_Text_CaseName_Text", tonumber(InOpenData.CaseContentTextID))
end

function c_UMG_Scenario_GetClueSide:LoadIcon()
  _SP.Logger.Log("c_UMG_Scenario_GetClueSide:LoadIcon")
  if not self.IconLoader then
    return
  end
  if self.CurDelegateID then
    self.IconLoader:ReleaseHandle(self.CurDelegateID)
    self.CurDelegateID = nil
  end
  self.CurDelegateID = self.IconLoader:LoadIcon(self.OpenData.CaseIconPath, self, self.OnIconLoaded, self.WidgetBP.UMG_ClueSide.Image_Cule)
end

function c_UMG_Scenario_GetClueSide:OnIconLoaded(IconObject, Widget)
  _SP.Logger.Log("c_UMG_Scenario_GetClueSide:OnIconLoaded")
  if self.WidgetBP == nil then
    return
  end
  if Widget and Widget:IsValid() then
    UE.USPUIFunctionLibrary.SetImageBrushFromTexture(Widget, IconObject, false)
  end
  if self.WidgetBP and self.WidgetBP.UMG_ClueSide and self.WidgetBP.UMG_ClueSide.Common_In then
    self.WidgetBP.UMG_ClueSide:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.CurrentPlayingAnimName = "Common_In"
    self.WidgetBP.UMG_ClueSide:PlayAnimation(self.WidgetBP.UMG_ClueSide.Common_In)
    local ScenarioClueDisplayTime = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "ScenarioClueDisplayTime")) or 4
    if self.WidgetBP.UMG_ClueSide.Common_Out then
      local AnimEndTime = self.WidgetBP.UMG_ClueSide.Common_Out:GetEndTime()
      ScenarioClueDisplayTime = ScenarioClueDisplayTime - AnimEndTime
    end
    self.DisplayTimerHandle = self.ViewModel:StartTimer_Callback(ScenarioClueDisplayTime, self, self.ScenarioClueDisplayTimeEnd, {})
    self:RefreshClueSidePauseState()
  end
end

function c_UMG_Scenario_GetClueSide:ScenarioClueDisplayTimeEnd()
  _SP.Logger.Log("c_UMG_Scenario_GetClueSide:ScenarioClueDisplayTimeEnd")
  self.DisplayTimerHandle = nil
  self.CurrentPlayingAnimName = nil
  if self.WidgetBP and self.WidgetBP:IsValid() then
    if self.WidgetBP.UMG_ClueSide and self.WidgetBP.UMG_ClueSide:IsValid() and self.WidgetBP.UMG_ClueSide.Common_Out then
      self.WidgetBP.UMG_ClueSide:StopAllAnimations()
      local AnimEndTime = self.WidgetBP.UMG_ClueSide.Common_Out:GetEndTime()
      self.CurrentPlayingAnimName = "Common_Out"
      self.OutTimerHandle = self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimCommonOutPlayEnd, {})
      self.WidgetBP.UMG_ClueSide:PlayAnimation(self.WidgetBP.UMG_ClueSide.Common_Out)
      self:RefreshClueSidePauseState()
    end
  else
    self:AnimCommonOutPlayEnd()
  end
end

function c_UMG_Scenario_GetClueSide:AnimCommonOutPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_GetClueSide:AnimCommonOutPlayEnd")
  self.OutTimerHandle = nil
  self.CurrentPlayingAnimName = nil
  self.bIsClueSidePaused = false
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_GetClueSide:GetScenarioUISys()
  if not self.ParentSubModule or not self.ParentSubModule.SubSystems then
    return nil
  end
  return self.ParentSubModule.SubSystems.ScenarioUISys
end

function c_UMG_Scenario_GetClueSide:RegisterReviewOpenStateChangedEvent()
  if self.Handle_OnReviewOpenStateChangedEvent then
    return
  end
  local ScenarioUISys = self:GetScenarioUISys()
  if not ScenarioUISys then
    _SP.Logger.LogWarn("c_UMG_Scenario_GetClueSide:RegisterReviewOpenStateChangedEvent - ScenarioUISys is nil")
    return
  end
  self.Handle_OnReviewOpenStateChangedEvent = ScenarioUISys:RegisterOnReviewOpenStateChangedEvent(self, self.OnReviewOpenStateChanged)
  self:RefreshClueSidePauseState()
end

function c_UMG_Scenario_GetClueSide:UnRegisterReviewOpenStateChangedEvent()
  if not self.Handle_OnReviewOpenStateChangedEvent then
    return
  end
  local ScenarioUISys = self:GetScenarioUISys()
  if ScenarioUISys then
    ScenarioUISys:UnRegisterOnReviewOpenStateChangedEvent(self.Handle_OnReviewOpenStateChangedEvent)
  end
  self.Handle_OnReviewOpenStateChangedEvent = nil
end

function c_UMG_Scenario_GetClueSide:OnReviewOpenStateChanged()
  local ScenarioUISys = self:GetScenarioUISys()
  local bIsReviewOpened = ScenarioUISys and ScenarioUISys.bIsReviewOpened == true
  _SP.Logger.LogFormat("c_UMG_Scenario_GetClueSide:OnReviewOpenStateChanged - bIsReviewOpened = %s", tostring(bIsReviewOpened))
  if bIsReviewOpened then
    self:PauseClueSidePlay()
  else
    self:ResumeClueSidePlay()
  end
end

function c_UMG_Scenario_GetClueSide:RefreshClueSidePauseState()
  local ScenarioUISys = self:GetScenarioUISys()
  if not ScenarioUISys then
    return
  end
  if ScenarioUISys.bIsReviewOpened == true then
    self:PauseClueSidePlay()
  else
    self:ResumeClueSidePlay()
  end
end

function c_UMG_Scenario_GetClueSide:PauseClueSidePlay()
  _SP.Logger.Log("c_UMG_Scenario_GetClueSide:PauseClueSidePlay")
  self.bIsClueSidePaused = true
  if self.DisplayTimerHandle and self.ViewModel then
    self.ViewModel:PauseTimerByHandleID(self.DisplayTimerHandle)
  end
  if self.OutTimerHandle and self.ViewModel then
    self.ViewModel:PauseTimerByHandleID(self.OutTimerHandle)
  end
  local ClueSideWidget = self:GetClueSideWidget()
  if not ClueSideWidget or not self.CurrentPlayingAnimName then
    return
  end
  local CurrentAnim = ClueSideWidget[self.CurrentPlayingAnimName]
  if CurrentAnim then
    ClueSideWidget:SetPlaybackSpeed(CurrentAnim, 0)
  end
end

function c_UMG_Scenario_GetClueSide:ResumeClueSidePlay()
  if self.bIsClueSidePaused ~= true then
    return
  end
  _SP.Logger.Log("c_UMG_Scenario_GetClueSide:ResumeClueSidePlay")
  self.bIsClueSidePaused = false
  if self.DisplayTimerHandle and self.ViewModel then
    self.ViewModel:ContinueTimerByHandleID(self.DisplayTimerHandle)
  end
  if self.OutTimerHandle and self.ViewModel then
    self.ViewModel:ContinueTimerByHandleID(self.OutTimerHandle)
  end
  local ClueSideWidget = self:GetClueSideWidget()
  if not ClueSideWidget or not self.CurrentPlayingAnimName then
    return
  end
  local CurrentAnim = ClueSideWidget[self.CurrentPlayingAnimName]
  if CurrentAnim then
    ClueSideWidget:SetPlaybackSpeed(CurrentAnim, 1)
  end
end

function c_UMG_Scenario_GetClueSide:GetClueSideWidget()
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    return nil
  end
  local ClueSideWidget = self.WidgetBP.UMG_ClueSide
  if not ClueSideWidget or not ClueSideWidget:IsValid() then
    return nil
  end
  return ClueSideWidget
end

function c_UMG_Scenario_GetClueSide:ClearClueSideTimers()
  if self.DisplayTimerHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self.DisplayTimerHandle)
  end
  self.DisplayTimerHandle = nil
  if self.OutTimerHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self.OutTimerHandle)
  end
  self.OutTimerHandle = nil
  self.CurrentPlayingAnimName = nil
  self.bIsClueSidePaused = false
end

function c_UMG_Scenario_GetClueSide:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_GetClueSide:CloseScenarioWidget")
end

return c_UMG_Scenario_GetClueSide
