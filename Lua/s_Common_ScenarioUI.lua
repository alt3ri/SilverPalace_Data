local s_Common_ScenarioUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DragStrategyRegistry = require("Module/CommonSubModule/SubModule_Scenario/Controller/DragStrategy/DragStrategyRegistry")

local function UsesScenarioPanelCursor(ScenarioType)
  local ScenarioTypes = _SP.DataManager.DataEnumTypeConfig.ScenarioType
  return ScenarioType <= ScenarioTypes.C or ScenarioType == ScenarioTypes.E1 or ScenarioType == ScenarioTypes.G
end

local function CopyScenarioPOVTrackPointParam(SourceParam)
  if type(SourceParam) ~= "table" then
    return SourceParam
  end
  local ParamCopy = {}
  for Key, Value in pairs(SourceParam) do
    if "ParentCrosshairPanel" ~= Key then
      ParamCopy[Key] = Value
    end
  end
  return ParamCopy
end

function s_Common_ScenarioUI:OnConstruct()
  _SP.Logger.Log("============>s_Common_ScenarioUI:OnConstruct")
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_ScenarioUMGTable, nil, nil)
  self.OnShowOneLine = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnShowOptions = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHideCurrentLine = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSkipCurScenario = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnContinueCurScenario = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SummaryPopupStateChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ReviewOpenStateChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.NodeProtectStateChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnClickedChangedTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.OnClickedChangedTimer:Bind(self, self.OnSetClickedChanged)
  self.NodeProtectTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.NodeProtectTimer:Bind(self, self.OnNodeProtectTimeEnd)
  self.OnShowSkipBtnEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAutoBtnClickedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnReviewBtnClickedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnNextLineCanClick = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnNextLineClickedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPreCurrentNodeStartEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnQTEStateChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnQTESkipEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnQTETimeOutNodeOpenedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnQTEPrepareSeekNodeOpenedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.hideSkipTime = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "HideSkipBtnTime"))
  self.DefaultProtectTime = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "DefaultProtectTime"))
  self.isShowOption = false
  self.curUIStyle = {}
  self.ScenarioUIEnabled = {}
  self.DynamicSkipBlockOwners = {}
  self.nowScenarioType = -1
  self.CurrentScenarioIsSkip = false
  self.bIsSkipPopWindowOpened = false
  self.bIsSummaryPopupOpened = false
  self.bIsReviewOpened = false
  self.ReviewPausePlayer = nil
  self.bNodeProtected = false
  self.bIsInQTE = false
  self.ScenarioMouseCursorState = {}
  self.LastAppliedMouseCursorState = nil
  self.ActiveCrosshairPanel = nil
  self.ScenarioPOVRandomGroupMap = {}
  self.mouseDisplayTime = 2
  self.ScenarioHistoryAudioID = 0
  self.AudioIdTab = {
    14042,
    14360,
    14359,
    14358,
    14338,
    14337,
    30083,
    30183,
    30015,
    30188,
    30448,
    30449
  }
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
end

function s_Common_ScenarioUI:PushDynamicSkipBlock(Owner)
  if nil == Owner then
    return
  end
  local bWasBlocked = nil ~= next(self.DynamicSkipBlockOwners)
  self.DynamicSkipBlockOwners[Owner] = true
  if not bWasBlocked then
    local ScenarioDialogue = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_Dialogue") or self:GetScenarioDialogue(self.nowScenarioType)
    if ScenarioDialogue and ScenarioDialogue.SetDynamicSkipBlocked then
      ScenarioDialogue:SetDynamicSkipBlocked(true)
    end
  end
end

function s_Common_ScenarioUI:PopDynamicSkipBlock(Owner)
  if nil == Owner then
    return
  end
  self.DynamicSkipBlockOwners[Owner] = nil
  if nil == next(self.DynamicSkipBlockOwners) then
    local ScenarioDialogue = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_Dialogue") or self:GetScenarioDialogue(self.nowScenarioType)
    if ScenarioDialogue and ScenarioDialogue.SetDynamicSkipBlocked then
      ScenarioDialogue:SetDynamicSkipBlocked(false)
    end
  end
end

function s_Common_ScenarioUI:IsDynamicSkipBlocked()
  return next(self.DynamicSkipBlockOwners) ~= nil
end

function s_Common_ScenarioUI:OnInitialize()
  self.GlobalTimeModule = self.ParentSubModule.MainModule:GetSubModule("GlobalTime")
  self.ApplicationDeactive = _SP.ApplicationStateSystem:IsDeactive()
  self.deactiveID = _SP.ApplicationStateSystem:RegisterApplicationWillDeactive(self, self.OnDeactive)
  self.reactiveID = _SP.ApplicationStateSystem:RegisterApplicationHasReactive(self, self.OnReactive)
end

function s_Common_ScenarioUI:SetScenarioAutoPlayButtonAudioMuted(bMuted)
  local bEnableMute = true == bMuted
  if UE.USPUIFunctionLibrary and UE.USPUIFunctionLibrary.SetScenarioAutoPlayButtonAudioMuted then
    UE.USPUIFunctionLibrary.SetScenarioAutoPlayButtonAudioMuted(bEnableMute)
  end
end

function s_Common_ScenarioUI:OnUnInitialize()
  self:SetScenarioAutoPlayButtonAudioMuted(false)
  self:CloseScenarioReview()
  if self.PlayerContentTimer then
    self.PlayerContentTimer:UnBind()
    self.PlayerContentTimer:Reset()
    self.PlayerContentTimer = nil
  end
  if nil ~= self.returnStaminaRecovereTimer then
    self.returnStaminaRecovereTimer:UnBind()
    self.returnStaminaRecovereTimer:Reset()
    self.returnStaminaRecovereTimer = nil
  end
  self.ActiveCrosshairPanel = nil
  self.ScenarioPOVRandomGroupMap = nil
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
  if self.deactiveID then
    _SP.ApplicationStateSystem:UnRegisterApplicationWillDeactive(self.deactiveID)
    self.deactiveID = nil
  end
  if self.reactiveID then
    _SP.ApplicationStateSystem:UnRegisterApplicationHasReactive(self.reactiveID)
    self.reactiveID = nil
  end
  self.PendingReactiveCursorRestore = nil
end

function s_Common_ScenarioUI:OnDeactive()
  _SP.Logger.Log("s_Common_ScenarioUI:OnDeactive")
  self.ApplicationDeactive = true
  self.PendingReactiveCursorRestore = nil
end

function s_Common_ScenarioUI:OnReactive()
  _SP.Logger.Log("s_Common_ScenarioUI:OnReactive")
  self.ApplicationDeactive = false
  if self:HasCursorOwningPanel() and not self:GetLastMouseCursorState() then
    local Pending = {}
    local MyPC = UE.UGameplayStatics.GetPlayerController(_SP.GetWorld(), 0)
    if MyPC then
      local bInViewport, X, Y = MyPC:GetMousePosition()
      if bInViewport then
        Pending.X, Pending.Y = X, Y
      end
    end
    self.PendingReactiveCursorRestore = Pending
  end
end

function s_Common_ScenarioUI:ResetOnlyScenarioState()
  self:CloseScenarioReview()
  if self.OnClickedChangedTimer and self.OnClickedChangedTimer:IsStart() then
    self.OnClickedChangedTimer:Reset()
  end
  if self.NodeProtectTimer and self.NodeProtectTimer:IsStart() then
    self.NodeProtectTimer:Reset()
  end
  self.isShowOption = false
  self.CurrentScenarioIsSkip = false
  self.bIsSkipPopWindowOpened = false
  self.bIsSummaryPopupOpened = false
  local bWasNodeProtected = self.bNodeProtected == true
  self.bNodeProtected = false
  self.bIsInQTE = false
  self.DynamicSkipBlockOwners = {}
  if bWasNodeProtected then
    self:NotifyNodeProtectStateChanged()
  end
end

function s_Common_ScenarioUI:SetScenarioUIEnabled(ScenarioInstanceID, bEnable)
  if nil == ScenarioInstanceID then
    return
  end
  local bPreviousEnabled = self:IsScenarioUIEnabled(ScenarioInstanceID)
  self.ScenarioUIEnabled[ScenarioInstanceID] = false ~= bEnable
  if bPreviousEnabled ~= self.ScenarioUIEnabled[ScenarioInstanceID] then
    _SP.Logger.LogWithGFrameNumber("s_Common_ScenarioUI:SetScenarioUIEnabled ScenarioInstanceID=%s Enabled=%s", tostring(ScenarioInstanceID), tostring(self.ScenarioUIEnabled[ScenarioInstanceID]))
  end
end

function s_Common_ScenarioUI:IsScenarioUIEnabled(ScenarioInstanceID)
  if nil == ScenarioInstanceID then
    return true
  end
  return self.ScenarioUIEnabled[ScenarioInstanceID] ~= false
end

