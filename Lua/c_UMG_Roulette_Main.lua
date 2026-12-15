local c_UMG_Roulette_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local MainSlotPrefix = "UMG_RouletteOptions_"
local MainIconPrefix = "Roulette_Icon_"
local VisIconKeyPrefix = "Vis_Icon_"
local NullIconPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/Roulette/img_Roulette_Null1.img_Roulette_Null1"
local MainWheelSlotCapacity = 8
local AnimSlotChoose = "Anim_RouletteOptions_Choose"
local AnimSlotUnChoose = "Anim_RouletteOptions_UnChoose"
local AnimEnter = "Roulette_Enter"
local AnimFade = "Roulette_Fade"
local DefaultCenterTipsID = 1510000071
local StickDeadZone = 0.8
local SmallWheelClassPath = "Module/CommonSubModule/SubModule_Roulette/Controller/lt_Roulette_Small"

local function IconColorKey(SlotIndex)
  return string.format("IconColor_%02d", SlotIndex)
end

local function WrapAngle(AxisAngle)
  if AxisAngle < 0 then
    return AxisAngle + 360
  end
  if AxisAngle >= 360 then
    return AxisAngle - 360
  end
  return AxisAngle
end

local function CalcSlotIndex(AxisAngle, SlotCount)
  if type(SlotCount) ~= "number" or SlotCount < 1 then
    return 0
  end
  AxisAngle = WrapAngle(AxisAngle)
  local AxisStepDeg = 360.0 / SlotCount
  local HalfStepDeg = AxisStepDeg / 2
  for Index = 1, SlotCount do
    local Mid = (Index - 1) * AxisStepDeg
    local NormLeft = (Mid - HalfStepDeg + 360) % 360
    local NormRight = (Mid + HalfStepDeg + 360) % 360
    if NormLeft < NormRight then
      if AxisAngle >= NormLeft and AxisAngle < NormRight then
        return Index
      end
    elseif AxisAngle >= NormLeft or AxisAngle < NormRight then
      return Index
    end
  end
  return 0
end

local function StickAngle(X, Y)
  return WrapAngle(math.deg(math.atan(X, Y)))
end

function c_UMG_Roulette_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CenterTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    IconColor_01 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Icon_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IconColor_02 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Icon_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IconColor_03 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Icon_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IconColor_04 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Icon_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IconColor_05 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Icon_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IconColor_06 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Icon_6 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IconColor_07 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Icon_7 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IconColor_08 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Icon_8 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CenterTips_Shortcutkey = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CenterTips_Shortcutkey_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    OperationTips_Text_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.NowIndex = 0
  self.IconStatus = {}
  self.RedDotRegisterMap = {}
  self.TextureHandleMap = {}
  self.bInitedIconStatus = false
  self.bPointerWarned = false
  self.SelectedSlot = nil
  self.SelectedIndex = 0
  self:ResetStickTracking()
  self.bSubmitted = false
  self.PlayingClip = nil
  self.LastPhase = nil
  self.DrawnWheels = nil
  self.Session = nil
  self.bIgnoreRouletteClipEnd = false
  self.bMouseActive = false
  self.ScreenCenterX = nil
  self.ScreenCenterY = nil
  self:CreateWheelUnits()
  self:BuildDirectionKeyMap()
  self:RegisterSession()
  self.CommonInEndHandle = self:RegisterCommonInAnimationEndDelegate(self, self.OnCommonInFinished)
  self.CommonOutEndHandle = self:RegisterCommonOutAnimationEndDelegate(self, self.OnCommonOutFinished)
end

function c_UMG_Roulette_Main:OnUnInitialize()
  if self.CommonInEndHandle then
    self:UnRegisterCommonInAnimationEndDelegate(self.CommonInEndHandle)
    self.CommonInEndHandle = nil
  end
  if self.CommonOutEndHandle then
    self:UnRegisterCommonOutAnimationEndDelegate(self.CommonOutEndHandle)
    self.CommonOutEndHandle = nil
  end
  self:StopSelectionTick()
  self:UnregisterSession()
  self:DestroyWheelUnits()
  self:ReleaseMainWheelRedDots()
  self:ReleaseMainWheelIcons()
