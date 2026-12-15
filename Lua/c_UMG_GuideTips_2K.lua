local c_UMG_GuideTips_2K = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local IconWidgetList = {
  {
    WidgetName = "UMG_GuideTips_Slot",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideTips/UMG_GuideTips_Slot.UMG_GuideTips_Slot_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GuideTips/Controller/c_UMG_GuideTips_Slot"
  }
}
local VideoWidgetList = {
  {
    WidgetName = "UMG_GuideTips_Movie_Slot",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideTips/UMG_GuideTips_Movie_Slot.UMG_GuideTips_Movie_Slot_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GuideTips/Controller/c_UMG_GuideTips_Movie_Slot"
  }
}

function c_UMG_GuideTips_2K:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ButtonConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Confirm_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Switch_UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Q_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_E_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Left_FlipPage_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Right_FlipPage_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Confirm_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.GuideSlotControllerIDMap = {}
  self.SlotLoadHandleMap = {}
  self:ResetParam()
  self.GuideSystem = self.ParentSubModule.SubSystems.GuideData
  self.EngineSystem = nil
  if self.WidgetBP and self.WidgetBP.UMG_Switch then
    self.PaginationController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Switch)
  end
  if not self.PaginationController then
    _SP.Logger.LogWarn("c_UMG_GuideTips_2K:OnInitialize() PaginationController is nil")
    return
  end
  self.OnPageChangedHandle = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.PageView_GuideList.BP_OnPageChanged, self, self.OnPageChangedCallBack)
  self.OnPageDragStartHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.PageView_GuideList.OnDragStart, self, self.OnPageDragStart)
  self.OnPageDragEndHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.PageView_GuideList.OnDragEnd, self, self.OnPageDragEnd)
  self.OnPageSnapFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.PageView_GuideList.OnSnapFinished, self, self.OnPageSnapFinished)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:SetWidgetLuaBindingLocalizedText("ButtonConfirm", 1011300016)
  self:SetWidgetLuaBindingLocalizedText("Btn_Confirm_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("Btn_Left_Key_Console_WBPText", 1000001005)
  self:SetWidgetLuaBindingLocalizedText("Btn_Right_Key_Console_WBPText", 1000001006)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Confirm, 1, false)
end