function s_Common_ScenarioUI:ClearScenarioUIEnabled(ScenarioInstanceID)
  if nil ~= ScenarioInstanceID then
    if self.ScenarioUIEnabled[ScenarioInstanceID] == false then
      _SP.Logger.LogWithGFrameNumber("s_Common_ScenarioUI:ClearScenarioUIEnabled ScenarioInstanceID=%s DisabledStateCleared=true", tostring(ScenarioInstanceID))
    end
    self.ScenarioUIEnabled[ScenarioInstanceID] = nil
  end
end

function s_Common_ScenarioUI:OnSetClickedChanged()
  self:OnShowSkipTimer(false)
  self.OnShowSkipBtnEvent:Broadcast()
end

function s_Common_ScenarioUI:OnShowSkipBtn(isShow)
  self:OnShowSkipTimer(isShow)
end

function s_Common_ScenarioUI:OnShowSkipTimer(isShow)
  if isShow then
    if self.OnClickedChangedTimer then
      self.OnClickedChangedTimer:Start(false, self.hideSkipTime)
    end
  elseif self.OnClickedChangedTimer:IsStart() then
    self.OnClickedChangedTimer:Reset()
  end
end

function s_Common_ScenarioUI:OnNextLineClicked(isShowProtect)
  if isShowProtect then
    self.OnNextLineCanClick:Broadcast()
  elseif not self.bNodeProtected then
    self.OnNextLineClickedEvent:Broadcast()
  end
end

function s_Common_ScenarioUI:GetIsShowOption()
  return self.isShowOption
end

function s_Common_ScenarioUI:IsNodeProtected()
  return self.bNodeProtected == true
end

function s_Common_ScenarioUI:OnQTEStart()
  self.bIsInQTE = true
  self.OnQTEStateChangedEvent:Broadcast(true)
end

function s_Common_ScenarioUI:OnQTEEnd(QTENodeID, Param)
  local IsReviewPanelOpened = self:IsReviewOpened()
  if IsReviewPanelOpened then
    _SP.Logger.Log("s_Common_ScenarioUI:OnQTEEnd return:IsReviewOpened is true")
    return
  end
  self.bIsInQTE = false
  self.OnQTEStateChangedEvent:Broadcast(false, QTENodeID, Param)
end

function s_Common_ScenarioUI:ResetQTEStateOnScenarioEnd()
  _SP.Logger.Log("s_Common_ScenarioUI:ResetQTEStateOnScenarioEnd")
  self.bIsInQTE = false
end

function s_Common_ScenarioUI:IsInQTE()
  return self.bIsInQTE
end

function s_Common_ScenarioUI:OnQTESkip()
  self.OnQTESkipEvent:Broadcast()
end

function s_Common_ScenarioUI:SimulateQTEEnd()
end

function s_Common_ScenarioUI:StartSimulateTest()
end

function s_Common_ScenarioUI:RegisterQTESkipEvent(luaobject, callback, ...)
  return self.OnQTESkipEvent:Register(luaobject, callback, ...)
end

function s_Common_ScenarioUI:UnRegisterQTESkipEvent(bindId)
  self.OnQTESkipEvent:UnRegister(bindId)
end

function s_Common_ScenarioUI:RegisterQTEStateChangedEvent(luaobject, callback, ...)
  return self.OnQTEStateChangedEvent:Register(luaobject, callback, ...)
end

function s_Common_ScenarioUI:UnRegisterQTEStateChangedEvent(bindId)
  self.OnQTEStateChangedEvent:UnRegister(bindId)
end

function s_Common_ScenarioUI:RegisterQTETimeOutNodeOpenedEvent(luaobject, callback, ...)
  return self.OnQTETimeOutNodeOpenedEvent:Register(luaobject, callback, ...)
end

function s_Common_ScenarioUI:UnRegisterQTETimeOutNodeOpenedEvent(bindId)
  self.OnQTETimeOutNodeOpenedEvent:UnRegister(bindId)
end

function s_Common_ScenarioUI:RegisterQTEPrepareSeekNodeOpenedEvent(luaobject, callback, ...)
  return self.OnQTEPrepareSeekNodeOpenedEvent:Register(luaobject, callback, ...)
end

function s_Common_ScenarioUI:UnRegisterQTEPrepareSeekNodeOpenedEvent(bindId)
  self.OnQTEPrepareSeekNodeOpenedEvent:UnRegister(bindId)
end

function s_Common_ScenarioUI:RegisterOnNextLineClickedEvent(luaobject, callback, ...)
  return self.OnNextLineClickedEvent:Register(luaobject, callback, ...)
end

function s_Common_ScenarioUI:UnRegisterOnNextLineClickedEvent(bindId)
  self.OnNextLineClickedEvent:UnRegister(bindId)
end

function s_Common_ScenarioUI:RegisterOnPreCurrentNodeStartEvent(luaobject, callback, ...)
  return self.OnPreCurrentNodeStartEvent:Register(luaobject, callback, ...)
end

function s_Common_ScenarioUI:UnRegisterOnPreCurrentNodeStartEvent(bindId)
  self.OnPreCurrentNodeStartEvent:UnRegister(bindId)
end

function s_Common_ScenarioUI:OnPreCurrentNodeStart(param)
  self.OnPreCurrentNodeStartEvent:Broadcast(param)
end

function s_Common_ScenarioUI:RegisterOnNodeProtectStateChangedEvent(luaobject, callback, ...)
  return self.NodeProtectStateChangedEvent:Register(luaobject, callback, ...)
end

function s_Common_ScenarioUI:UnRegisterOnNodeProtectStateChangedEvent(bindId)
  self.NodeProtectStateChangedEvent:UnRegister(bindId)
end

function s_Common_ScenarioUI:NotifyNodeProtectStateChanged()
  self.NodeProtectStateChangedEvent:Broadcast(self:IsNodeProtected())
end

function s_Common_ScenarioUI:RegisterOnAutoBtnClickedEvent(luaobject, callback, ...)
  return self.OnAutoBtnClickedEvent:Register(luaobject, callback, ...)
end

function s_Common_ScenarioUI:UnRegisterOnAutoBtnClickedEvent(bindId)
  self.OnAutoBtnClickedEvent:UnRegister(bindId)
end

function s_Common_ScenarioUI:RegisterOnReviewBtnClickedEvent(luaobject, callback, ...)
  return self.OnReviewBtnClickedEvent:Register(luaobject, callback, ...)
end

function s_Common_ScenarioUI:UnRegisterOnReviewBtnClickedEvent(bindId)
  self.OnReviewBtnClickedEvent:UnRegister(bindId)
end

function s_Common_ScenarioUI:RegisterOnSkipCurScenarioEvent(luaobject, callback, ...)
  return self.OnSkipCurScenario:Register(luaobject, callback, ...)
end

function s_Common_ScenarioUI:UnRegisterOnSkipCurScenarioEvent(bindId)
  self.OnSkipCurScenario:UnRegister(bindId)
end

function s_Common_ScenarioUI:RegisterOnContinueCurScenarioEvent(luaobject, callback, ...)
  return self.OnContinueCurScenario:Register(luaobject, callback, ...)
end

function s_Common_ScenarioUI:UnRegisterOnContinueCurScenarioEvent(bindId)
  self.OnContinueCurScenario:UnRegister(bindId)
end

function s_Common_ScenarioUI:RegisterOnSummaryPopupStateChangedEvent(luaobject, callback, ...)
  return self.SummaryPopupStateChangedEvent:Register(luaobject, callback, ...)
end

function s_Common_ScenarioUI:UnRegisterOnSummaryPopupStateChangedEvent(bindId)
  self.SummaryPopupStateChangedEvent:UnRegister(bindId)
end

function s_Common_ScenarioUI:NotifySummaryPopupStateChanged(bIsOpened)
  self.bIsSummaryPopupOpened = true == bIsOpened
  self.SummaryPopupStateChangedEvent:Broadcast(self.bIsSummaryPopupOpened)
end

function s_Common_ScenarioUI:IsSummaryPopupOpened()
  return self.bIsSummaryPopupOpened == true
end

function s_Common_ScenarioUI:RegisterOnReviewOpenStateChangedEvent(luaobject, callback, ...)
  return self.ReviewOpenStateChangedEvent:Register(luaobject, callback, ...)
end

function s_Common_ScenarioUI:UnRegisterOnReviewOpenStateChangedEvent(bindId)
  self.ReviewOpenStateChangedEvent:UnRegister(bindId)
end

function s_Common_ScenarioUI:NotifyReviewOpenStateChanged(bIsOpened)
  self.bIsReviewOpened = true == bIsOpened
  self.ReviewOpenStateChangedEvent:Broadcast(self.bIsReviewOpened)
end

function s_Common_ScenarioUI:IsReviewOpened()
  return self.bIsReviewOpened == true
end

function s_Common_ScenarioUI:OnAutoBtnIsClicked(IsClicked)
  self.OnAutoBtnClickedEvent:Broadcast(IsClicked)
end

function s_Common_ScenarioUI:OnSkipCurScenarioClick()
  self.CurrentScenarioIsSkip = true
  self.OnSkipCurScenario:Broadcast()
