local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local s_CSM_GUI_UISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GUI_UISystem:OnConstruct(waitingList)
  self.OnCoreTickMultiDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CurActiveUICount = 0
end

function s_CSM_GUI_UISystem:OnInitialize(waitingList)
  self.HighlightMain_Lua = self.ViewModel:GetWidgetLuaObject("UMG_GuideUI_HighlightMain")
  self.GuideModule = self:GetOtherSubModule("Guide")
  if self.GuideModule then
    self.GuideDispatcher = self.GuideModule:GetGuideDispatcher()
    self.GuideGroupStopHandle = self.GuideModule:RegisterGuideGroupStopDelegate(self, self.OnGuideGroupStop)
  end
  self._presentation_state = "idle"
  self.Time_GMHighlight = 2
  self.CurActiveUICount = 0
  self._guide_mask_clicked_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._guide_highlight_area_clicked_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_GUI_UISystem:OnUnInitialize()
  if self.GuideModule and self.GuideGroupStopHandle then
    self.GuideModule:UnRegisterGuideGroupStopDelegate(self.GuideGroupStopHandle)
    self.GuideGroupStopHandle = nil
  end
  self.HighlightMain_Lua = nil
end

function s_CSM_GUI_UISystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_GUI_UISystem:OnActive()
  self:UpdateStaticText()
end

function s_CSM_GUI_UISystem:OnClear(waitingList)
end

function s_CSM_GUI_UISystem:OnCoreTick(DeltaTime)
  if self.CurActiveUICount > 0 then
    self.OnCoreTickMultiDelegate:Broadcast(DeltaTime)
  end
end

function s_CSM_GUI_UISystem:SkipGuide(GuideID)
  if self.GuideModule then
    self.GuideModule:StopAllGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Skip)
  end
end

function s_CSM_GUI_UISystem:ShowGuideTextBox(step_cfg)
  if not self.HighlightMain_Lua then
    return
  end
  self:_OnGuidePresentationStart(step_cfg)
  self.HighlightMain_Lua:ShowTextBox(step_cfg)
end

function s_CSM_GUI_UISystem:ShowGuideHighlightBoxes(step_cfg, widget_finder)
  if not self.HighlightMain_Lua then
    return
  end
  self:_OnGuidePresentationStart(step_cfg)
  self.HighlightMain_Lua:ShowHighlightBoxes(step_cfg, widget_finder)
end

function s_CSM_GUI_UISystem:ShowGuideMask(step_id, step_cfg, block_input)
  if not self.HighlightMain_Lua then
    return
  end
  self:_OnGuidePresentationStart(step_cfg)
  self.HighlightMain_Lua:ShowMask(step_id, step_cfg, block_input)
end

function s_CSM_GUI_UISystem:PlayMaskAudio(bPlayStartAudio)
  if not self.HighlightMain_Lua then
    return
  end
  self.HighlightMain_Lua:PlayMaskAudio(bPlayStartAudio)
end

function s_CSM_GUI_UISystem:HideGuideTextBox(play_success)
  if not self.HighlightMain_Lua then
    return 0
  end
  self:_BeginGuidePresentationEnd()
  local transition_duration = self.HighlightMain_Lua:HideTextBox(play_success)
  self:_TryFinishGuidePresentation()
  return transition_duration
end

function s_CSM_GUI_UISystem:HideGuideHighlightBoxes()
  if not self.HighlightMain_Lua then
    return 0
  end
  self:_BeginGuidePresentationEnd()
  local transition_duration = self.HighlightMain_Lua:HideHighlightBoxes()
  self:_TryFinishGuidePresentation()
  return transition_duration
end

function s_CSM_GUI_UISystem:HoldGuideMask(step_id, step_cfg)
  if self.HighlightMain_Lua then
    self.HighlightMain_Lua:HoldMask(step_id, step_cfg)
  end
end

function s_CSM_GUI_UISystem:HideGuideMask(step_id)
  if not self.HighlightMain_Lua then
    return 0
  end
  return self.HighlightMain_Lua:ReleaseMask(step_id)
end

function s_CSM_GUI_UISystem:ShowGuideMotionUMG(umg_name, step_cfg)
  if not self.HighlightMain_Lua then
    return
  end
  self:_OnGuidePresentationStart(step_cfg)
  self.HighlightMain_Lua:ShowMotionUMG(umg_name)
end

function s_CSM_GUI_UISystem:HideGuideMotionUMG()
  if not self.HighlightMain_Lua then
    return 0
  end
  self:_BeginGuidePresentationEnd()
  local transition_duration = self.HighlightMain_Lua:HideMotionUMG()
  self:_TryFinishGuidePresentation()
  return transition_duration
end

function s_CSM_GUI_UISystem:HideAllGuideUI(play_success)
  if self._presentation_state == "idle" then
    return
  end
  if self.HighlightMain_Lua then
    local deferred = self.HighlightMain_Lua:HideAll(play_success)
    if deferred then
      self._presentation_state = "ending"
      return
    end
  end
  self:_FinishGuidePresentation()
end

function s_CSM_GUI_UISystem:OnGuidePresentationFullyClosed()
  self:_TryFinishGuidePresentation()
end

function s_CSM_GUI_UISystem:_BeginGuidePresentationEnd()
  if self._presentation_state ~= "showing" then
    return
  end
  self._presentation_state = "ending"
end