end

function c_UMG_Roulette_Main:OnShow()
  self:SetWidgetLuaBindingValue("Overlay_Tips_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CenterTips_Shortcutkey_Visibility", UE.ESlateVisibility.Collapsed)
  self:StartSelectionTick()
  self:ApplySession(self:ReadSession())
end

function c_UMG_Roulette_Main:OnHidden()
  self.bIgnoreRouletteClipEnd = true
  self:StopAnimation(AnimEnter)
  self:StopAnimation(AnimFade)
  self.PlayingClip = nil
  self:StopSelectionTick()
  if self.LeftWheel then
    self.LeftWheel:HideRoulette()
    self.LeftWheel:CollapseRoulette()
  end
  if self.RightWheel then
    self.RightWheel:HideRoulette()
    self.RightWheel:CollapseRoulette()
  end
  self:ReleaseMainWheelRedDots()
  self:ReleaseMainWheelIcons()
  local QuickWheel = self:GetQuickWheel()
  local Cfg = self:QWConfig()
  local Phase = self.Session and Cfg and self.Session.Phase
  if QuickWheel and Cfg and (Phase == Cfg.Phase.Opening or Phase == Cfg.Phase.Enter or Phase == Cfg.Phase.Active or Phase == Cfg.Phase.Fade) then
    QuickWheel:NotifyWidgetUnloaded()
  end
end

function c_UMG_Roulette_Main:OnCommonInFinished()
  local QuickWheel = self:GetQuickWheel()
  if QuickWheel and QuickWheel.NotifyCommonInFinished then
    QuickWheel:NotifyCommonInFinished()
  end
end

function c_UMG_Roulette_Main:OnCommonOutFinished()
  local QuickWheel = self:GetQuickWheel()
  if QuickWheel and QuickWheel.NotifyCommonOutFinished then
    QuickWheel:NotifyCommonOutFinished()
  end
end

function c_UMG_Roulette_Main:GetQuickWheel()
  return self:GetOtherSubModule("QuickWheelModule")
end

function c_UMG_Roulette_Main:QWConfig()
  local QuickWheel = self:GetQuickWheel()
  return QuickWheel and QuickWheel.SubModuleConfig or nil
end

function c_UMG_Roulette_Main:RegisterSession()
  local QuickWheel = self:GetQuickWheel()
  if nil == QuickWheel then
    _SP.Logger.LogWarn("c_UMG_Roulette_Main: QuickWheelModule is nil")
    return
  end
  self.SessionBind = QuickWheel:RegisterSessionChanged(self, self.OnSessionChanged)
end

function c_UMG_Roulette_Main:UnregisterSession()
  local QuickWheel = self:GetQuickWheel()
  if QuickWheel and self.SessionBind then
    QuickWheel:UnRegisterSessionChanged(self.SessionBind)
  end
  self.SessionBind = nil
end

function c_UMG_Roulette_Main:ReadSession()
  local QuickWheel = self:GetQuickWheel()
  if nil == QuickWheel then
    return nil
  end
  return QuickWheel:GetSession()
end

function c_UMG_Roulette_Main:OnSessionChanged()
  if self.bIsShow ~= true then
    return
  end
  self:ApplySession(self:ReadSession())
end

function c_UMG_Roulette_Main:ApplySession(Session)
  self.Session = Session
  if nil == Session then
    return
  end
  local Cfg = self:QWConfig()
  if nil == Cfg then
    return
  end
  if Session.Wheels ~= self.DrawnWheels then
    self.DrawnWheels = Session.Wheels
    self:ResetStickTracking()
    self:ApplyWheels(Session)
    self:ClearSelection()
  end
  if (Session.Phase == Cfg.Phase.Enter or Session.Phase == Cfg.Phase.Active) and Session.bSubmitRequested == true then
    self:SubmitSelection(self.SelectedSlot or Cfg.WheelSlot.Main, self.SelectedIndex or 0, "SwitchRelease")
    return
  end
  self:ApplyPhase(Session.Phase)
end