end

function s_Common_ScenarioUI:OnContinueCurScenarioClick()
  self.CurrentScenarioIsSkip = false
  self.OnContinueCurScenario:Broadcast()
end

function s_Common_ScenarioUI:OnReviewBtnClicked()
  if not self:GetReviewPlayer() then
    return false
  end
  self.OnReviewBtnClickedEvent:Broadcast()
  return true
end

function s_Common_ScenarioUI:OnCoreTick(deltaTime)
  if self.GlobalTimeModule then
    deltaTime = deltaTime * self.GlobalTimeModule:QueryCurrentDilationValue()
  end
  if self.OnClickedChangedTimer and self.OnClickedChangedTimer:IsStart() then
    self.OnClickedChangedTimer:TickEvent(deltaTime)
  end
  if self.NodeProtectTimer and self.NodeProtectTimer:IsStart() then
    self.NodeProtectTimer:TickEvent(deltaTime)
  end
  if self.PlayerContentTimer and self.PlayerContentTimer:IsStart() then
    self.PlayerContentTimer:TickEvent(deltaTime)
  end
  self:UpdateMouseCursor()
end

function s_Common_ScenarioUI:RestartMouseCursorHideCountdown()
  if not self.inputSys then
    self.inputSys = _SP.ModuleManager.CurrentModule.SubModules.InputSystem.SubSystems.InputSystem
  end
  local LocationX, LocationY = self.inputSys:GetMouseInputStateInfo()
  self.lastMouseMovedX = LocationX
  self.lastMouseMovedY = LocationY
  self.lastMouseMovedTime = os.clock()
end

function s_Common_ScenarioUI:HasCursorOwningPanel()
  for ScenarioType in pairs(self.curUIStyle) do
    if UsesScenarioPanelCursor(ScenarioType) then
      return true
    end
  end
  return false
end

function s_Common_ScenarioUI:TryRestoreMouseCursorAfterReactive(Pending)
  if not self:HasCursorOwningPanel() or self:GetLastMouseCursorState() or self:IsMouseCursorPOVState() or self:GetSkipUIOpenState() or self.bIsReviewOpened or self.bIsSummaryPopupOpened then
    self.PendingReactiveCursorRestore = nil
    return
  end
  local MyPC = UE.UGameplayStatics.GetPlayerController(_SP.GetWorld(), 0)
  if not MyPC then
    return
  end
  local bInViewport, X, Y = MyPC:GetMousePosition()
  if not bInViewport then
    Pending.X, Pending.Y = nil, nil
    return
  end
  if X == Pending.X and Y == Pending.Y then
    return
  end
  self.PendingReactiveCursorRestore = nil
  self:UpdateMouseCursorState("s_Common_ScenarioUI", true, true)
  if self:GetLastMouseCursorState() then
    local targetWidget = self:GetQTEControllerWidget()
    if targetWidget then
      local _, center = self:GetMouseShowArea(targetWidget)
      X, Y = center.CenterX, center.CenterY
    end
    MyPC:SetMouseLocation(math.ceil(X), math.ceil(Y))
    self:RestartMouseCursorHideCountdown()
  end
end

function s_Common_ScenarioUI:UpdateMouseCursor()
  if self.PendingReactiveCursorRestore then
    self:TryRestoreMouseCursorAfterReactive(self.PendingReactiveCursorRestore)
  end
  if not self.lastMouseMovedTime then
    return
  end
  if not self.inputSys then
    self.inputSys = _SP.ModuleManager.CurrentModule.SubModules.InputSystem.SubSystems.InputSystem
  end
  local LocationX, LocationY = self.inputSys:GetMouseInputStateInfo()
  if LocationX ~= self.lastMouseMovedX or LocationY ~= self.lastMouseMovedY then
    self.lastMouseMovedX = LocationX
    self.lastMouseMovedY = LocationY
    self.lastMouseMovedTime = os.clock()
    return
  end
  if os.clock() - self.lastMouseMovedTime < self.mouseDisplayTime then
    return
  end
  if self:IsMouseCursorPOVState() then
    return
  end
  local ReviewMain = self.ViewModel:GetWidgetLuaObject("UMG_Scenario_Review_Main")
  if ReviewMain and ReviewMain.bIsShow then
    return
  end
  if self.ApplicationDeactive then
    return
  end
  if self:GetSkipUIOpenState() then
    self.lastMouseMovedTime = os.clock()
    return
  end
  local Pc = UE.UGameplayStatics.GetPlayerController(_SP.GetWorld(), 0)
  if Pc then
    local bIsInViewport = Pc:GetMousePosition()
    if not bIsInViewport then
      return
    end
  end
  self.lastMouseMovedTime = nil
  if not self:GetQTEControllerWidget() then
    self:UpdateMouseCursorState("s_Common_ScenarioUI", true, false)
    return
  end
  if not Pc then
    self.lastMouseMovedTime = os.clock()
    return
  end
  if not self:IsMouseInActiveArea(self.lastMouseMovedX, self.lastMouseMovedY) then
    self:UpdateMouseCursorState("s_Common_ScenarioUI", true, false)
  else
    self.lastMouseMovedTime = os.clock()
  end
end

function s_Common_ScenarioUI:HidePOVStateCursor()
  if self:IsMouseCursorPOVState() and self.lastMouseMovedTime then
    _SP.UIManager.UIMouseCursorManager:LoadMouseCursorStyleByTag("MouseCursorPOVState", _SP.DataManager.DataEnumTypeConfig.ESoftMouseCursorStyle.EmptyCursor)
    self.LoadEmptyCursor = true
  end
end

function s_Common_ScenarioUI:ShowPOVStateCursor()
  if self:IsMouseCursorPOVState() and self.lastMouseMovedTime then
    _SP.UIManager.UIMouseCursorManager:ResetMouseCursorStyle()
    if self.LoadEmptyCursor then
      self.LoadEmptyCursor = false
      _SP.UIManager.UIMouseCursorManager:ReleaseAllMouseCursorWidgetByTag("MouseCursorPOVState")
    end
  end
end

function s_Common_ScenarioUI:IsMouseInActiveArea(MouseMovedX, MouseMovedY)
  if not MouseMovedX or not MouseMovedY then
    return false
  end
  local targetWidget = self:GetQTEControllerWidget()
  if targetWidget then
    local area = self:GetMouseShowArea(targetWidget)
    if MouseMovedX > area.XMin and MouseMovedX < area.XMax and MouseMovedY > area.YMin and MouseMovedY < area.YMax then
      return true
    end
  end
  return false
end

local ZeroFVector2D = UE.FVector2D(0, 0)
local ViewportPosition = UE.FVector2D(0, 0)
local PixelPosition = UE.FVector2D(0, 0)
local MouseShowArea = {}
local MouseShowAreaCenter = {}

function s_Common_ScenarioUI:GetMouseShowArea(widget)
  if not widget then
    MouseShowArea.XMin = 0
    MouseShowArea.XMax = 0
    MouseShowArea.YMin = 0
    MouseShowArea.YMax = 0
    MouseShowAreaCenter.CenterX = 0
    MouseShowAreaCenter.CenterY = 0
    return MouseShowArea, MouseShowAreaCenter
  end
  ZeroFVector2D.X = 0
  ZeroFVector2D.Y = 0
  ViewportPosition.X = 0
  ViewportPosition.Y = 0
  PixelPosition.X = 0
  PixelPosition.Y = 0
  local CrosshairGeometry = widget:GetCachedGeometry()
  UE.USlateBlueprintLibrary.LocalToViewport(_SP.GetWorld(), CrosshairGeometry, ZeroFVector2D, PixelPosition, ViewportPosition)
  local posX, posY = PixelPosition.X, PixelPosition.Y
  local sizeX, sizeY = UE.USPUIFunctionLibrary.GetGeometrySize(widget, 0, 0)
  local DPIScale = UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  sizeX = sizeX * DPIScale
  sizeY = sizeY * DPIScale
  MouseShowArea.XMin = posX
  MouseShowArea.XMax = posX + sizeX
  MouseShowArea.YMin = posY
  MouseShowArea.YMax = posY + sizeY
  MouseShowAreaCenter.CenterX = posX + sizeX / 2
  MouseShowAreaCenter.CenterY = posY + sizeY / 2
  return MouseShowArea, MouseShowAreaCenter
end

function s_Common_ScenarioUI:SyncScenarioUILayout(WidgetName, ScenarioInstanceID)
  local Controller = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(WidgetName)
  if not Controller or not Controller.SetScenarioUILayout then
    return
  end
  local ScenarioSys = self.ParentSubModule.SubSystems.ScenarioSys
  local Player = ScenarioSys and ScenarioSys.Players and ScenarioSys.Players[ScenarioInstanceID]
  local Layout = Player and Player.GetScenarioUILayout and Player:GetScenarioUILayout() or nil
  Controller:SetScenarioUILayout(Layout)
end

