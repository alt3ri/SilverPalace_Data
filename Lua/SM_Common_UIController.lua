local SM_Common_UIController = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_UIController.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_UIController/SMC_Common_UIController"):New()
SM_Common_UIController.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_UIController/SL_Common_UIController"):New()

function SM_Common_UIController:OnConstruct()
  self.Delegate_OnMainUIActive = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnMainUIDeActive = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiDelegate_OnQuickTouch = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_Common_UIController:OnInitialize(MainModuleConfig)
  self.InitHUDSystemGroup = nil
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.UIController)
  if nil ~= self.Handle then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnUIControllerFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnUIControllerFunctionDeActive)
    self.Handle:RegisterOnSystemFunctionUpdate(self, self.OnUIControllerFunctionUpdate)
    self.Handle:RegisterOnSystemFunctionSwitchStart(self, self.OnUIControllerFunctionSwitchStart)
    self.Handle:RegisterOnSystemFunctionSwitchFinish(self, self.OnUIControllerFunctionSwitchFinish)
  end
end

function SM_Common_UIController:OnUnInitialize()
  if self.Handle ~= nil then
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
    self.Handle:UnRegisterOnSystemFunctionSwitchStart()
    self.Handle:UnRegisterOnSystemFunctionSwitchFinish()
    self.Handle = nil
  end
end

function SM_Common_UIController:NeedAutoTickSystem()
  return true
end

function SM_Common_UIController:SetInitHUDSystemGroup(InitHUDSystemGroup)
  self.InitHUDSystemGroup = InitHUDSystemGroup
end

function SM_Common_UIController:OnSubModuleActive(WaitingList)
  local CurrentMainModule = _SP.ModuleManager.CurrentModule
  if nil == CurrentMainModule then
    _SP.Logger.LogWarn("SM_Common_UIController:OnSubModuleActive: Current main module not found !")
    return
  end
  if nil == CurrentMainModule:GetSubModule("SystemFunctionController") then
    _SP.Logger.LogFormat("SM_Common_UIController:OnSubModuleActive: SystemFunctionController not found in current main module (type = %s, path = %s)", CurrentMainModule.ModuleType, CurrentMainModule.MainModulePath)
    self:OpenWidget("UMG_MainUIController")
    return
  end
  local LayoutManager = self:GetSubModuleSystem("LayoutManagerV2")
  if LayoutManager then
    LayoutManager:OnSubModuleActive()
  else
    _SP.Logger.LogError("SM_Common_UIController:OnSubModuleActive: LayoutManager not found")
  end
end

function SM_Common_UIController:DebugHideShowCurrentUI(bNeedHide)
  if not bNeedHide then
    _SP.UIManager:GetMainWidget().CanvasPanel_LayerInScene:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    _SP.UIManager:GetMainWidget().CanvasPanel_LayerLow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    _SP.UIManager:GetMainWidget().CanvasPanel_LayerDefault:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    _SP.UIManager:GetMainWidget().CanvasPanel_LayerHigh:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    _SP.UIManager:GetMainWidget().CanvasPanel_LayerDialogue:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    _SP.UIManager:GetMainWidget().CanvasPanel_LayerTop:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    _SP.UIManager:GetMainWidget().CanvasPanel_LayerInScene:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.UIManager:GetMainWidget().CanvasPanel_LayerLow:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.UIManager:GetMainWidget().CanvasPanel_LayerDefault:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.UIManager:GetMainWidget().CanvasPanel_LayerHigh:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.UIManager:GetMainWidget().CanvasPanel_LayerDialogue:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.UIManager:GetMainWidget().CanvasPanel_LayerTop:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function SM_Common_UIController:ShowDieUI(IsShow)
  if IsShow then
    self:OpenWidget("UMG_DieWidget")
  else
    self:CloseWidget("UMG_DieWidget")
  end
end