function c_UMG_Roulette_Main:ApplyWheels(Session)
  local Cfg = self:QWConfig()
  if nil == Cfg then
    return
  end
  local Slot = Cfg.WheelSlot
  local Wheels = Session.Wheels or {}
  local Phase = Cfg.Phase
  local bPresentNow = Session.Phase == Phase.Active
  local MainWheel = Wheels[Slot.Main]
  self:RefreshMainWheel(MainWheel and MainWheel.Items or {})
  self:RefreshInputPrompt(Session.DisplayType)
  local LeftWheel = Wheels[Slot.Left]
  if self.LeftWheel then
    self.LeftWheel:RefreshRouletteBoxs(LeftWheel and LeftWheel.Items or nil, LeftWheel and LeftWheel.CanSwitchPage == true, bPresentNow)
  end
  local RightWheel = Wheels[Slot.Right]
  if self.RightWheel then
    self.RightWheel:RefreshRouletteBoxs(RightWheel and RightWheel.Items or nil, RightWheel and RightWheel.CanSwitchPage == true, bPresentNow)
  end
end

function c_UMG_Roulette_Main:ApplyPhase(NextPhase)
  local Cfg = self:QWConfig()
  if nil == Cfg or nil == NextPhase or NextPhase == self.LastPhase then
    return
  end
  local Phase = Cfg.Phase
  local Previous = self.LastPhase
  _SP.Logger.LogFormat("[QuickWheel] apply phase from=%s to=%s", tostring(Previous), tostring(NextPhase))
  self.LastPhase = NextPhase
  if NextPhase == Phase.Enter then
    self.bSubmitted = false
    self:ResetStickTracking()
    if Previous ~= Phase.Fade then
      self:ClearSelection()
    end
    self:PlaceMouseAtScreenCenter()
    self:PlayRouletteClip("Enter")
  elseif NextPhase == Phase.Fade then
    self:PlayRouletteClip("Fade")
  elseif NextPhase == Phase.Closed and nil ~= Previous then
    self:RequestExit()
  end
end

function c_UMG_Roulette_Main:RequestExit()
  if self.ParentSubModule and self.ParentSubModule.TryExitSystem then
    self.ParentSubModule:TryExitSystem()
  end
end

function c_UMG_Roulette_Main:PlayRouletteClip(ClipName)
  self.bIgnoreRouletteClipEnd = true
  if "Enter" == ClipName then
    self:StopAnimation(AnimFade)
  else
    self:StopAnimation(AnimEnter)
  end
  self.bIgnoreRouletteClipEnd = false
  self.PlayingClip = ClipName
  _SP.Logger.LogFormat("[QuickWheel] play clip=%s", tostring(ClipName))
  local AnimationName = "Enter" == ClipName and AnimEnter or AnimFade
  local Callback = "Enter" == ClipName and self.OnRouletteEnterFinished or self.OnRouletteFadeFinished
  local bPlayed = self:PlayUserWidgetAnimation({
    WidgetBP = self.WidgetBP,
    AnimationName = AnimationName,
    LuaObject = self,
    Callback = Callback
  })
  self:PlaySmallWheelWithClip(ClipName)
  if true ~= bPlayed then
    Callback(self)
  end
end

function c_UMG_Roulette_Main:PlaySmallWheelWithClip(ClipName)
  local Wheels = {
    self.LeftWheel,
    self.RightWheel
  }
  for _, Wheel in ipairs(Wheels) do
    if Wheel then
      if "Enter" == ClipName then
        Wheel:PlayIn()
      else
        Wheel:PlayOut()
      end
    end
  end
end

function c_UMG_Roulette_Main:OnRouletteEnterFinished()
  if self.bIgnoreRouletteClipEnd or self.PlayingClip ~= "Enter" then
    return
  end
  self.PlayingClip = nil
  local QuickWheel = self:GetQuickWheel()
  if QuickWheel then
    QuickWheel:NotifyEnterFinished()
  end
end

function c_UMG_Roulette_Main:OnRouletteFadeFinished()
  if self.bIgnoreRouletteClipEnd or self.PlayingClip ~= "Fade" then
    return
  end
  self.PlayingClip = nil
  local QuickWheel = self:GetQuickWheel()
  if QuickWheel then
    QuickWheel:NotifyFadeFinished()
  end
end