function c_UMG_GuideTips_2K:OnUnInitialize()
  self:DestroyPageWidget()
  if self.OnPageChangedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnPageChangedHandle)
    self.OnPageChangedHandle = nil
  end
  if self.OnPageDragStartHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnPageDragStartHandle)
    self.OnPageDragStartHandle = nil
  end
  if self.OnPageDragEndHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnPageDragEndHandle)
    self.OnPageDragEndHandle = nil
  end
  if self.OnPageSnapFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnPageSnapFinishedHandle)
    self.OnPageSnapFinishedHandle = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_GuideTips_2K:OnShow()
  self:DestroyPageWidget()
  self.WidgetBinding.Btn_Left_bDisable = true
  self.WidgetBinding.Btn_Right_bDisable = true
  self.WidgetBinding.Btn_Confirm_Visibility = UE.ESlateVisibility.Collapsed
  self:RefreshInputPromptVisibility(self.PageIndex)
  self:RefreshKeyConsoleVisibility(_SP.GameSettingSystem:GetCurrentInputDevice())
  _SP.SPUtil.ShowMouseCursor(true, self.WidgetName)
  self:LoadGuidePageView()
  local PageCount = #self.GuidePageData
  if PageCount <= 1 then
    self:SetWidgetLuaBindingValue("UMG_Switch_UniFallView_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Left_FlipPage_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Right_FlipPage_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("UMG_Switch_UniFallView_Visibility", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingValue("Left_FlipPage_Visibility", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingValue("Right_FlipPage_Visibility", UE.ESlateVisibility.Visible)
  end
  if self.PaginationController then
    self.PaginationController:InitPointWidget(PageCount, 1)
  end
end

function c_UMG_GuideTips_2K:OnHidden()
  self:ReportCurrentGraphicPageEndTrack()
  if self.GuideSystem and self.GuideSystem.isTimeDilation then
    _SP.GMSystem:Debug_CancelPauseGame()
    self.GuideSystem.isTimeDilation = false
  end
  _SP.SPUtil.ShowMouseCursor(false, self.WidgetName)
  for k, v in pairs(self.GuideSlotControllerIDMap) do
    local LuaController = self.ViewModel:GetWidgetLuaObjectByID(v)
    if LuaController and LuaController.ResetParam then
      LuaController:ResetParam()
    end
  end
  self:ResetParam()
  self:DestroyPageWidget()
end

function c_UMG_GuideTips_2K:DestroyPageWidget()
  for k, ControllerID in pairs(self.GuideSlotControllerIDMap) do
    self.ViewModel:CloseWidgetByID(ControllerID)
  end
  self.GuideSlotControllerIDMap = {}
  for k, LoadHandle in pairs(self.SlotLoadHandleMap) do
    LoadHandle:ReleaseAll()
  end
  self.SlotLoadHandleMap = {}
end

function c_UMG_GuideTips_2K:RefreshInputPromptVisibility(NewPageIndex)
  local PageCount = #self.GuidePageData
  local bShowPrompt = 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice()
  local QVisibility = UE.ESlateVisibility.Collapsed
  local EVisibility = UE.ESlateVisibility.Collapsed
  if bShowPrompt then
    if NewPageIndex > 1 then
      QVisibility = UE.ESlateVisibility.Visible
    end
    if NewPageIndex < PageCount then
      EVisibility = UE.ESlateVisibility.Visible
    end
  end
  self:SetWidgetLuaBindingValue("UMG_InputPrompt_Q_Visibility", QVisibility)
  self:SetWidgetLuaBindingValue("UMG_InputPrompt_E_Visibility", EVisibility)
end

function c_UMG_GuideTips_2K:RefreshKeyConsoleVisibility(InputDevice)
  local Visibility = 2 == InputDevice and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Btn_Left_Key_Console_Visibility", Visibility)
  self:SetWidgetLuaBindingValue("Btn_Right_Key_Console_Visibility", Visibility)
  self:SetWidgetLuaBindingValue("Btn_Confirm_Key_Console_Visibility", Visibility)
end

function c_UMG_GuideTips_2K:OnInputDeviceChanged(InputDevice)
  if self.bIsShow then
    self:RefreshInputPromptVisibility(self.PageIndex)
    self:RefreshKeyConsoleVisibility(InputDevice)
  end
end

function c_UMG_GuideTips_2K:ResetParam()
  self.TrackedGraphicPageIDs = {}
  self.EndedGraphicPageIDs = {}
  self.IsAllPagesViewed = false
  self.PageIndex = 1
  self.bPageTurning = false
  self.CurrentGuideStepID = 0
  self.CurrentGuideGruopID = 0
  self.CurrentGraphicPageID = 0
  self:SetPageViewDragEnabled(true)
  self.WidgetBP.PageView_GuideList:ClearChildren()
end

function c_UMG_GuideTips_2K:SetData(GuideData)
  if not GuideData then
    _SP.Logger.LogWarn("c_UMG_GuideTips_2K:SetData() GuideData is nil")
    return
  end
  self.GuidePageData = GuideData.content
  if not self.GuidePageData then
    _SP.Logger.LogWarn("c_UMG_GuideTips_2K:SetData() GuidePageData is nil")
    return
  end
  self.EngineSystem = GuideData.EngineSystem
  if not self.EngineSystem then
    _SP.Logger.LogWarn("c_UMG_GuideTips_2K:SetData() EngineSystem is nil")
    return
  end
  self.CurrentGuideStepID = self.GuideSystem.CurrentGuideBookID or 0
  self.CurrentGuideGruopID = self.GuideSystem.CurrentGuideGroupID or 0
end

function c_UMG_GuideTips_2K:RefreshPageButtonState(NewPageIndex)
  local ToTalPageNum = #self.GuidePageData
  if ToTalPageNum > 1 then
    self.WidgetBinding.Btn_Left_bDisable = 1 == NewPageIndex
    self.WidgetBinding.Btn_Right_bDisable = NewPageIndex == ToTalPageNum
  end
  if self.PaginationController then
    self.PaginationController:SetNewIndex(NewPageIndex)
  end
end

function c_UMG_GuideTips_2K:UpdateGuidePageUIInfo(NewPageIndex)
  local CurrentPageData = self.GuidePageData[NewPageIndex]
  if not CurrentPageData then
    _SP.Logger.LogWarn("c_UMG_GuideTips_2K:UpdateGuidePageUIInfo() CurrentPageData is nil, Index : " .. NewPageIndex)
    return
  end
  self:_TrackGraphicGuidePage(CurrentPageData)
  local ToTalPageNum = #self.GuidePageData
  if NewPageIndex == ToTalPageNum then
    self.IsAllPagesViewed = true
  end
  self:RefreshPageButtonState(NewPageIndex)
  self:RefreshInputPromptVisibility(NewPageIndex)
  if self.IsAllPagesViewed then
    self.WidgetBinding.Btn_Confirm_Visibility = UE.ESlateVisibility.Visible
  else
    self.WidgetBinding.Btn_Confirm_Visibility = UE.ESlateVisibility.Collapsed
  end
  local GuideTitle = CurrentPageData.GuideTitle or 0
  self:SetWidgetLuaBindingValue("Text_Title_Text", GuideTitle)
  local GuideContent = CurrentPageData.GuideContent or 0
  self:SetWidgetLuaBindingValue("Text_Content_Text", GuideContent)
end

function c_UMG_GuideTips_2K:ActivatePage(OldPageIndex, NewPageIndex)
  if OldPageIndex and OldPageIndex ~= NewPageIndex then
    local OldControllerID = self.GuideSlotControllerIDMap[OldPageIndex]
    if OldControllerID then
      local OldController = self.ViewModel:GetWidgetLuaObjectByID(OldControllerID)
      if OldController then
        OldController:SetActive(false)
      end
    end
  end
  local NewControllerID = self.GuideSlotControllerIDMap[NewPageIndex]
  if NewControllerID then
    local NewController = self.ViewModel:GetWidgetLuaObjectByID(NewControllerID)
    if NewController then
      NewController:SetActive(true)
    end
  end
end

function c_UMG_GuideTips_2K:LoadGuidePageView()
  local CurrentPageData = self.GuidePageData[1]
  if not CurrentPageData then
    _SP.Logger.LogWarn("c_UMG_GuideTips_2K:LoadGuidePageView() CurrentPageData is nil, Index : " .. 1)
    return
  end
  for Index, CurrentPageData in ipairs(self.GuidePageData) do
    if CurrentPageData.GuideIcon then
      self:CreateSingleGuideSlot(Index, IconWidgetList)
    elseif CurrentPageData.GuideVideo then
      self:CreateSingleGuideSlot(Index, VideoWidgetList)
    end
  end
end

function c_UMG_GuideTips_2K:CreateSingleGuideSlot(Index, WidgetList)
  local WidgetName = WidgetList[1].WidgetName .. Index
  local LoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetList, self.ParentSubModule, WidgetName)
  if not LoadHandle then
    _SP.Logger.LogError("[Guide] c_UMG_GuideTips_2K Failed to request LoadHandle for %s", tostring(WidgetName))
    return
  end
  self.SlotLoadHandleMap[Index] = LoadHandle
  LoadHandle:BindWidgetCreatedEvent(self, self.InitGuideSlotByConfig, Index)
  LoadHandle:LoadWidget()
  LoadHandle:CreateWidget()
