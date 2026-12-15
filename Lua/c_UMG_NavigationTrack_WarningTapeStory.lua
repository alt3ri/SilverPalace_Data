local c_UMG_NavigationTrack_WarningTapeStory = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/Controller/c_UMG_NavigationTrack_Base")
local SP_UILib = UE.USPUIFunctionLibrary

function c_UMG_NavigationTrack_WarningTapeStory:OnInitialize()
  local NavSubModule = _SP.ModuleManager.CurrentModule.SubModules.NavigationSubModule
  if NavSubModule then
    self.NavSys = NavSubModule:GetSubModuleSystem("Navigation")
  end
  self.curAlertValue = -1
  self.NavigationUISystem = self.ParentSubModule:GetSubModuleSystem("NavigationUISystem")
  self:RegisterTick()
  self:RefreshDisplay()
end

function c_UMG_NavigationTrack_WarningTapeStory:OnTick(DeltaTime)
  self:RefreshDisplay()
end

function c_UMG_NavigationTrack_WarningTapeStory:OnUnInitialize()
  self:UnRegisterTick()
end

function c_UMG_NavigationTrack_WarningTapeStory:RefreshDisplay()
  if not self.NavSys then
    local NavSubModule = _SP.ModuleManager.CurrentModule.SubModules.NavigationSubModule
    if NavSubModule then
      self.NavSys = NavSubModule:GetSubModuleSystem("Navigation")
    end
    return
  end
  self:RefreshWarningTapeState()
end

function c_UMG_NavigationTrack_WarningTapeStory:RefreshWarningTapeState()
  if not self.WidgetBP then
    return
  end
  local SneakGameplayModule = self:GetOtherSubModule("SneakGameplay")
  if not SneakGameplayModule then
    return
  end
  local AlertValue = SneakGameplayModule:GetAlertValue(self.PointID)
  if not self.curAlertValue then
    self.curAlertValue = AlertValue
  else
    if self.curAlertValue == AlertValue then
      return
    end
    self.WidgetBP.ProgressBar:SetPercent(AlertValue / 100)
    if AlertValue >= 100 and self.curAlertValue < 100 then
      self:StopAnimation("SwitchBack")
      self:StopAnimation("Alert_Loop")
      self:PlayAnimation("AlertFull_In")
    elseif AlertValue < 100 and self.curAlertValue >= 100 then
      self:StopAnimation("AlertFull_In")
      self:StopAnimation("AlertFull_Loop")
      self:PlayAnimation("SwitchBack")
    end
    self.curAlertValue = AlertValue
  end
end

function c_UMG_NavigationTrack_WarningTapeStory:OnShow()
  if self.WidgetBP and self.WidgetBP.Navigation_In then
    self:PlayAnimation("Navigation_In")
  end
end

function c_UMG_NavigationTrack_WarningTapeStory:OnHidden()
end

function c_UMG_NavigationTrack_WarningTapeStory:Navigation_In_OnAnimationEnd()
  self:PlayAnimation("Alert_Loop")
end

function c_UMG_NavigationTrack_WarningTapeStory:SwitchBack_OnAnimationEnd()
  if self.WidgetBP:IsAnimationPlaying(self.WidgetBP.AlertFull_In) then
    return
  end
  self:PlayAnimation("Alert_Loop")
end

function c_UMG_NavigationTrack_WarningTapeStory:AlertFull_In_OnAnimationEnd()
  if self.WidgetBP:IsAnimationPlaying(self.WidgetBP.SwitchBack) then
    return
  end
  self:PlayAnimation("AlertFull_Loop")
end

return c_UMG_NavigationTrack_WarningTapeStory