function s_Common_ScenarioUI:ShowOneLine(line, ScenarioInstanceID)
  if not self:IsScenarioUIEnabled(ScenarioInstanceID) then
    return false
  end
  if self:_ShowOverlayLine(line, ScenarioInstanceID) then
    return true
  end
  local scenarioUMGTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ScenarioUMGTable)
  local ScenarioSys = ScenarioInstanceID and self:GetSubModuleOtherSystem("ScenarioSys")
  local LineType = ScenarioSys and ScenarioInstanceID and ScenarioSys:GetScenarioType(ScenarioInstanceID) or self.nowScenarioType
  if line then
    local bLayoutSynced = false
    if line.UIStyle and LineType and line.UIStyle ~= self.curUIStyle[LineType] then
      if scenarioUMGTable and scenarioUMGTable[line.UIStyle] then
        if self.curUIStyle[LineType] and scenarioUMGTable[self.curUIStyle[LineType]] then
          self.ParentSubModule:GetViewModel():CloseWidget(scenarioUMGTable[self.curUIStyle[LineType]].UIName)
        end
        self:SyncScenarioUILayout(scenarioUMGTable[line.UIStyle].UIName, ScenarioInstanceID)
        bLayoutSynced = true
        self.ParentSubModule:GetViewModel():OpenWidget(scenarioUMGTable[line.UIStyle].UIName)
        self.curUIStyle[LineType] = line.UIStyle
      else
        _SP.Logger.Log("s_Common_ScenarioUI:ShowOneLine, scenarioUMGTable or scenarioUMGTable[line.UIStyle] is nil UIStyle:" .. line.UIStyle)
      end
    end
    local SelectedUIStyle = self.curUIStyle[LineType]
    local UIConfig = scenarioUMGTable and SelectedUIStyle and scenarioUMGTable[SelectedUIStyle]
    if UIConfig and not bLayoutSynced then
      self:SyncScenarioUILayout(UIConfig.UIName, ScenarioInstanceID)
    end
    if line.text then
      _SP.Logger.Log("==============>s_Common_ScenarioUI ShowOneLine:" .. line.speaker .. ":" .. line.text)
      self.OnShowOneLine:Broadcast(line)
      return true
    end
  end
  return false
end

function s_Common_ScenarioUI:_ShowOverlayLine(line, ScenarioInstanceID)
  local ScenarioSys = self:GetSubModuleOtherSystem("ScenarioSys")
  local FOverlay = ScenarioSys and ScenarioSys.OnlyPlayingPlayerF
  if not (line and line.text and ScenarioInstanceID and FOverlay and FOverlay.PlayerParams) or not FOverlay.PlayerParams.bFromLightWeightPlay then
    return false
  end
  local LineType = ScenarioSys:GetScenarioType(ScenarioInstanceID)
  if line.UIStyle and LineType and line.UIStyle ~= self.curUIStyle[LineType] then
    local UMGTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ScenarioUMGTable)
    local Config = UMGTable and UMGTable[line.UIStyle]
    if Config then
      if self.curUIStyle[LineType] and UMGTable[self.curUIStyle[LineType]] then
        self.ParentSubModule:GetViewModel():CloseWidget(UMGTable[self.curUIStyle[LineType]].UIName)
      end
      self:SyncScenarioUILayout(Config.UIName, ScenarioInstanceID)
      self.ParentSubModule:GetViewModel():OpenWidget(Config.UIName)
      self.curUIStyle[LineType] = line.UIStyle
    end
  end
  local Dialogue = LineType and self:GetScenarioDialogue(LineType)
  if not Dialogue or not Dialogue.ShowLine then
    return false
  end
  Dialogue:ShowLine(line.text, line.LineID, line.ContentTime, line.ContentTimeScale)
  if Dialogue.ShowSpeaker then
    Dialogue:ShowSpeaker(line.speaker, line.LineID)
  end
  return true
end

function s_Common_ScenarioUI:HideCurrentLine(id)
  self.OnHideCurrentLine:Broadcast(id)
end

function s_Common_ScenarioUI:SetPlayerContentTimer(contentTime)
  self:ResetPlayerContentTimer()
  if contentTime and contentTime > 0 then
    if not self.PlayerContentTimer then
      self.PlayerContentTimer = _SP.DeclarationUtil.LuaTimerEvent()
      self.PlayerContentTimer:Bind(self, self.HideCurrentLine)
    end
    self.PlayerContentTimer:Start(false, contentTime)
  else
    _SP.Logger.LogWarn("s_Common_ScenarioUI:SetPlayerContentTimer:contentTime == 0.")
  end
end

function s_Common_ScenarioUI:ResetPlayerContentTimer()
  if self.PlayerContentTimer then
    self.PlayerContentTimer:Reset()
  end
end

function s_Common_ScenarioUI:SetPlayerContentTimerPause(pause)
  if self.PlayerContentTimer and self.PlayerContentTimer:IsStart() then
    if pause then
      self.PlayerContentTimer:Pause()
    else
      self.PlayerContentTimer:Continue()
    end
  end
end

function s_Common_ScenarioUI:SetSkipState(CanSkip, UIStyle, bKeepVisibleWhenDisabled)
  if not UIStyle then
    return
  end
  local scenarioUMGTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ScenarioUMGTable)
  if not scenarioUMGTable then
    return
  end
  local scenarioDialogue = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(scenarioUMGTable[UIStyle].UIName)
  if not (scenarioDialogue and scenarioDialogue.SetSkipState) or type(scenarioDialogue.SetSkipState) ~= "function" then
    return
  end
  scenarioDialogue:SetSkipState(CanSkip, bKeepVisibleWhenDisabled)
  if self:IsDynamicSkipBlocked() and scenarioDialogue.SetDynamicSkipBlocked then
    scenarioDialogue:SetDynamicSkipBlocked(true)
  end
end

function s_Common_ScenarioUI:NotifyCrosshairVisible(bShow)
  if nil == bShow then
    _SP.Logger.LogWarn("s_Common_ScenarioUI:NotifyCrosshairVisible bShow is nil")
    return
  end
  local scenarioDialogue = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_Dialogue")
  if not (scenarioDialogue and scenarioDialogue.NotifyCrosshairVisible) or type(scenarioDialogue.NotifyCrosshairVisible) ~= "function" then
    _SP.Logger.LogWarn("s_Common_ScenarioUI:NotifyCrosshairVisible scenarioDialogue is nil or NotifyCrosshairVisible is nil")
    return
  end
  scenarioDialogue:NotifyCrosshairVisible(bShow)
end

function s_Common_ScenarioUI:GetSkipState(UIStyle)
  if not UIStyle then
    return true
  end
  local scenarioUMGTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ScenarioUMGTable)
  if not scenarioUMGTable or not scenarioUMGTable[UIStyle] then
    return true
  end
  local scenarioDialogue = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(scenarioUMGTable[UIStyle].UIName)
  if not (scenarioDialogue and scenarioDialogue.SetSkipState) or type(scenarioDialogue.SetSkipState) ~= "function" then
    return true
  end
  return scenarioDialogue.canSkip
end

function s_Common_ScenarioUI:GetScenarioDialogue(scenarioType)
  local scenarioUMGTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ScenarioUMGTable)
  if not scenarioUMGTable or not self.curUIStyle[scenarioType] then
    return nil
  end
  local UIStyle = self.curUIStyle[scenarioType]
  if not scenarioUMGTable[UIStyle] then
    return nil
  end
  local UIName = scenarioUMGTable[UIStyle].UIName
  local scenarioDialogue = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(UIName)
  return scenarioDialogue
end

function s_Common_ScenarioUI:SetDialogueHypertextVisible(bVisible)
  local ViewModel = self.ParentSubModule:GetViewModel()
  local ScenarioDialogue = ViewModel and ViewModel:GetWidgetLuaObject("UMG_Scenario_Dialogue")
  if not (ScenarioDialogue and ScenarioDialogue.WidgetBP) or not ScenarioDialogue.WidgetBP:IsValid() then
    _SP.Logger.Log("s_Common_ScenarioUI:SetDialogueHypertextVisible - Dialogue widget is unavailable")
    return
  end
  local Visibility = bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden
  local HypertextWidget = ScenarioDialogue.WidgetBP.SPRichTextBlock_Hypertext
  if HypertextWidget and HypertextWidget:IsValid() then
    HypertextWidget:SetVisibility(Visibility)
  else
    _SP.Logger.Log("s_Common_ScenarioUI:SetDialogueHypertextVisible - Dialogue hypertext is unavailable")
  end
  local NameWidget = ScenarioDialogue.WidgetBP.Name
  if NameWidget and NameWidget:IsValid() then
    NameWidget:SetVisibility(Visibility)
  else
    _SP.Logger.Log("s_Common_ScenarioUI:SetDialogueHypertextVisible - Dialogue name is unavailable")
  end
end