end

function c_UMG_GuideTips_2K:InitGuideSlotByConfig(ControllerIDList, Index)
  for k, ControllerID in pairs(ControllerIDList) do
    local Widget = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
    local LuaController = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
    if Widget and LuaController then
      self.WidgetBP.PageView_GuideList:InsertChildAt(Widget, Index)
      self.ViewModel:OpenWidgetByID(ControllerID)
      LuaController:UpdateGuideInfo(Index, self.GuidePageData[Index])
      self.GuideSlotControllerIDMap[Index] = ControllerID
      if _SP.SPUtil.CountTableNum(self.GuideSlotControllerIDMap) == #self.GuidePageData then
        self.PageIndex = (self.WidgetBP.PageView_GuideList:GetCurrentPage() or 0) + 1
        self:ActivatePage(nil, self.PageIndex)
        self:UpdateGuidePageUIInfo(self.PageIndex)
      end
    end
  end
end

function c_UMG_GuideTips_2K:_TrackGraphicGuidePage(GuideTipsData)
  if not (self.GuideSystem and GuideTipsData) or type(GuideTipsData.ID) ~= "number" then
    return
  end
  local stepID = self.CurrentGuideStepID
  local groupID = self.CurrentGuideGruopID
  local newPageID = GuideTipsData.ID
  if stepID <= 0 or groupID <= 0 or newPageID == self.CurrentGraphicPageID then
    return
  end
  self:ReportCurrentGraphicPageEndTrack()
  self.GuideSystem:OnUpdateGraphicGuidePage(groupID, stepID, newPageID)
  if not self.TrackedGraphicPageIDs[newPageID] then
    self.GuideSystem:OnTrackGraphicGuidePage(groupID, stepID, newPageID, true)
    self.TrackedGraphicPageIDs[newPageID] = true
  end
  self.CurrentGraphicPageID = newPageID
end

function c_UMG_GuideTips_2K:ReportCurrentGraphicPageEndTrack()
  local pageID = self.CurrentGraphicPageID
  local stepID = self.CurrentGuideStepID
  local groupID = self.CurrentGuideGruopID
  if not self.GuideSystem or pageID <= 0 or stepID <= 0 or groupID <= 0 then
    return
  end
  if self.TrackedGraphicPageIDs[pageID] and not self.EndedGraphicPageIDs[pageID] then
    self.GuideSystem:OnTrackGraphicGuidePage(groupID, stepID, pageID, false)
    self.EndedGraphicPageIDs[pageID] = true
  end
