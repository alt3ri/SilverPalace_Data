local c_UMG_MobileOperation_Focus = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_JoystickButton_Base")
local MutexRouteAnimationMap = {
  Normal_In = {"Normal_Out", "Close_Red"},
  Normal_Out = {"Normal_In", "Close_Red"},
  Close_Red = {"Normal_In", "Normal_Out"}
}

function c_UMG_MobileOperation_Focus:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Roulette_CanvasPanel_Yellow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Roulette_CanvasPanel_Red_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Roulette_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Roulette_Image_Ring_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Roulette_Image_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  self:SetWidgetLuaBindingValue("Roulette_CanvasPanel_Red_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Roulette_CanvasPanel_Yellow_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Roulette_Visibility", UE.ESlateVisibility.Collapsed)
  self:OnInitialize_Base()
  self.Timer_EnableCancelFocus = _SP.DeclarationUtil.LuaTimerEvent()
  self.TimeOfEnableCancelFocus = 0.2
  self.Timer_EnableCancelFocus:Bind(self, self.DoNothing)
  self.CurTouchPos_Roulette = UE.FVector2D(0, 0)
  self.EFocusRouletteType = self.ParentSubModule.SubModuleConfig.EFocusRouletteType
  self.CurRouletteType = self.EFocusRouletteType.None
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CurSelectRegionName = nil
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  self.bHasExposeMonster = false
  self.bInObserveHouse = false
  if self.WidgetBP.Roulette and self.WidgetBP.Roulette.Image_RingColor then
    self.Image_RingColorList = self.WidgetBP.Roulette.Image_RingColor:ToTable()
  end
  self.ExposeModule = self:GetOtherSubModule("ExposeModule")
  if self.ExposeModule then
    if self.ExposeModule.MultiCastDelegate_OnObserveUIStateChange then
      self.OnObserveUIStateChangeHandle = self.ExposeModule.MultiCastDelegate_OnObserveUIStateChange:Register(self, self.OnObserveUIStateChange)
    end
    self.ExposeSystem = self.ExposeModule:GetSubModuleSystem("Expose")
    if self.ExposeSystem and self.ExposeSystem.MultiCastDelegate_OnProgressReachMax then
      self.OnProgressReachMaxHandle = self.ExposeSystem.MultiCastDelegate_OnProgressReachMax:Register(self, self.OnProgressReachMax)
    end
    if self.ExposeModule.OnObserveBarShow_Event then
      self.OnObserveBarShowHandle = self.ExposeModule.OnObserveBarShow_Event:Register(self, self.OnObserveBarShow)
    end
    if self.ExposeModule.OnObserveBarHide_Event then
      self.OnObserveBarHideHandle = self.ExposeModule.OnObserveBarHide_Event:Register(self, self.OnObserveBarHide)
    end
  end
  self.HouseRegionModule = self:GetOtherSubModule("HouseRegion")
  if self.HouseRegionModule then
    self.OnHouseObserveUILaunchedHandle = self.HouseRegionModule:RegisterHouseObserveUILaunchedEvent(self, self.OnHouseObserveUILaunched)
    self.OnHouseSubStateChangedHandle = self.HouseRegionModule:RegisterHouseSubStateChangedEvent(self, self.OnHouseSubStateChanged)
  end
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  if self.WidgetBP.Roulette and self.WidgetBP.Roulette.OnTouchedStart then
    self.OnTouchedStartHandle_Roulette = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Roulette.OnTouchedStart, self, self.OnTouchedStart_Roulette)
  end
end

function c_UMG_MobileOperation_Focus:OnUnInitialize()
  self:UnRegisterCoreTick()
  if self.OnProgressReachMaxHandle then
    self.ExposeSystem.MultiCastDelegate_OnProgressReachMax:UnRegister(self.OnProgressReachMaxHandle)
    self.OnProgressReachMaxHandle = nil
  end
  if self.OnObserveUIStateChangeHandle then
    self.ExposeModule.MultiCastDelegate_OnObserveUIStateChange:UnRegister(self.OnObserveUIStateChangeHandle)
    self.OnObserveUIStateChangeHandle = nil
  end
  if self.OnObserveBarShowHandle then
    self.ExposeModule.OnObserveBarShow_Event:UnRegister(self.OnObserveBarShowHandle)
    self.OnObserveBarShowHandle = nil
  end
  if self.OnObserveBarHideHandle then
    self.ExposeModule.OnObserveBarHide_Event:UnRegister(self.OnObserveBarHideHandle)
    self.OnObserveBarHideHandle = nil
  end
  if self.OnHouseObserveUILaunchedHandle then
    self.HouseRegionModule:UnregisterHouseObserveUILaunchedEvent(self.OnHouseObserveUILaunchedHandle)
    self.OnHouseObserveUILaunchedHandle = nil
  end
  if self.OnHouseSubStateChangedHandle then
    self.HouseRegionModule:UnregisterHouseSubStateChangedEvent(self.OnHouseSubStateChangedHandle)
    self.OnHouseSubStateChangedHandle = nil
  end
  if self.OnEnterWorldStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
    self.OnEnterWorldStateHandle = nil
  end
  if self.OnTouchedStartHandle_Roulette then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnTouchedStartHandle_Roulette)
    self.OnTouchedStartHandle_Roulette = nil
  end
  self.IconLoader:UnInitializeIconLoader()
  self:OnUnInitialize_Base()