function s_Common_ScenarioUI:EnableDrag(scenarioType, dragStrategyType, context)
  if dragStrategyType ~= DragStrategyRegistry.DragStrategyEnum.C_POV_UIInput_Camera then
    local ScenarioSys = self:GetSubModuleOtherSystem("ScenarioSys")
    if ScenarioSys then
      local Player = ScenarioSys.OnlyPlayingPlayer
      if Player and Player:GetDisableDragPivotCamera() == true then
        _SP.Logger.Log("==============>s_Common_ScenarioUI EnableDrag: DisableDragCamera scenarioType" .. tostring(scenarioType))
        local ScenarioPlayerManager = Player:GetScenarioPlayerManager()
        if ScenarioPlayerManager then
          ScenarioPlayerManager:SetPlayerZoomInputActive(Player.ScenarioInstanceID, false)
        end
        return
      end
    end
  end
  local strategyClass = DragStrategyRegistry:GetStrategyClass(dragStrategyType)
  if nil == strategyClass then
    _SP.Logger.LogWarn("s_Common_ScenarioUI:EnableDrag no strategy for type: " .. tostring(dragStrategyType))
    return
  end
  self.POVDragStrategyType = dragStrategyType == DragStrategyRegistry.DragStrategyEnum.C_POV_UIInput_Camera
  local scenarioDialogue = self:GetScenarioDialogue(scenarioType)
  if nil ~= scenarioDialogue and nil ~= scenarioDialogue.RegDrag then
    scenarioDialogue:RegDrag(strategyClass, context)
  end
end

function s_Common_ScenarioUI:DisableDrag()
  if self.nowScenarioType == nil then
    return
  end
  self.POVDragStrategyType = false
  self:SetPOVUIHiddenByFOV(false)
  local scenarioDialogue = self:GetScenarioDialogue(self.nowScenarioType)
  if nil ~= scenarioDialogue and nil ~= scenarioDialogue.RegDrag then
    scenarioDialogue:UnRegDrag(false)
  end
end

function s_Common_ScenarioUI:CheckEnablePhoto()
  local ScenarioDialogue = self.ViewModel:GetWidgetLuaObject("UMG_Scenario_Dialogue")
  if not ScenarioDialogue then
    return
  end
  local RomanticDate = self:GetOtherSubModule("RomanticDate")
  if RomanticDate then
    local bInRomanticDate = RomanticDate:GetRomanticDateFlowState() > 0
    local bInRomanticDateInteraction = RomanticDate:GetRomanticDateInteractionType() > _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType.HoldHand
    if bInRomanticDate and bInRomanticDateInteraction then
      ScenarioDialogue:SetPhotoVisibility(true)
      self.PhotoObserveHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.PhotoUI)
      if self.PhotoObserveHandle then
        self.PhotoObserveActiveBindID = self.PhotoObserveHandle:RegisterOnSystemFunctionActive(self, self.OnPhotoActive)
        self.PhotoObserveDeActiveBindID = self.PhotoObserveHandle:RegisterOnSystemFunctionDeActive(self, self.OnPhotoDeActive)
      end
      return
    end
  end
  ScenarioDialogue:SetPhotoVisibility(false)
end

function s_Common_ScenarioUI:HandlePhotoClose()
  local PhotoUIModule = self.ParentSubModule:GetOtherSubModule("PhotoUI")
  if PhotoUIModule then
    PhotoUIModule:TryExitSystem()
  end
  if self.PhotoObserveHandle then
    if self.PhotoObserveActiveBindID then
      self.PhotoObserveHandle:UnRegisterOnSystemFunctionActive(self.PhotoObserveActiveBindID)
      self.PhotoObserveActiveBindID = nil
    end
    if self.PhotoObserveDeActiveBindID then
      self.PhotoObserveHandle:UnRegisterOnSystemFunctionDeActive(self.PhotoObserveDeActiveBindID)
      self.PhotoObserveDeActiveBindID = nil
    end
    self.PhotoObserveHandle = nil
  end
end

function s_Common_ScenarioUI:OnPhotoActive()
  _SP.Logger.LogWithGFrameNumber("s_Common_ScenarioUI:OnPhotoActive CloseWidget=UMG_Scenario_Dialogue")
  self.ViewModel:CloseWidget("UMG_Scenario_Dialogue")
end

function s_Common_ScenarioUI:OnPhotoDeActive()
  _SP.Logger.LogWithGFrameNumber("s_Common_ScenarioUI:OnPhotoDeActive OpenWidget=UMG_Scenario_Dialogue")
  self:EnableDrag(_SP.DataManager.DataEnumTypeConfig.ScenarioType.G, DragStrategyRegistry.DragStrategyEnum.G_DragCamera)
  self.ViewModel:OpenWidget("UMG_Scenario_Dialogue")
  local ScenarioDialogue = self.ViewModel:GetWidgetLuaObject("UMG_Scenario_Dialogue")
  if ScenarioDialogue then
    ScenarioDialogue:SetPhotoVisibility(true)
  end
end

function s_Common_ScenarioUI:ShowPanel(ScenarioType, isShow, canSkip, UIStyle, bForceClose, ScenarioInstanceID)
  if nil == canSkip then
    canSkip = true
  end
  local scenarioUMGTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ScenarioUMGTable)
  if isShow then
    if not self:IsScenarioUIEnabled(ScenarioInstanceID) then
      _SP.Logger.LogWithGFrameNumber("s_Common_ScenarioUI:ShowPanel ScenarioInstanceID=%s Reason=ScenarioUIDisabled UIStyle=%s", tostring(ScenarioInstanceID), tostring(UIStyle))
      return false
    end
    if UIStyle then
      if scenarioUMGTable and scenarioUMGTable[UIStyle] then
        self:SyncScenarioUILayout(scenarioUMGTable[UIStyle].UIName, ScenarioInstanceID)
        self.ParentSubModule:GetViewModel():OpenWidget(scenarioUMGTable[UIStyle].UIName)
        self.curUIStyle[ScenarioType] = UIStyle
        self.nowScenarioType = ScenarioType
        if UsesScenarioPanelCursor(ScenarioType) then
          local bHasDialogueText = self:HasDialogueText()
          local scenarioDialogue = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(scenarioUMGTable[UIStyle].UIName)
          if scenarioDialogue.SetSkipState and type(scenarioDialogue.SetSkipState) == "function" then
            scenarioDialogue:SetSkipState(canSkip)
          end
          if scenarioDialogue.SetReviewButtonVisibility and "function" == type(scenarioDialogue.SetReviewButtonVisibility) then
            scenarioDialogue:SetReviewButtonVisibility(bHasDialogueText)
          end
          if ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.C then
            self:EnableDrag(ScenarioType, DragStrategyRegistry.DragStrategyEnum.C_DragCamera)
          elseif ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.E1 then
            self:EnableDrag(ScenarioType, DragStrategyRegistry.DragStrategyEnum.E1_DragCamera)
          elseif ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.G then
            self:EnableDrag(ScenarioType, DragStrategyRegistry.DragStrategyEnum.G_DragCamera)
            self:CheckEnablePhoto()
          end
          local needShowCursor = self.curUIStyle[ScenarioType]
          needShowCursor = nil ~= needShowCursor and needShowCursor >= 1
          if ScenarioType <= _SP.DataManager.DataEnumTypeConfig.ScenarioType.C then
            needShowCursor = nil
          end
          local lastMousePosValid = false
          if needShowCursor and self.lastMouseMovedTime and os.clock() - self.lastMouseMovedTime < self.mouseDisplayTime and self.lastMouseMovedX and self.lastMouseMovedY then
            lastMousePosValid = true
          end
          self:UpdateMouseCursorState("s_Common_ScenarioUI", true, needShowCursor)
          if lastMousePosValid then
            local Pc = UE.UGameplayStatics.GetPlayerController(_SP.GetWorld(), 0)
            if Pc then
              Pc:SetMouseLocation(math.ceil(self.lastMouseMovedX), math.ceil(self.lastMouseMovedY))
            end
          end
        end
      else
        _SP.Logger.LogWarn("s_Common_ScenarioUI:ShowPanel ScenarioInstanceID=%s UIStyle=%s Reason=UIStyleNotFound", tostring(ScenarioInstanceID), tostring(UIStyle))
      end
    else
      _SP.Logger.LogWarn("s_Common_ScenarioUI:ShowPanel ScenarioInstanceID=%s Reason=UIStyleIsNil", tostring(ScenarioInstanceID))
    end
  else
    local SelectedUIStyle = self.curUIStyle[ScenarioType]
    local UIConfig = scenarioUMGTable and SelectedUIStyle and scenarioUMGTable[SelectedUIStyle]
    _SP.Logger.LogWithGFrameNumber("s_Common_ScenarioUI:ShowPanel Close ScenarioInstanceID=%s ScenarioType=%s UIStyle=%s UIName=%s bForceClose=%s", tostring(ScenarioInstanceID), tostring(ScenarioType), tostring(SelectedUIStyle), tostring(UIConfig and UIConfig.UIName), tostring(bForceClose))
    if nil ~= self.curUIStyle[ScenarioType] then
      if scenarioUMGTable and scenarioUMGTable[self.curUIStyle[ScenarioType]] then
        if UsesScenarioPanelCursor(ScenarioType) then
          self.ParentSubModule:GetViewModel():CloseWidget(scenarioUMGTable[self.curUIStyle[ScenarioType]].UIName)
          self.curUIStyle[ScenarioType] = nil
          self:HideOptions()
          self:UpdateMouseCursorState("s_Common_ScenarioUI", false, false)
          if ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.G then
            self:HandlePhotoClose()
          end
        else
          local scenarioDialogue = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(scenarioUMGTable[self.curUIStyle[ScenarioType]].UIName)
          if scenarioDialogue.CloseWithAnim and "function" == type(scenarioDialogue.CloseWithAnim) and not bForceClose then
            scenarioDialogue:CloseWithAnim()
          else
            self.ParentSubModule:GetViewModel():CloseWidget(scenarioUMGTable[self.curUIStyle[ScenarioType]].UIName)
          end
          self.curUIStyle[ScenarioType] = nil
        end
      else
        self.curUIStyle[ScenarioType] = nil
      end
    end
    if not self:HasCursorOwningPanel() then
      self.PendingReactiveCursorRestore = nil
      self:UpdateMouseCursorState("s_Common_ScenarioUI", false, false)
    end
  end
  return true