end

function c_UMG_GuideTips_2K:OnExitKeyExecute()
  return
end

function c_UMG_GuideTips_2K:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  local LK = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  local LogicKey = UIInputEvent.InputLogicKey
  if LogicKey == LK.LK_Key_Q or LogicKey == LK.LK_Key_E then
    if not bIsTrigger or UIInputEvent.bIsKeyRepeat then
      return false
    end
    if LogicKey == LK.LK_Key_Q then
      self:Button_Left_OnButtonClicked()
    else
      self:Button_Right_OnButtonClicked()
    end
    return true
  end
  if bIsTrigger then
    if LogicKey == LK.LK_Gamepad_A then
      _SP.AudioUtil.PlayAudioAt2DSync(14007)
      self:Button_Confirm_OnButtonClicked()
    elseif LogicKey == LK.LK_Gamepad_LB then
      _SP.AudioUtil.PlayAudioAt2DSync(14005)
      self:Button_Left_OnButtonClicked()
    elseif LogicKey == LK.LK_Gamepad_RB then
      _SP.AudioUtil.PlayAudioAt2DSync(14005)
      self:Button_Right_OnButtonClicked()
    end
  end
  return true
end

function c_UMG_GuideTips_2K:SetPageViewDragEnabled(bEnabled)
  if bEnabled then
    self.WidgetBP.PageView_GuideList:SetVisibility(UE.ESlateVisibility.Visible)
  else
    self.WidgetBP.PageView_GuideList:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_GuideTips_2K:BeginPageTurning()
  self.bPageTurning = true
  self:SetPageViewDragEnabled(false)
end

function c_UMG_GuideTips_2K:EndPageTurning()
  self.bPageTurning = false
  self:SetPageViewDragEnabled(true)
end

function c_UMG_GuideTips_2K:OnPageDragStart()
  self.bPageTurning = true
end

function c_UMG_GuideTips_2K:OnPageDragEnd()
  self:EndPageTurning()
end

function c_UMG_GuideTips_2K:OnPageSnapFinished()
  self:EndPageTurning()
  self:CheckDiagPageViewSize()
end

function c_UMG_GuideTips_2K:CheckDiagPageViewSize()
  if not self.bIsShow then
    return
  end
  local PageView = self.WidgetBP.PageView_GuideList
  local Size = UE.USlateBlueprintLibrary.GetLocalSize(PageView:GetCachedGeometry())
  if Size.X > 0 and Size.Y > 0 then
    return
  end
  _SP.Logger.LogWarn("[GuideTips][Res] PageView\229\176\186\229\175\184\228\184\1860 size=(%.1f,%.1f) vis=%s pageIndex=%s slots=%s", Size.X, Size.Y, tostring(PageView:GetVisibility()), tostring(self.PageIndex), tostring(_SP.SPUtil.CountTableNum(self.GuideSlotControllerIDMap)))
end

function c_UMG_GuideTips_2K:OnPageChangedCallBack(_, WidgetIndex)
  if not self.bIsShow or nil == WidgetIndex then
    return
  end
  local NewPageIndex = WidgetIndex + 1
  if NewPageIndex == self.PageIndex then
    return
  end
  self:ActivatePage(self.PageIndex, NewPageIndex)
  self.PageIndex = NewPageIndex
  self:UpdateGuidePageUIInfo(NewPageIndex)
end

function c_UMG_GuideTips_2K:Button_Left_OnButtonClicked()
  if self.WidgetBinding.Btn_Left_bDisable or self.bPageTurning then
    return
  end
  self:TurnToTargetPage(self.PageIndex - 2)
end

function c_UMG_GuideTips_2K:Button_Right_OnButtonClicked()
  if self.WidgetBinding.Btn_Right_bDisable or self.bPageTurning then
    return
  end
  self:TurnToTargetPage(self.PageIndex)
end

function c_UMG_GuideTips_2K:TurnToTargetPage(TargetPage)
  local PageView = self.WidgetBP.PageView_GuideList
  local PageCount = PageView:GetPageCount() or 0
  local CurrentPage = PageView:GetCurrentPage() or 0
  if TargetPage < 0 or TargetPage >= PageCount or TargetPage == CurrentPage then
    return
  end
  self:BeginPageTurning()
  PageView:TurnToPage(TargetPage)
end

function c_UMG_GuideTips_2K:Button_Confirm_OnButtonClicked()
  if not self.IsAllPagesViewed then
    return
  end
  if self.EngineSystem then
    self.EngineSystem:OnSystemExit(self.IsAllPagesViewed)
    self.EngineSystem = nil
  end
end

return c_UMG_GuideTips_2K
