local c_UMG_SpecialMovePanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SpecialMovePanel:OnInitialize()
  self.bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.bindid_LeaveState = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  self:ShowByWorldState(WorldState)
  self.SpecialMoveSystem = self:GetSubModuleSystem("SpecialMove")
  if self.SpecialMoveSystem then
    self.SpecialMoveSystem.OnHookPointSearched:Bind(self, self.OnHookPointSearched)
    self.SpecialMoveSystem.OnHookPointUnsearched:Bind(self, self.OnHookPointUnsearched)
    self.SpecialMoveSystem.OnHookPointValid:Bind(self, self.OnHookPointValid)
    self.SpecialMoveSystem.OnHookPointInvalid:Bind(self, self.OnHookPointInvalid)
    self.SpecialMoveSystem.OnHookPointExecuted:Bind(self, self.OnHookPointExecuted)
    self.SpecialMoveSystem.TickHookPointWidget:Bind(self, self.TickHookPointWidget)
    self.SpecialMoveSystem.OnSystemActive:Bind(self, self.ResetRichText)
  end
  self.TimerEvent_ExecutedOver = _SP.DeclarationUtil:LuaTimerEvent()
  self.HookPoint_SearchedMap = {}
  self.HookPoint_ExecutedMap = {}
  self.HookPoint_UnusedWidgetList = {}
  self.ActivatedHookPointMap = {}
  local Tip = _SP.MultiLanguageManager:GetLanguageTransData(1000012115)
  Tip = _SP.RichTextUtil.TryRichTextConversation(Tip)
  local i = 1
  while self.WidgetBP["HookPoint" .. i] do
    self.WidgetBP["HookPoint" .. i].Txt_CouplerLock:SetText(Tip)
    self.HookPoint_UnusedWidgetList[i] = self.WidgetBP["HookPoint" .. i]
    i = i + 1
  end
  local SpecialMove = self:GetOtherSubModule("SpecialMove")
  if SpecialMove then
    local SpecialMoveManagerSystem = SpecialMove.SubSystems.SpecialMove_Manager
    if SpecialMoveManagerSystem then
      self.SpecialMoveManager = SpecialMoveManagerSystem:GetSPSpecialMoveManager()
    end
  end
  self.RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  self.SafeViewScale = _SP.BaseType.FVector2D:new(0.05, 0.05)
  self.XScale = 0.05
  self.YScale = 0.05
  self.DelegateHandler_LanguageChanged = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.ResetRichText)
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.ResetRichText)
end

function c_UMG_SpecialMovePanel:ResetRichText()
  local Tip = _SP.MultiLanguageManager:GetLanguageTransData(1000012115)
  Tip = _SP.RichTextUtil.TryRichTextConversation(Tip)
  local i = 1
  while self.WidgetBP["HookPoint" .. i] do
    self.WidgetBP["HookPoint" .. i].Txt_CouplerLock:SetText(Tip)
    i = i + 1
  end
end

function c_UMG_SpecialMovePanel:OnUnInitialize()
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.bindid_EnterState)
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.bindid_LeaveState)
  self.SpecialMoveSystem.OnHookPointSearched:UnBind()
  self.SpecialMoveSystem.OnHookPointUnsearched:UnBind()
  self.SpecialMoveSystem.OnHookPointValid:UnBind()
  self.SpecialMoveSystem.OnHookPointInvalid:UnBind()
  self.SpecialMoveSystem.OnHookPointExecuted:UnBind()
  self.SpecialMoveSystem.TickHookPointWidget:UnBind()
  self.SpecialMoveSystem.OnSystemActive:UnBind()
  if self.DelegateHandler_LanguageChanged then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.DelegateHandler_LanguageChanged)
  end
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
end

function c_UMG_SpecialMovePanel:OnEnterWorldState(fromState, toState)
  self:ShowByWorldState(toState.EWS)
end