function SM_Common_UIController:OnUIControllerFunctionActive(Params)
  self:OpenWidget("UMG_MainUIController")
  local LayoutManager = self:GetSubModuleSystem("LayoutManagerV2")
  if LayoutManager then
    LayoutManager:OnLayoutManagerActive(Params)
  end
  self.Delegate_OnMainUIActive:Broadcast()
  self.GuideParams = Params.ObserverParams ~= nil and Params.ObserverParams.Guide_Highlight or nil
end

function SM_Common_UIController:OnGuideAction(ActionName)
  if self.GuideParams == nil or self.GuideParams.Params[1] ~= ActionName then
    return
  end
  self.GuideParams.Callback()
end

function SM_Common_UIController:OnUIControllerFunctionDeActive(Params)
  self:CloseWidget("UMG_MainUIController")
  local LayoutManager = self:GetSubModuleSystem("LayoutManagerV2")
  if LayoutManager then
    LayoutManager:OnLayoutManagerDeActive(Params)
  end
  self.Delegate_OnMainUIDeActive:Broadcast()
end

function SM_Common_UIController:OnUIControllerFunctionUpdate(Params, Reason)
  local LayoutManager = self:GetSubModuleSystem("LayoutManagerV2")
  if LayoutManager then
    LayoutManager:OnLayoutManagerUpdate(Params, Reason)
  end
end

function SM_Common_UIController:OnUIControllerFunctionSwitchStart(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong)
  self.SwitcherHandle = SwitcherHandle
end

function SM_Common_UIController:OnUIControllerFunctionSwitchFinish(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result)
  self.SwitcherHandle = nil
end

function SM_Common_UIController:GetCountdownController(Tag, RedTime)
  local CountdownSystem = self:GetSubModuleSystem("Countdown")
  if CountdownSystem then
    return CountdownSystem:GetCountdownController(Tag, RedTime)
  end
end

function SM_Common_UIController:GetTraceInfoController(Tag, ...)
  local TraceInfoSystem = self:GetSubModuleSystem("TraceInfo")
  if TraceInfoSystem then
    return TraceInfoSystem:GetTraceInfoController(Tag, ...)
  end
end

function SM_Common_UIController:GetOperationTipController(Tag)
  local OperationTipSystem = self:GetSubModuleSystem("OperationTip")
  if OperationTipSystem then
    return OperationTipSystem:GetOperationTipController(Tag)
  end
end

function SM_Common_UIController:AddWidgetToHUD(WidgetBP, OverlayName, HorAlignment, VerAlignment)
  local LayoutManager = self:GetSubModuleSystem("LayoutManagerV2")
  if LayoutManager then
    return LayoutManager:AddWidgetToHUD(WidgetBP, OverlayName, HorAlignment, VerAlignment)
  end
end

function SM_Common_UIController:RemoveWidgetFromHUDByHandle(Handle)
  local LayoutManager = self:GetSubModuleSystem("LayoutManagerV2")
  if LayoutManager then
    LayoutManager:RemoveWidgetFromHUDByHandle(Handle)
  end
end

function SM_Common_UIController:ShowHeadListByBannedList(BannedList)
  if not self:GetViewModel() then
    return
  end
  local c_UMG_MainHeadList = self:GetViewModel():GetWidgetLuaObject("UMG_MainHeadList")
  if not c_UMG_MainHeadList then
    return
  end
  c_UMG_MainHeadList:ShowHeadListByBannedList(BannedList)
end

function SM_Common_UIController:PlayMainUIControllerAnim(AnimName)
  if not self:GetViewModel() then
    return
  end
  local MainUICtrlWidget = self:GetViewModel():GetWidgetBlueprintObject("UMG_MainUIController")
  if not MainUICtrlWidget then
    _SP.Logger.LogWarn(string.format("SM_Common_UIController:PlayHUDAnim MainUICtrlWidget is nil"))
    return
  end
  MainUICtrlWidget:PlayAnimation(MainUICtrlWidget[AnimName])
end

function SM_Common_UIController:RegisterOnQuickTouchScreen(LuaObject, Callback, ...)
  return self.MultiDelegate_OnQuickTouch:Register(LuaObject, Callback, ...)
end

