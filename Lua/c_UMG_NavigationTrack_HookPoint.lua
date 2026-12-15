local c_UMG_NavigationTrack_HookPoint = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/Controller/c_UMG_NavigationTrack_Base")
local HookStateType = {
  Searched = 0,
  UnSearched = 1,
  Valid = 2,
  Invalid = 3,
  Executed = 4,
  MAX = 5,
  None = 6
}
local TipTextID = {
  [UE.ESPSpecialMoveUIType.SMUI_RapidAscent] = 1000012183,
  [UE.ESPSpecialMoveUIType.SMUI_RapidDescent] = 1000012184
}

function c_UMG_NavigationTrack_HookPoint:OnInitialize()
  self.CurHookState = HookStateType.None
  self.AnimTable = {
    [HookStateType.Searched] = "Anim_Showup",
    [HookStateType.UnSearched] = "Anim_Interact",
    [HookStateType.Valid] = "Anim_BecameActive",
    [HookStateType.Invalid] = "Anim_InActive",
    [HookStateType.Executed] = "Anim_Active"
  }
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule then
    self.SpecialMoveSystem = CommonUISubModule:GetSubModuleSystem("SpecialMove")
  end
  if self.SpecialMoveSystem then
    self.SpecialMoveSystem.OnSystemActive:Bind(self, self.ResetRichText)
    self.OnHookStateChangedHandle = self.SpecialMoveSystem.OnHookStateChanged:Register(self, self.OnHookStateChanged)
  end
  local NavSubModule = _SP.ModuleManager.CurrentModule.SubModules.NavigationSubModule
  if NavSubModule then
    self.NavSys = NavSubModule:GetSubModuleSystem("Navigation")
  end
  self.NavigationTrackManager = self.ParentSubModule:GetSubModuleSystem("NavigationTrackManager")
  self.NavigationUISystem = self.ParentSubModule:GetSubModuleSystem("NavigationUISystem")
  self:RegisterTick()
  local ViewModel = self.ParentSubModule:GetViewModel()
  if ViewModel then
    ViewModel:OpenWidgetByID(self.ControllerID)
  end
  self:OnRichTextChangedByType()
  self.OnGameSettingChangedHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.ResetRichText)
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.ResetRichText)
  self.SystemHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SM_HookMoveTrigger)
  if self.SystemHandle ~= nil then
    self.OnSMHookMoveTriggerEnableHandle = self.SystemHandle:RegisterOnSystemFunctionEnable(self, self.OnSMHookMoveTriggerEnable)
    self.OnSMHookMoveTriggerDisableHandle = self.SystemHandle:RegisterOnSystemFunctionDisable(self, self.OnSMHookMoveTriggerDisable)
  end
  self:InitCheckHookState()
end

function c_UMG_NavigationTrack_HookPoint:OnUnInitialize()
  local OnSystemActive = self.SpecialMoveSystem and self.SpecialMoveSystem.OnSystemActive
  local ActiveBinding = OnSystemActive and OnSystemActive.callbackinfo
  if nil ~= ActiveBinding and nil ~= OnSystemActive then
    OnSystemActive:UnBind()
  end
  _SP.Logger.LogFormat("[HookUIDebug] WidgetDestroy ControllerID=%s PointID=%s State=%s System=%s", tostring(self.ControllerID), tostring(self.PointID), tostring(self.CurHookState), tostring(self.SpecialMoveSystem))
  self:UnRegisterTick()
  if self.OnHookStateChangedHandle then
    self.SpecialMoveSystem.OnHookStateChanged:UnRegister(self.OnHookStateChangedHandle)
  end
  if self.OnGameSettingChangedHandle then
    _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.OnGameSettingChangedHandle)
  end
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  if self.SystemHandle then
    if self.OnSMHookMoveTriggerEnableHandle then
      self.SystemHandle:UnRegisterOnSystemFunctionEnable(self.OnSMHookMoveTriggerEnableHandle)
    end
    if self.OnSMHookMoveTriggerDisableHandle then
      self.SystemHandle:UnRegisterOnSystemFunctionDisable(self.OnSMHookMoveTriggerDisableHandle)
    end
    self.SystemHandle = nil
  end
