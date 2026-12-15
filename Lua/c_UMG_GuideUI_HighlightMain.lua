local c_UMG_GuideUI_HighlightMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ElementName = {
  TextBox = "TextBox",
  HighlightBoxes = "HighlightBoxes",
  Mask = "Mask",
  MotionUMG = "MotionUMG"
}

function c_UMG_GuideUI_HighlightMain:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Mask_Button_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GuideUI_Mask_WidgetSwitcher_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GuideUI_Mask_WidgetSwitcher_Mask_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.UISystem = self:GetSubModuleSystem("UISystem")
  self.SlotLoadHandleMap = {}
  self.HighlightControllerMap = {}
  self._active_elements = {}
  self._container_open = false
  self._text_hide_delay_timer = nil
  self._mask_holder_ids = {}
  if self.UISystem then
    self.CoreTickHandle = self.UISystem.OnCoreTickMultiDelegate:Register(self, self.OnCoreTick)
  end
end

function c_UMG_GuideUI_HighlightMain:OnUnInitialize()
  if self.CoreTickHandle and self.UISystem then
    self.UISystem.OnCoreTickMultiDelegate:UnRegister(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self:_DestroyHighlightSlots()
  for k, Config in pairs(self.ParentSubModule.SubModuleConfig.GuideTextFrameConfig) do
    if self.WidgetBP.GuideUI_Mask[Config.SlotName] then
      self.WidgetBP.GuideUI_Mask[Config.SlotName]:ClearChildren()
    end
  end
end

function c_UMG_GuideUI_HighlightMain:OnShow()
  _SP.Logger.LogWithGFrameNumber("[Guide] c_UMG_GuideUI_HighlightMain:OnShow")
  self._container_open = true
end

function c_UMG_GuideUI_HighlightMain:OnHidden()
  _SP.Logger.LogWithGFrameNumber("[Guide] c_UMG_GuideUI_HighlightMain:OnHidden")
  self:UnBindHighlightData()
  self._container_open = false
  if self.UISystem and self.UISystem.OnGuidePresentationFullyClosed then
    self.UISystem:OnGuidePresentationFullyClosed()
  end
end

function c_UMG_GuideUI_HighlightMain:OnExitKeyExecute()
  return true
end

function c_UMG_GuideUI_HighlightMain:PlayMaskAudio(PlayStartAudio)
  _SP.AudioUtil.PlayAudioAt2DSync(PlayStartAudio and 30417 or 30418)
end

function c_UMG_GuideUI_HighlightMain:_CollapseMaskVisuals()
  self.WidgetBinding.GuideUI_Mask_WidgetSwitcher_Mask_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Mask_Button_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_GuideUI_HighlightMain:_RegisterElement(element_name)
  if self._active_elements[element_name] then
    return
  end
  local was_empty = next(self._active_elements) == nil
  self._active_elements[element_name] = true
  if was_empty and not self._container_open then
    self.ViewModel:OpenWidget(self.WidgetName)
    self._container_open = true
  end
end

function c_UMG_GuideUI_HighlightMain:_UnregisterElement(element_name)
  if not self._active_elements[element_name] then
    return false
  end
  self._active_elements[element_name] = nil
  if nil == next(self._active_elements) then
    local closed_container = false
    if self._container_open then
      self.ViewModel:CloseWidget(self.WidgetName)
      self._container_open = false
      closed_container = true
    end
    self.GuideInfo = nil
    self._widget_finder = nil
    if self.UISystem and self.UISystem.OnGuidePresentationFullyClosed then
      self.UISystem:OnGuidePresentationFullyClosed()
    end
    return closed_container
  end
  return false
end

function c_UMG_GuideUI_HighlightMain:_PrepareStepInfo(GuideInfo)
  self.GuideInfo = GuideInfo
end

function c_UMG_GuideUI_HighlightMain:ShowTextBox(GuideInfo)
  local TextFrameAlignment = GuideInfo.TextFrameAlignment
  if not TextFrameAlignment then
    return
  end
  self:_PrepareStepInfo(GuideInfo)
  local TextFrameType = GuideInfo.TextFrameType
  local CurConfig = self.ParentSubModule.SubModuleConfig.GuideTextFrameConfig[TextFrameType]
  if not CurConfig then
    return
  end
  local WidgetName = CurConfig.WidgetName
  local UseSlot = self.WidgetBP.GuideUI_Mask[CurConfig.SlotName]
  if UseSlot then
    UseSlot:ClearChildren()
    local GuideTextWidgetBP = self.ViewModel:GetWidgetBlueprintObject(WidgetName)
    UseSlot:AddChild(GuideTextWidgetBP)
    self.GuideTextLuaObj = self.ViewModel:GetWidgetLuaObject(WidgetName)
    self.GuideTextLuaObj:SetGuideInfo(self.GuideInfo, false, self.UISystem and self.UISystem.GuideDispatcher)
    self._text_frame_widget_name = WidgetName
    self:_RegisterElement(ElementName.TextBox)
    _SP.Logger.LogWithGFrameNumber("[Guide] c_UMG_GuideUI_HighlightMain:ShowTextBox: TextFrameType=%s", tostring(TextFrameType))
  end
end

function c_UMG_GuideUI_HighlightMain:HideTextBox(play_success)
  if not self._active_elements[ElementName.TextBox] then
    return 0
  end
  if play_success and self.GuideTextLuaObj and self.GuideTextLuaObj.OnSuccess then
    local container_out_duration = self:_GetContainerOutDuration()
    if self._text_hide_delay_timer then
      return self.GuideTextLuaObj:GetSuccessAnimationTime() + container_out_duration
    end
    local success_duration = self.GuideTextLuaObj:GetSuccessAnimationTime()
    self.GuideTextLuaObj:OnSuccess()
    if type(success_duration) == "number" and success_duration > 0 then
      self:_StartTextHideDelay(success_duration)
      return success_duration + container_out_duration
    end
    local closed_container = self:_FinishTextHide()
    return closed_container and container_out_duration or 0
  end
  local closed_container = self:_FinishTextHide()
  return closed_container and self:_GetContainerOutDuration() or 0
end

function c_UMG_GuideUI_HighlightMain:_StartTextHideDelay(duration)
  self:_ResetTextHideDelayTimer()
  if type(duration) ~= "number" or duration <= 0 then
    self:_FinishTextHide()
    return
  end
  self._text_hide_delay_timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._text_hide_delay_timer:Bind(self, self._FinishTextHide)
  self._text_hide_delay_timer:Start(false, duration)
end

function c_UMG_GuideUI_HighlightMain:_ResetTextHideDelayTimer()
  if self._text_hide_delay_timer then
    self._text_hide_delay_timer:UnBind()
    self._text_hide_delay_timer = nil
  end
end

function c_UMG_GuideUI_HighlightMain:_FinishTextHide()
  self:_ResetTextHideDelayTimer()
  if self._text_frame_widget_name then
    local text_widget = self.ViewModel:GetWidgetBlueprintObject(self._text_frame_widget_name)
    self.ViewModel:CloseWidget(self._text_frame_widget_name)
    if text_widget then
      text_widget:RemoveFromParent()
    end
    self._text_frame_widget_name = nil
  end
  self.GuideTextLuaObj = nil
  return self:_UnregisterElement(ElementName.TextBox)
end

function c_UMG_GuideUI_HighlightMain:ShowHighlightBoxes(GuideInfo, widget_finder)
  self:_PrepareStepInfo(GuideInfo)
  self._widget_finder = widget_finder
  local HighlightWidgetType = GuideInfo.HighlightWidgetType
  if HighlightWidgetType == _SP.DataManager.DataEnumTypeConfig.HighlightWidgetType.Single then
    local HighLightWidgetList = GuideInfo.HighLightWidget
    for i, HighLightWidget in ipairs(HighLightWidgetList) do
      self:CreateSingleGuideSlot(i)
    end
    self:_RegisterElement(ElementName.HighlightBoxes)
  elseif HighlightWidgetType == _SP.DataManager.DataEnumTypeConfig.HighlightWidgetType.Amount then
    self:CreateSingleGuideSlot(1)
    self:_RegisterElement(ElementName.HighlightBoxes)
  elseif HighlightWidgetType == _SP.DataManager.DataEnumTypeConfig.HighlightWidgetType.Logic then
    self:_ShowLogicHighlight(GuideInfo)
  end
end

function c_UMG_GuideUI_HighlightMain:_ShowLogicHighlight(GuideInfo)
  local logic_key = self:_GetLogicRegistryKey(GuideInfo)
  if not logic_key then
    _SP.Logger.LogWarn("[Guide] c_UMG_GuideUI_HighlightMain:_ShowLogicHighlight: HighLightWidget[1] missing")
    return
  end
  if not self._widget_finder then
    _SP.Logger.LogWarn("[Guide] c_UMG_GuideUI_HighlightMain:_ShowLogicHighlight: widget finder missing")
    return
  end
  if self._widget_finder:CallHighlightLogic(logic_key, "show", self.GuideInfo) then
    self:_RegisterElement(ElementName.HighlightBoxes)
  end
end

function c_UMG_GuideUI_HighlightMain:_GetLogicRegistryKey(GuideInfo)
  local highlight_list = GuideInfo and GuideInfo.HighLightWidget
  local logic_key = type(highlight_list) == "table" and highlight_list[1] or nil
  if type(logic_key) ~= "string" or "" == logic_key then
    return nil
  end
  return logic_key
end

function c_UMG_GuideUI_HighlightMain:_InvokeLogicHide()
  local guide_info = self.GuideInfo
  local logic_type = _SP.DataManager.DataEnumTypeConfig.HighlightWidgetType.Logic
  if not guide_info or guide_info.HighlightWidgetType ~= logic_type then
    return
  end
  local logic_key = self:_GetLogicRegistryKey(guide_info)
  if not self._widget_finder or not logic_key then
    _SP.Logger.LogWarn("[Guide] c_UMG_GuideUI_HighlightMain:_InvokeLogicHide: hide spec unavailable")
    return
  end
  self._widget_finder:CallHighlightLogic(logic_key, "hide", guide_info)
end

function c_UMG_GuideUI_HighlightMain:HideHighlightBoxes()
  if not self._active_elements[ElementName.HighlightBoxes] then
    return 0
  end
  self:_InvokeLogicHide()
  self:_DestroyHighlightSlots()
  self.ViewModel:CloseWidget("UMG_GuideUI_HighlightDesc")
  local closed_container = self:_UnregisterElement(ElementName.HighlightBoxes)
  return closed_container and self:_GetContainerOutDuration() or 0
end

function c_UMG_GuideUI_HighlightMain:ShowMask(step_id, GuideInfo, block_input)
  local CoverType = GuideInfo.CoverType
  if 1 ~= CoverType then
    self:_CollapseMaskVisuals()
    return
  end
  self:_PrepareStepInfo(GuideInfo)
  if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Fight then
    self.WidgetBinding.GuideUI_Mask_WidgetSwitcher_Mask_ActiveWidgetIndex = 1
    self.HoleWidget = self.WidgetBP.GuideUI_Mask.Img_MultiHoleMask_Battle
  else
    self.WidgetBinding.GuideUI_Mask_WidgetSwitcher_Mask_ActiveWidgetIndex = 0
    self.HoleWidget = self.WidgetBP.GuideUI_Mask.Img_MultiHoleMask
  end
  if block_input then
    self.WidgetBinding.Mask_Button_Visibility = UE.ESlateVisibility.Visible
    self.WidgetBinding.GuideUI_Mask_WidgetSwitcher_Mask_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Mask_Button_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.GuideUI_Mask_WidgetSwitcher_Mask_Visibility = UE.ESlateVisibility.Visible
  end
  self:_RegisterElement(ElementName.Mask)
  if type(step_id) == "number" then
    self:HoldMask(step_id)
  end
end

function c_UMG_GuideUI_HighlightMain:HoldMask(step_id, GuideInfo)
  if not self._active_elements[ElementName.Mask] then
    return
  end
  if GuideInfo and 1 ~= GuideInfo.CoverType then
    return
  end
  for _, id in ipairs(self._mask_holder_ids) do
    if id == step_id then
      return
    end
  end
  self._mask_holder_ids[#self._mask_holder_ids + 1] = step_id
end

function c_UMG_GuideUI_HighlightMain:ReleaseMask(step_id)
  local removed = false
  for i, id in ipairs(self._mask_holder_ids) do
    if id == step_id then
      table.remove(self._mask_holder_ids, i)
      removed = true
      break
    end
  end
  if not removed then
    return 0
  end
  if #self._mask_holder_ids > 0 then
    return 0
  end
  return self:HideMask()
end

function c_UMG_GuideUI_HighlightMain:HideMask()
  if not self._active_elements[ElementName.Mask] then
    return 0
  end
  self:_CollapseMaskVisuals()
  local closed_container = self:_UnregisterElement(ElementName.Mask)
  return closed_container and self:_GetContainerOutDuration() or 0
end

function c_UMG_GuideUI_HighlightMain:ShowMotionUMG(umg_name)
  if not umg_name or self._active_elements[ElementName.MotionUMG] then
    return
  end
  self._motion_umg_name = umg_name
  self.ViewModel:OpenWidget(umg_name)
  self:_RegisterElement(ElementName.MotionUMG)
end

function c_UMG_GuideUI_HighlightMain:HideMotionUMG()
  if not self._active_elements[ElementName.MotionUMG] then
    return 0
  end
  if self._motion_umg_name then
    self.ViewModel:CloseWidget(self._motion_umg_name)
    self._motion_umg_name = nil
  end
  local closed_container = self:_UnregisterElement(ElementName.MotionUMG)
  return closed_container and self:_GetContainerOutDuration() or 0
end

function c_UMG_GuideUI_HighlightMain:HasActiveElements()
  return next(self._active_elements) ~= nil
end

function c_UMG_GuideUI_HighlightMain:HideAll(play_success)
  if #self._mask_holder_ids > 0 then
    _SP.Logger.LogWarn("[Guide] c_UMG_GuideUI_HighlightMain:HideAll: force closing mask with unreleased holders: %s", table.concat(self._mask_holder_ids, ","))
  end
  self._mask_holder_ids = {}
  self:HideTextBox(play_success)
  self:HideHighlightBoxes()
  self:HideMask()
  self:HideMotionUMG()
  self.GuideInfo = nil
  self._widget_finder = nil
  if self._active_elements[ElementName.TextBox] then
    return true
  end
  self:_ResetTextHideDelayTimer()
  if self._text_frame_widget_name then
    self.ViewModel:CloseWidget(self._text_frame_widget_name)
  end
  if self._motion_umg_name then
    self.ViewModel:CloseWidget(self._motion_umg_name)
    self._motion_umg_name = nil
  end
  self._text_frame_widget_name = nil
  self.GuideTextLuaObj = nil
  self._active_elements = {}
  if self._container_open then
    self.ViewModel:CloseWidget(self.WidgetName)
    self._container_open = false
  end
  self.GuideInfo = nil
  self._widget_finder = nil
  _SP.Logger.LogWithGFrameNumber("[Guide] c_UMG_GuideUI_HighlightMain:HideAll")
  return false
end

function c_UMG_GuideUI_HighlightMain:CreateSingleGuideSlot(Index)
  local WidgetName = "GuideHighLightBox_" .. Index
  local WidgetList = {
    {
      WidgetName = WidgetName,
      WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
      WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideUI/UMG_GuideUI_Highlight_Slot.UMG_GuideUI_Highlight_Slot_C",
      ZOrder = 4,
      LuaFile = "Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_GuideUI_Highlight_Slot"
    }
  }
  local LoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetList, self.ParentSubModule, WidgetName)
  if not LoadHandle then
    _SP.Logger.LogFormat("[Guide] c_UMG_GuideUI_HighlightMain Failed to request LoadHandle for " .. WidgetName)
    return
  end
  self.SlotLoadHandleMap[Index] = LoadHandle
  local CurrentIndex = Index
  LoadHandle:BindWidgetCreatedEvent(self, self.InitGuideSlotByConfig, CurrentIndex)
  LoadHandle:LoadWidget()
  LoadHandle:CreateWidget()
end

function c_UMG_GuideUI_HighlightMain:InitGuideSlotByConfig(ControllerIDList, Index)
  local NeedHole = self.GuideInfo and 1 == self.GuideInfo.CoverType or false
  for k, ControllerID in pairs(ControllerIDList) do
    self.HighlightControllerMap[Index] = ControllerID
    local Widget = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
    local LuaController = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
    _SP.UIUtil.AddChildToPanel(self.WidgetBP.CanvasPanel_Main, self.WidgetBP, self.ControllerID, Widget, ControllerID)
    self.ViewModel:OpenWidgetByID(ControllerID)
    LuaController:UpdateHighLightInfo(self.GuideInfo, Index, self._widget_finder, NeedHole, self.HoleWidget, self.UISystem and self.UISystem.GuideDispatcher)
  end
end

function c_UMG_GuideUI_HighlightMain:GetSlotController(Index)
  return self.HighlightControllerMap[Index]
end

function c_UMG_GuideUI_HighlightMain:_DestroyHighlightSlots()
  for k, v in pairs(self.HighlightControllerMap) do
    if self.SlotLoadHandleMap[k] then
      self.SlotLoadHandleMap[k]:DestroyWidget(v)
    end
  end
  self.HighlightControllerMap = {}
  for Index, loadHandle in pairs(self.SlotLoadHandleMap) do
    loadHandle:ReleaseAll()
  end
  self.SlotLoadHandleMap = {}
  if self.HoleWidget then
    self.HoleWidget:ClearHoles()
  end
  self.ViewModel:CloseWidget("UMG_GuideUI_Arrow")
end

function c_UMG_GuideUI_HighlightMain:_GetContainerOutDuration()
  return self.WidgetBP.Common_Out:GetEndTime()
end

function c_UMG_GuideUI_HighlightMain:OnCoreTick(DeltaTime)
  if self._text_hide_delay_timer then
    self._text_hide_delay_timer:TickEvent(DeltaTime)
  end
end

function c_UMG_GuideUI_HighlightMain:UnBindHighlightData()
  _SP.Logger.Log("c_UMG_GuideUI_HighlightMain:UnBindHighlightData")
  self:_ResetTextHideDelayTimer()
  self:_DestroyHighlightSlots()
  self:_CollapseMaskVisuals()
  if self._motion_umg_name then
    self.ViewModel:CloseWidget(self._motion_umg_name)
    self._motion_umg_name = nil
  end
  self._active_elements = {}
  self._text_frame_widget_name = nil
  self.GuideTextLuaObj = nil
  self._mask_holder_ids = {}
end

function c_UMG_GuideUI_HighlightMain:Mask_OnButtonClicked()
  _SP.Logger.LogWithGFrameNumber("[Guide] c_UMG_GuideUI_HighlightMain:Mask_OnButtonClicked")
  if self.UISystem then
    self.UISystem:BroadcastGuideMaskClicked()
  end
end

function c_UMG_GuideUI_HighlightMain:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  local dispatcher = self.UISystem and self.UISystem.GuideDispatcher
  if not dispatcher then
    return false
  end
  local has_click_anywhere = dispatcher:GetCurrentStepTriggerInfo(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.ClickAnywhere)
  if not has_click_anywhere then
    if UIInputEvent.NavInputKey == UE.EUINavigationInputKey.FaceButton_Bottom and self.UISystem:HasStepClickTrigger() then
      return true
    end
    return false
  end
  if UIInputEvent.NavInputKey == UE.EUINavigationInputKey.FaceButton_Bottom then
    if bIsTrigger then
      self:Mask_OnButtonClicked()
    end
    return true
  end
  return false
end

return c_UMG_GuideUI_HighlightMain