function c_UMG_Roulette_Main:CanSelect()
  local Cfg = self:QWConfig()
  local Phase = self.Session and Cfg and self.Session.Phase
  return Phase == Cfg.Phase.Enter or Phase == Cfg.Phase.Active
end

function c_UMG_Roulette_Main:BuildDirectionKeyMap()
  self.DirectionKeyMap = {}
  local Cfg = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local KeyMap = Cfg and Cfg.SmallWheelInputLogicKey
  if type(KeyMap) ~= "table" then
    return
  end
  for Slot, DirectionKeys in pairs(KeyMap) do
    if type(DirectionKeys) == "table" then
      for Index, LogicKey in pairs(DirectionKeys) do
        self.DirectionKeyMap[LogicKey] = {Slot = Slot, Index = Index}
      end
    end
  end
end

function c_UMG_Roulette_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if nil == UIInputEvent then
    return false
  end
  local LogicKey = UIInputEvent.InputLogicKey
  local InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  if LogicKey == InputLogicKey.LK_Gamepad_RightAxis then
    if bIsTrigger then
      self:LatchRightStick(UIInputEvent.AxisValue.X, UIInputEvent.AxisValue.Y)
    else
      self:LatchRightStick(0, 0)
    end
    return true
  end
  local Direction = self.DirectionKeyMap and self.DirectionKeyMap[LogicKey]
  if Direction then
    if bIsTrigger then
      self:OnDirectionKey(Direction.Slot, Direction.Index)
    else
      local Wheel = self:CanSelect() and self.Session.Wheels and self.Session.Wheels[Direction.Slot]
      if Wheel then
        self:SubmitSelection(Direction.Slot, Direction.Index, "Direction")
      end
    end
    return true
  end
  return false
end

function c_UMG_Roulette_Main:OnDirectionKey(Slot, Index)
  if not self:CanSelect() then
    return
  end
  local Wheel = self.Session.Wheels and self.Session.Wheels[Slot]
  if nil == Wheel then
    return
  end
  self:SetExclusiveSelection(Slot, Index, nil)
end

function c_UMG_Roulette_Main:ResetStickTracking()
  self.bStickEngaged = false
  self.LastStickIndex = nil
  self.bHasStickSample = false
  self.StickSampleX = nil
  self.StickSampleY = nil
end

function c_UMG_Roulette_Main:LatchRightStick(X, Y)
  self.bHasStickSample = true
  self.StickSampleX = X
  self.StickSampleY = Y
end

function c_UMG_Roulette_Main:ConsumeRightStick()
  local Cfg = self:QWConfig()
  if not (nil ~= Cfg and nil ~= self.Session and self:CanSelect()) or self.bSubmitted then
    return
  end
  if self.Session.DisplayType ~= Cfg.WheelDisplayType.Gamepad then
    self:ResetStickTracking()
    return
  end
  if self.bHasStickSample ~= true then
    self:ConfirmStickSelection()
    return
  end
  local X = self.StickSampleX or 0
  local Y = self.StickSampleY or 0
  self.bHasStickSample = false
  self.StickSampleX = nil
  self.StickSampleY = nil
  local Length = math.sqrt(X * X + Y * Y)
  if Length < StickDeadZone then
    self:ConfirmStickSelection()
    return
  end
  local Angle = StickAngle(X, Y)
  local Index = CalcSlotIndex(Angle, MainWheelSlotCapacity)
  self.bStickEngaged = true
  self.LastStickIndex = Index
  self:SetExclusiveSelection(Cfg.WheelSlot.Main, Index, Angle)
end

function c_UMG_Roulette_Main:ConfirmStickSelection()
  if self.bStickEngaged ~= true then
    return
  end
  local Cfg = self:QWConfig()
  local Index = self.LastStickIndex
  self.bStickEngaged = false
  self.LastStickIndex = nil
  if nil == Cfg or type(Index) ~= "number" or Index <= 0 then
    return
  end
  self:SubmitSelection(Cfg.WheelSlot.Main, Index, "Stick")
  if not self.bSubmitted then
    self:ClearSelection()
  end
end

