local c_UMG_NavigationTrack_UIHookAction = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/Controller/c_UMG_NavigationTrack_Base")
local ANIMATIONS = {
  Showing = "Anim_Showup",
  Valid = "Anim_BecameActive",
  Inactive = "Anim_InActive",
  Executing = "Anim_Active",
  Leaving = "Anim_Interact"
}

function c_UMG_NavigationTrack_UIHookAction:OnInitialize()
  self.NavigationTrackManager = self.ParentSubModule:GetSubModuleSystem("NavigationTrackManager")
  local Module = self:GetOtherSubModule("InteractingObjectSubModule")
  self.HookActionSystem = Module and Module:GetSubModuleSystem("UIHookAction")
  self.HookActionID = self.PointID
  self.AnimationGeneration = 0
  self.bCancelled = false
  self.DesiredState = "Inactive"
  self:RegisterTick()
  if not self.HookActionSystem or not self.HookActionSystem:OnNavigationControllerReady(self.PointID, self) then
    self:CancelPresentation()
    return
  end
  local Data = self.HookActionSystem:GetUIActionDataByHandleID(self.PointID)
  self.ActionName = Data.ActionName
  self:RefreshPrompt()
  self.DeviceHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshPrompt)
  self.SettingHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.RefreshPrompt)
  self.IconLoader = self.ParentSubModule.IconLoader
  self.IconHandle = self.IconLoader:LoadIcon(Data.ActionIcon, self, self.OnIconLoaded)
end

function c_UMG_NavigationTrack_UIHookAction:OnShow()
end

function c_UMG_NavigationTrack_UIHookAction:RefreshPrompt()
  if self.bCancelled then
    return
  end
  local Text = _SP.MultiLanguageManager:GetLanguageTransData(self.ActionName) or ""
  self.WidgetBP.Text_FunBase:SetText(_SP.RichTextUtil.TryRichTextConversation(Text))
  self.WidgetBP.UMG_InputPrompt:WBPSetText(_SP.RichTextUtil.TryRichTextConversation("<RickTextImage_Input Key=\"SpecialMoveAction\">"))
end

function c_UMG_NavigationTrack_UIHookAction:OnIconLoaded(Texture)
  if self.bCancelled or not self.HookActionSystem then
    return
  end
  UE.USPUIFunctionLibrary.SetImageBrushFromTexture(self.WidgetBP.Image_ActionIcon, Texture, false)
  self.bHasShown = true
  if self.WidgetBP.RootPanel then
    self.WidgetBP.RootPanel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:PlayStateAnimation("Showing")
end

function c_UMG_NavigationTrack_UIHookAction:ApplyActionState(State)
  self.DesiredState = State
  if self.bCancelled or not self.bHasShown then
    return
  end
  if self.PresentationState == "Showing" and "Leaving" ~= State and "Executing" ~= State then
    return
  end
  if self.PresentationState ~= State then
    self:PlayStateAnimation(State)
  end
end

function c_UMG_NavigationTrack_UIHookAction:PlayStateAnimation(State)
  self.AnimationGeneration = self.AnimationGeneration + 1
  local Generation = self.AnimationGeneration
  if self.PlayingAnimation then
    self:StopAnimation(self.PlayingAnimation)
  end
  self.PresentationState = State
  self.PlayingAnimation = ANIMATIONS[State]
  local Success = self:PlayUserWidgetAnimation({
    WidgetBP = self.WidgetBP,
    AnimationName = self.PlayingAnimation,
    LuaObject = self,
    Callback = self.OnStateAnimationFinished,
    CallbackParams = {Generation, State}
  })
  if not Success then
    self:OnStateAnimationFinished(Generation, State)
  end
end

function c_UMG_NavigationTrack_UIHookAction:OnStateAnimationFinished(Generation, State)
  if self.bCancelled or Generation ~= self.AnimationGeneration or not self.HookActionSystem then
    return
  end
  self.PlayingAnimation = nil
  if "Showing" == State then
    self.PresentationState = nil
    self.HookActionSystem:OnVisualReady(self.HookActionID, self)
    self:ApplyActionState(self.DesiredState)
  elseif "Executing" == State or "Leaving" == State then
    self.HookActionSystem:OnActionAnimationFinished(self.HookActionID, self, State)
  end
end

function c_UMG_NavigationTrack_UIHookAction:CancelPresentation()
  self.bCancelled = true
  self.AnimationGeneration = (self.AnimationGeneration or 0) + 1
  if self.PlayingAnimation then
    self:StopAnimation(self.PlayingAnimation)
  end
  if self.WidgetBP.RootPanel then
    self.WidgetBP.RootPanel:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_NavigationTrack_UIHookAction:OnUnInitialize()
  self:CancelPresentation()
  self:UnRegisterTick()
  if self.IconHandle then
    self.IconLoader:ReleaseHandle(self.IconHandle)
  end
  if self.DeviceHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.DeviceHandle)
  end
  if self.SettingHandle then
    _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.SettingHandle)
  end
  if self.HookActionSystem then
    self.HookActionSystem:OnNavigationControllerDestroyed(self.HookActionID, self)
  end
  self.HookActionSystem, self.IconLoader, self.IconHandle = nil, nil, nil
  self.NavigationTrackManager, self.NavModule = nil, nil
end

function c_UMG_NavigationTrack_UIHookAction:OnTick()
  if self.bCancelled or not self.NavigationTrackManager then
    return
  end
  self.NavModule = self.NavModule or self:GetOtherSubModule("NavigationSubModule")
  local NavSys = self.NavModule and self.NavModule:GetSubModuleSystem("Navigation")
  local Info = NavSys and NavSys:GetNavPointInfo(self.NavType, self.PointID)
  if Info and Info.UIWorldLocation then
    local P = Info.UIWorldLocation
    self.NavigationTrackManager:OnNavigationUpdateWorldLocationByControllerId(self.ControllerID, P.X, P.Y, P.Z)
  end
end

return c_UMG_NavigationTrack_UIHookAction