function s_CSM_GUI_UISystem:_TryFinishGuidePresentation()
  if self._presentation_state ~= "ending" then
    return
  end
  if self.HighlightMain_Lua and self.HighlightMain_Lua:HasActiveElements() then
    return
  end
  self:_FinishGuidePresentation()
end

function s_CSM_GUI_UISystem:_FinishGuidePresentation()
  if self._presentation_state == "idle" then
    return
  end
  self._presentation_state = "idle"
  self.CurActiveUICount = math.max(0, self.CurActiveUICount - 1)
end

function s_CSM_GUI_UISystem:_OnGuidePresentationStart(step_cfg)
  if self._presentation_state == "showing" then
    return
  end
  if self._presentation_state == "ending" then
    self._presentation_state = "showing"
    return
  end
  self._presentation_state = "showing"
  self.CurActiveUICount = self.CurActiveUICount + 1
end

function s_CSM_GUI_UISystem:RegisterGuideMaskClickedDelegate(luaobject, callback, ...)
  return self._guide_mask_clicked_delegate:Register(luaobject, callback, ...)
end

function s_CSM_GUI_UISystem:UnRegisterGuideMaskClickedDelegate(bind_id)
  self._guide_mask_clicked_delegate:UnRegister(bind_id)
end

function s_CSM_GUI_UISystem:RegisterGuideHighlightAreaClickedDelegate(luaobject, callback, ...)
  return self._guide_highlight_area_clicked_delegate:Register(luaobject, callback, ...)
end

function s_CSM_GUI_UISystem:UnRegisterGuideHighlightAreaClickedDelegate(bind_id)
  self._guide_highlight_area_clicked_delegate:UnRegister(bind_id)
end

function s_CSM_GUI_UISystem:BroadcastGuideMaskClicked()
  if self._guide_mask_clicked_delegate then
    self._guide_mask_clicked_delegate:Broadcast()
  end
end

function s_CSM_GUI_UISystem:BroadcastGuideHighlightAreaClicked(widget_name)
  if self._guide_highlight_area_clicked_delegate then
    self._guide_highlight_area_clicked_delegate:Broadcast(widget_name)
  end
end

function s_CSM_GUI_UISystem:GetStepTimeElapsedPercent()
  if not self.GuideDispatcher then
    return 0
  end
  return self.GuideDispatcher:GetTimeElapsedPercent()
end

function s_CSM_GUI_UISystem:IsStepClickAnywhere()
  if not self.GuideDispatcher then
    return false
  end
  return self.GuideDispatcher:GetCurrentStepTriggerInfo(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.ClickAnywhere) or false
end

function s_CSM_GUI_UISystem:IsStepClickAnyHighlightArea()
  if not self.GuideDispatcher then
    return false
  end
  return self.GuideDispatcher:GetCurrentStepTriggerInfo(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.ClickAnyHighlightArea) or false
end

function s_CSM_GUI_UISystem:IsStepClickAnySimulateButtons()
  if not self.GuideDispatcher then
    return false
  end
  return self.GuideDispatcher:GetCurrentStepTriggerInfo(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.ClickAnySimulateButtons) or false
end

function s_CSM_GUI_UISystem:IsStepClickAllWidgets()
  if not self.GuideDispatcher then
    return false
  end
  return self.GuideDispatcher:GetCurrentStepTriggerInfo(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.ClickAllWidgets) or false
end

function s_CSM_GUI_UISystem:GetStepClickTriggerParam()
  if not self.GuideDispatcher then
    return nil
  end
  local TriggerEnum = _SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger
  local _, param = self.GuideDispatcher:GetCurrentStepTriggerInfo(TriggerEnum.ClickWidget)
  if not param then
    _, param = self.GuideDispatcher:GetCurrentStepTriggerInfo(TriggerEnum.ClickDynWidget)
  end
  if not param then
    _, param = self.GuideDispatcher:GetCurrentStepTriggerInfo(TriggerEnum.ClickAllWidgets)
  end
  return param
end

function s_CSM_GUI_UISystem:GetStepClickWidgetParam()
  if not self.GuideDispatcher then
    return nil
  end
  local TriggerEnum = _SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger
  local Has, Param = self.GuideDispatcher:GetCurrentStepTriggerInfo(TriggerEnum.ClickWidget)
  if not Has then
    Has, Param = self.GuideDispatcher:GetCurrentStepTriggerInfo(TriggerEnum.ClickDynWidget)
  end
  if not Has or type(Param) ~= "string" or "" == Param then
    return nil
  end
  return Param
end

function s_CSM_GUI_UISystem:HasStepClickTrigger()
  if not self.GuideDispatcher then
    return false
  end
  local TriggerEnum = _SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger
  return self.GuideDispatcher:GetCurrentStepTriggerInfo(TriggerEnum.ClickWidget) or self.GuideDispatcher:GetCurrentStepTriggerInfo(TriggerEnum.ClickDynWidget) or self.GuideDispatcher:GetCurrentStepTriggerInfo(TriggerEnum.ClickAnyHighlightArea) or self.GuideDispatcher:GetCurrentStepTriggerInfo(TriggerEnum.ClickAnySimulateButtons) or self.GuideDispatcher:GetCurrentStepTriggerInfo(TriggerEnum.ClickAllWidgets)
end

function s_CSM_GUI_UISystem:OnGuideGroupStop(guide_id, reason, reason_param)
  self:HideAllGuideUI(false)
end

function s_CSM_GUI_UISystem:UpdateStaticText()
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("HighlightSkipText", 1050100011)
end

return s_CSM_GUI_UISystem