function c_UMG_Roulette_Main:SubmitSelection(Slot, Index, Source)
  if self.bSubmitted or not self:CanSelect() then
    return
  end
  local QuickWheel = self:GetQuickWheel()
  if nil == QuickWheel then
    return
  end
  _SP.Logger.LogFormat("[QuickWheel] submit source=%s slot=%s index=%s", tostring(Source), tostring(Slot), tostring(Index))
  if QuickWheel:SubmitSelection(Slot, Index, Source) == true then
    self.bSubmitted = true
  end
end

function c_UMG_Roulette_Main:SetExclusiveSelection(Slot, Index, Angle)
  if not self:CanSelect() then
    return
  end
  local Cfg = self:QWConfig()
  if nil == Cfg then
    return
  end
  local WheelSlot = Cfg.WheelSlot
  self.SelectedSlot = Slot
  self.SelectedIndex = Index
  if Slot == WheelSlot.Main then
    self:SetPointerVisible(0 ~= Index)
    if type(Angle) == "number" then
      self:SetPointerAngle(Angle)
    end
    self:SetMainWheelSelectedIndex(Index)
  else
    self:SetPointerVisible(false)
    self:SetMainWheelSelectedIndex(0)
  end
  if self.LeftWheel then
    self.LeftWheel:SetSelectedIndex(Slot == WheelSlot.Left and Index or 0)
  end
  if self.RightWheel then
    self.RightWheel:SetSelectedIndex(Slot == WheelSlot.Right and Index or 0)
  end
end

function c_UMG_Roulette_Main:ClearSelection()
  local Cfg = self:QWConfig()
  self.SelectedSlot = Cfg and Cfg.WheelSlot.Main or nil
  self.SelectedIndex = 0
  self:SetPointerVisible(false)
  self:SetMainWheelSelectedIndex(0)
  if self.LeftWheel then
    self.LeftWheel:SetSelectedIndex(0)
  end
  if self.RightWheel then
    self.RightWheel:SetSelectedIndex(0)
  end
end

function c_UMG_Roulette_Main:StartSelectionTick()
  if self.SelectionTickHandle then
    return
  end
  self.SelectionTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnSelectionTick)
end

function c_UMG_Roulette_Main:StopSelectionTick()
  if self.SelectionTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.SelectionTickHandle)
    self.SelectionTickHandle = nil
  end
end

function c_UMG_Roulette_Main:OnSelectionTick()
  self:ConsumeRightStick()
  self:ConsumeMouseSelection()
end

function c_UMG_Roulette_Main:PlaceMouseAtScreenCenter()
  local Cfg = self:QWConfig()
  if nil == Cfg or nil == self.Session or self.Session.DisplayType ~= Cfg.WheelDisplayType.KeyboardMouse then
    self.ScreenCenterX = nil
    self.ScreenCenterY = nil
    return
  end
  local PlayerController = UE.UGameplayStatics.GetPlayerController(_SP.GetWorld(), 0)
  local ScreenSize = UE.UWidgetLayoutLibrary.GetViewportSize(PlayerController)
  if nil == ScreenSize then
    self.ScreenCenterX = nil
    self.ScreenCenterY = nil
    return
  end
  self.ScreenCenterX = ScreenSize.X / 2
  self.ScreenCenterY = ScreenSize.Y / 2
  if PlayerController then
    PlayerController:SetMouseLocation(math.ceil(self.ScreenCenterX), math.ceil(self.ScreenCenterY))
  end
  self:SyncMouseActiveFromWidgets()
end

function c_UMG_Roulette_Main:SyncMouseActiveFromWidgets()
  local WidgetBP = self.WidgetBP
  local Overlay = WidgetBP and WidgetBP.Button_Overlay
  local CenterButton = WidgetBP and WidgetBP.Button_Center
  local bOverlay = Overlay and Overlay.IsHovered and Overlay:IsHovered() == true
  local bCenter = CenterButton and CenterButton.IsHovered and CenterButton:IsHovered() == true
  if bCenter then
    self.bMouseActive = false
  else
    self.bMouseActive = true == bOverlay
  end
end