end

function c_UMG_MobileOperation_Focus:OnShow()
  self:PlayRouletteAnimation("Reset")
  self:SelectRegion()
  self:SetCurRouletteType(self.EFocusRouletteType.None)
end

function c_UMG_MobileOperation_Focus:OnHidden()
  self:UnRegisterCoreTick()
  self:OnHidden_Base()
  self:StopObserveHouse()
end

function c_UMG_MobileOperation_Focus:OnCoreTick(DeltaTime)
  self.Timer_EnableCancelFocus:TickEvent(DeltaTime)
end

function c_UMG_MobileOperation_Focus:OnObserveBarShow()
  self:SetShowSkillsButton(true)
end

function c_UMG_MobileOperation_Focus:OnObserveBarHide()
  self:SetShowSkillsButton(false)
end

function c_UMG_MobileOperation_Focus:OnProgressReachMax()
  if self:IsInExposeState() then
    self:SetCurRouletteType(self.EFocusRouletteType.Expose)
  end
end

function c_UMG_MobileOperation_Focus:OnObserveUIStateChange(bInObserveNPC)
  if bInObserveNPC then
    if self:IsInExposeState() then
      self:SetCurRouletteType(self.EFocusRouletteType.Expose)
    end
  else
    self:SetCurRouletteType(self.EFocusRouletteType.None)
  end
end

function c_UMG_MobileOperation_Focus:OnHouseObserveUILaunched(HouseID, bInObserveHouse)
  if bInObserveHouse then
    local HouseSubState = self.HouseRegionModule:GetHouseSubState(HouseID)
    if HouseSubState == self.HouseRegionModule.SubModuleConfig.EHouseSubState.None then
      self:StartObserveHouse(HouseID)
    end
  else
    self:StopObserveHouse()
  end
end

function c_UMG_MobileOperation_Focus:OnHouseSubStateChanged(HouseID, OldHouseSubState, NewHouseSubState)
  if self.bInObserveHouse and self.HouseID == HouseID and OldHouseSubState == self.HouseRegionModule.SubModuleConfig.EHouseSubState.None then
    self:StopObserveHouse()
  end
end

function c_UMG_MobileOperation_Focus:StartObserveHouse(HouseID)
  if not self.bInObserveHouse then
    self.bInObserveHouse = true
    self.HouseID = HouseID
    self:SetCurRouletteType(self.EFocusRouletteType.House)
    if self.InputSystemModule then
      self.InputSystemModule:SetForbidPlayerLookInput(true)
    end
  end
end

function c_UMG_MobileOperation_Focus:StopObserveHouse()
  if self.bInObserveHouse then
    self.HouseID = nil
    self.bInObserveHouse = false
    self:SetCurRouletteType(self.EFocusRouletteType.None)
    if self.InputSystemModule then
      self.InputSystemModule:SetForbidPlayerLookInput(false)
    end
  end
end

function c_UMG_MobileOperation_Focus:OnEnterWorldState(FromStateObj, ToStateObj)
  local FromWorldState = FromStateObj.EWS
  if FromWorldState == UE.EWorldState.EWS_Focus then
    self:SetCurRouletteType(self.EFocusRouletteType.None)
    self:SetShowSkillsButton(false)
    self:StopObserveHouse()
  end
end

function c_UMG_MobileOperation_Focus:OnTouchedStart()
  if not self.InputSystemModule then
    return
  end
  if self:IsInExposeState() then
    return
  end
  if _SP.WorldStateSystem:GetCurrentWorldState() ~= UE.EWorldState.EWS_Focus then
    self.Timer_EnableCancelFocus:Reset()
    self.Timer_EnableCancelFocus:Start(false, self.TimeOfEnableCancelFocus)
    self:RegisterCoreTick()
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse1, 1, 1, false, UE.ESPInputTriggerType.Pressed)
  end
end