function SM_Common_UIController:UnRegisterOnQuickTouchScreen(Handle)
  self.MultiDelegate_OnQuickTouch:UnRegister(Handle)
end

function SM_Common_UIController:UpdateOperationEntryList(InOperationEntryList)
  local OperationTipSystem = self:GetSubModuleSystem("OperationTip")
  if OperationTipSystem then
    OperationTipSystem:UpdateOperationEntryList(InOperationEntryList)
  end
end

function SM_Common_UIController:SetHUDBySystemFunctionGroup(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, IsCritical, CustomPriority)
  local LayoutManager = self:GetSubModuleSystem("LayoutManagerV2")
  if not LayoutManager then
    _SP.Logger.LogError("SM_Common_UIController:SetHUDBySystemFunctionGroup LayoutManager not found")
    return nil
  end
  return LayoutManager:SetHUDBySystemFunctionGroup(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, IsCritical, CustomPriority)
end

function SM_Common_UIController:DisableHUDSystemFunctionGroup(Handle)
  local LayoutManager = self:GetSubModuleSystem("LayoutManagerV2")
  if not LayoutManager then
    _SP.Logger.LogError("SM_Common_UIController:DisableHUDSystemFunctionGroup LayoutManager not found")
    return false
  end
  return LayoutManager:DisableHUDSystemFunctionGroup(Handle)
end

function SM_Common_UIController:EnterPause(PauseType)
  if PauseType and self.SubModuleConfig.PauseTickSystemNameMap and self.SubModuleConfig.PauseTickSystemNameMap[PauseType] then
    for _, SystemName in ipairs(self.SubModuleConfig.PauseTickSystemNameMap[PauseType]) do
      local System = self:GetSubModuleSystem(SystemName)
      if System and System.bCoreTick ~= nil then
        System.bCoreTick = false
        if "SpecialMove" == SystemName then
          _SP.Logger.LogFormat("[HookUIDebug] EnterPause System=%s PauseType=%s CoreTick=%s HasValid=%s", tostring(System), tostring(PauseType), tostring(System.bCoreTick), tostring(System.bHasValidHook))
        end
      end
    end
  end
  local ViewModel = self:GetViewModel()
  if PauseType and self.SubModuleConfig.PauseTickControllerNameMap and self.SubModuleConfig.PauseTickControllerNameMap[PauseType] and ViewModel then
    for _, ControllerName in ipairs(self.SubModuleConfig.PauseTickControllerNameMap[PauseType]) do
      local Controller = ViewModel:GetWidgetLuaObject(ControllerName)
      if Controller and Controller.bCoreTick ~= nil then
        Controller.bCoreTick = false
      end
    end
  end
end

function SM_Common_UIController:ExitPause(PauseType)
  if PauseType and self.SubModuleConfig.PauseTickSystemNameMap and self.SubModuleConfig.PauseTickSystemNameMap[PauseType] then
    for _, SystemName in ipairs(self.SubModuleConfig.PauseTickSystemNameMap[PauseType]) do
      local System = self:GetSubModuleSystem(SystemName)
      if System and System.bCoreTick ~= nil then
        System.bCoreTick = true
        if "SpecialMove" == SystemName then
          _SP.Logger.LogFormat("[HookUIDebug] ExitPause System=%s PauseType=%s CoreTick=%s HasValid=%s", tostring(System), tostring(PauseType), tostring(System.bCoreTick), tostring(System.bHasValidHook))
        end
      end
    end
  end
  local ViewModel = self:GetViewModel()
  if PauseType and self.SubModuleConfig.PauseTickControllerNameMap and self.SubModuleConfig.PauseTickControllerNameMap[PauseType] and ViewModel then
    for _, ControllerName in ipairs(self.SubModuleConfig.PauseTickControllerNameMap[PauseType]) do
      local Controller = ViewModel:GetWidgetLuaObject(ControllerName)
      if Controller and Controller.bCoreTick ~= nil then
        Controller.bCoreTick = true
      end
    end
  end
end

return SM_Common_UIController