end

function s_Common_ScenarioUI:SetAutoButtonVisibility(bIsVisible)
  local ScenarioDialogue = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_Dialogue")
  if ScenarioDialogue then
    ScenarioDialogue:SetAutoButtonVisibility(bIsVisible)
  end
end

function s_Common_ScenarioUI:ShowOptions(lines, luaobject, callback, ...)
  local ScenarioInstanceID = luaobject and luaobject.ScenarioInstanceID
  if not self:IsScenarioUIEnabled(ScenarioInstanceID) then
    return false
  end
  local scenarioOptions = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_InteractingObjectList")
  if scenarioOptions then
    self.ParentSubModule:GetViewModel():OpenWidget("UMG_Scenario_InteractingObjectList")
    scenarioOptions:OnShowOptions(lines, luaobject, callback, ...)
    local ScenarioDialogue = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_Dialogue")
    if ScenarioDialogue then
      ScenarioDialogue:SetArrowVisibility(false)
      if ScenarioDialogue._dragHandler then
        ScenarioDialogue._dragHandler:OnShowOptions()
      end
    end
  end
  self.isShowOption = true
  return true
end

function s_Common_ScenarioUI:AutoSelectOptions(index)
  if not index or index < 1 then
    return
  end
  local scenarioOptions = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_InteractingObjectList")
  if scenarioOptions then
    scenarioOptions:AutoSelectOptions(index)
  end
end

function s_Common_ScenarioUI:HideOptions()
  if self.isShowOption then
    local scenarioOptions = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_InteractingObjectList")
    if scenarioOptions then
      self.ParentSubModule:GetViewModel():CloseWidget("UMG_Scenario_InteractingObjectList")
    end
    local ScenarioDialogue = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_Dialogue")
    if ScenarioDialogue then
      ScenarioDialogue:SetArrowVisibility(true)
      if ScenarioDialogue._dragHandler then
        ScenarioDialogue._dragHandler:OnHideOptions()
      end
    end
    self.isShowOption = false
  end
end

function s_Common_ScenarioUI:OnSelectNextOption()
  if self.isShowOption then
    local scenarioOptions = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_InteractingObjectList")
    scenarioOptions:OnSelectNextOption()
  end
end

function s_Common_ScenarioUI:OnPressSelectedKey()
  if self.isShowOption then
    local scenarioOptions = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_InteractingObjectList")
    scenarioOptions:OnPressSelectedKey()
  end
end

function s_Common_ScenarioUI:PickOption(index)
end

function s_Common_ScenarioUI:UIStyleIsVaild(ScenarioType, UIStyle)
  if self.curUIStyle[ScenarioType] == nil or self.curUIStyle[ScenarioType] ~= UIStyle then
    return false
  end
  return true
end

function s_Common_ScenarioUI:GetSkipUIOpenState()
  return self.bIsSkipPopWindowOpened
end

function s_Common_ScenarioUI:SetSkipUIOpenState(bIsOpen)
  self.bIsSkipPopWindowOpened = bIsOpen
end

function s_Common_ScenarioUI:SetCurrentNodeProtect(bPretect, OverrideProtectTime)
  local bNodeProtected = true == bPretect
  local bNodeProtectChanged = self.bNodeProtected ~= bNodeProtected
  self.bNodeProtected = bNodeProtected
  if bNodeProtected then
    local CurrentNodeProtectTime = self.DefaultProtectTime
    if OverrideProtectTime and OverrideProtectTime > 0 then
      CurrentNodeProtectTime = OverrideProtectTime
    end
    if self.NodeProtectTimer then
      self.NodeProtectTimer:Reset()
      self.NodeProtectTimer:Start(false, CurrentNodeProtectTime)
    end
  elseif self.NodeProtectTimer and self.NodeProtectTimer:IsStart() then
    self.NodeProtectTimer:Reset()
  end
  if bNodeProtectChanged then
    self:NotifyNodeProtectStateChanged()
  end
end

function s_Common_ScenarioUI:ShowBPlayerBlackBorder()
  local Widget = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_DialogueB_BlackBorder")
  if Widget then
    self.ParentSubModule:GetViewModel():OpenWidget("UMG_Scenario_DialogueB_BlackBorder")
  end
end

function s_Common_ScenarioUI:HideBPlayerBlackBorder()
  local Widget = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_DialogueB_BlackBorder")
  if Widget then
    self.ParentSubModule:GetViewModel():CloseWidget("UMG_Scenario_DialogueB_BlackBorder")
  end
end

function s_Common_ScenarioUI:ShowBlackBorderFadeOut(TransitionTime)
  local Widget = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_DialogueB_FadeOut")
  if Widget then
    self.ParentSubModule:GetViewModel():OpenWidget("UMG_Scenario_DialogueB_FadeOut")
    Widget:StartFadeOut(TransitionTime)
  end
end

function s_Common_ScenarioUI:PrepareBlackBorderFadeOut()
  local Widget = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_DialogueB_FadeOut")
  if Widget then
    self.ParentSubModule:GetViewModel():OpenWidget("UMG_Scenario_DialogueB_FadeOut")
    Widget:PrepareFadeOut()
  end
end

function s_Common_ScenarioUI:CloseBlackBorderFadeOut()
  local Widget = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_DialogueB_FadeOut")
  if Widget then
    self.ParentSubModule:GetViewModel():CloseWidget("UMG_Scenario_DialogueB_FadeOut")
  end
end

function s_Common_ScenarioUI:IsBlackBorderTransitioning()
  local Widget = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_DialogueB_FadeOut")
  if Widget then
    self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_DialogueB_FadeOut")
    return Widget:IsTransitioning()
  end
  return false
end

function s_Common_ScenarioUI:OnNodeProtectTimeEnd()
  if not self.bNodeProtected then
    return
  end
  self.bNodeProtected = false
  self:NotifyNodeProtectStateChanged()
end

function s_Common_ScenarioUI:OpenSkipUI(Args, ScenarioInstanceID)
  if not self:IsScenarioUIEnabled(ScenarioInstanceID) then
    return false
  end
  local viewModel = self.ParentSubModule:GetViewModel()
  local popupDialogWidget = viewModel:GetWidgetLuaObject("UMG_Scenario_Summary")
  popupDialogWidget:Init(Args)
  viewModel:OpenWidget("UMG_Scenario_Summary")
  return true
end

function s_Common_ScenarioUI:CloseSkipUI()
  local viewModel = self.ParentSubModule:GetViewModel()
  local UMG_Popup_Dialog = viewModel:GetWidgetLuaObject("UMG_Scenario_Summary")
  if UMG_Popup_Dialog then
    UMG_Popup_Dialog:ClosePopup()
  end
end

function s_Common_ScenarioUI:GetScenarioTransFormatText(ScenarioTextID)
  return UE.USPFunctionLibrary.NamedFormatText_CPP(_SP.LocalizeUtil.GetScenarioLocalizeText(ScenarioTextID), _SP.LocalizeUtil.GetScenarioArgs())
end

function s_Common_ScenarioUI:GetGeneralTransFormatText(GeneralTextID)
  return UE.USPFunctionLibrary.NamedFormatText_CPP(_SP.LocalizeUtil.GetLocalizeText(GeneralTextID), _SP.LocalizeUtil.GetScenarioArgs())
end

function s_Common_ScenarioUI:RecordReportData_Option(NodeData, OptionIndex)
  if not self.OptionRecord then
    self.OptionRecord = {}
  end
  local SingleRecordString = string.format("{\"dialog_id\":%d,\"option_id\":%d}", NodeData, OptionIndex)
  table.insert(self.OptionRecord, SingleRecordString)
end

function s_Common_ScenarioUI:ClearReportData_Option()
  self.OptionRecord = nil
end

function s_Common_ScenarioUI:RecordReportData_Skip(IsSkip)
  self.CurrentScenarioIsSkip = IsSkip