function c_UMG_Roulette_Main:ConsumeMouseSelection()
  local Cfg = self:QWConfig()
  if not (nil ~= Cfg and self:CanSelect()) or self.Session.DisplayType ~= Cfg.WheelDisplayType.KeyboardMouse then
    return
  end
  local InputSystem = self:GetOtherSubModule("InputSystem")
  if nil == InputSystem or nil == self.ScreenCenterX or nil == self.ScreenCenterY then
    return
  end
  local LocationX, LocationY = InputSystem:GetActivePointInScreenSpace()
  if self.bMouseActive ~= true or 0 == LocationX and 0 == LocationY then
    self:SetExclusiveSelection(Cfg.WheelSlot.Main, 0, 0)
    return
  end
  if type(LocationX) ~= "number" or type(LocationY) ~= "number" then
    self:SetExclusiveSelection(Cfg.WheelSlot.Main, 0, 0)
    return
  end
  local DeltaX = LocationX - self.ScreenCenterX
  local DeltaY = LocationY - self.ScreenCenterY
  local AxisAngle = math.deg(math.atan(DeltaY, DeltaX))
  if AxisAngle < 0 then
    AxisAngle = AxisAngle + 360
  end
  AxisAngle = (AxisAngle + 90) % 360
  self:SetExclusiveSelection(Cfg.WheelSlot.Main, CalcSlotIndex(AxisAngle, MainWheelSlotCapacity), AxisAngle)
end

function c_UMG_Roulette_Main:BindEvent_Button_Overlay_OnHovered()
  self.bMouseActive = true
end

function c_UMG_Roulette_Main:BindEvent_Button_Overlay_OnUnhovered()
  self.bMouseActive = false
end

function c_UMG_Roulette_Main:BindEvent_Button_Center_OnHovered()
  self.bMouseActive = false
end

function c_UMG_Roulette_Main:BindEvent_Button_Center_OnUnhovered()
  self.bMouseActive = true
end

function c_UMG_Roulette_Main:RefreshMainWheel(ItemArray)
  self:ReleaseMainWheelRedDots()
  self:ReleaseMainWheelIcons()
  self.IconStatus = {}
  self.NowIndex = 0
  self.bInitedIconStatus = false
  for SlotIndex = 1, MainWheelSlotCapacity do
    self:SetMainWheelSlotColor(SlotIndex, self.ViewModel.PrevIewColor_3)
    self:SetWidgetLuaBindingValue(VisIconKeyPrefix .. SlotIndex, UE.ESlateVisibility.Collapsed)
    self:SetMainWheelSlotAnimation(SlotIndex, AnimSlotUnChoose)
    local Item = type(ItemArray) == "table" and ItemArray[SlotIndex] or nil
    if nil ~= Item and type(Item) ~= "table" then
      _SP.Logger.LogWarn("c_UMG_Roulette_Main:RefreshMainWheel invalid item, SlotIndex=%s", tostring(SlotIndex))
      Item = nil
    end
    self:RefreshMainWheelSlot(SlotIndex, Item)
  end
  self:SetWidgetLuaBindingLocalizedText("CenterTips_Text", DefaultCenterTipsID)
  self:RefreshInputPrompt(self.Session and self.Session.DisplayType)
  self.bInitedIconStatus = true
end

function c_UMG_Roulette_Main:RefreshInputPrompt(DisplayType)
  local Cfg = self:QWConfig()
  local Display = Cfg and Cfg.WheelDisplayType
  local Tips = -1
  if Display and DisplayType == Display.Gamepad then
    Tips = 1000001018
  elseif Display and DisplayType == Display.KeyboardMouse then
    Tips = 1000001102
  end
  local InputPrompt = self.WidgetBP.UMG_InputPrompt
  if nil == InputPrompt then
    _SP.Logger.LogWarn("c_UMG_Roulette_Main:RefreshInputPrompt UMG_InputPrompt is nil")
  elseif Tips <= 0 then
    InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    InputPrompt:WBPSetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(Tips)))
  end
end