end

function c_UMG_NavigationTrack_HookPoint:OnShow()
end

function c_UMG_NavigationTrack_HookPoint:OnHidden()
end

function c_UMG_NavigationTrack_HookPoint:OnSMHookMoveTriggerEnable()
  self:OnStateChanged(self.CurHookState)
end

function c_UMG_NavigationTrack_HookPoint:OnSMHookMoveTriggerDisable()
  self:OnStateChanged(self.CurHookState)
end

function c_UMG_NavigationTrack_HookPoint:OnHookStateChanged(InInstanceID, InHookPointState, InUIType)
  if self.PointID ~= InInstanceID then
    return
  end
  self:OnStateChanged(InHookPointState)
  self:OnRichTextChangedByType(InUIType)
end

function c_UMG_NavigationTrack_HookPoint:OnStateChanged(InHookPointState)
  if self.AnimTable[InHookPointState] == nil then
    return
  end
  if self.CurHookState ~= InHookPointState then
    _SP.Logger.LogFormat("[HookUIDebug] ApplyState ControllerID=%s PointID=%s State=%s->%s Anim=%s", tostring(self.ControllerID), tostring(self.PointID), tostring(self.CurHookState), tostring(InHookPointState), tostring(self.AnimTable[InHookPointState]))
    self.WidgetBP:StopAllAnimations()
    self:PlayAnimation(self.AnimTable[InHookPointState])
  end
  local NoEntryWidget = self.WidgetBP.UMG_NavigationTrack_NoEntry
  if NoEntryWidget then
    local bDisabledByCurrentCharacter = false
    if InHookPointState == HookStateType.Valid then
      local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SM_HookMoveTrigger
      local CurrentCharacter = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.CurrentCharacter
      bDisabledByCurrentCharacter = nil ~= SystemFunctionType and _SP.SystemFunctionController:IsSystemFunctionDisableByReason(SystemFunctionType, CurrentCharacter)
      if bDisabledByCurrentCharacter then
        local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
        if RoleManagerModule then
          local CharacterID = RoleManagerModule:GetCurrentCharacterID()
          if CharacterID then
            _SP.UIManager.UIIconManager:LoadCharacterHeadIcon(CharacterID, self, self.OnLoadCharacterHeadIcon, NoEntryWidget.Image_PlayerHead)
          end
        end
      end
    end
    NoEntryWidget:SetVisibility(bDisabledByCurrentCharacter and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  self.CurHookState = InHookPointState
end

function c_UMG_NavigationTrack_HookPoint:OnLoadCharacterHeadIcon(Texture, ImageWidget)
  if not ImageWidget then
    return
  end
  local ImageMaterial = ImageWidget:GetDynamicMaterial()
  if not ImageMaterial then
    return
  end
  ImageMaterial:SetTextureParameterValue("BaseTexture", Texture)
end

function c_UMG_NavigationTrack_HookPoint:OnRichTextChangedByType(InUIType)
  local TipID = self.RichTextID or 1000012115
  if InUIType and self.UIType ~= InUIType then
    self.UIType = InUIType
    if TipTextID[InUIType] then
      TipID = TipTextID[InUIType]
    end
  end
  if TipID ~= self.RichTextID then
    self.RichTextID = TipID
    self:ResetRichText()
  end
end

function c_UMG_NavigationTrack_HookPoint:ResetRichText()
  if self.RichTextID == nil then
    return
  end
  local Tip = _SP.MultiLanguageManager:GetLanguageTransData(self.RichTextID)
  Tip = _SP.RichTextUtil.TryRichTextConversation(Tip)
  self.WidgetBP.Txt_CouplerLock:SetText(Tip)
end

function c_UMG_NavigationTrack_HookPoint:InitCheckHookState()
  if self.SpecialMoveSystem == nil then
    _SP.Logger.LogFormat("[HookUIDebug] WidgetInit ControllerID=%s PointID=%s Result=SkipNoSystem", tostring(self.ControllerID), tostring(self.PointID))
    return
  end
  local bHasValidHook = self.SpecialMoveSystem:CheckValidHookNotBroadcast()
  local DebugValidIDs = {}
  for ID in pairs(self.SpecialMoveSystem.CurValidHookList) do
    DebugValidIDs[#DebugValidIDs + 1] = tostring(ID)
  end
  table.sort(DebugValidIDs)
  local DebugResult = "SkipNoValidHook"
  if bHasValidHook then
    local NewHookState = self.SpecialMoveSystem:GetHookState(self.PointID)
    DebugResult = "SkipNoStateOrUnchanged"
    if NewHookState and self.CurHookState ~= NewHookState then
      DebugResult = "SkipNoNavContext"
      if self.NavType and self.NavigationTrackManager then
        local PointInfo = self.NavSys:GetNavPointInfo(self.NavType, self.PointID)
        DebugResult = "SkipNoNavPoint"
        if PointInfo then
          self:OnHookStateChanged(self.PointID, NewHookState, PointInfo.CustomData.UIType)
          DebugResult = "Applied"
        end
      end
    end
  end
  local DebugPointInfo = self.NavSys and self.NavType and self.NavSys:GetNavPointInfo(self.NavType, self.PointID)
  local DebugLocation = DebugPointInfo and DebugPointInfo.UIWorldLocation
  _SP.Logger.LogFormat("[HookUIDebug] WidgetInit ControllerID=%s PointID=%s System=%s Result=%s HasValid=%s ValidIDs=[%s] RawState=%s ReadState=%s CurState=%s CoreTick=%s WorldState=%s NavExists=%s Pos=(%s,%s,%s)", tostring(self.ControllerID), tostring(self.PointID), tostring(self.SpecialMoveSystem), DebugResult, tostring(bHasValidHook), table.concat(DebugValidIDs, ","), tostring(self.SpecialMoveSystem.HookStateTable[self.PointID]), tostring(self.SpecialMoveSystem:GetHookState(self.PointID)), tostring(self.CurHookState), tostring(self.SpecialMoveSystem.bCoreTick), tostring(_SP.WorldStateSystem:GetCurrentWorldState()), tostring(nil ~= DebugPointInfo), tostring(DebugLocation and DebugLocation.X), tostring(DebugLocation and DebugLocation.Y), tostring(DebugLocation and DebugLocation.Z))
end

function c_UMG_NavigationTrack_HookPoint:OnTick(DeltaTime)
  self:RefreshDisplay()
end

function c_UMG_NavigationTrack_HookPoint:RefreshDisplay()
  if not (self.NavSys and self.NavigationTrackManager and self.SpecialMoveSystem) or not self.SpecialMoveSystem.SpecialMoveManager then
    return
  end
  local PointInfo = self.NavSys:GetNavPointInfo(self.NavType, self.PointID)
  if PointInfo and PointInfo.CustomData.UIType == UE.ESPSpecialMoveUIType.SMUI_SplineHook then
    local bHasCandidate, SplineHookID, SplineHookLocation = self.SpecialMoveSystem.SpecialMoveManager:GetSplineHookCandidateLocation_CPP()
    if bHasCandidate then
      SplineHookLocation = _SP.TypeConversion.toUEVector(SplineHookLocation)
      local NavParam = self.NavSys:GetNavParam()
      NavParam.WorldID = _SP.ModuleManager:GetSubModule("WorldRegionModule"):GetCurrentWorldID()
      NavParam.WorldLocation = SplineHookLocation
      NavParam.bAutoExitNav = false
      self.NavSys:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.HookPoint, SplineHookID, NavParam)
    end
    self.NavigationTrackManager:OnNavigationUpdateWorldLocationByControllerId(self.ControllerID, PointInfo.UIWorldLocation.X, PointInfo.UIWorldLocation.Y, PointInfo.UIWorldLocation.Z)
  end
end

return c_UMG_NavigationTrack_HookPoint