function c_UMG_MobileOperation_Focus:OnTouchedEnd()
  if not self.InputSystemModule then
    return
  end
  if self:IsInExposeState() or self.bInObserveHouse or self.Timer_EnableCancelFocus:IsStart() then
    return
  end
  self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse1, 1, 1, true, UE.ESPInputTriggerType.Released)
end

function c_UMG_MobileOperation_Focus:IsInExposeState()
  if self.ExposeSystem and self.ExposeSystem:GetCurrentObserveInfo() and self.ExposeSystem:IsProgressReachMax() and self.ExposeSystem:IsObserveMonster() then
    return true
  end
  return false
end

function c_UMG_MobileOperation_Focus:OnRegionEntered(RegionName)
  if not self.InputSystemModule then
    return
  end
  self:SelectRegion(RegionName)
end

function c_UMG_MobileOperation_Focus:OnRegionReleased(RegionName)
  if not self.InputSystemModule then
    return
  end
  if "Left" == RegionName then
    if self.CurRouletteType == self.EFocusRouletteType.Expose and self:IsInExposeState() then
      self.bHasExposeMonster = true
      self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse0)
      self:PlayRouletteAnimation("Close_Red")
    elseif self.CurRouletteType == self.EFocusRouletteType.House then
      self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse0)
    end
  elseif "Up" == RegionName then
    if self.CurRouletteType == self.EFocusRouletteType.Expose then
      self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse1)
    elseif self.CurRouletteType == self.EFocusRouletteType.House then
      self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse1, 1, 1, true, UE.ESPInputTriggerType.Released)
    end
  end
  _SP.Logger.Log("c_UMG_MobileOperation_Focus:OnRegionReleased", RegionName)
end