end

function s_Common_ScenarioUI:UpdateMouseCursorState(Instigator, bAdd, State)
  local Result = false
  if bAdd then
    Result = self:AddMouseCursorState(Instigator, State)
  else
    Result = self:RemoveMouseCursorState(Instigator)
  end
  if false == Result then
    return
  end
  local CurState = self:GetLastMouseCursorState()
  if nil == CurState then
    if "CameraPOV" == Instigator then
      CurState = false
    else
      CurState = State
    end
  end
  if self.LastAppliedMouseCursorState ~= CurState then
    self.LastAppliedMouseCursorState = CurState
    _SP.Logger.Log("s_Common_ScenarioUI:UpdateMouseCursorState:Instigator=" .. tostring(Instigator) .. " State=" .. tostring(CurState))
    _SP.SPUtil.ShowMouseCursor(CurState, "s_Common_Scenario")
  end
end

function s_Common_ScenarioUI:IsMouseCursorPOVState()
  if self.POVDragStrategyType then
    return true
  end
  if not self.ScenarioMouseCursorState or #self.ScenarioMouseCursorState < 1 then
    return false
  end
  for _, s in ipairs(self.ScenarioMouseCursorState) do
    if s.ID == "CameraPOV" then
      return s.State == false
    end
  end
  return false
end

function s_Common_ScenarioUI:AddMouseCursorState(ID, State)
  for i, s in ipairs(self.ScenarioMouseCursorState) do
    if s.ID == ID then
      s.State = State
      return true
    end
  end
  table.insert(self.ScenarioMouseCursorState, {ID = ID, State = State})
  return true
end

function s_Common_ScenarioUI:RemoveMouseCursorState(ID)
  for i, s in ipairs(self.ScenarioMouseCursorState) do
    if s.ID == ID then
      table.remove(self.ScenarioMouseCursorState, i)
      return true
    end
  end
  return false
end