function c_UMG_SpecialMovePanel:ShowByWorldState(WoeldState)
  local showtbl = {
    [UE.EWorldState.EWS_Min] = 0,
    [UE.EWorldState.EWS_Normal] = 1,
    [UE.EWorldState.EWS_Focus] = 0,
    [UE.EWorldState.EWS_Interrogate] = 0,
    [UE.EWorldState.EWS_PreFight] = 0,
    [UE.EWorldState.EWS_Fight] = 0,
    [UE.EWorldState.EWS_PostFight] = 0,
    [UE.EWorldState.EWS_Dialogue] = 0,
    [UE.EWorldState.EWS_Die] = 0,
    [UE.EWorldState.EWS_Max] = 0
  }
  if 1 == showtbl[WoeldState] then
    self.ParentSubModule:OpenWidget(self.WidgetName)
  else
    self.ParentSubModule:CloseWidget(self.WidgetName)
  end
end

function c_UMG_SpecialMovePanel:OnHookPointSearched(InInstanceID, InSetupData)
  local SearchedHookWidgetPtr = self.HookPoint_SearchedMap[InInstanceID]
  if SearchedHookWidgetPtr then
    self.WidgetBP:HookPointSearched_1(SearchedHookWidgetPtr)
    SearchedHookWidgetPtr:StopAllAnimations()
    SearchedHookWidgetPtr:PlayAnimation(SearchedHookWidgetPtr.Anim_Showup, 0.2, 1, 0, 1, false)
  else
    if #self.HookPoint_UnusedWidgetList <= 0 then
      _SP.Logger.LogWarn("OnHookPointSearched:: HookPoint widget Insufficient quantity.")
      return
    end
    local UnusedHookPointWidget = self.HookPoint_UnusedWidgetList[#self.HookPoint_UnusedWidgetList]
    self.HookPoint_UnusedWidgetList[#self.HookPoint_UnusedWidgetList] = nil
    _SP.Logger.LogFormat("c_UMG_SpecialMovePanel  OnHookPointSearched self.HookPoint_UnusedWidgetList Count:%d", #self.HookPoint_UnusedWidgetList)
    self.ActivatedHookPointMap[InInstanceID] = InSetupData
    self.HookPoint_SearchedMap[InInstanceID] = UnusedHookPointWidget
    UnusedHookPointWidget:StopAllAnimations()
    UnusedHookPointWidget:PlayAnimation(UnusedHookPointWidget.Anim_Showup)
  end
end

function c_UMG_SpecialMovePanel:OnHookPointUnsearched(InInstanceID, InSetupData)
  if not self.HookPoint_SearchedMap[InInstanceID] then
    return
  end
  local BindWidget = self.HookPoint_SearchedMap[InInstanceID]
  BindWidget:StopAllAnimations()
  BindWidget:PlayAnimation(BindWidget.Anim_Interact)
  self.HookPoint_UnusedWidgetList[#self.HookPoint_UnusedWidgetList + 1] = BindWidget
  _SP.Logger.LogFormat("c_UMG_SpecialMovePanel UnsearchedOver self.HookPoint_UnusedWidgetList Count:%d", #self.HookPoint_UnusedWidgetList)
  self.HookPoint_SearchedMap[InInstanceID] = nil
  self.ActivatedHookPointMap[InInstanceID] = nil
end

function c_UMG_SpecialMovePanel:OnHookPointValid(InInstanceID, InSetupData)
  local SearchedHookWidgetPtr = self.HookPoint_SearchedMap[InInstanceID]
  if SearchedHookWidgetPtr then
    self.HookPoint_ExecutedMap[SearchedHookWidgetPtr] = InInstanceID
    SearchedHookWidgetPtr:StopAnimation(SearchedHookWidgetPtr.Anim_BecameActive)
    SearchedHookWidgetPtr:PlayAnimation(SearchedHookWidgetPtr.Anim_BecameActive)
  end
end

function c_UMG_SpecialMovePanel:OnHookPointInvalid(InInstanceID, InSetupData)
  local SearchedHookWidgetPtr = self.HookPoint_SearchedMap[InInstanceID]
  if SearchedHookWidgetPtr then
    self.HookPoint_ExecutedMap[SearchedHookWidgetPtr] = nil
    SearchedHookWidgetPtr:StopAllAnimations()
    SearchedHookWidgetPtr:PlayAnimation(SearchedHookWidgetPtr.Anim_InActive, 0, 1, 0, 1, false)
  end
end

function c_UMG_SpecialMovePanel:OnHookPointExecuted(InInstanceID, InSetupData)
  if not self.HookPoint_SearchedMap[InInstanceID] then
    return
  end
  local BindWidget = self.HookPoint_SearchedMap[InInstanceID]
  BindWidget:StopAllAnimations()
  BindWidget:PlayAnimation(BindWidget.Anim_Active, 0, 1, 0, 1, false)
  self.HookPoint_UnusedWidgetList[#self.HookPoint_UnusedWidgetList + 1] = BindWidget
  _SP.Logger.LogFormat("OnHookPointExecuted self.HookPoint_UnusedWidgetList Count:%d", #self.HookPoint_UnusedWidgetList)
  self.TimerEvent_ExecutedOver:Bind(self, self.ExecutedOver, BindWidget, InInstanceID)
  self.TimerEvent_ExecutedOver:Start(false, 0.25)
end

function c_UMG_SpecialMovePanel:ExecutedOver(BindWidget, InInstanceID)
  self.ActivatedHookPointMap[InInstanceID] = nil
  self.HookPoint_SearchedMap[InInstanceID] = nil
  self.HookPoint_ExecutedMap[BindWidget] = nil
  self.TimerEvent_ExecutedOver:UnBind()
end

function c_UMG_SpecialMovePanel:TickHookPointWidget(DeltaTime)
  self.TimerEvent_ExecutedOver:TickEvent(DeltaTime)
  if not self.RoleManager:IsValid() or not self.SpecialMoveManager then
    _SP.Logger.LogError("USPSpecialMoveWidget::TickHookPointWidget:: RoleManager or SpecialMoveManager is NULL.")
    return
  end
  if not self.PlayerCharacter then
    self.PlayerCharacter = self.RoleManager:Ca_GetCurrentCharacter()
    if not self.PlayerCharacter then
      return
    end
  end
  if not self.PlayerController then
    self.PlayerController = self.PlayerCharacter:GetLocalViewingPlayerController()
    if not self.PlayerController then
      return
    end
  end
  local CameraProxy = self.PlayerCharacter:GetSPComponentByClass(UE.USPCameraProxyComponent.StaticClass)
  if CameraProxy then
    _SP.Logger.LogError("USPSpecialMoveWidget::TickHookPointWidget:: CameraProxy component is NULL.")
    return
  end
  for Key, Value in pairs(self.HookPoint_SearchedMap) do
    local SearchedHookPointPtr = self.ActivatedHookPointMap[Key]
    if SearchedHookPointPtr then
      local HookableLocation = SearchedHookPointPtr.SMHook_HookableLocation
      local bSuccess, ScreenPosition = self:ProjectNavCenterToScreen(self.PlayerController, HookableLocation)
      if bSuccess then
        local HookPointWidgetSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(Value)
        if HookPointWidgetSlot then
          HookPointWidgetSlot:SetPosition(ScreenPosition)
        end
      end
    end
  end
  for Key, Value in pairs(self.HookPoint_ExecutedMap) do
    local ExecutedHookPointPtr = self.ActivatedHookPointMap[Value]
    if ExecutedHookPointPtr then
      local HookableLocation = ExecutedHookPointPtr.SMHook_HookableLocation
      local bSuccess, ScreenPosition = self:ProjectNavCenterToScreen(self.PlayerController, HookableLocation)
      if bSuccess then
        local HookPointWidgetSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(Key)
        if HookPointWidgetSlot then
          HookPointWidgetSlot:SetPosition(ScreenPosition)
        end
      end
    end
  end
end

function c_UMG_SpecialMovePanel:ProjectNavCenterToScreen(PlayerController, InWorldPosition)
  if not PlayerController then
    _SP.Logger.Log("find PlayerController is nullptr")
    return
  end
  local screenPosition = UE.FVector2D(0, 0)
  local bRet = UE.UWidgetLayoutLibrary.ProjectWorldLocationToWidgetPosition(PlayerController, InWorldPosition, screenPosition, false)
  if bRet then
    screenPosition = self:ProjectNavCenterToNavArea(screenPosition, self.XScale, self.YScale)
  else
    local Pos = UE.UGameplayStatics.GetPlayerCameraManager(_SP.GetWorld(), 0):GetCameraLocation()
    local Rotation = UE.UGameplayStatics.GetPlayerCameraManager(_SP.GetWorld(), 0):GetCameraRotation()
    local CameraTransform = _SP.TypeConversion.NewTransform(Pos, Rotation)
    local CameraSpaceLocation = CameraTransform:InverseTransformPositionNoScale(InWorldPosition)
    CameraSpaceLocation.X = -CameraSpaceLocation.X
    local loc = CameraTransform:TransformPositionNoScale(CameraSpaceLocation)
    bRet = UE.UWidgetLayoutLibrary.ProjectWorldLocationToWidgetPosition(PlayerController, loc, screenPosition, false)
    if bRet then
      screenPosition = self:ProjectNavCenterToNavArea(screenPosition, self.XScale, self.YScale, true)
    else
      _SP.Logger.Log("Project BackForward Point Error")
      return false
    end
  end
  return true, screenPosition
end

function c_UMG_SpecialMovePanel:ProjectNavCenterToNavArea(ScreenPos, XScale, YScale, bBackFace)
  local pc = UE.UGameplayStatics.GetPlayerController(_SP.GetWorld(), 0)
  if not pc then
    _SP.Logger.Log("PlayerController is nullptr")
    return
  end
  local ViewPortX, ViewPortY = pc:GetViewportSize()
  ViewPortX = ViewPortX / UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  ViewPortY = ViewPortY / UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  if ScreenPos.X >= ViewPortX * XScale and ScreenPos.X <= ViewPortX * (1 - XScale) and ScreenPos.Y >= ViewPortY * YScale and ScreenPos.Y <= ViewPortY * (1 - YScale) then
    local X0 = ScreenPos.X
    local Y0 = ScreenPos.Y
    return self:CalNearerEdge(bBackFace, X0, Y0, ViewPortX, ViewPortY, XScale, YScale, ScreenPos)
  end
  local NavAreaCenter = UE.FVector2D(ViewPortX * 0.5, ViewPortY * 0.5)
  local X1 = ScreenPos.X
  local Y1 = ScreenPos.Y
  local X2 = NavAreaCenter.X
  local Y2 = NavAreaCenter.Y
  local MinX = UE.UKismetMathLibrary.FMin(X1, X2)
  local MaxX = UE.UKismetMathLibrary.FMax(X1, X2)
  local MinY = UE.UKismetMathLibrary.FMin(Y1, Y2)
  local MaxY = UE.UKismetMathLibrary.FMax(Y1, Y2)
  local X0 = ViewPortX * XScale
  local Y0 = (X0 - X2) * (Y1 - Y2) / (X1 - X2) + Y2
  if Y0 >= ViewPortY * YScale and Y0 <= ViewPortY * (1 - YScale) and MinX <= X0 and MaxX >= X0 and MinY <= Y0 and MaxY >= Y0 then
    ScreenPos = UE.FVector2D(X0, Y0)
    return self:CalNearerEdge(bBackFace, X0, Y0, ViewPortX, ViewPortY, XScale, YScale, ScreenPos)
  end
  X0 = ViewPortX * (1 - XScale)
  Y0 = (X0 - X2) * (Y1 - Y2) / (X1 - X2) + Y2
  if Y0 >= ViewPortY * YScale and Y0 <= ViewPortY * (1 - YScale) and MinX <= X0 and MaxX >= X0 and MinY <= Y0 and MaxY >= Y0 then
    ScreenPos = UE.FVector2D(X0, Y0)
    return self:CalNearerEdge(bBackFace, X0, Y0, ViewPortX, ViewPortY, XScale, YScale, ScreenPos)
  end
  Y0 = ViewPortY * YScale
  X0 = (Y0 - Y2) * (X1 - X2) / (Y1 - Y2) + X2
  if X0 >= ViewPortX * XScale and X0 <= ViewPortX * (1 - XScale) and MinX <= X0 and MaxX >= X0 and MinY <= Y0 and MaxY >= Y0 then
    ScreenPos = UE.FVector2D(X0, Y0)
    return self:CalNearerEdge(bBackFace, X0, Y0, ViewPortX, ViewPortY, XScale, YScale, ScreenPos)
  end
  Y0 = ViewPortY * (1 - YScale)
  X0 = (Y0 - Y2) * (X1 - X2) / (Y1 - Y2) + X2
  if X0 >= ViewPortX * XScale and X0 <= ViewPortX * (1 - XScale) and MinX <= X0 and MaxX >= X0 and MinY <= Y0 and MaxY >= Y0 then
    ScreenPos = UE.FVector2D(X0, Y0)
    return self:CalNearerEdge(bBackFace, X0, Y0, ViewPortX, ViewPortY, XScale, YScale, ScreenPos)
  end
end

function c_UMG_SpecialMovePanel:CalNearerEdge(bBackFace, X0, Y0, ViewPortX, ViewPortY, XScale, YScale, ScreenPos)
  if bBackFace then
    if Y0 > ViewPortY * 0.5 then
      local YOffset = (Y0 - ViewPortY * 0.5) / ViewPortY
      if X0 > ViewPortX * 0.5 then
        local XOffset = (X0 - ViewPortX * 0.5) / ViewPortX
        if YOffset < XOffset then
          ScreenPos = UE.FVector2D(ViewPortX * (1 - XScale), Y0)
        else
          ScreenPos = UE.FVector2D(X0, ViewPortY * (1 - YScale))
        end
      else
        local XOffset = (ViewPortX * 0.5 - X0) / ViewPortX
        if YOffset < XOffset then
          ScreenPos = UE.FVector2D(ViewPortX * XScale, Y0)
        else
          ScreenPos = UE.FVector2D(X0, ViewPortY * (1 - YScale))
        end
      end
    else
      local YOffset = (ViewPortY * 0.5 - Y0) / ViewPortY
      if X0 > ViewPortX * 0.5 then
        local XOffset = (X0 - ViewPortX * 0.5) / ViewPortX
        if YOffset < XOffset then
          ScreenPos = UE.FVector2D(ViewPortX * (1 - XScale), Y0)
        else
          ScreenPos = UE.FVector2D(X0, ViewPortY * YScale)
        end
      else
        local XOffset = (ViewPortX * 0.5 - X0) / ViewPortX
        if YOffset < XOffset then
          ScreenPos = UE.FVector2D(ViewPortX * XScale, Y0)
        else
          ScreenPos = UE.FVector2D(X0, ViewPortY * YScale)
        end
      end
    end
  end
  return ScreenPos
end

function c_UMG_SpecialMovePanel:OnLeaveWorldState(fromState, toState)
end

function c_UMG_SpecialMovePanel:OnShow()
  self:ResetRichText()
end

function c_UMG_SpecialMovePanel:OnHidden()
end

return c_UMG_SpecialMovePanel