function c_UMG_MobileOperation_Focus:SetCurRouletteType(FocusRouletteType)
  if not self.WidgetBP.Roulette then
    return
  end
  if FocusRouletteType == self.CurRouletteType then
    return
  end
  local PrevWorldState = self.CurRouletteType
  self.CurRouletteType = FocusRouletteType
  if self.CurRouletteType == self.EFocusRouletteType.None then
    if PrevWorldState == self.EFocusRouletteType.Expose then
      if not self.bHasExposeMonster then
        self:PlayRouletteAnimation("Normal_Out")
      end
    elseif PrevWorldState == self.EFocusRouletteType.House then
      self:PlayRouletteAnimation("Normal_Out")
    end
    if self.WidgetBP.SizeBox_SkillsButton then
      self.WidgetBP.SizeBox_SkillsButton:SetRenderOpacity(1)
    end
    if self.WidgetBP.SizeBox_Image then
      self.WidgetBP.SizeBox_Image:SetRenderOpacity(1)
    end
    return
  elseif self.CurRouletteType == self.EFocusRouletteType.Expose then
    if self.CurSelectRegionName == "Left" then
      self:PlayRouletteAnimation("Pressed_Red")
    end
    self.bHasExposeMonster = false
    self:SetWidgetLuaBindingValue("Roulette_CanvasPanel_Red_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Roulette_CanvasPanel_Yellow_Visibility", UE.ESlateVisibility.Collapsed)
    if self.Image_RingColorList and self.Image_RingColorList[2] then
      self:SetWidgetLuaBindingValue("Roulette_Image_Ring_ColorAndOpacity", self.Image_RingColorList[2])
    end
  elseif self.CurRouletteType == self.EFocusRouletteType.House then
    if self.CurSelectRegionName == "Left" then
      self:PlayRouletteAnimation("Pressed_Yellow")
    end
    self:SetWidgetLuaBindingValue("Roulette_CanvasPanel_Red_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Roulette_CanvasPanel_Yellow_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    if self.Image_RingColorList and self.Image_RingColorList[1] then
      self:SetWidgetLuaBindingValue("Roulette_Image_Ring_ColorAndOpacity", self.Image_RingColorList[1])
    end
  end
  if self.WidgetBP.SizeBox_SkillsButton then
    self.WidgetBP.SizeBox_SkillsButton:SetRenderOpacity(0.5)
  end
  if self.WidgetBP.SizeBox_Image then
    self.WidgetBP.SizeBox_Image:SetRenderOpacity(0.5)
  end
  if self.CurSelectRegionName == "Up" then
    self:PlayRouletteAnimation("Pressed_Close")
  end
  local IconPath = self.ParentSubModule.SubModuleConfig.FocusRouletteIconPath[self.CurRouletteType]
  if IconPath then
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadedRouletteIcon)
  end
  self:SetWidgetLuaBindingValue("Roulette_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:PlayRouletteAnimation("Normal_In")
end

function c_UMG_MobileOperation_Focus:OnLoadedRouletteIcon(Texture)
  if not (Texture and self.WidgetBP.Roulette) or not self.WidgetBP.Roulette.Image_Icon then
    return
  end
  self.WidgetBP.Roulette.Image_Icon:SetBrushFromTexture(Texture)
end

function c_UMG_MobileOperation_Focus:PlayRouletteAnimation(AnimationName, bReverse)
  if not (self.WidgetBP.Roulette and AnimationName) or not self.WidgetBP.Roulette[AnimationName] then
    return
  end
  local MutexAnimationList = MutexRouteAnimationMap[AnimationName]
  if MutexAnimationList then
    for _, AnimationName in pairs(MutexAnimationList) do
      self:StopUserWidgetAnimation(self.WidgetBP.Roulette, AnimationName)
    end
  end
  local CallbackFunctionName = "OnRouletteAnimationEnd_" .. AnimationName
  local Args = {
    WidgetBP = self.WidgetBP.Roulette,
    AnimationName = AnimationName
  }
  if type(self[CallbackFunctionName]) == "function" then
    Args.LuaObject = self
    Args.Callback = self[CallbackFunctionName]
  end
  if bReverse then
    Args.AnimationParams = {PlayMode = 1}
  end
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
end

function c_UMG_MobileOperation_Focus:SelectRegion(RegionName)
  if self.CurSelectRegionName == RegionName then
    return
  end
  local PrevRegionName = self.CurSelectRegionName
  self.CurSelectRegionName = RegionName
  if "Left" == PrevRegionName then
    if self.CurRouletteType == self.EFocusRouletteType.Expose then
      self:PlayRouletteAnimation("Pressed_Red", true)
    elseif self.CurRouletteType == self.EFocusRouletteType.House then
      self:PlayRouletteAnimation("Pressed_Yellow", true)
    end
  elseif "Up" == PrevRegionName then
    self:PlayRouletteAnimation("Pressed_Close", true)
  end
  if "Left" == RegionName then
    if self.CurRouletteType == self.EFocusRouletteType.Expose then
      self:PlayRouletteAnimation("Pressed_Red")
    elseif self.CurRouletteType == self.EFocusRouletteType.House then
      self:PlayRouletteAnimation("Pressed_Yellow")
    end
  elseif "Up" == RegionName then
    self:PlayRouletteAnimation("Pressed_Close")
  end
end

function c_UMG_MobileOperation_Focus:OnTouchedStart_Roulette()
  if not (self.WidgetBP.Roulette and self.WidgetBP.Roulette.CurTouchPos) or not self.InputSystemModule then
    return
  end
  if 0 == self.CenterAbsolutePos.X and 0 == self.CenterAbsolutePos.Y then
    self:InitWidgetData()
  end
  self.CurTouchPos_Roulette = self.WidgetBP.Roulette.CurTouchPos
  local Dir = self.CurTouchPos_Roulette - self.CenterAbsolutePos
  local AngleInRadians = UE.UKismetMathLibrary.Atan2(-Dir.Y, Dir.X)
  local HandleAngle = 90 - UE.UKismetMathLibrary.RadiansToDegrees(AngleInRadians)
  if HandleAngle < 0 then
    HandleAngle = HandleAngle + 360
  end
  _SP.Logger.Log("c_UMG_MobileOperation_Focus:OnTouchedStart_Roulette,HandleAngle:", HandleAngle)
  for RegionName, Config in pairs(self.RegionInfoMap) do
    local OffsetAngle = math.fmod(HandleAngle - Config.Start_Angle + 360, 360)
    local OffsetEnd = math.fmod(Config.End_Angle - Config.Start_Angle + 360, 360)
    if OffsetAngle <= OffsetEnd then
      if "Left" == RegionName then
        self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse0)
        self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse0, 1, 1, true, UE.ESPInputTriggerType.Released)
      elseif "Up" == RegionName then
        if self.CurRouletteType == self.EFocusRouletteType.Expose then
          self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse1)
        elseif self.CurRouletteType == self.EFocusRouletteType.House then
          self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse1, 1, 1, true, UE.ESPInputTriggerType.Released)
        end
      end
      return
    end
  end
end

function c_UMG_MobileOperation_Focus:OnRouletteAnimationEnd_Normal_Out()
  self:SetWidgetLuaBindingValue("Roulette_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_MobileOperation_Focus:OnRouletteAnimationEnd_Close_Red()
  self:SetWidgetLuaBindingValue("Roulette_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_MobileOperation_Focus:RegisterCoreTick()
  self:UnRegisterCoreTick()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_MobileOperation_Focus:UnRegisterCoreTick()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_MobileOperation_Focus:DoNothing()
  self:UnRegisterCoreTick()
end

return c_UMG_MobileOperation_Focus