function s_Common_ScenarioUI:GetLastMouseCursorState()
  local LastState = self.ScenarioMouseCursorState[#self.ScenarioMouseCursorState]
  return LastState and LastState.State
end

function s_Common_ScenarioUI:OnMouseMoved(MoveVec)
  self:OnMouseMovedInternal(MoveVec.X, MoveVec.Y, true)
end

function s_Common_ScenarioUI:OnMouseMovedInternal(x, y, bFromInputAxis)
  x = x * 10
  y = y * -10
  local distance = math.sqrt(x * x + y * y)
  if distance > 10 then
    local Controller = bFromInputAxis and self.QTEController
    if Controller and Controller.OnOptionNavigationMouseMoved and 1 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      Controller:OnOptionNavigationMouseMoved()
    end
    self:UpdateMouseCursorState("s_Common_ScenarioUI", true, true)
    _SP.UIManager.UIMouseCursorManager:ResetMouseCursorStyle()
    if self.LoadEmptyCursor then
      self.LoadEmptyCursor = false
      _SP.UIManager.UIMouseCursorManager:ReleaseAllMouseCursorWidgetByTag("MouseCursorPOVState")
    end
    self.inputSys = _SP.ModuleManager.CurrentModule.SubModules.InputSystem.SubSystems.InputSystem
    local LocationX, LocationY = self.inputSys:GetMouseInputStateInfo()
    self.lastMouseMovedX = LocationX
    self.lastMouseMovedY = LocationY
    local curShow = self.lastMouseMovedTime
    self.lastMouseMovedTime = os.clock()
    local Pc = UE.UGameplayStatics.GetPlayerController(_SP.GetWorld(), 0)
    if Pc and not curShow then
      local targetWidget = self:GetQTEControllerWidget()
      if targetWidget then
        local _, center = self:GetMouseShowArea(targetWidget)
        Pc:SetMouseLocation(math.ceil(center.CenterX), math.ceil(center.CenterY))
      end
    end
  end
end

function s_Common_ScenarioUI:GetQTEControllerWidget()
  local targetWidget
  if self.QTEController and self.QTEController.WidgetBP then
    local WidgetBP = self.QTEController.WidgetBP
    targetWidget = WidgetBP.UniFallView_Interacting or WidgetBP.Button_Item or WidgetBP.Btn_Continue or WidgetBP.ScenarioCustomInteractingObject and WidgetBP.ScenarioCustomInteractingObject.Button_Item or WidgetBP.Btn_Scenario or WidgetBP.Img_Area or WidgetBP.TouchEventPanel_PC
  end
  return targetWidget
end

function s_Common_ScenarioUI:RegisterCrosshairPanel(Panel)
  if not (Panel and Panel.WidgetBP) or not Panel.WidgetBP:IsValid() then
    _SP.Logger.LogError("s_Common_ScenarioUI:RegisterCrosshairPanel Panel or WidgetBP is invalid")
    return
  end
  if self.ActiveCrosshairPanel and self.ActiveCrosshairPanel ~= Panel then
    _SP.Logger.LogWarn("s_Common_ScenarioUI:RegisterCrosshairPanel overwriting existing ActiveCrosshairPanel")
  end
  self.ActiveCrosshairPanel = Panel
end

function s_Common_ScenarioUI:UnRegisterCrosshairPanel(Panel)
  if Panel and self.ActiveCrosshairPanel and self.ActiveCrosshairPanel ~= Panel then
    _SP.Logger.LogWarn("s_Common_ScenarioUI:UnRegisterCrosshairPanel caller is not the active panel, skip")
    return
  end
  self.ActiveCrosshairPanel = nil
end

function s_Common_ScenarioUI:GetActiveCrosshairPanel()
  return self.ActiveCrosshairPanel
end

function s_Common_ScenarioUI:GetScenarioPOVRandomGroupMap(ScenarioInstanceID)
  if nil == ScenarioInstanceID then
    return nil
  end
  self.ScenarioPOVRandomGroupMap = self.ScenarioPOVRandomGroupMap or {}
  local ScenarioKey = tostring(ScenarioInstanceID)
  local StoredGroupMap = self.ScenarioPOVRandomGroupMap[ScenarioKey]
  if not StoredGroupMap then
    StoredGroupMap = {}
    self.ScenarioPOVRandomGroupMap[ScenarioKey] = StoredGroupMap
    _SP.Logger.Log("s_Common_ScenarioUI:GetScenarioPOVRandomGroupMap create, ScenarioInstanceID: %s", ScenarioKey)
  end
  local GroupMapCopy = {}
  for GroupKey, GroupState in pairs(StoredGroupMap) do
    local GroupStateCopy = {
      RandomGroupID = GroupState.RandomGroupID,
      UsedItemMap = {},
      LastItemIndex = GroupState.LastItemIndex,
      ClickCount = GroupState.ClickCount,
      DisplayParam = CopyScenarioPOVTrackPointParam(GroupState.DisplayParam),
      Items = {}
    }
    for ItemIndex, bUsed in pairs(GroupState.UsedItemMap or {}) do
      GroupStateCopy.UsedItemMap[ItemIndex] = bUsed
    end
    for ItemIndex, Item in ipairs(GroupState.Items or {}) do
      GroupStateCopy.Items[ItemIndex] = {
        ItemIndex = Item.ItemIndex,
        NodeID = Item.NodeID,
        SelectedIndex = Item.SelectedIndex,
        TrackPointParam = CopyScenarioPOVTrackPointParam(Item.TrackPointParam)
      }
    end
    GroupMapCopy[GroupKey] = GroupStateCopy
  end
  return GroupMapCopy
end

function s_Common_ScenarioUI:SetScenarioPOVRandomGroupMap(ScenarioInstanceID, RandomGroupMap)
  if nil == ScenarioInstanceID or type(RandomGroupMap) ~= "table" then
    return
  end
  self.ScenarioPOVRandomGroupMap = self.ScenarioPOVRandomGroupMap or {}
  local ScenarioKey = tostring(ScenarioInstanceID)
  local StoredGroupMap = {}
  for GroupKey, GroupState in pairs(RandomGroupMap) do
    local GroupStateCopy = {
      RandomGroupID = GroupState.RandomGroupID,
      UsedItemMap = {},
      LastItemIndex = GroupState.LastItemIndex,
      ClickCount = GroupState.ClickCount,
      DisplayParam = CopyScenarioPOVTrackPointParam(GroupState.DisplayParam),
      Items = {}
    }
    for ItemIndex, bUsed in pairs(GroupState.UsedItemMap or {}) do
      GroupStateCopy.UsedItemMap[ItemIndex] = bUsed
    end
    for ItemIndex, Item in ipairs(GroupState.Items or {}) do
      GroupStateCopy.Items[ItemIndex] = {
        ItemIndex = Item.ItemIndex,
        NodeID = Item.NodeID,
        SelectedIndex = Item.SelectedIndex,
        TrackPointParam = CopyScenarioPOVTrackPointParam(Item.TrackPointParam)
      }
    end
    StoredGroupMap[GroupKey] = GroupStateCopy
  end
  self.ScenarioPOVRandomGroupMap[ScenarioKey] = StoredGroupMap
  _SP.Logger.Log("s_Common_ScenarioUI:SetScenarioPOVRandomGroupMap ScenarioInstanceID: %s, GroupCount: %s", ScenarioKey, tostring(_SP.SPUtil.CountTableNum(StoredGroupMap)))
end

function s_Common_ScenarioUI:ClearScenarioPOVRandomGroupMap(ScenarioInstanceID)
  if nil == ScenarioInstanceID or not self.ScenarioPOVRandomGroupMap then
    return
  end
  local ScenarioKey = tostring(ScenarioInstanceID)
  if self.ScenarioPOVRandomGroupMap[ScenarioKey] then
    self.ScenarioPOVRandomGroupMap[ScenarioKey] = nil
    _SP.Logger.Log("s_Common_ScenarioUI:ClearScenarioPOVRandomGroupMap ScenarioInstanceID: %s", ScenarioKey)
  end
end

function s_Common_ScenarioUI:ClearAllScenarioPOVRandomGroupMap()
  if self.ScenarioPOVRandomGroupMap and next(self.ScenarioPOVRandomGroupMap) then
    _SP.Logger.Log("s_Common_ScenarioUI:ClearAllScenarioPOVRandomGroupMap")
  end
  self.ScenarioPOVRandomGroupMap = {}
end

function s_Common_ScenarioUI:IsGamepadCrosshairSnapped()
  if not self.ActiveCrosshairPanel then
    return false
  end
  return self.ActiveCrosshairPanel.bIsGamepadCrosshairSnapped == true
end

function s_Common_ScenarioUI:MoveCrosshair(X, Y)
  if self.ActiveCrosshairPanel then
    self.ActiveCrosshairPanel:MoveCrosshair(UE.FVector2D(X, Y))
  end
  self:OnMouseMovedInternal(X, Y)
end

function s_Common_ScenarioUI:SetPOVUIHiddenByFOV(bHidden)
  if self.ActiveCrosshairPanel and self.ActiveCrosshairPanel.SetPOVUIHiddenByFOV then
    self.ActiveCrosshairPanel:SetPOVUIHiddenByFOV(bHidden)
  end
end

function s_Common_ScenarioUI:SimulateRandomCrosshairPanelTrackPointInteraction()
end

function s_Common_ScenarioUI:GetScenarioHistory()
  for _, ScenarioPlayer in pairs(self.ParentSubModule.SubSystems.ScenarioSys.Players) do
    local bSuitScenarioType = ScenarioPlayer.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.B or ScenarioPlayer.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.C or ScenarioPlayer.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.E1 or ScenarioPlayer.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.G
    if bSuitScenarioType and ScenarioPlayer.NodeHistory and #ScenarioPlayer.NodeHistory > 0 then
      local ResTable = {}
      for _, HistoryNode in ipairs(ScenarioPlayer.NodeHistory) do
        local NodeData = self:GetScenarioHistoryNodeData(ScenarioPlayer, HistoryNode.NodeID, HistoryNode.bOptionNode)
        if next(NodeData) and (NodeData.LineTextID or 0) > 0 then
          table.insert(ResTable, NodeData)
        end
      end
      return ResTable
    end
  end
  return {}
end

function s_Common_ScenarioUI:GetScenarioHistoryNodeData(ScenarioPlayer, NodeID, bOptionNode)
  local NodeData = {}
  local NodeTableData = ScenarioPlayer.NodeTable[NodeID]
  if not NodeTableData then
    return NodeData
  end
  local NodeContent = ScenarioPlayer.NodeContentTable[NodeTableData.NodeContent]
  if not (NodeContent and NodeContent.TextID) or not ScenarioPlayer.TextTable[NodeContent.TextID] then
    return NodeData
  end
  if NodeContent.UIStyle == 10001 then
    return NodeData
  end
  NodeData.NodeID = NodeID
  NodeData.bIsOption = bOptionNode
  local NodeAudioData = ScenarioPlayer:GetNodeAudioData(NodeContent)
  NodeData.AudioID = ScenarioPlayer:ResolveAudioPlotIDForPlay(NodeContent, NodeAudioData, false)
  NodeData.AudioTransTypes = NodeAudioData and NodeAudioData.AudioTransTypes
  NodeData.AudioTransTimes = NodeAudioData and NodeAudioData.AudioTransTimes
  NodeData.NodeContentType = NodeTableData.NodeContentType
  NodeData.LineTextID = ScenarioPlayer.TextTable[NodeContent.TextID].Text
  NodeData.LineSpeakerID = NodeContent.SpeakerName
  return NodeData
end

function s_Common_ScenarioUI:PlayScenarioHistoryAudio(AudioID)
  self:StopScenarioHistoryAudio()
  if not AudioID or AudioID <= 0 then
    return
  end
  local PlayingID = _SP.AudioUtil.PlayESAudioAt2DSync(AudioID)
  if PlayingID and 0 ~= PlayingID then
    self.ScenarioHistoryAudioID = PlayingID
  end
  return self.ScenarioHistoryAudioID
end

function s_Common_ScenarioUI:StopScenarioHistoryAudio()
  if 0 ~= self.ScenarioHistoryAudioID then
    _SP.AudioUtil.StopPlayAudio(self.ScenarioHistoryAudioID)
  end
  self.ScenarioHistoryAudioID = 0
  return self.ScenarioHistoryAudioID
end

function s_Common_ScenarioUI:GetReviewPlayer()
  local ScenarioSys = self.ParentSubModule.SubSystems.ScenarioSys
  local Player = ScenarioSys and ScenarioSys.OnlyPlayingPlayer
  if not Player or Player.bPlayerPauseReleased or not Player:IsPlaying() then
    return nil
  end
  local ScenarioType = _SP.DataManager.DataEnumTypeConfig.ScenarioType
  if Player.ScenarioType == ScenarioType.B or Player.ScenarioType == ScenarioType.C or Player.ScenarioType == ScenarioType.E1 or Player.ScenarioType == ScenarioType.G then
    return Player
  end
  return nil
end

function s_Common_ScenarioUI:PauseScenario(Player)
  local CurrentPlayer = self:GetReviewPlayer()
  Player = Player or CurrentPlayer
  if not Player or Player ~= CurrentPlayer then
    return false
  end
  if self.ReviewPausePlayer then
    return self.ReviewPausePlayer == Player
  end
  self.ReviewPausePlayer = Player
  Player:SetPlayerPause(true, Player.PlayerPauseReason.Review)
  return true
end

function s_Common_ScenarioUI:ContinueScenario(Player)
  local PausedPlayer = self.ReviewPausePlayer
  if not PausedPlayer or Player and Player ~= PausedPlayer then
    return false
  end
  self.ReviewPausePlayer = nil
  if not PausedPlayer.bPlayerPauseReleased then
    PausedPlayer:SetPlayerPause(false, PausedPlayer.PlayerPauseReason.Review)
  end
  if self.bIsReviewOpened then
    self:NotifyReviewOpenStateChanged(false)
  end
  return true
end

function s_Common_ScenarioUI:CloseScenarioReview(Player)
  if Player and self.ReviewPausePlayer ~= Player then
    return
  end
  self:ContinueScenario(Player)
  if self.bIsReviewOpened then
    self:NotifyReviewOpenStateChanged(false)
  end
  local ReviewMain = self.ViewModel:GetWidgetLuaObject("UMG_Scenario_Review_Main")
  if ReviewMain and ReviewMain.bIsShow then
    self.ViewModel:CloseWidget("UMG_Scenario_Review_Main")
  end
end

function s_Common_ScenarioUI:HasDialogueText()
  local ScenarioSys = self:GetSubModuleOtherSystem("ScenarioSys")
  if ScenarioSys then
    local Player = ScenarioSys.OnlyPlayingPlayer
    if not Player then
      _SP.Logger.LogFormat("s_Common_ScenarioUI:HasDialogueText - OnlyPlayingPlayer is nil")
      return false
    end
    return Player.bTextFree == false
  end
  return false
end

function s_Common_ScenarioUI:GetCurrentScenarioInstanceIDAndNodeID()
  local ScenarioSys = self:GetSubModuleOtherSystem("ScenarioSys")
  if not ScenarioSys then
    return nil, nil
  end
  local Player = ScenarioSys.OnlyPlayingPlayer
  if not Player then
    return nil, nil
  end
  return Player.ScenarioInstanceID, Player.CurrentNode
end

function s_Common_ScenarioUI:SetLookStickVisible(bLookStickVisible)
  local ScenarioDialogue = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_Dialogue")
  if not (ScenarioDialogue and ScenarioDialogue.SetLookStickVisible) or type(ScenarioDialogue.SetLookStickVisible) ~= "function" then
    _SP.Logger.Log("s_Common_ScenarioUI:SetLookStickVisible - SetLookStickVisible is InValid!")
    return
  end
  ScenarioDialogue:SetLookStickVisible(bLookStickVisible)
end

return s_Common_ScenarioUI