function c_UMG_Roulette_Main:RefreshMainWheelSlot(SlotIndex, Item)
  local SystemJumpID = type(Item) == "table" and Item.SystemJumpID or nil
  local bIsUnlock = false
  local bIsEnable = false
  local IconPath = NullIconPath
  local SystemName = DefaultCenterTipsID
  if nil ~= SystemJumpID then
    bIsUnlock = _SP.SystemFunctionController:IsSystemJumpUnlock(SystemJumpID)
    bIsEnable = _SP.SystemFunctionController:IsSystemJumpEnable(SystemJumpID)
    if bIsUnlock then
      SystemName = Item.SystemName or DefaultCenterTipsID
      if type(Item.IconPath) == "string" and Item.IconPath ~= "" then
        IconPath = Item.IconPath
      end
    end
  end
  self.IconStatus[SlotIndex] = {
    bIsUnlock = bIsUnlock,
    bIsEnable = bIsEnable,
    SystemJumpID = SystemJumpID,
    SystemName = SystemName
  }
  self:SetMainWheelSlotColor(SlotIndex, self.ViewModel.PrevIewColor_6)
  if not bIsUnlock then
    self:SetMainWheelSlotColor(SlotIndex, self.ViewModel.PrevIewColor_3)
  end
  self:SetWidgetLuaBindingValue(VisIconKeyPrefix .. SlotIndex, UE.ESlateVisibility.Collapsed)
  local IconWidget = self.WidgetBP[MainIconPrefix .. SlotIndex]
  local ChildWidget = IconWidget and IconWidget.Icon or nil
  if nil == ChildWidget then
    _SP.Logger.LogWarn("c_UMG_Roulette_Main:RefreshMainWheel icon widget missing, SlotIndex=%s, Name=%s", tostring(SlotIndex), MainIconPrefix .. SlotIndex)
    return
  end
  if bIsUnlock and Item.RedDotEnum and IconWidget.UMG_Common_RedDot then
    local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
    local QuickWheel = self:GetQuickWheel()
    if RedDotUIModule and QuickWheel then
      local DynamicIDMap = QuickWheel:GetRedDotEnumDynamicIDMap(Item.RedDotEnum)
      self.RedDotRegisterMap[SlotIndex] = self.RedDotRegisterMap[SlotIndex] or {}
      if DynamicIDMap then
        for DynamicID, _ in pairs(DynamicIDMap) do
          local RegisterID = RedDotUIModule:RegisterRedDotWidget(DynamicID, IconWidget.UMG_Common_RedDot)
          if RegisterID then
            local Length = #self.RedDotRegisterMap[SlotIndex]
            self.RedDotRegisterMap[SlotIndex][Length + 1] = RegisterID
          end
        end
      else
        local RegisterID = RedDotUIModule:RegisterRedDotWidget(Item.RedDotEnum, IconWidget.UMG_Common_RedDot)
        if RegisterID then
          local Length = #self.RedDotRegisterMap[SlotIndex]
          self.RedDotRegisterMap[SlotIndex][Length + 1] = RegisterID
        end
      end
    end
  end
  local Handle = _SP.LoadManager:AsyncLoadAsset(IconPath, self, self.OnLoadMainWheelIcon, {ChildWidget, SlotIndex}, "Roulette")
  if Handle and Handle > 0 then
    self.TextureHandleMap[SlotIndex] = Handle
  end
end

function c_UMG_Roulette_Main:SetMainWheelSelectedIndex(Index)
  if self.bInitedIconStatus ~= true then
    return
  end
  if type(Index) ~= "number" or Index < 0 or Index > MainWheelSlotCapacity then
    _SP.Logger.LogWarn("c_UMG_Roulette_Main:SetMainWheelSelectedIndex invalid Index=%s", tostring(Index))
    Index = 0
  end
  if Index == self.NowIndex then
    return
  end
  local LastIndex = self.NowIndex
  local LastInfo = 0 ~= LastIndex and self.IconStatus[LastIndex] or nil
  if LastInfo then
    if LastInfo.bIsUnlock then
      self:SetMainWheelSlotColor(LastIndex, self.ViewModel.PrevIewColor_6)
    end
    self:SetMainWheelSlotAnimation(LastIndex, AnimSlotUnChoose)
  end
  self.NowIndex = Index
  if 0 == Index then
    self:SetWidgetLuaBindingLocalizedText("CenterTips_Text", DefaultCenterTipsID)
    return
  end
  local Info = self.IconStatus[Index]
  if nil == Info then
    return
  end
  if Info.bIsUnlock then
    self:SetMainWheelSlotColor(Index, self.ViewModel.PrevIewColor_10)
  end
  self:SetMainWheelSlotAnimation(Index, AnimSlotChoose)
  self:SetWidgetLuaBindingLocalizedText("CenterTips_Text", Info.SystemName)
end

function c_UMG_Roulette_Main:SetMainWheelSlotColor(SlotIndex, Color)
  self:SetWidgetLuaBindingValue(IconColorKey(SlotIndex), Color)
end

function c_UMG_Roulette_Main:SetMainWheelSlotAnimation(SlotIndex, AnimationName)
  local SlotWidget = self.WidgetBP[MainSlotPrefix .. SlotIndex]
  if nil == SlotWidget then
    _SP.Logger.LogWarn("c_UMG_Roulette_Main:SetMainWheelSlotAnimation slot widget missing, Name=%s", MainSlotPrefix .. SlotIndex)
    return
  end
  local OppositeName = AnimationName == AnimSlotChoose and AnimSlotUnChoose or AnimSlotChoose
  self:StopUserWidgetAnimation(SlotWidget, OppositeName)
  self:PlayUserWidgetAnimation({WidgetBP = SlotWidget, AnimationName = AnimationName})
end

function c_UMG_Roulette_Main:GetPointerWidget()
  local Pointer = self.WidgetBP.Roulette_Pointer
  if nil == Pointer and self.bPointerWarned ~= true then
    self.bPointerWarned = true
    _SP.Logger.LogWarn("c_UMG_Roulette_Main: Roulette_Pointer is nil")
  end
  return Pointer
end

function c_UMG_Roulette_Main:SetPointerAngle(Angle)
  if type(Angle) ~= "number" then
    return
  end
  local Pointer = self:GetPointerWidget()
  if Pointer then
    Pointer:SetRenderTransformAngle(Angle)
  end
end

function c_UMG_Roulette_Main:SetPointerVisible(bVisible)
  local Pointer = self:GetPointerWidget()
  if Pointer then
    Pointer:SetVisibility(bVisible and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Roulette_Main:ReleaseMainWheelRedDots()
  if next(self.RedDotRegisterMap) == nil then
    return
  end
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    for _, RegisterIDList in pairs(self.RedDotRegisterMap) do
      for _, RegisterID in pairs(RegisterIDList) do
        RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
      end
    end
  end
  self.RedDotRegisterMap = {}
end

function c_UMG_Roulette_Main:ReleaseMainWheelIcons()
  for SlotIndex, Handle in pairs(self.TextureHandleMap) do
    _SP.LoadManager:ReleaseLoadHandle(Handle)
    self.TextureHandleMap[SlotIndex] = nil
  end
end

function c_UMG_Roulette_Main:OnLoadMainWheelIcon(DelegateID, Texture, ChildWidget, SlotIndex, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_Roulette_Main:OnLoadMainWheelIcon load failed, SlotIndex=%s, ErrorCode=%s", tostring(SlotIndex), tostring(ErrorCode))
    return
  end
  if nil == Texture or nil == ChildWidget then
    return
  end
  ChildWidget:SetBrushFromTexture(Texture)
end

function c_UMG_Roulette_Main:CreateWheelUnits()
  local Cfg = self:QWConfig()
  if nil == Cfg then
    _SP.Logger.LogWarn("c_UMG_Roulette_Main:CreateWheelUnits QuickWheel config is nil")
    return
  end
  local WheelClass = _SP.MakeClass(SmallWheelClassPath)
  self.LeftWheel = WheelClass.New(self.WidgetBP, Cfg.WheelSlot.Left)
  self.RightWheel = WheelClass.New(self.WidgetBP, Cfg.WheelSlot.Right)
end

function c_UMG_Roulette_Main:DestroyWheelUnits()
  if self.LeftWheel then
    self.LeftWheel:OnDestruct()
    self.LeftWheel = nil
  end
  if self.RightWheel then
    self.RightWheel:OnDestruct()
    self.RightWheel = nil
  end
end

return c_UMG_Roulette_Main
